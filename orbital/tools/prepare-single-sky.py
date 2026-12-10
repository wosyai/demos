"""Create a local Orbital package, or a sky-only package without --engine."""
import argparse
from hashlib import sha256
from html.parser import HTMLParser
from math import sqrt
from pathlib import Path
import re
import shutil
from runpy import run_path
import subprocess
import sys

root = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("wasm", type=Path)
parser.add_argument("output", type=Path)
parser.add_argument("--engine", type=Path)
parser.add_argument("--labels", type=Path)
parser.add_argument("--audio", type=Path)
parser.add_argument("--cargo-policy", type=Path)
parser.add_argument("--turned-mesh", type=Path)
parser.add_argument("--debris-policy", type=Path)
parser.add_argument("--mission-copy", type=Path)
parser.add_argument("--apollo-pose", type=Path)
parser.add_argument("--opening-selector", type=Path)
parser.add_argument("--flight-session", type=Path)
parser.add_argument("--opening-engine", type=Path)
parser.add_argument("--opening-menu", type=Path)
parser.add_argument("--opening-relay", type=Path)
parser.add_argument("--opening-pointer", type=Path)
parser.add_argument("--opening-mission", type=Path)
parser.add_argument("--opening-warning", type=Path)
parser.add_argument("--opening-flight-hud", type=Path)
parser.add_argument("--opening-drift", type=Path)
args = parser.parse_args()
if bool(args.opening_selector) != bool(args.flight_session):
    parser.error("the canonical opening selector and Flight Session must be provided together")
if bool(args.opening_menu) != bool(args.opening_relay) or (args.opening_menu and not args.opening_selector):
    parser.error("--opening-menu and --opening-relay must be provided together with canonical opening")
if args.opening_drift and not args.opening_flight_hud:
    parser.error("--opening-drift requires the pinned flight HUD")
if args.opening_flight_hud and not args.opening_warning:
    parser.error("--opening-flight-hud requires the pinned mission warning")
if args.opening_warning and not args.opening_mission:
    parser.error("--opening-warning requires --opening-mission")
if args.opening_mission and not args.opening_selector:
    parser.error("--opening-mission requires canonical opening")
if args.opening_pointer and not args.opening_selector:
    parser.error("--opening-pointer requires canonical opening")
if args.opening_engine and not args.opening_selector:
    parser.error("--opening-engine requires canonical opening")
if args.opening_engine and args.engine and args.opening_engine.resolve() != args.engine.resolve():
    parser.error("the opening and flight engine must be the same input")
if args.engine and not (args.labels and args.audio and args.cargo_policy and args.turned_mesh and args.debris_policy and args.mission_copy and args.apollo_pose):
    parser.error("--engine requires the original --labels, --audio, --cargo-policy, --turned-mesh, --debris-policy --mission-copy and --apollo-pose components")
# Reject missing or different externally recovered models before staging.
# Use the same canonical source catalog as official publication.
model_reader = run_path(str(root / "tools/package-artifact-integrity.py"))["pinned_source_model"]
model_catalog = root / "tools/browser-assets.json"
original_apple = None
if args.engine:
    model_reader(root / "assets", model_catalog, "apollo-body.glb")
    if args.opening_relay:
        original_apple = model_reader(root / "assets", model_catalog, "art/kenney-apple.glb")
