"""Build a pinned Orbital browser closure from canonical source and WOSY artifacts."""
import argparse
import base64
import hashlib
import importlib.util
from html import escape
import json
import os
from pathlib import Path, PurePosixPath
import posixpath
import re
import shutil
import subprocess
import tempfile
from runpy import run_path

TOKEN = re.compile(r'''(["'])([^"'\s<>?#]+)(\?[^"'\s<>]*)?\1''')
TILES = 'earth-detail/'
def sha(b): return hashlib.sha256(b).hexdigest()
def write(root,rel,data):
    f=root/rel; f.parent.mkdir(exist_ok=True,parents=True); f.write_bytes(data)
TARGETS={
    'engine':('.','app'),'mission':('.','mission_hud'),'warning':('.','visor_warning'),
    'relay_parts':('.','relay_parts'),'contact_layout':('.','contact_layout'),'drift':('.','drift'),
    'apollo_hand':('.','apollo_hand'),'visor_text':('.','visor_text'),'render_scene':('.','render_scene'),
    'menu':('components/menu_presentation','menu'),'marker':('components/marker','menu'),
    'flight_hud':('components/flight_hud','menu'),'session':('components/flight_session','app'),
    'opening_shell':('components/flight_session','shell'),'audio':('components/suit_audio','app'),
    'pointer':('components/pointer','pointer'),'spacecraft':('components/spacecraft','menu'),
    'plaque':('components/plaque','plaque'),'turned_mesh':('components/turned_mesh','app'),
}
def baked_catalog_assets(root, catalog):
    if catalog['schema']!='orbital-binary-asset-catalog-v1':
        raise ValueError('Expected the canonical binary asset catalog')
    digests=catalog['sha256']
    authored=catalog.get('source_assets',{})
    recipes={
        'spacecraft-art.mesh':('tools/bake-rack-faces.py','assets/spacecraft-art.mesh'),
        'apollo-material.webp':('tools/bake-apollo-webp.py','assets/apollo-material.png'),
    }
    unknown=set(authored)-set(recipes)
    if unknown:raise ValueError('Unrecognized source-authored browser assets '+repr(sorted(unknown)))
    source_assets={}
    for name,spec in authored.items():
        recipe,original=recipes[name]
        if spec['recipe']!=recipe or not re.fullmatch(r'[0-9a-f]{40}',spec['baseline']):
            raise ValueError('Unrecognized bake recipe or baseline commit: '+name)
        path=root/recipe
        if sha(path.read_bytes())!=spec['recipe_sha256']:raise ValueError('Bake recipe digest mismatch: '+name)
        old=subprocess.check_output(['git','-C',str(root),'show',spec['baseline']+':orbital/'+original])
        if sha(old)!=spec['baseline_sha256']:raise ValueError('Bake baseline digest mismatch: '+name)
        recipe_spec=importlib.util.spec_from_file_location('orbital_authored_bake',path)
        module=importlib.util.module_from_spec(recipe_spec)
        recipe_spec.loader.exec_module(module)
        baker=module.bake
        built=bytes(baker(old))
        if sha(built)!=digests[name]:raise ValueError('Regenerated asset digest mismatch: '+name)
        source_assets[name]=built
    return source_assets

