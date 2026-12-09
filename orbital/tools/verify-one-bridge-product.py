"""Run the eligible product gates against an immutable one-bridge package.

This verifies gameplay and rendering only. It does not issue a release receipt
or attest production opening, visor, or browser controls qualification.
"""
import argparse
from hashlib import sha256
import re
from pathlib import Path
from runpy import run_path
import subprocess
import sys


def snapshot(package):
    rows = {}
    for path in sorted(package.rglob("*")):
        if path.is_file() or path.is_symlink():
            if path.is_symlink():
                raise ValueError(f"Unexpected symlink in the product package: {path}")
            data = path.read_bytes()
            name = path.relative_to(package).as_posix()
            rows[name] = {"url": name, "bytes": len(data), "sha256": sha256(data).hexdigest()}
    return rows


def verify(package, tools):
    package = package.resolve(strict=True)
    tools = tools.resolve(strict=True)
    checks = run_path(str(tools / "package-artifact-integrity.py"))
    files = snapshot(package)
    checks["verify_artifacts"](package, files)
    checks["verify_browser_layout"](package, files, tools.parent, "one-bridge", "index.html")
    game_engine = package / "orbital-engine.wasm"
    document = (package / "index.html").read_text(encoding="utf-8")
    pinned = re.search(r'<meta id="wasm/engine\.wasm" data-wosy-resource="\./(opening-engine\.[0-9a-f]{16}\.wasm)">', document)
    if pinned is None:
        raise ValueError("Missing authored opening engine content pin")
    if pinned[1] not in files or files[pinned[1]]["sha256"] != files[game_engine.name]["sha256"]:
        raise ValueError("Opening and Orbital gameplay tests must run the same engine bytes")
    pointer = re.search(r'<meta id="wasm/pointer\.wasm" data-wosy-resource="\./(opening-pointer\.[0-9a-f]{16}\.wasm)">', document)
    if pointer is None:
        raise ValueError("Missing authored opening pointer content pin")
    name = pointer[1]
    if name not in files or name != f"opening-pointer.{files[name]['sha256'][:16]}.wasm":
        raise ValueError("Packaged pointer does not match the authored content pin")
    subprocess.run(["node", str(tools / "verify-single-browser-world.mjs"), str(package),
                    "--power", "--limb-physics", "--apollo"], check=True)
    for prop in ("12", "7"):
        subprocess.run(["node", str(tools / "verify-field-interaction.mjs"), str(game_engine), prop],
                       check=True)
    subprocess.run(["node", str(tools / "verify-mobile-thrust-policy.mjs"),
                    str(game_engine), str(package / name)], check=True)
    for control in ([], ["--closed-control"]):
        subprocess.run(["node", str(tools / "verify-kestrel-hatch.mjs"), str(game_engine),
                        "--physical-hatch-push", "--verify-leg-ik", *control], check=True)
        subprocess.run(["node", str(tools / "verify-kestrel-hatch.mjs"), str(game_engine),
                        "--native-package=" + str(package), *control], check=True)
    subprocess.run([sys.executable, str(tools / "verify-single-sky-gles.py"), str(package)],
                   check=True)
    checks["verify_artifacts"](package, files)
    print("PASS the product checks used the same 1-bridge package bytes before and after testing")
    print("Not a release qualification: production opening, visor and controls are unverified")


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("package", type=Path)
    verify(cli.parse_args().package, Path(__file__).parent)