out = args.output.resolve()
out.mkdir()
bridge = root / "platform/browser.mjs"
opening_entry = ""
opening_settings = ""
opening_roles = ""
def authored_roles(source, ids):
    starts = [0]
    for line in source.splitlines(keepends=True):
        starts.append(starts[-1] + len(line))
    chosen = set(ids)
    fragments = {}
    void = {"area", "base", "br", "col", "embed", "hr", "img", "input", "link", "meta", "param", "source", "track", "wbr"}

    class Roles(HTMLParser):
        def __init__(self):
            super().__init__(convert_charrefs=False)
            self.stack = []

        def source_offset(self):
            line, column = self.getpos()
            return starts[line - 1] + column

        def handle_starttag(self, tag, attrs):
            name = dict(attrs).get("id")
            start = self.source_offset()
            if tag not in void:
                self.stack.append((tag, name, start))
            elif name in chosen:
                self.save(name, start, start + len(self.get_starttag_text()))

        def handle_endtag(self, tag):
            if self.stack and self.stack[-1][0] == tag:
                _, name, start = self.stack.pop()
                if name in chosen:
                    self.save(name, start, source.index(">", self.source_offset()) + 1)

        def save(self, name, start, end):
            if name in fragments:
                raise ValueError(f"Duplicate authored opening role: {name}")
            fragments[name] = source[start:end]

    Roles().feed(source)
    if fragments.keys() != chosen:
        raise ValueError(f"Absent authored opening roles: {sorted(chosen - fragments.keys())}")
    return "\n".join(fragments[name] for name in ids)

def stage_opening_wasm(path, stem):
    executable = path.read_bytes()
    if not executable.startswith(b"\x00asm\x01\x00\x00\x00"):
        parser.error(f"{stem} must be a WASM module")
    digest = sha256(executable).hexdigest()
    name = f"{stem}.{digest[:16]}.wasm"
    (out / name).write_bytes(executable)
    return {"url": name, "sha256": digest, "bytes": len(executable)}