def prepare_catalog_assets(root, preview, out):
    """Prepare the asset directory consumed by build; never produce a site or receipt."""
    root = root.resolve(strict=True)
    out = out.absolute()
    if out.exists() or out.is_symlink():
        raise ValueError(f"Asset preparation refuses to overwrite {out}")
    catalog = json.loads((root / "tools/browser-assets.json").read_text())
    baked = baked_catalog_assets(root, catalog)
    source = re.fullmatch(r"demos-preview@([0-9a-f]{40})", catalog["source"])
    if not source:
        raise ValueError("Expected the pinned demos-preview catalog")
    # These four external assets are published under content-addressed names.
    external = {"hull-coat-wear.webp", "woby-original-chalk.webp",
                "wosy-original-annotation.woff2", "wosy-original-semibold.woff2"}
    with tempfile.TemporaryDirectory(dir=out.parent) as tmp:
        prepared = Path(tmp) / "assets"
        for name, digest in catalog["sha256"].items():
            if name in baked:
                data = baked[name]
            elif name in external:
                stem, ext = name.rsplit(".", 1)
                blob = f"{source[1]}:orbital/{stem}.{digest[:16]}.{ext}"
                data = subprocess.check_output(["git", "-C", preview, "cat-file", "blob", blob])
            else:
                data = (root / "assets" / name).read_bytes()
            if sha(data) != digest:
                raise ValueError(f"Catalog asset differs: {name}")
            write(prepared, name, data)
        if out.exists() or out.is_symlink():
            raise ValueError(f"Asset preparation refuses to overwrite {out}")
        prepared.rename(out)
    print(f"Prepared {len(catalog['sha256'])} catalog assets at {out}; no site or receipt")

def build(root,assets,manifest,out,compiler,entry_name="preview.html"):
    root=root.resolve()
    compiler=compiler.resolve(strict=True)
    subprocess.run([os.environ.get('PYTHON','python3'),str(root/'tools/check-browser-boundary.py')],check=True)
    subprocess.run(['git','-C',str(root),'diff','--quiet','HEAD','--','.'],check=True)
    wasm={}
    synced=set()
    for role,(subpath,target) in TARGETS.items():
        project=root/subpath
        if project not in synced:
            if (project/'wosy.lock').exists():subprocess.run([str(compiler),'dep','sync'],cwd=project,check=True)
            synced.add(project)
        print(f'WOSY {role}: {subpath}/{target}',flush=True)
        subprocess.run([str(compiler),'build',target],cwd=project,check=True)
        wasm[role]=project/'.wosy'/'artifacts'/target/'dev'/'main'/'main'
    subprocess.run(['git','-C',str(root),'diff','--quiet','HEAD','--','.'],check=True)
    create(root,assets,manifest,out,wasm,sha(compiler.read_bytes()),entry_name)
def check_cooling(root,wasm):
    node=os.environ.get('NODE','node')
    env=dict(os.environ,ORBITAL_TEST_WASM=str(wasm['engine'].resolve(strict=True)),
             RELAY_PARTS_WASM=str(wasm['relay_parts'].resolve(strict=True)),
             ORBITAL_AUDIO_WASM=str(wasm['audio'].resolve(strict=True)))
    for verifier in ('verify-mission-hud.mjs','verify-mission-keyboard.mjs'):
        subprocess.run([node,str(root/'tools'/verifier),str(wasm['mission'].resolve(strict=True))],
                       cwd=root,env=env,check=True)
    pick_env=dict(env,ORBITAL_POINTER_WASM=str(wasm['pointer'].resolve(strict=True)),
                  ORBITAL_RENDER_SCENE_WASM=str(wasm['render_scene'].resolve(strict=True)))
    subprocess.run([node,str(root/'tools/verify-presented-pick.mjs')],cwd=root,env=pick_env,check=True)
    subprocess.run([node,str(root/'tools/verify-earth-residency.mjs')],cwd=root,env=env,check=True)
    for controls in ([],['--keyboard']):
        subprocess.run([node,str(root/'tools/replay-relay-packet.mjs'),'--receipt','--normal-cooling-berth',*controls],
                       cwd=root,env=env,check=True)
