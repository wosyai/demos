"""Validate the exact files proposed by an Orbital package, independent of layout."""
from hashlib import sha256
from pathlib import PurePosixPath
from runpy import run_path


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


def verify_browser_layout(root, files, authored_root, layout, entry_name):
    """Check the selected layout against the same bytes that were inventoried."""
    script_ext = {".js", ".mjs", ".cjs", ".jsx", ".ts", ".tsx"}
    scripts = {key for key, row in files.items()
               if PurePosixPath(row["url"]).suffix.lower() in script_ext}
    if layout == "legacy":
        expected = {"web/host.mjs", "web/browser-boundary.mjs"}
    elif layout == "one-bridge":
        expected = {"browser.mjs"}
        if entry_name != "index.html":
            raise ValueError("Single bridge must use the inventory's startup document")
    else:
        raise ValueError(f"Unknown Orbital browser layout: {layout}")
    if scripts != expected:
        raise ValueError(f"Unexpected packaged JavaScript source closure: {sorted(scripts ^ expected)}")
    if layout == "one-bridge":
        check = run_path(str(authored_root / "tools/check-single-browser-runtime.py"))["verify"]
        check(root, (authored_root / "platform/browser.mjs").resolve(strict=True))