if args.opening_selector:
    artifact_checks = run_path(str(root / "tools/package-artifact-integrity.py"))
    pins = {"wasm/selector.wasm": stage_opening_wasm(args.opening_selector, "opening-selector"),
            "wasm/session.wasm": stage_opening_wasm(args.flight_session, "flight-session")}
    selector_name = pins["wasm/selector.wasm"]["url"]
    selector_url = artifact_checks["opening_selector_url"](pins, "wasm/selector.wasm")
    opening_entry = f'<meta data-wosy-select-opening="{selector_url}">'
    modules = ["wasm/session.wasm"]
    engine = args.opening_engine or args.engine
    if engine:
        pins["wasm/engine.wasm"] = stage_opening_wasm(engine, "opening-engine")
        modules.append("wasm/engine.wasm")
    if args.opening_menu:
        pins["wasm/menu.wasm"] = stage_opening_wasm(args.opening_menu, "opening-menu")
        pins["wasm/relay_parts.wasm"] = stage_opening_wasm(args.opening_relay, "opening-relay")
        modules.extend(("wasm/menu.wasm", "wasm/relay_parts.wasm"))
    if args.opening_pointer:
        pins["wasm/pointer.wasm"] = stage_opening_wasm(args.opening_pointer, "opening-pointer")
        modules.append("wasm/pointer.wasm")
    if args.opening_mission:
        pins["wasm/mission.wasm"] = stage_opening_wasm(args.opening_mission, "opening-mission")
        modules.append("wasm/mission.wasm")
    if args.opening_warning:
        pins["wasm/warning.wasm"] = stage_opening_wasm(args.opening_warning, "opening-warning")
        modules.append("wasm/warning.wasm")
        for kind, original in (("vertex", "visor-boot-lidar-wosy-vertex-1.glsl"),
                               ("fragment", "visor-boot-lidar-wosy-fragment-2.glsl")):
            key = "web/shaders/" + original
            shader_bytes = (root / key).read_bytes()
            digest = sha256(shader_bytes).hexdigest()
            filename = f"orbital-boot-{kind}.{digest[:16]}.glsl"
            (out / filename).write_bytes(shader_bytes)
            pins[key] = {"url": filename, "sha256": digest, "bytes": len(shader_bytes)}
            modules.append(key)
    if args.opening_flight_hud:
        pins["wasm/flight_hud.wasm"] = stage_opening_wasm(args.opening_flight_hud, "opening-flight-hud")
        modules.append("wasm/flight_hud.wasm")
        for kind, ordinal in (("vertex", 1), ("fragment", 2)):
            key = f"web/shaders/visor-holograph-thin-{kind}-{ordinal}.glsl"
            data = (root / key).read_bytes()
            digest = sha256(data).hexdigest()
            name = f"orbital-flight-visor-{kind}.{digest[:16]}.glsl"
            (out / name).write_bytes(data)
            pins[key] = {"url": name, "sha256": digest, "bytes": len(data)}
            modules.append(key)
    if args.opening_drift:
        pins["wasm/drift.wasm"] = stage_opening_wasm(args.opening_drift, "opening-drift")
        modules.append("wasm/drift.wasm")
        for kind in ("vertex", "fragment"):
            ordinal = 1 if kind == "vertex" else 2
            key = f"web/shaders/drift-projection-{kind}-{ordinal}.glsl"
            source = (root / key).read_text(encoding="utf-8")
            if kind == "vertex":
                if source.count("{{@0}}") != 1:
                    raise ValueError("authored drift vertex needs its original camera section")
                source = source.replace("{{@0}}", (root / "web/shaders/host-view-1.glsl").read_text(encoding="utf-8"))
            shader_bytes = source.encode("utf-8")
            digest = sha256(shader_bytes).hexdigest()
            filename = f"orbital-drift-{kind}.{digest[:16]}.glsl"
            (out / filename).write_bytes(shader_bytes)
            pins[key] = {"url": filename, "sha256": digest, "bytes": len(shader_bytes)}
            modules.append(key)
    if args.engine:
        relay_bytes = (root / "assets/relay-debris.mesh").read_bytes()
        relay_digest = sha256(relay_bytes).hexdigest()
        relay_asset = f"relay-debris.{relay_digest[:16]}.mesh"
        (out / relay_asset).write_bytes(relay_bytes)
        pins["assets/relay-debris.mesh"] = {"url": relay_asset, "sha256": relay_digest, "bytes": len(relay_bytes)}
        modules.append("assets/relay-debris.mesh")
    if args.engine and args.opening_relay:
        prepare_apple = run_path(str(root / "tools/pack-kenney-apple.py"))["prepare"]
        mesh_apple, map_apple = prepare_apple(original_apple)
        apple_shader = root / "web/shaders"
        vertex = (apple_shader / "apple-physical-vertex-1.glsl").read_text()
        fragment = (apple_shader / "apple-physical-fragment-2.glsl").read_text()
        assert vertex.count("{{@0}}") == fragment.count("{{@0}}") == vertex.count("turn(pos)") == 1
        camera = (apple_shader / "host-view-1.glsl").read_text()
        ink = (apple_shader / "cargo-interaction-mix-interactionMix-1.glsl").read_text()
        vertex = vertex.replace("{{@0}}", "uniform float meshRadius;\n" + camera).replace("turn(pos)", "turn(pos*meshRadius)")
        fragment = fragment.replace("{{@0}}", ink)
        for key, stem, format_, contents in (
            ("assets/art/kenney-apple.glb", "kenney-apple", "glb", original_apple),
            ("assets/art/kenney-apple.mesh", "kenney-apple", "mesh", mesh_apple),
            ("assets/art/kenney-apple.png", "kenney-apple-color", "png", map_apple),
            ("assets/art/kenney-apple.vert", "kenney-apple-vertex", "glsl", vertex.encode()),
            ("assets/art/kenney-apple.frag", "kenney-apple-fragment", "glsl", fragment.encode()),
        ):
            digest = sha256(contents).hexdigest()
            asset = f"{stem}.{digest[:16]}.{format_}"
            (out / asset).write_bytes(contents)
            pins[key] = {"url": asset, "sha256": digest, "bytes": len(contents)}
            modules.append(key)
    opening_entry += artifact_checks["opening_resource_markup"](pins, modules)
    if args.engine:
        opening_entry += '<meta id="wosy-one-bridge-graphics" content="pinned">'
        if args.opening_flight_hud:
            opening_entry += '<meta id="wosy-one-bridge-flight-visor" content="pinned">'
            opening_entry += '<style>main[data-wosy-flight-ink=curved] #visor-instructions,main[data-wosy-flight-ink=curved] #network-visor,main[data-wosy-flight-ink=curved] aside[aria-label="Flight instruments"]>strong,main[data-wosy-flight-ink=curved] aside[aria-label="Flight instruments"]>span:not(#audio-caption){opacity:0;pointer-events:none}</style>'
    opening_settings = """<section id="intro">
<button id="start" type="button" disabled>Begin spacewalk</button>
<button id="training" type="button" disabled>Indoor training</button>
<button id="reentry" type="button" disabled>Reentry scenario</button>
<div id="launch-settings"><label for="render-quality">Resolution
<select id="render-quality"><option value="auto">Auto</option><option value="full">Full detail</option></select>
</label></div>
</section>"""
    authored_index = (root / "index.html").read_text(encoding="utf-8")
    base_roles = ("wosy-plaque-link", "wosy-plaque-summary", "wosy-start-action", "wosy-controls-action",
                  "wosy-boot-announcement", "touch-controls", "menu", "pause", "coast", "visor-zoom")
    if args.opening_flight_hud:
        opening_roles = authored_roles(authored_index, base_roles + ("visor-instructions", "controls", "flight-instrument", "push-off"))
    else:
        opening_roles = authored_roles(authored_index, base_roles + ("compact-help", "equipment-prompt", "exercise", "help", "desktop-mouse-hint"))
    authored_style = (root / "web/style.css").read_text(encoding="utf-8").splitlines()
    zoom_status_style = [line for line in authored_style if line.startswith(("#visor-zoom{", "main[data-wosy-intro] #visor-zoom{",
        "@media(pointer:coarse),(max-width:680px){#visor-zoom{"))]
    if len(zoom_status_style) != 3:
        raise ValueError("The existing zoom-status element requires its authored style")
    (out / "zoom-status.css").write_text("\n".join(zoom_status_style) + "\n")
    opening_entry += '<link rel="stylesheet" href="./zoom-status.css">'
    if not args.engine and not args.opening_flight_hud:
        opening_roles += authored_roles(authored_index, ("objective", "flight-speed"))
    if args.opening_mission:
        # Stage the visual controls authored for this exact WOSY policy; no
        # legacy host, JS template, or substitute buttons enter the package.
        opening_roles += authored_roles(authored_index, ("network-touch", "relay-asset-panel"))
        if args.opening_warning:
            opening_roles += authored_roles(authored_index, ("network-visor",))
        touch_style = (root / "web/network-visor.css").read_text(encoding="utf-8")
        if args.opening_warning:
            visor_css = (root / "web/visor-instrument.css").read_text(encoding="utf-8")
            accessible = re.search(r"\.visor-ax-only\{[^}]+\}", visor_css)
            if not accessible:
                raise ValueError("the authored warning accessibility rule is required")
            touch_style += "\n" + accessible[0] + "\n"
        (out / "network-touch.css").write_text(touch_style, encoding="utf-8")
        opening_entry += '<link rel="stylesheet" href="./network-touch.css">'

