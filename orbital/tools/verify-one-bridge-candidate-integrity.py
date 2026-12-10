"""Exercise the local acceptance coordinator's inventory binding in isolation.

The synthetic stages below do not certify any Orbital deliverable.
"""
from hashlib import sha256
import json
from pathlib import Path
from runpy import run_path
from tempfile import TemporaryDirectory
from unittest.mock import patch


def check_source_model_pin(tools_dir):
    read_model = run_path(str(tools_dir / "package-artifact-integrity.py"))["pinned_source_model"]
    with TemporaryDirectory(prefix="orbital-model-pin-") as td:
        root = Path(td)
        expected = b"known local GLB bytes"
        catalog = root / "catalog.json"
        model = root / "kenney-apple.glb"
        catalog.write_text(json.dumps({
            "schema": "orbital-binary-asset-catalog-v1", "sha256": {model.name: sha256(expected).hexdigest()},
        }), encoding="utf-8")
        for status, data in (("Missing Orbital model", None), ("differs from the canonical input", b"other GLB")):
            if data is not None:
                model.write_bytes(data)
            try:
                read_model(root, catalog, model.name)
            except ValueError as error:
                assert status in str(error), error
            else:
                raise AssertionError(f"Expected a model input rejection: {status}")
        model.write_bytes(expected)
        assert read_model(root, catalog, model.name) == expected
    print("PASS local staging accepts the original input and rejects missing or different source models")


def main():
    tools_dir = Path(__file__).resolve().parent
    check_source_model_pin(tools_dir)
    coordinator = run_path(str(tools_dir / "package-preview.py"))["verify_one_bridge_candidate"]
    original_run_path = coordinator.__globals__["run_path"]
    for mutation in ("none", "preflight", "product", "unexpected-receipt"):
        with TemporaryDirectory(prefix="orbital-inventory-test-") as td:
            candidate = Path(td)
            payload = candidate / "index.html"
            payload.write_bytes(b"original")
            stages = []

            def preflight(root, site):
                assert site == candidate
                stages.append("preflight")
                if mutation == "preflight":
                    payload.write_bytes(b"changed!")
                return 0

            def product(site, tools):
                assert site == candidate
                stages.append("product")
                if mutation == "product":
                    payload.write_bytes(b"changed!")
                if mutation == "unexpected-receipt":
                    (site / "preview-receipt.json").write_bytes(b"{}")

            def tests_only_run_path(path):
                if Path(path).name == "verify-one-bridge-product.py":
                    return {"verify": product}
                return original_run_path(path)

            with patch.dict(coordinator.__globals__, {
                "check_one_bridge_opening": preflight,
                "run_path": tests_only_run_path,
            }):
                try:
                    coordinator(tools_dir.parent, candidate)
                except ValueError as exc:
                    assert mutation != "none", str(exc)
                    expected = ("Final directory does not match" if mutation == "unexpected-receipt"
                                else "Packaged file differs from recorded bytes")
                    assert expected in str(exc), str(exc)
                else:
                    assert mutation == "none", f"Accepted mutation: {mutation}"
            expected_stages = ["preflight"] if mutation == "preflight" else ["preflight", "product"]
            assert stages == expected_stages, (mutation, stages)
    print("PASS local coordinator rejects changes between stages, during product checks, and unexpected receipts")


if __name__ == "__main__":
    main()
