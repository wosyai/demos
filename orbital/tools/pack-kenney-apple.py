"""Prepare the exact existing Apple mesh and unmodified color map for native upload."""
from hashlib import sha256
from math import isfinite, sqrt
import json
import struct
from pathlib import Path
import sys

EXPECTED = "80617eb699d267f4bc377415aff8e5397de4184b88d43974501b11bc3b5f33a1"


def require(check, label):
    if not check:
        raise ValueError(f"Unexpected pinned Kenney Apple: {label}")


def prepare(source):
    require(sha256(source).hexdigest() == EXPECTED, "SHA256")
    require(struct.unpack_from("<4sII", source) == (b"glTF", 2, len(source)), "GLB header")
    size, kind = struct.unpack_from("<I4s", source, 12)
    require(kind == b"JSON", "JSON chunk")
    meta = json.loads(source[20:20 + size])
    count, kind = struct.unpack_from("<I4s", source, 20 + size)
    require(kind == b"BIN\0" and 28 + size + count == len(source), "binary chunk")
    raw = memoryview(source)[28 + size:]
    require(meta["nodes"] == [{"mesh": 0, "name": "apple"}], "authored scene")
    primitive, = meta["meshes"][0]["primitives"]
    require(primitive.get("mode", 4) == 4 and primitive["material"] == 0, "triangle/material")
    material, = meta["materials"]
    require(material["pbrMetallicRoughness"]["baseColorTexture"]["index"] == 0, "base-color texture")

    def segment(index):
        view = meta["bufferViews"][index]
        offset, length = view.get("byteOffset", 0), view["byteLength"]
        require(view["buffer"] == 0 and 0 <= offset <= offset + length <= len(raw), "buffer view")
        return raw[offset:offset + length]

    def accessor(index, tag, component, width):
        row = meta["accessors"][index]
        require(row["type"] == tag and row["componentType"] == component and "sparse" not in row, "accessor")
        require(meta["bufferViews"][row["bufferView"]].get("byteStride", width) == width, "packed accessor stride")
        view = segment(row["bufferView"])
        start, size = row.get("byteOffset", 0), row["count"] * width
        require(0 <= start <= start + size <= len(view), "accessor bounds")
        return view[start:start + size]

    attributes = primitive["attributes"]
    points = list(struct.iter_unpack("<3f", accessor(attributes["POSITION"], "VEC3", 5126, 12)))
    normals = list(struct.iter_unpack("<3f", accessor(attributes["NORMAL"], "VEC3", 5126, 12)))
    uv = list(struct.iter_unpack("<2f", accessor(attributes["TEXCOORD_0"], "VEC2", 5126, 8)))
    indices = bytes(accessor(primitive["indices"], "SCALAR", 5121, 1))
    require(len(points) == len(normals) == len(uv) == 252 and len(indices) == 408 and max(indices) < len(points), "counts")
    require(all(isfinite(n) for group in (points, normals, uv) for row in group for n in row), "finite geometry")
    axes = list(zip(*points))
    center = [(min(a) + max(a)) * .5 for a in axes]
    centered = [tuple(x - c for x, c in zip(point, center)) for point in points]
    envelope = max(sqrt(sum(x*x for x in point)) for point in centered)
    require(isfinite(envelope) and envelope > 0, "unit-radius envelope")
    geometry = bytearray(struct.pack("<4sIII", b"KAPL", 1, len(points), len(indices)))
    for point, normal, texel in zip(centered, normals, uv):
        geometry += struct.pack("<8f", *(x / envelope for x in point), *normal, *texel)
    geometry += indices
    texture = meta["textures"][0]["source"]
    view = meta["images"][texture]
    texels = bytes(segment(view["bufferView"]))
    require(view["mimeType"] == "image/png" and texels.startswith(b"\x89PNG\r\n\x1a\n"), "original PNG")
    return geometry, texels


if __name__ == "__main__":
    original, mesh, texture = map(Path, sys.argv[1:])
    geometry, texels = prepare(original.read_bytes())
    mesh.write_bytes(geometry)
    texture.write_bytes(texels)
    print(f"PASS exact Kenney apple: 252 source vertices, 408 indices, {len(texels)} original color-map bytes")