def stage_entry_asset(source, stem, extension):
    data = source.read_bytes()
    name = f"{stem}.{sha256(data).hexdigest()[:16]}.{extension}"
    (out / name).write_bytes(data)
    return name

bridge_name = stage_entry_asset(bridge, "browser", "mjs")
main_name = stage_entry_asset(args.wasm, "main", "wasm")
if args.engine:
    shutil.copyfile(args.engine, out / "orbital-engine.wasm")
    shutil.copyfile(args.labels, out / "flight-labels.wasm")
    shutil.copyfile(args.audio, out / "suit-audio.wasm")
    shutil.copyfile(args.cargo_policy, out / "cargo-policy.wasm")
    shutil.copyfile(args.turned_mesh, out / "turned-mesh.wasm")
    shutil.copyfile(args.debris_policy, out / "debris-policy.wasm")
    shutil.copyfile(args.mission_copy, out / "mission-copy.wasm")
    if not args.opening_selector:
        shutil.copyfile(root / "assets/relay-debris.mesh", out / "relay-debris.mesh")
    shutil.copyfile(args.apollo_pose, out / "apollo-pose.wasm")
    for legal in ("apollo-NOTICE", "apollo-LICENSE"):
        shutil.copyfile(root / "art" / legal, out / legal)
    subprocess.run([sys.executable, root / "tools/pack-canonical-apollo.py", root / "assets/apollo-body.glb", out], check=True)
    for stage in ("vertex", "fragment"):
        asset = f"apollo-weighted-{stage}.glsl"
        shutil.copyfile(root / "web/shaders" / asset, out / asset)
    transform = """uniform vec3 eye;uniform vec2 viewAngles,optics;
vec3 toEye(vec3 world){
 vec3 p=world-eye;
 float s=sin(viewAngles.x),c=cos(viewAngles.x),v=sin(viewAngles.y),w=cos(viewAngles.y);
 vec3 q=vec3(c*p.x+s*p.z,p.y,-s*p.x+c*p.z);
 return vec3(q.x,w*q.y+v*q.z,-v*q.y+w*q.z);
}
"""
    highlight = "mix(lit,vec3(.29,.82,1.),.68+.20*rim)"
    for stage,name,replacement in (("vertex",1,transform),("fragment",2,highlight)):
        authored=(root / "web/shaders" / f"coolant-cartridge-recessed-{stage}-{name}.glsl").read_text()
        flattened=authored.replace("{{@0}}",replacement)
        assert "{{" not in flattened
        (out / f"cartridge-{stage}.glsl").write_text(flattened)
    for stage,name,replacement in (("vertex",1,transform),("fragment",2,highlight)):
        authored=(root / "web/shaders" / f"power-module-drawing-{stage}-{name}.glsl").read_text()
        flattened=authored.replace("{{@0}}",replacement)
        assert "{{" not in flattened
        (out / f"power-{stage}.glsl").write_text(flattened)
    for stage,name,replacement in (("vertex",1,transform),("fragment",2,highlight)):
        authored=(root / "web/shaders" / f"field-debris-drawing-{stage}-{name}.glsl").read_text()
        flattened=authored.replace("{{@0}}",replacement)
        assert "{{" not in flattened
        (out / f"debris-{stage}.glsl").write_text(flattened)
    for asset in ("earth.jpg", "moon-relief.webp", "pressure-skin.jpg", "cargo-fascia.jpg", "thermal-panel.jpg"):
        shutil.copyfile(root / "assets" / asset, out / asset)
    for stage in ("vertex", "fragment"):
        shutil.copyfile(root / "web/shaders" / f"one-bridge-station-{stage}.glsl", out / f"station-{stage}.glsl")
