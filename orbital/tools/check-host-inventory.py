"""A migration ratchet, not a semantic proof. Run from any directory."""
import json
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
BASE = Path(__file__).with_name("host-inventory.json")
def inventory():
    return {str(p.relative_to(ROOT).as_posix()): len(p.read_bytes().replace(b"\r\n", b"\n"))
            for p in ROOT.rglob("*") if p.is_file() and
            p.suffix.lower() in {".mjs", ".js", ".cjs", ".jsx", ".ts", ".tsx", ".html"} and
            not {"tools","node_modules",".git","dist","build","target"}.intersection(p.relative_to(ROOT).parts[:-1])}
def growth(actual, old):
    return [name for name,size in sorted(actual.items()) if name not in old or size > old[name]]
if __name__ == "__main__":
    actual = inventory()
    if sys.argv[1:] == ["--inventory"]:
        print(json.dumps(actual, indent=2, sort_keys=True))
    else:
        changes = growth(actual, json.loads(BASE.read_text(encoding="utf-8")))
        for name in changes: print("New or expanded host surface:", name)
        print("Inventoried", len(actual), "runtime host/entry files")
        sys.exit(bool(changes))