def create(root,assets,manifest,out,wasm,compiler_digest,entry_name):
    subprocess.run([os.environ.get('PYTHON','python3'),str(root/'tools/check-browser-boundary.py')],check=True)
    # Test the full visor panel through the real browser adapter and the exact Wasm
    # inputs being packaged. Standalone line wrapping does not exercise field returns.
    visor_env=dict(os.environ,
        ORBITAL_MENU_WASM=str(wasm['menu'].resolve(strict=True)),
        ORBITAL_VISOR_TEXT_WASM=str(wasm['visor_text'].resolve(strict=True)),
        ORBITAL_RENDER_SCENE_WASM=str(wasm['render_scene'].resolve(strict=True)),
        ORBITAL_OPENING_WASM=str(wasm['opening_shell'].resolve(strict=True)))
    subprocess.run([os.environ.get('NODE','node'),str(root/'tools/verify-visor-cache.mjs')],
        cwd=root,env=visor_env,check=True)
    subprocess.run([os.environ.get('NODE','node'),str(root/'tools/verify-visor-composition.mjs')],
        cwd=root,env=visor_env,check=True)
    subprocess.run([os.environ.get('NODE','node'),str(root/'tools/verify-native-records.mjs'),
        str(wasm['opening_shell'].resolve(strict=True)),str(wasm['engine'].resolve(strict=True))],cwd=root,check=True)
    subprocess.run([os.environ.get('NODE','node'),str(root/'tools/verify-hud-copy-transport.mjs'),
        str(wasm['menu'].resolve(strict=True))],cwd=root,check=True)
    subprocess.run([os.environ.get('NODE','node'),str(root/'tools/verify-flight-hud-document.mjs'),
        str(wasm['flight_hud'].resolve(strict=True))],cwd=root,check=True)
    for verifier in ('verify-display-shader-sources.mjs','verify-plaque-shader-sources.mjs'):
        subprocess.run([os.environ.get('NODE','node'),str(root/'tools'/verifier),
            str(wasm['opening_shell'].resolve(strict=True))],cwd=root,check=True)
    # Exercise the exact engine receiver and Flight Session clock built for this preview.
    # Run both before an output file or a receipt can be written.
    for verifier, role in (
        ('verify-flight-lifecycle.mjs', 'session'),
        ('verify-timestamped-input.mjs', 'engine'),
    ):
        subprocess.run([
            os.environ.get('NODE','node'), str(root/'tools'/verifier),
            str(wasm[role].resolve(strict=True)),
        ], cwd=root,check=True)
    # Test the actual compiled HUD and the first ordinary Cooling berth; a second
    # specially chosen docking point can hide a broken highlighted socket.
    check_cooling(root,wasm)
    node=os.environ.get('NODE','node')
    menu_env={**os.environ,'ORBITAL_MENU_WASM':str(wasm['menu'].resolve(strict=True))}
    subprocess.run([node,str(root/'tools/verify-hologram-layout.mjs')],cwd=root,env=menu_env,check=True)
    subprocess.run([node,str(root/'tools/verify-menu-native-surface.mjs'),str(wasm['menu'].resolve(strict=True))],cwd=root,check=True)
    subprocess.run([node,str(root/'tools/verify-visor-telemetry.mjs')],cwd=root,env=menu_env,check=True)
    subprocess.run([node,str(root/'tools/verify-apple-frame.mjs')],cwd=root,env={**os.environ,
        'RELAY_PARTS_WASM':str(wasm['relay_parts'].resolve(strict=True)),
        'ORBITAL_TEST_WASM':str(wasm['engine'].resolve(strict=True))},check=True)
    subprocess.run([node,str(root/'tools/verify-scene-shadow.mjs')],cwd=root,env=visor_env,check=True)
    subprocess.run([node,str(root/'tools/verify-scene-plan.mjs'),str(wasm['relay_parts'].resolve(strict=True)),
        str(wasm['render_scene'].resolve(strict=True))],cwd=root,check=True)
    subprocess.run([node,str(root/'tools/verify-native-timer-animation.mjs'),
        str(wasm['menu'].resolve(strict=True))],cwd=root,check=True)
    subprocess.run([node,str(root/'tools/verify-native-glb-byte-span.mjs'),
        str(wasm['relay_parts'].resolve(strict=True)),str(assets/'apollo-body.glb'),
        str(assets/'art/kenney-apple.glb')],cwd=root,check=True)
    for verifier,role in (
        ('verify-pointer-action.mjs','pointer'),
        ('verify-apple-native-spans.mjs','relay_parts'),
        ('verify-thumb-route.mjs','pointer'),
        ('verify-desktop-lock-route.mjs','pointer'),
        ('verify-native-plaque-lifetime.mjs','plaque'),
        ('verify-plaque-render.mjs','plaque'),
        ('verify-warning-document.mjs','warning'),
        ('verify-native-keyboard-input.mjs','menu'),
        ('verify-fx-uniforms.mjs','render_scene'),
        ('verify-backdrop-flow.mjs','render_scene'),
    ):
        subprocess.run([node,str(root/'tools'/verifier),str(wasm[role].resolve(strict=True))],cwd=root,check=True)
    subprocess.run([node,str(root/'tools/verify-native-interlinks.mjs'),*[str(wasm[role].resolve(strict=True))
        for role in ('opening_shell','engine','mission','audio','warning','spacecraft','relay_parts','contact_layout',
            'drift','apollo_hand','turned_mesh','session','flight_hud','pointer','menu','render_scene')]],cwd=root,check=True)
    subprocess.run([node,str(root/'tools/verify-flight-coast.mjs'),*[str(wasm[role].resolve(strict=True))
        for role in ('session','menu')]],cwd=root,check=True)
    subprocess.run([node,str(root/'tools/verify-frame-transport.mjs'),str(wasm['engine'].resolve(strict=True)),
        str(wasm['render_scene'].resolve(strict=True))],cwd=root,check=True)
    subprocess.run([node,str(root/'tools/verify-native-viewport-links.mjs'),*[str(wasm[role].resolve(strict=True))
        for role in ('engine','relay_parts','pointer','render_scene','turned_mesh','menu')]],cwd=root,check=True)
    subprocess.run([node,str(root/'tools/verify-native-spark-span.mjs'),*[str(wasm[role].resolve(strict=True))
        for role in ('relay_parts','render_scene')]],cwd=root,check=True)
    subprocess.run([node,str(root/'tools/verify-marker.mjs'),*[str(wasm[role].resolve(strict=True))
        for role in ('engine','marker','relay_parts','opening_shell','mission')]],cwd=root,check=True)
    subprocess.run([node,str(root/'tools/verify-native-opening-sound.mjs'),
        str(root/'web/browser-boundary.mjs'),str(wasm['opening_shell'].resolve(strict=True)),
        str(wasm['audio'].resolve(strict=True))],cwd=root,check=True)
    audio_env={**os.environ,'ORBITAL_AUDIO_WASM':str(wasm['audio'].resolve(strict=True))}
    subprocess.run([node,str(root/'tools/verify-audio-synth.mjs')],cwd=root,env=audio_env,check=True)
    render_env={**os.environ,'ORBITAL_RENDER_SCENE_WASM':str(wasm['render_scene'].resolve(strict=True)),
                'ORBITAL_POINTER_WASM':str(wasm['pointer'].resolve(strict=True)),
                'ORBITAL_CONTACT_WASM':str(wasm['contact_layout'].resolve(strict=True))}
    for verifier in ('verify-pick-pass.mjs','verify-contact-layout.mjs'):
        subprocess.run([node,str(root/'tools'/verifier)],cwd=root,env=render_env,check=True)
    subprocess.run([node,str(root/'tools/verify-native-material-transfer.mjs'),
        str(root/'web/browser-boundary.mjs'),str(wasm['render_scene'].resolve(strict=True))],cwd=root,check=True)
    subprocess.run([node,str(root/'tools/verify-drift-overlay.mjs')],cwd=root,
        env={**os.environ,'ORBITAL_DRIFT_WASM':str(wasm['drift'].resolve(strict=True))},check=True)
    subprocess.run([node,str(root/'tools/verify-rack-redraw.mjs'),
        str(wasm['engine'].resolve(strict=True)),str(wasm['spacecraft'].resolve(strict=True)),
        str((assets/'spacecraft-art.mesh').resolve(strict=True))],cwd=root,check=True)
    catalog=json.loads(manifest.read_text())
    source_assets=baked_catalog_assets(root,catalog)
    digests=catalog['sha256']
    authored=catalog.get('source_assets',{})
    entry='index.html'
    stack=set()
    done={}
    shell=wasm['opening_shell'].read_bytes()
    if not shell.startswith(b'\x00asm\x01\x00\x00\x00'):
        raise ValueError('Invalid WOSY opening selector')
    tiles=sorted(k for k in digests if k.startswith(TILES))
    tile_prefix=TILES.rstrip('/')+'.'+sha(''.join(digests[k] for k in tiles).encode())[:16]+'/'
    resource_names=json.loads(subprocess.check_output([
        os.environ.get('NODE','node'),str(root/'tools/list-opening-resources.mjs'),
        str(wasm['opening_shell'].resolve(strict=True)),
    ],cwd=root,text=True))
    if len(set(resource_names))!=len(resource_names):
        raise ValueError('Duplicate resource names in the opening selector')
    if any(not re.fullmatch(r'(?:assets/(?:[a-z0-9_][a-z0-9_.-]*/)*[a-z0-9_][a-z0-9_.-]*/?|wasm/[a-z0-9_.-]+|web/shaders/[A-Za-z0-9_.-]+\.glsl)',name) for name in resource_names):
        raise ValueError('Invalid resource names in the opening selector')
    def emit(logical):
        if logical in done:return done[logical]['url']
        if logical in stack:raise ValueError('Cycle in browser references: '+logical)
        stack.add(logical)
        ext=PurePosixPath(logical).suffix
        if logical.startswith('wasm/'):
            role=PurePosixPath(logical).stem
            src=wasm[role].read_bytes()
            if not src.startswith(b'\x00asm\x01\x00\x00\x00'):
                raise ValueError('Invalid WOSY output '+logical)
        elif logical.startswith('assets/'):
            key=logical.removeprefix('assets/')
            src=source_assets[key] if key in source_assets else (assets/key).read_bytes()
            if sha(src)!=digests[key]:raise ValueError('Asset digest mismatch '+logical)
        elif logical.startswith('web/shaders/'):
            src=(root/logical).read_bytes()
        else:
            source=(root/logical).read_text()
            def rewrite(m):
                ref=m[2]
                if not ref.startswith(('./','../')):return m[0]
                child=posixpath.normpath(posixpath.join(posixpath.dirname(logical),ref))
                if child=='assets/'+TILES.rstrip('/'):
                    for tile in tiles:emit('assets/'+tile)
                    url=tile_prefix
                elif child.startswith(('web/','wasm/','assets/')):url=emit(child)
                else:raise ValueError('Unexpected browser source reference '+logical+' -> '+ref)
                return m[1]+'./'+url+(m[3] or '')+m[1]
            source=TOKEN.sub(rewrite,source)
            if logical==entry:
                if source.count('data-wosy-assets=""')!=1:raise ValueError('Expected exactly one native resource table slot')
                def resource_url(name):
                    if name=='assets/'+TILES:
                        for tile in tiles:emit('assets/'+tile)
                        return './'+tile_prefix
                    return './'+emit(name)
                table=json.dumps({name:resource_url(name) for name in resource_names},separators=(',',':'))
                source=source.replace('data-wosy-assets=""','data-wosy-assets="'+escape(table,quote=True)+'"')
                if source.count('data-wosy-shell=""')!=1:raise ValueError('Expected exactly one opening selector slot')
                source=source.replace('data-wosy-shell=""','data-wosy-shell="'+base64.b64encode(shell).decode('ascii')+'"')
            src=source.encode()
        digest=sha(src)
        if logical==entry:name=entry_name
        elif logical.startswith('assets/'+TILES):name=tile_prefix+PurePosixPath(logical).name
        else:name=PurePosixPath(logical).stem+'.'+digest[:16]+ext
        write(out,name,src)
        done[logical]={'url':name,'sha256':digest,'bytes':len(src),'source':logical}
        stack.remove(logical)
        return name
    emit(entry)
    expected_wasm={name for name in wasm if name!='opening_shell'}
    observed_wasm={PurePosixPath(key).stem for key in done if key.startswith('wasm/')}
    if expected_wasm!=observed_wasm:
        raise ValueError('WOSY build roles differ from the browser closure: '+repr(sorted(expected_wasm^observed_wasm)))
    checks=run_path(str(root/'tools/package-artifact-integrity.py'))
    checks['verify_browser_layout'](out,done,root,'legacy',entry_name)
    modules=[str(out/row['url']) for row in done.values() if row['url'].endswith('.mjs')]
    if modules:
        check=Path(__file__).resolve().with_name('verify-browser-bindings.cjs')
        subprocess.run([os.environ.get('NODE','node'),'--expose-internals',str(check),*modules],check=True)
    run_path(str(root/'tools/package-artifact-integrity.py'))['verify_artifacts'](out,done)
    rev=subprocess.check_output(['git','-C',str(root),'rev-parse','HEAD'],text=True).strip()
    index={'source_wosy':rev,'binary_assets_source':catalog['source'],'opening_shell_sha256':sha(shell),'compiler_sha256':compiler_digest,'files':done}
    if authored:index['source_assets']=authored
    write(out,'preview-receipt.json',(json.dumps(index,sort_keys=True,indent=2)+'\n').encode())