style = """<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
<style>
 html,body{margin:0;height:100%;background:#07131d;color:#d5f9ff;font:16px system-ui;overflow:hidden}
 #wosy-application{position:relative;width:100%;height:100%;isolation:isolate;
  --flight-bottom:max(1rem,env(safe-area-inset-bottom));--thumb-size:4.75rem;
  --flight-top:max(1rem,env(safe-area-inset-top))}
 #wosy-application{--ink-left:env(safe-area-inset-left,0px);--ink-right:env(safe-area-inset-right,0px);
  --ink-top:env(safe-area-inset-top,0px);--ink-bottom:env(safe-area-inset-bottom,0px)}
 #view{display:block;position:absolute;inset:0;width:100%;height:100%}
 #opening-status{position:absolute;top:var(--flight-top);left:1rem;right:1rem;z-index:3;pointer-events:none}
 #opening-status :is(h1,p):empty{display:none}
 html:not([data-wosy-opening]) #wosy-application[data-wosy-session="playing"] #opening-status{display:none}
 #world-waypoint{position:absolute;pointer-events:none;display:block;width:.7rem;height:.7rem;
  left:calc(var(--waypoint-x)*1%);top:calc(var(--waypoint-y)*1%);color:#7cecff;
  transform:translate(-50%,-50%) rotate(calc(var(--waypoint-angle)*1deg));
  filter:drop-shadow(0 0 .25rem #0c3450)}
 #world-waypoint[hidden]{display:none}
 #world-waypoint[data-edge="0"]{border:2px solid currentColor;border-radius:50%}
 #world-waypoint[data-edge="1"]::after{content:"";display:block;margin:auto;width:.48rem;height:.48rem;
  border:solid currentColor;border-width:2px 0 0 2px;transform:rotate(45deg)}
 .mission{position:absolute;top:calc(var(--flight-top) + 3.25rem);left:1rem;right:1rem;max-width:35rem;padding:.75rem 1rem;
 background:#071722e8;border:1px solid #4790a3;border-radius:.5rem;pointer-events:none}
 .mission h1{font-size:clamp(1rem,3vw,1.5rem);margin:.25rem 0}
 #wosy-application[data-wosy-hud-ready] #early-flight{display:none}
 #visor-instructions{position:absolute;top:calc(var(--flight-top) + 3.25rem);left:1rem;max-width:min(30rem,calc(100% - 2rem));z-index:2;padding:.75rem 1rem;
 background:#071722e8;border:1px solid #4790a3;border-radius:.5rem;pointer-events:none}
 #visor-instructions small,#visor-instructions strong{display:block}
 #flight-instrument{position:absolute;right:1rem;top:calc(var(--flight-top) + 3.25rem);color:#b6e1ee;pointer-events:none}
 #controls{position:absolute;left:1rem;bottom:var(--flight-bottom);font-size:.75rem;pointer-events:none}
 @media(pointer:coarse){#controls{display:none}}
 .mission div:empty,.mission p:empty{display:none}
 #sound-toggle,#flight-context,#flight-push,#flight-undock{pointer-events:auto;font:inherit;color:inherit;background:#174052;border:1px solid #4790a3;border-radius:.25rem;cursor:pointer}
 aside{position:absolute;bottom:var(--flight-bottom);left:1rem;box-sizing:border-box;max-width:calc(100% - 2rem);display:flex;flex-wrap:wrap;gap:.35rem 1rem;
 padding:.65rem 1rem;background:#071722e8;border:1px solid #4790a3;border-radius:.5rem;pointer-events:none}
 [hidden]{display:none!important}
 #touch-controls{pointer-events:none}
 #touch-controls .thumb-zone{position:absolute;bottom:var(--flight-bottom);
  display:grid;place-items:center;box-sizing:border-box;width:var(--thumb-size);height:var(--thumb-size);pointer-events:auto;touch-action:none;
  border:1px solid #54c5d9;border-radius:50%;background:#071722b3}
 #move-stick{left:max(1rem,env(safe-area-inset-left))}
 #elevation-stick{right:max(1rem,env(safe-area-inset-right))}
 #menu{position:absolute;top:var(--flight-top);right:max(1rem,env(safe-area-inset-right));z-index:2}
 @media (pointer:coarse){
  aside{bottom:calc(var(--flight-bottom) + var(--thumb-size) + .75rem)}
 }
 @media (max-width:380px),(max-height:570px){
  #wosy-application{--thumb-size:4rem}
  aside{padding:.4rem .6rem;gap:.25rem .6rem}
  .mission{padding:.5rem .7rem}
 }
 #pause{background:#071722;color:#d5f9ff;border:1px solid #4790a3}
 #pause:not([open]){display:none}
</style>""" if args.engine or args.opening_selector else ""
telemetry = """<i id="world-waypoint" aria-hidden="true" hidden></i>
<section class="mission" aria-label="Flight objective">
 <div id="early-flight">
  <small id="section"></small><h1 id="objective"></h1><p id="tip"></p>
  <div id="action"></div><div id="short"></div><div id="instruction"></div>
 </div>
 <div id="mission-flight" hidden>
  <small id="mission-section"></small><h1 id="mission-objective"></h1><p id="mission-help"></p>
  <div id="mission-compact"></div><div id="mission-action"></div>
 </div>
 <button type="button" id="flight-context">Interact</button><button type="button" id="flight-push" hidden>Push off</button>
 <button type="button" id="flight-undock" hidden>Undock</button>
 <span id="systems"></span><span id="marker" aria-hidden="true"></span>
</section>
<aside aria-label="Flight instruments">
 <button id="sound-toggle" aria-pressed="true" type="button">Sound</button>
 <span id="audio-caption" aria-live="polite"></span>
 <strong id="flight-status">Loading</strong>
 <span><output id="flight-speed">0</output> m/s</span>
 <span>Propellant <output id="flight-fuel">0</output> / <output id="flight-fuel-capacity">0</output> m/s</span>
 <span>O₂ <output id="flight-oxygen">0</output> s</span>
</aside>""" if args.engine else ""
if args.opening_flight_hud:
    telemetry = telemetry.replace('id="flight-speed"', 'id="flight-speed-numeric"').replace('<h1 id="objective"></h1>', '<h1 id="early-objective"></h1>')
