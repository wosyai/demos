"""The HTML that will run must use exactly the files the packager pinned."""
from pathlib import Path
from runpy import run_path

checks = run_path(str(Path(__file__).with_name("package-artifact-integrity.py")))
selector = {"url": f"selector.{'a' * 16}.wasm", "sha256": "a" * 64, "bytes": 55}
menu = {"url": f"menu.{'b' * 16}.wasm", "sha256": "b" * 64, "bytes": 77}
relay = {"url": f"relay.{'c' * 16}.wasm", "sha256": "c" * 64, "bytes": 77}
files = {entry["url"]: entry for entry in (selector, menu, relay)}
pins = {"wasm/menu.wasm": menu, "wasm/relay_parts.wasm": relay}
entry = f'<meta data-wosy-select-opening="./{selector["url"]}"><main id="view"></main>'
resources = checks["opening_resource_markup"](pins, pins)


def verify(html, inventory):
    checks["verify_opening_entry"](html, inventory, selector["url"], ["view"], pins, list(pins))


verify(entry + resources, files)
for html, inventory in (
    (entry, files),
    (entry + resources.replace(menu["url"], relay["url"]), files),
    (entry + resources + f'<meta id="wasm/extra.wasm" data-wosy-resource="./{menu["url"]}">', files),
    (entry + resources.replace("<meta id=", "<div id=", 1), files),
    (entry + resources.replace('id="wasm/menu.wasm" ', ""), files),
    (entry + resources, {name: row for name, row in files.items() if name != menu["url"]}),
):
    try:
        verify(html, inventory)
    except ValueError:
        continue
    raise AssertionError(f"Accepted mismatched opening resource inventory: {html}")
print("PASS exact opening content pins; rejected six altered documents/inventories")
