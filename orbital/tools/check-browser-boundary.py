"""Check source and artifact ownership for Orbital's native web ports."""
from pathlib import Path
import re

ROOT=Path(__file__).resolve().parents[1]
expected={"web/host.mjs","web/browser-boundary.mjs"}
js={p.relative_to(ROOT).as_posix() for p in (ROOT/"web").rglob("*")
    if p.is_file() and p.suffix in (".js",".mjs",".cjs",".jsx",".ts",".tsx")}
if js!=expected:
    raise SystemExit(f"Unexpected authored browser sources: {sorted(js^expected)}")
for name in sorted(js):
    source=(ROOT/name).read_text(encoding="utf-8")
    if re.search(r"#version\s+\d+|\bgl_Position\s*=", source):
        raise SystemExit(f"GPU program embedded in native JavaScript: {name}")
    if re.search(r"\beval\s*\(|\bnew\s+Function\s*\(",source):
        raise SystemExit(f"Executable text in native JavaScript: {name}")
refs={ref for name in js for ref in re.findall(r'["\']\./shaders/([^"\']+\.glsl)["\']',(ROOT/name).read_text())}
actual={p.name for p in (ROOT/"web/shaders").glob("*.glsl")}
if refs!=actual:
    raise SystemExit(f"Orphaned or missing authored shader: {sorted(refs^actual)}")
print(f"{len(js)} authored browser ports; {len(actual)} explicit GLSL sources")