timing = '<aside id="timing-panel" class="orbital-timing" hidden><output id="timing-readout"></output><button id="timing-start" type="button"></button><button id="timing-save" type="button" disabled></button></aside>' if args.opening_selector else ""
if timing:
    timing_css = "\n".join(line for line in (root / "web/style.css").read_text(encoding="utf-8").splitlines() if line.startswith(".orbital-timing"))
    style += "<style>" + timing_css + "</style>"
(out / "index.html").write_text("""<!doctype html>
<meta charset="utf-8"><title>Orbital procedural sky</title>
""" + style + """
""" + opening_entry + """
<main id="wosy-application">
<section id="opening-status"><p id="wosy-entry-kicker"></p><h1 id="wosy-entry-title"></h1>
<p id="wosy-entry-description"></p><p id="wosy-opening-status" role="status"></p><p id="error" role="alert"></p></section>
<canvas id="view" width="384" height="720" aria-label="Procedural Orbital sky"></canvas>
""" + opening_settings + opening_roles + telemetry + timing + """
</main>
<script type="module" src="./""" + bridge_name + """" data-wasm="./""" + main_name + """"></script>
""", encoding="utf-8")
(out / "sky-vertex.glsl").write_text("""#version 300 es
void main() {
    vec2 vertex=vec2((gl_VertexID<<1)&2,gl_VertexID&2);
    gl_Position=vec4(vertex*2.-1.,0.,1.);
}
""", encoding="utf-8")
profile = (root / "src/sky_art.w").read_text()
packet_text = profile.split("f64[37] packet=[", 1)[1].split("];", 1)[0]
packet = [float(item) for item in packet_text.split(",")]
packet[29] = float(re.search(r"reference_disc=fn\{([0-9.]+)\}", profile).group(1))
source = (root / "web/shaders/exterior-sky-airglow-exteriorSky-1.glsl").read_text()

