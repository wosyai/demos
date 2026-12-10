"""Validate the exact files proposed by an Orbital package, independent of layout."""
from hashlib import sha256
from html import escape
from html.parser import HTMLParser
import json
import re
from pathlib import PurePosixPath
from runpy import run_path


def pinned_source_model(assets, catalog, name):
    """Read a locally recovered source model only if its canonical bytes match."""
    manifest = json.loads(catalog.read_text(encoding="utf-8"))
    if manifest.get("schema") != "orbital-binary-asset-catalog-v1":
        raise ValueError("Expected the canonical binary asset catalog")
    expected = manifest["sha256"][name]
    path = assets / name
    try:
        contents = path.read_bytes()
    except FileNotFoundError:
        raise ValueError(f"Missing Orbital model {name}; see art/checkpoint-model-provenance.md") from None
    if sha256(contents).hexdigest() != expected:
        raise ValueError(f"Orbital model differs from the canonical input: {name}")
    return contents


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
        expected = {"browser." + sha256((authored_root / "platform/browser.mjs").read_bytes()).hexdigest()[:16] + ".mjs"}
        if entry_name != "index.html":
            raise ValueError("Single bridge must use the inventory's startup document")
    else:
        raise ValueError(f"Unknown Orbital browser layout: {layout}")
    if scripts != expected:
        raise ValueError(f"Unexpected packaged JavaScript source closure: {sorted(scripts ^ expected)}")
    if layout == "one-bridge":
        check = run_path(str(authored_root / "tools/check-single-browser-runtime.py"))["verify"]
        check(root, (authored_root / "platform/browser.mjs").resolve(strict=True))


def opening_resource_urls(files, resource_names):
    """Expose selector names exclusively for pinned members of this inventory."""
    names = list(resource_names)
    if len(names) != len(set(names)):
        raise ValueError("Duplicate opening resource")
    urls = {}
    for logical in sorted(names):
        if not re.fullmatch(r"(?:assets|wasm|web/shaders)/[a-zA-Z0-9][a-zA-Z0-9_.-]*(?:/[a-zA-Z0-9][a-zA-Z0-9_.-]*)*", logical):
            raise ValueError(f"Invalid opening resource name: {logical}")
        if logical not in files:
            raise ValueError(f"Opening resource was not pinned by the package: {logical}")
        row = files[logical]
        name = row["url"]
        digest = row["sha256"]
        if not re.fullmatch(r"[0-9a-f]{64}", digest) or not re.fullmatch(r"[a-zA-Z0-9][a-zA-Z0-9_.-]*", name):
            raise ValueError(f"Invalid opening resource path: {logical}")
        if f".{digest[:16]}." not in name:
            raise ValueError(f"Opening resource URL is not content-addressed: {logical}")
        url = f"./{name}"
        if url in urls.values():
            raise ValueError(f"Aliased opening resource URL: {logical}")
        urls[logical] = url
    return urls


def opening_resource_markup(files, resource_names):
    return "\n".join(
        f'<meta id="{escape(logical, quote=True)}" data-wosy-resource="{escape(url, quote=True)}">'
        for logical, url in opening_resource_urls(files, resource_names).items()
    )


class OpeningEntry(HTMLParser):
    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.ids = set()
        self.selectors = []
        self.resources = {}

    def handle_starttag(self, tag, attrs):
        fields = dict(attrs)
        if len(fields) != len(attrs):
            raise ValueError("Duplicate opening document attribute")
        if "id" in fields:
            name = fields["id"]
            if not name or name in self.ids:
                raise ValueError(f"Missing or duplicate opening document ID: {name}")
            self.ids.add(name)
        if "data-wosy-select-opening" in fields:
            if tag != "meta":
                raise ValueError("Opening executable must be declared in a meta element")
            self.selectors.append(fields["data-wosy-select-opening"])
        if "data-wosy-resource" in fields:
            if tag != "meta" or "id" not in fields:
                raise ValueError("Opening resource must be declared in a named meta element")
            self.resources[fields["id"]] = fields["data-wosy-resource"]


def opening_selector_url(files, logical):
    row = files[logical]
    name = row["url"]
    digest = row["sha256"]
    if not re.fullmatch(r"[0-9a-f]{64}", digest) or not re.fullmatch(r"[a-zA-Z0-9][a-zA-Z0-9_.-]*\.wasm", name):
        raise ValueError("Invalid opening selector executable path")
    if f".{digest[:16]}." not in name:
        raise ValueError("Opening selector must be content-addressed")
    return f"./{name}"


def verify_opening_entry(markup, files, selector, document_ids, resource_files=None, resource_names=()):
    """Confirm that the proposed HTML boots the exact pinned selector."""
    expected = opening_selector_url(files, selector)
    parsed = OpeningEntry()
    parsed.feed(markup)
    parsed.close()
    if parsed.selectors != [expected]:
        raise ValueError("Opening document must load exactly the pinned selector")
    missing = sorted(set(document_ids) - parsed.ids)
    if missing:
        raise ValueError(f"Opening document roles missing: {missing}")
    if resource_files is not None:
        expected_resources = opening_resource_urls(resource_files, resource_names)
        for logical in resource_names:
            candidate = resource_files[logical]
            inventoried = files.get(candidate["url"])
            if candidate != inventoried:
                raise ValueError(f"Opening resource differs from the final file inventory: {logical}")
        if parsed.resources != expected_resources:
            raise ValueError("Opening document resources must exactly match the pinned opening files")