def opening_inventory(site):
    if (site / "preview-receipt.json").exists():
        raise ValueError("Preflight takes a candidate directory, not an existing publication")
    rows = {}
    for path in sorted(site.rglob("*")):
        if path.is_symlink():
            raise ValueError(f"Unexpected symlink in the opening package: {path}")
        if path.is_file():
            data = path.read_bytes()
            name = path.relative_to(site).as_posix()
            rows[name] = {"url": name, "sha256": sha(data), "bytes": len(data)}
    return rows


def stage_one_bridge_opening(root, site):
    """Stage an exact local acceptance candidate from the existing authored artifacts."""
    root = root.resolve(strict=True)
    site = site.resolve()
    if site.exists():
        raise ValueError(f"Opening staging refuses to overwrite {site}")
    artifacts = {
        "world": (".", "single_browser_world"),
        "engine": (".", "app"), "labels": ("components/flight_hud", "labels"),
        "audio": TARGETS["audio"], "cargo-policy": (".", "single_browser_cargo_policy"),
        "turned-mesh": TARGETS["turned_mesh"], "debris-policy": (".", "single_browser_debris_policy"),
        "mission-copy": (".", "single_browser_mission_copy"), "apollo-pose": (".", "single_browser_apollo_pose"),
        "opening-selector": TARGETS["opening_shell"], "flight-session": TARGETS["session"],
        "opening-engine": (".", "app"), "opening-menu": TARGETS["menu"],
        "opening-relay": TARGETS["relay_parts"], "opening-pointer": TARGETS["pointer"],
        "opening-mission": TARGETS["mission"], "opening-warning": TARGETS["warning"],
        "opening-flight-hud": TARGETS["flight_hud"], "opening-drift": TARGETS["drift"],
    }

    def artifact(target):
        subpath, name = target
        return (root / subpath / ".wosy" / "artifacts" / name / "dev" / "main" / "main").resolve(strict=True)

    inputs = {role: artifact(target) for role, target in artifacts.items()}
    with tempfile.TemporaryDirectory(prefix=".orbital-opening-", dir=site.parent) as pending:
        staged = Path(pending) / "site"
        command = [os.environ.get("PYTHON", "python3"), str(root / "tools/prepare-single-sky.py"),
                   str(inputs.pop("world")), str(staged)]
        for role, path in inputs.items():
            command += ["--"+role, str(path)]
        subprocess.run(command, check=True, cwd=root)
        status = check_one_bridge_opening(root, staged)
        if status != 0:
            raise ValueError(f"Opening import preflight failed ({status}); no candidate staged")
        inventory = opening_inventory(staged)
        identity = sha(json.dumps(inventory, sort_keys=True, separators=(",", ":")).encode())
        if site.exists():
            raise ValueError(f"Opening staging refuses to overwrite {site}")
        staged.rename(site)
    print(f"Local Orbital acceptance candidate: {site}")
    print(f"Package inventory SHA256: {identity}")
    print("Staged only: flight and visor qualification, preview receipt and publication are separate.")


