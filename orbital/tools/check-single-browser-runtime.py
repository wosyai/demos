"""Check the proposed WOSY-first browser package, not the legacy preview."""
import argparse
from hashlib import sha256
from html.parser import HTMLParser
from pathlib import Path
from urllib.parse import urlsplit


class Entry(HTMLParser):
    def __init__(self):
        super().__init__()
        self.scripts = []

    def handle_starttag(self, tag, attributes):
        fields = dict(attributes)
        if any(k.startswith("on") or (isinstance(v, str) and v.strip().lower().startswith("javascript:"))
               for k, v in attributes):
            raise ValueError("Executable markup outside the native bridge")
        if tag == "script":
            if fields.get("type") != "module" or not fields.get("src"):
                raise ValueError("Use one external module; no inline or alternate script")
            self.scripts.append((fields["src"], fields.get("data-wasm", "")))
        if tag in ("iframe", "embed", "object"):
            raise ValueError("An independent executable surface is not part of the browser package")


def resolve(root, entry, name):
    url = urlsplit(name)
    if url.scheme or url.netloc or url.query or url.fragment or url.path.startswith("/"):
        raise ValueError("The bridge and the runtime must be local package files")
    path = (entry.parent / url.path).resolve()
    if not path.is_relative_to(root) or not path.is_file():
        raise ValueError("The entry refers outside the local package")
    return path


def verify(root, authored):
    scripts = [p.resolve() for p in root.rglob("*") if p.is_file() and p.suffix.lower() in (".js", ".mjs", ".cjs")]
    if len(scripts) != 1:
        raise ValueError(f"Expected exactly one JavaScript file, found {len(scripts)}")
    bridge = scripts[0]
    if bridge.read_bytes() != authored.read_bytes():
        raise ValueError("The packaged bridge differs from the single readable authored source")
    lines = len(bridge.read_text(encoding="utf-8").splitlines())
    if not 1 <= lines <= 100:
        raise ValueError(f"Browser bridge has {lines} lines; maximum is 100")
    entry = root / "index.html"
    parsed = Entry()
    parsed.feed(entry.read_text(encoding="utf-8"))
    if len(parsed.scripts) != 1:
        raise ValueError("Expected one browser startup module")
    source, wasm = parsed.scripts[0]
    main = resolve(root, entry, wasm)
    if resolve(root, entry, source) != bridge or main.suffix != ".wasm":
        raise ValueError("The bridge must launch the local WOSY/WASI entry")
    for path, stem, suffix, ref in ((bridge, "browser", ".mjs", source), (main, "main", ".wasm", wasm)):
        data = path.read_bytes()
        expected = f"{stem}.{sha256(data).hexdigest()[:16]}{suffix}"
        if path.parent != root or path.name != expected or ref != f"./{expected}":
            raise ValueError(f"Startup resource must use its content-addressed name: {stem}")
        if suffix == ".wasm" and not data.startswith(b"\x00asm\x01\x00\x00\x00"):
            raise ValueError("Startup WOSY/WASI entry is not WebAssembly")
    print(f"PASS one authored and packaged browser bridge ({lines} lines); no inline JavaScript")


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("package", type=Path)
    cli.add_argument("--authored", type=Path, default=Path(__file__).resolve().parents[1] / "platform/browser.mjs")
    options = cli.parse_args()
    verify(options.package.resolve(), options.authored.resolve())
