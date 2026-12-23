"""Recover Orbital's two external GLBs from the documented preview commit."""
import argparse
import os
from pathlib import Path
from runpy import run_path
import subprocess
from tempfile import TemporaryDirectory


PREVIEW = "0a2b73b1dd077c9532a678b3a86debe7a8cd4490"
MODELS = ("apollo-body.glb", "art/kenney-apple.glb")


def recover(preview, root):
    assets = root / "assets"
    catalog = root / "tools/browser-assets.json"
    check = run_path(str(root / "tools/package-artifact-integrity.py"))["pinned_source_model"]
    with TemporaryDirectory(dir=assets) as directory:
        staged = Path(directory)
        missing = []
        for name in MODELS:
            dest = assets / name
            if dest.exists():
                check(assets, catalog, name)
                continue
            path = staged / name
            path.parent.mkdir(exist_ok=True)
            with path.open("xb") as output:
                subprocess.run(["git", "-C", preview, "cat-file", "blob",
                                f"{PREVIEW}:orbital/{name}"], stdout=output, check=True)
            check(staged, catalog, name)
            missing.append(name)
        for name in missing:
            dest = assets / name
            dest.parent.mkdir(exist_ok=True)
            os.link(staged / name, dest)
        print(f"{len(MODELS)} catalog matches; {len(missing)} models installed locally")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("preview", help="existing local demos-preview Git repository")
    recover(parser.parse_args().preview, Path(__file__).resolve().parents[1])