def check_one_bridge_opening(root, site):
    """Read-only stage: check the exact candidate before release qualification."""
    root = root.resolve(strict=True)
    site = site.resolve(strict=True)
    if (site / "preview-receipt.json").exists():
        raise ValueError("Preflight takes a candidate directory, not an existing publication")
    initial = opening_inventory(site)
    checks = run_path(str(root / "tools/package-artifact-integrity.py"))
    checks["verify_artifacts"](site, initial)
    checks["verify_browser_layout"](site, initial, root, "one-bridge", "index.html")
    try:
        result = subprocess.run([
            os.environ.get("NODE", "node"), str(root / "tools/verify-one-bridge-canonical-selector.mjs"),
            str(site), "--require-complete-imports", "--require-pointer",
        ], cwd=root, check=False)
    finally:
        checks["verify_artifacts"](site, initial)
    return result.returncode


def verify_one_bridge_candidate(root, site):
    """Bind both local gates to one inventory, without creating a release receipt."""
    root = root.resolve(strict=True)
    site = site.resolve(strict=True)
    initial = opening_inventory(site)
    verify_artifacts = run_path(str(root / "tools/package-artifact-integrity.py"))["verify_artifacts"]
    identity = sha(json.dumps(initial, sort_keys=True, separators=(",", ":")).encode())
    try:
        if check_one_bridge_opening(root, site) != 0:
            raise ValueError("Opening preflight rejected the local product candidate")
        verify_artifacts(site, initial)
        run_path(str(root / "tools/verify-one-bridge-product.py"))["verify"](site, root / "tools")
    finally:
        verify_artifacts(site, initial)
    print(f"Local checks passed for package inventory SHA256: {identity}")
    print("No separate curved visor verification, preview receipt or publication in this step.")


