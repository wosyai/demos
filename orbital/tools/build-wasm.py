from pathlib import Path
import os
import subprocess
import sys
import tomllib

partition, output, _, runtime = map(Path, sys.argv[1:])
root = Path(__file__).resolve().parents[1]
startup = root.parent / "tools" / "start.ll"
manifest = tomllib.loads((root / "wosy.toml").read_text(encoding="utf-8"))
exports = manifest["targets"]["app"]["artifacts"]["main"]["profiles"]["dev"]["exports"]
# The compiler emits each manifest label. The linker only exposes those labels
# and the native WASI start shim; there is no second list to drift.
names = ("_start", *exports)
objects = []
for source, name in ((partition, "main.o"), (startup, "start.o"), (runtime, "runtime.o")):
    obj = output / name
    subprocess.run([os.environ.get("CLANG", "clang"), "--target=wasm32-wasi",
                    "-c", "-O2", "-x", "ir", str(source), "-o", str(obj)], check=True)
    objects.append(str(obj))
subprocess.run([os.environ.get("WASM_LD", "wasm-ld"), "--no-entry", "--allow-undefined",
                "--export-memory", "-z", "stack-size=8388608",
                *(f"--export={name}" for name in names), *objects, "-o", str(output / "main")],
               check=True)
