"""Check source and artifact ownership for Orbital's native web ports."""
from pathlib import Path
import re
import subprocess
import sys
from html.parser import HTMLParser

ROOT=Path(__file__).resolve().parents[1]
subprocess.run([sys.executable,str(ROOT/"tools/check-wosy-boundary.py")],check=True)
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
    if re.search(r"""["'](?:\.{1,2}/)+(?:assets|wasm|shaders)/""",source):
        raise SystemExit(f"Application resource path embedded in native JavaScript: {name}")
opening=(ROOT/"components/flight_session/src/opening_shell.w").read_text(encoding="utf-8")
refs=set(re.findall(r'"web/shaders/([A-Za-z0-9_.-]+\.glsl)"',opening))
actual={p.name for p in (ROOT/"web/shaders").glob("*.glsl")}
if refs!=actual:
    raise SystemExit(f"Orphaned or missing authored shader: {sorted(refs^actual)}")
print(f"{len(js)} authored browser ports; {len(actual)} explicit GLSL sources")


class Entry(HTMLParser):
    def __init__(self):
        super().__init__()
        self.scripts=set()
        self.active=False
        self.hosts=set()
    def handle_starttag(self,tag,attrs):
        attributes=dict(attrs)
        if any(k.startswith("on") or (v or "").strip().lower().startswith("javascript:") for k,v in attrs):
            raise ValueError("Executable HTML attribute is not an Orbital boundary")
        if tag=="script":
            self.active=True
            if not attributes.get("src"):
                raise ValueError("Inline script is not an Orbital boundary")
            self.scripts.add(attributes["src"])
            self.hosts.add(attributes.get("data-wosy-host"))
    def handle_endtag(self,tag):
        if tag=="script":self.active=False
    def handle_data(self,data):
        if self.active and data.strip():
            raise ValueError("Unexpected script body on Orbital entry")

entry=Entry()
entry.feed((ROOT/"index.html").read_text(encoding="utf-8"))
if entry.scripts!={"./web/browser-boundary.mjs"}:
    raise SystemExit("Unexpected Orbital entry module: "+repr(entry.scripts))
native=(ROOT/"web/browser-boundary.mjs").read_text(encoding="utf-8")
host=(ROOT/"web/host.mjs").read_text(encoding="utf-8")
if entry.hosts!={"./web/host.mjs"} or "import(new URL(bootNode.dataset.wosyHost" not in native or 'from "./browser-boundary.mjs"' not in host:
    raise SystemExit("Not both native ports are reachable from the Orbital entry")