def prepare_one_bridge_preview(root, site, out, compiler):
    """Prepare only the tested runtime for transfer to the existing preview repository."""
    root, site, compiler = (path.resolve(strict=True) for path in (root, site, compiler))
    out = out.absolute()
    if out.exists() or out.is_symlink():
        raise ValueError("Preview preparation refuses to overwrite its destination")
    if out == site or out.is_relative_to(site):
        raise ValueError("Preview output must not mutate the staged candidate")
    subprocess.run(["git", "-C", str(root), "diff", "--quiet", "HEAD", "--", "."], check=True)
    initial = opening_inventory(site)
    html = (site / "index.html").read_text(encoding="utf-8")
    entry = re.search(r'<script type="module" src="\./([^"/]+)" data-wasm="\./([^"/]+)"></script>', html)
    if entry is None or any(name not in initial for name in entry.groups()):
        raise ValueError("Missing staged runtime or bridge")
    bridge_sha = sha((root / "platform/browser.mjs").read_bytes())
    world_sha = sha((root / ".wosy/artifacts/single_browser_world/dev/main/main").read_bytes())
    if initial[entry[1]]["sha256"] != bridge_sha or initial[entry[2]]["sha256"] != world_sha:
        raise ValueError("Staged runtime or bridge differs from the one in this checkout")
    inventory_sha = sha(json.dumps(initial, sort_keys=True, separators=(",", ":")).encode())
    verify = run_path(str(root / "tools/package-artifact-integrity.py"))["verify_artifacts"]
    verify_one_bridge_candidate(root, site)
    subprocess.run([os.environ.get("PYTHON", "python3"),
                    str(root / "tools/verify-one-bridge-visor-gles.py"), str(site)], check=True, cwd=root)
    subprocess.run([os.environ.get("NODE", "node"),
                    str(root / "tools/verify-one-bridge-visor-runtime.mjs"), str(site)], check=True, cwd=root)
    verify(site, initial)
    selector = re.search(r'<meta data-wosy-select-opening="\./([^"/]+)">',
                         (site / "index.html").read_text(encoding="utf-8"))
    if selector is None or selector[1] not in initial:
        raise ValueError("The tested opening selector is missing from preview inventory")
    asset_catalog = json.loads((root / "tools/browser-assets.json").read_text(encoding="utf-8"))
    rev = subprocess.check_output(["git", "-C", str(root), "rev-parse", "HEAD"], text=True).strip()
    subprocess.run(["git", "-C", str(root), "diff", "--quiet", "HEAD", "--", "."], check=True)
    receipt = {
        "source_wosy": rev, "binary_assets_source": asset_catalog["source"],
        "opening_shell_sha256": initial[selector[1]]["sha256"],
        "compiler_sha256": sha(compiler.read_bytes()), "inventory_sha256": inventory_sha,
        "layout": "one-bridge", "validation": {
            "opening": "exact-package import preflight",
            "flight": "exact-package native simulation and rendering commands",
            "visor": "native curved visor composition and separate EGL rendering",
            "interactive_browser": "not performed",
        },
        "files": initial,
    }
    with tempfile.TemporaryDirectory(prefix=".orbital-preview-", dir=out.parent) as temporary:
        prepared = Path(temporary) / "site"
        shutil.copytree(site, prepared)
        verify(prepared, initial)
        write(prepared, "preview-receipt.json", (json.dumps(receipt, sort_keys=True, indent=2) + "\n").encode())
        if out.exists() or out.is_symlink():
            raise ValueError("Preview preparation refuses to overwrite its destination")
        prepared.rename(out)
    print(f"Prepared Orbital one-bridge preview {rev} at {out}; not uploaded")


