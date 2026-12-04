from pathlib import Path
import os
import subprocess
import sys

partition, output, _, runtime = map(Path, sys.argv[1:])
startup = Path(__file__).resolve().parents[2] / "tools" / "start.ll"
names = ("_start", "reset", "tick", "select_deck", "opening_attitude", "select_arm", "set_thrust", "set_rotator", "select_reentry", "camera_clip", "drift_horizon", "hud_code", "scenery_motion", "entry_flow", "project_visual", "project_viewport", "forward_marker", "camera_mode", "camera_advance", "camera_scrub", "camera_gesture", "camera_gesture_packet", "camera_gesture_effects", "camera_pause_toggle", "globe_tiles", "reentry_shell", "reentry_visual", "input_key", "input_action", "input_clear", "input_release", "input_pointer", "input_stick", "input_status", "input_advance", "frame_input_alpha", "frame_camera_step", "quality_adapt", "quality_plan", "quality_shadow", "hud_view", "equipment_activate", "context_action", "interface_command", "interface_pause_back", "frame_enter_exercise", "interface_lens", "interface_actions", "opening_prop", "mission_message", "mission_target", "mission_bearing", "visor_alert", "visor_alert_value", "scan_contacts", "scan_value", "spare_take", "spare_descriptor", "spare_use_ray", "world_use_ray", "world_pick_blocked", "world_pick_target", "field_debris_count", "field_debris", "field_begin", "field_prop", "field_focus", "field_ready", "field_grip", "field_event", "field_event_strength", "suit_event", "secondary_action", "secondary_input", "network_status", "network_select", "network_shape", "power_part", "power_reseat", "power_action", "debris_control", "debris_status", "interception_guidance", "debris_pose", "relay_effects", "relay_part_descriptor", "relay_part_focus", "cooling_latch_action", "cooling_fixture_ready", "cargo_cycle", "cargo_scene", "cargo_guidance", "cargo_shell", "cargo_event", "cargo_compartment", "cargo_cycle_action", "relay_part_take", "relay_part_use_ray", "relay_render_ready", "eva_leg_sample", "eva_boot_limit", "kit_status", "kit_take", "network_release", "network_route", "celestial_profile", "star_anchor_decode", "draw_plan", "sky_plan", "globe_request", "globe_retry", "globe_photo", "material_profile", "avatar_grip", "avatar_approach", "avatar_object_pose", "avatar_object_motion", "avatar_facing", "avatar_mmu", "avatar_mmu_grasps", "avatar_elbow", "avatar_grasp_style", "avatar_training_wrist")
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
