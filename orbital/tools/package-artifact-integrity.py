"""Validate the exact files proposed by an Orbital package, independent of layout."""
from hashlib import sha256
from pathlib import PurePosixPath


def verify_artifacts(root, files):
    """Re-read every output, checking its size, digest, and containment."""
    root = root.resolve(strict=True)
    claimed = set()
    for logical, row in files.items():
        name = row["url"]
        rel = PurePosixPath(name)
        if not rel.parts or rel.is_absolute() or rel.as_posix() != name or ".." in rel.parts:
            raise ValueError(f"Invalid package path for {logical}: {name}")
        path = root.joinpath(*rel.parts)
        resolved = path.resolve(strict=True)
        if not resolved.is_relative_to(root) or path != resolved or resolved in claimed:
            raise ValueError(f"Aliased or external package path: {name}")
        data = resolved.read_bytes()
        if len(data) != row["bytes"] or sha256(data).hexdigest() != row["sha256"]:
            raise ValueError(f"Packaged file differs from recorded bytes: {name}")
        claimed.add(resolved)
    present = {path for path in root.rglob("*") if path.is_file() or path.is_symlink()}
    if present != claimed:
        raise ValueError("Final directory does not match the recorded artifact list")
