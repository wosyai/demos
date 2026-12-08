from pathlib import Path
import os
import subprocess
import sys

partition, output, _, runtime = map(Path, sys.argv[1:])
startup = Path(__file__).resolve().parents[2] / "tools" / "start.ll"
objects = []
for source, name in ((partition, "main.o"), (startup, "start.o"), (runtime, "runtime.o")):
    obj = output / name
    subprocess.run([os.environ.get("CLANG", "clang"), "--target=wasm32-wasi",
                    "-c", "-O2", "-x", "ir", str(source), "-o", str(obj)], check=True)
    objects.append(str(obj))
subprocess.run([os.environ.get("WASM_LD", "wasm-ld"), "--no-entry", "--allow-undefined",
                "--export-memory", "-z", "stack-size=1048576",
                "--export=_start", "--export=mission_hud_view", "--export=mission_hud_present","--export=mission_display_value", "--export=mission_hud_record", "--export=mission_touch_event_record", "--export=mission_touch_blur_record", "--export=mission_touch_update_record", "--export=mission_hud_notice", "--export=mission_fixture_receipt", "--export=mission_secondary_receipt", "--export=mission_hud_copy", "--export=mission_hud_line", "--export=mission_hud_touch_label",
                "--export=mission_hud_touch_labels", "--export=mission_hud_touch", "--export=mission_hud_apply_touch", "--export=mission_hud_capture", "--export=mission_touch_dispatch", "--export=mission_hud_shortcut", "--export=mission_keyboard_dispatch", "--export=mission_keyboard_blur", "--export=mission_touch_run", "--export=mission_metrics_render", "--export=mission_prompt_recipe", "--export=mission_touch_group", "--export=mission_touch_group_document", "--export=mission_hud_touch_document", "--export=mission_touch_count", "--export=mission_input_blur", "--export=mission_blur_binding", "--export=mission_touch_register", "--export=mission_touch_host", "--export=mission_touch_from_event", "--export=mission_touch_from_blur", "--export=mission_touch_update_document",
                *objects, "-o", str(output / "main")], check=True)