def substitute(source):
    return re.sub(r"\{\{sky:(\d+):(\d+):(\d+)\}\}",
                  lambda match: ",".join(f"{x:.{int(match[3])}f}" for x in packet[int(match[1]):int(match[1])+int(match[2])]), source)

if args.engine:
    sunlight = sqrt(.48 * .48 + .35 * .35 + .80 * .80)
    sx, sy, sz = .48 / sunlight, .35 / sunlight, .80 / sunlight
    side = sqrt(sz * sz + sx * sx)
    xx, xz = sz / side, -sx / side
    packet[:9] = (sx, sy, sz, xx, 0., xz, sy * xz, sz * xx - sx * xz, -sy * xx)
    light_clip = substitute((root / "web/shaders/host-sunShader-4.glsl").read_text())
    shadow_vertex = (root / "web/shaders/host-depthVS-5.glsl").read_text()
    shadow_vertex = shadow_vertex.replace("{{@0}}", light_clip).replace("{{@1}}", "").replace("assetPoint(pos)", "pos")
    (out / "station-shadow-vertex.glsl").write_text(shadow_vertex)
    shutil.copyfile(root / "web/shaders/host-depthFS-6.glsl", out / "station-shadow-fragment.glsl")
    path = out / "station-fragment.glsl"
    fragment = path.read_text()
    assert fragment.count("// ORBITAL_LIGHT_CLIP") == 1
    path.write_text(fragment.replace("// ORBITAL_LIGHT_CLIP", light_clip))

