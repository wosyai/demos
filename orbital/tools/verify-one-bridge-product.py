"""Run the eligible product gates against an immutable one-bridge package.

This verifies gameplay and rendering only. It does not issue a release receipt
or attest production opening, visor, or browser controls qualification.
"""
import argparse
from hashlib import sha256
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
    subprocess.run(["node", str(tools / "verify-single-browser-world.mjs"), str(package),
                    "--power", "--limb-physics", "--apollo"], check=True)
    subprocess.run([sys.executable, str(tools / "verify-single-sky-gles.py"), str(package)],
                   check=True)
    checks["verify_artifacts"](package, files)
    print("PASS the product checks used the same 1-bridge package bytes before and after testing")
    print("Not a release qualification: production opening, visor and controls are unverified")


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("package", type=Path)
    verify(cli.parse_args().package, Path(__file__).parent)