if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__)
    s=p.add_subparsers(dest='action',required=True)
    assets=s.add_parser("prepare-catalog-assets",help="prepare a local verified asset directory for build")
    for arg in ("root", "preview", "out"):
        assets.add_argument(arg,type=Path)
    b=s.add_parser('build')
    for arg in ['root','assets','manifest','out','compiler']:b.add_argument(arg,type=Path)
    b.add_argument('--entry',choices=['index.html','preview.html'],default='preview.html')
    c=s.add_parser('check-one-bridge-opening',help='read-only exact-package import preflight; never publishes')
    for arg in ['root','site']:c.add_argument(arg,type=Path)
    local=s.add_parser("stage-one-bridge-opening", help="exact local candidate, never a publication receipt")
    for arg in ("root", "site"):
        local.add_argument(arg, type=Path)
    qualify=s.add_parser("verify-one-bridge-candidate", help="check both local gates on identical bytes; never publishes")
    for arg in ("root", "site"):
        qualify.add_argument(arg, type=Path)
    preview = s.add_parser("prepare-one-bridge-preview", help="prepare the exact checked one-bridge runtime for official preview")
    for arg in ("root", "site", "out", "compiler"):
        preview.add_argument(arg, type=Path)
    a=p.parse_args()
    if a.action == "prepare-catalog-assets":
        prepare_catalog_assets(a.root,a.preview,a.out)
        raise SystemExit(0)
    if a.action == "prepare-one-bridge-preview":
        prepare_one_bridge_preview(a.root, a.site, a.out, a.compiler)
        raise SystemExit(0)
    if a.action == "verify-one-bridge-candidate":
        verify_one_bridge_candidate(a.root, a.site)
        raise SystemExit(0)
    if a.action == 'check-one-bridge-opening':
        raise SystemExit(check_one_bridge_opening(a.root, a.site))
    if a.action == "stage-one-bridge-opening":
        stage_one_bridge_opening(a.root, a.site)
        raise SystemExit(0)
    build(a.root,a.assets,a.manifest,a.out,a.compiler,a.entry)