procedural = substitute(source.split("vec3 orbitalMoon", 1)[0])
assert "{{" not in procedural
assert not any(api in procedural for api in ("texture(", "textureGrad(", "textureLod(", "texelFetch("))
shader = procedural
surface = "orbitalStars(ray)"
if args.engine:
    # The candidate uses original globe and Moon surface imagery; the stellar background stays exact procedural code.
    shader = substitute(source)
    begin = shader.index("    vec2 tile=vec2(fract(uv.x)")
    end = shader.index("    float solar=", begin)
    shader = shader[:begin] + shader[end:]
    shader = re.sub(r"^uniform (?:highp sampler2DArray earthFine|int earthPages\[9\]|float earthTexelAngle|int moonReady);\n",
                    "", shader, flags=re.MULTILINE)
    shader = ("uniform vec4 globe;\nuniform sampler2D earthMap;\nconst int photo=1;\n"
              "const int moonReady=1;\nconst vec3 sunDir=vec3(.48,.35,.80);\n") + shader
    surface = "orbitalExterior(ray,orbitalStars(ray),normalize(globe.xyz),globe.w)"
assert "{{" not in shader
(out / "sky-fragment.glsl").write_text("""#version 300 es
precision highp float;
out vec4 color;
uniform vec3 camera;
uniform vec2 rasterSize;
""" + shader + """
void main() {
    vec2 uv=gl_FragCoord.xy/rasterSize-.5;
    float azimuth=camera.x,elevation=camera.y;
    vec3 facing=vec3(sin(azimuth)*cos(elevation),sin(elevation),-cos(azimuth)*cos(elevation));
    vec3 right=normalize(cross(facing,vec3(0.,1.,0.)));
    vec3 up=cross(right,facing);
    vec3 ray=normalize(facing+right*(uv.x*camera.z)+up*(uv.y*camera.z*rasterSize.y/rasterSize.x));
    color=vec4(""" + surface + """,1.);
}
""", encoding="utf-8")
# Use the release packager's layout-independent file integrity check, without
# granting this local package a publication receipt or bypassing product gates.
files = {}
for path in sorted(out.iterdir()):
    data = path.read_bytes()
    files[path.name] = {"url": path.name, "bytes": len(data), "sha256": sha256(data).hexdigest()}
checks = run_path(str(root / "tools/package-artifact-integrity.py"))
checks["verify_artifacts"](out, files)
checks["verify_browser_layout"](out, files, root, "one-bridge", "index.html")
if args.opening_selector:
    checks["verify_opening_entry"]((out / "index.html").read_text(encoding="utf-8"), files, selector_name, (
        "wosy-application", "wosy-entry-kicker", "wosy-entry-title", "wosy-entry-description", "wosy-opening-status", "error", "view", "intro", "render-quality", "launch-settings",
        "pause-settings", "start", "training", "reentry"
    ), pins, modules)
