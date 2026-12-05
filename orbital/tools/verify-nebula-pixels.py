"""Confirm the exact packaged nebula transport decodes to the approved image."""

import hashlib
import io
import json
import sys
from pathlib import Path

from PIL import Image

root = Path(sys.argv[1])
receipt = json.loads((root / "preview-receipt.json").read_text())
record = receipt["files"]["assets/nebula.jpg"]
encoded = (root / record["url"]).read_bytes()
assert hashlib.sha256(encoded).hexdigest() == record["sha256"]
assert len(encoded) == record["bytes"] < 329461    # Previous exact JPEG transport size.
with Image.open(io.BytesIO(encoded)) as nebula:
    assert nebula.format == "JPEG" and nebula.mode == "RGB" and nebula.size == (2560, 1280)
    expected = "a4d74a6ce58f3c8d56a0dadca253eae49a7d7ac8f097a0bd56d4b86a7d1977e1"
    assert hashlib.sha256(nebula.tobytes()).hexdigest() == expected
print(f"PASS byte-identical decoded nebula pixels in {len(encoded)} JPEG bytes")
