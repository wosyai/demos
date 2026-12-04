#!/usr/bin/env python3
"""Bake exterior-only rack panels into existing spacecraft mesh records."""
import argparse
import hashlib
import math
from pathlib import Path
import struct

BASE = "beabad87c0890b62813b91e280ad6d4035ff64f521850fbf9d15144f3d6e57f7"
TABLE, VERTICES, INDICES, BOUNDS = 1848, 212608, 19788, 2016
VERTEX_BYTES = 32
RACKS = {111: ("cooling", 4, 2), 112: ("cooling", 4, 2), 113: ("cooling", 4, 2),
         218: ("relay", 3, 2), 222: ("relay", 3, 1), 311: ("power", 4, 1)}
SHELL = {
    "cooling": (.29, .36, .39, .649), "relay": (.26, .31, .38, .649),
    "power": (.34, .33, .37, .649),
}
TRAY_TAG = .64625  # Material ABI: station_material.w profile lane 120.
TRAY = {
    "cooling": (.28, .38, .40, TRAY_TAG), "relay": (.31, .39, .48, TRAY_TAG),
    "power": (.40, .37, .35, TRAY_TAG),
}
VENT = (.083, .12, .15, .652)
FRAME = (.48, .56, .60, .649)
POWER_BUS = (.64, .53, .36, .649)
LED = {
    "cooling": (.13, .78, .48), "relay": (.16, .53, .96), "power": (.31, .60, .96),
}


def rack(record, style, rows, frame_count):
    ident, *rest = record
    ident = int(ident)
    origin, radii = rest[:3], rest[3:6]
    vertex, index = [], []

    def panel(axis, sign, rect, inset, color):
        u, v = (axis + 1) % 3, (axis + 2) % 3
        left, bottom, right, top = rect
        coords = [(left, bottom), (right, bottom), (right, top), (left, top)]
        if sign < 0:
            coords.reverse()
        start = len(vertex)
        for a, b in coords:
            p = origin.copy()
            p[axis] += sign * radii[axis] * (1 - inset)
            p[u] += a * radii[u]
            p[v] += b * radii[v]
            vertex.append((*p, *color[:3], .82, color[3]))
        index.extend([start, start+1, start+2, start, start+2, start+3])

    # The four edge plates keep the exact registered envelope; dark front wells
    # sit inside it so we add real relief without moving the clearance plane.
    for axis in (0, 1):
        for side in (-1, 1):
            panel(axis, side, (-1, -1, 1, 1), .035 if axis == 0 and style == "cooling" else 0, SHELL[style])
    for side in (-1, 1):
        panel(2, side, (-1, -1, 1, 1), .12, VENT)
        if style == "cooling" and side < 0:
            # Reallocate two rear trim quads; one longitudinal side manifold
            # per cheek makes the cooling bay legible in a grazing view.
            for cheek in (-1, 1):
                panel(0, cheek, (-.87, -.33, .87, .23), .008, FRAME if cheek < 0 else POWER_BUS)
        elif frame_count == 2:
            for x in (-.95, .84):
                panel(2, side, (x, -.89, x+.11, .89), .015, FRAME)
        else:
            panel(2, side, (-.94, -.88, -.81, .88), .015, POWER_BUS if style == "power" else FRAME)
        height = 1.59 / rows
        for row in range(rows):
            y = -.795 + row*height
            # Broad repeating carcass, a shadowed perforation band, a latch,
            # opposing grip, and one staggered diagnostic per tray.
            tint = tuple(c*(1-row*.035) for c in TRAY[style][:3]) + (TRAY[style][3],)
            panel(2, side, (-.80, y, .80, y+height*.79), .07, tint)
            left, right = (-.74, .29) if style == "cooling" else (-.61, .54) if style == "relay" else (-.69, .15)
            panel(2, side, (left, y+height*.24, right, y+height*.58), .049, VENT)
            panel(2, side, (-.76, y+height*.14, -.68, y+height*.67), .013, FRAME)
            panel(2, side, (.41, y+height*.21, .67, y+height*.60), .025, POWER_BUS if style == "power" else FRAME)
            group = (ident + row + (1 if side > 0 else 3)) % 4
            color = LED[style] if row % 3 else (.18, .88, .49)
            # Rack materials 1.02–1.05 are below the separate 1.098 navigation band.
            # Expand Relay lamps only; preserve the current geometry at every other rack.
            led_rect = ((.68, y+height*.08, .96, y+height*.84) if ident == 218
                        else (.678, y+height*.29, .794, y+height*.60))
            panel(2, side, led_rect, .006, (*color, 1.02+.01*group))
        if ident == 218 and side > 0:
            panel(2, side, (-.27, .875, .56, .93), .019, FRAME)
    return vertex, index


def bake(data):
    assert hashlib.sha256(data).hexdigest() == BASE, "input must be the exact reviewed base mesh"
    assert len(data) == TABLE+VERTICES+INDICES+BOUNDS
    out = bytearray(data)
    tables = list(struct.iter_unpack('<11f', data[:TABLE]))
    found = set()
    for rec in tables:
        ident = int(rec[0])
        if ident not in RACKS:
            continue
        start, count, index_start, index_count = map(int, rec[7:])
        v, ix = rack(rec, *RACKS[ident])
        assert len(v) == count and len(ix) == index_count, (ident, len(v), count, len(ix), index_count)
        assert all(all(math.isfinite(x) for x in row) for row in v)
        assert all(all(abs(row[i]-rec[i+1]) <= rec[i+4] + 1e-6 for i in range(3)) for row in v)
        assert all(0 <= i < count for i in ix)
        assert len({(row[3], row[4], row[5]) for row in v if row[7]>1.0}) >= 2
        assert all(len(set(ix[k:k+3])) == 3 for k in range(0, len(ix), 3))
        for i, row in enumerate(v):
            struct.pack_into('<8f', out, TABLE + (start+i)*VERTEX_BYTES, *row)
        struct.pack_into(f'<{index_count}H', out, TABLE+VERTICES+index_start*2, *ix)
        found.add(ident)
    assert found == set(RACKS)
    assert data[:TABLE] == out[:TABLE] and data[-BOUNDS:] == out[-BOUNDS:]
    return out


if __name__ == '__main__':
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument('baseline', type=Path)
    cli.add_argument('output', type=Path)
    args = cli.parse_args()
    data = bake(args.baseline.read_bytes())
    args.output.write_bytes(data)
    print(len(data), hashlib.sha256(data).hexdigest())
