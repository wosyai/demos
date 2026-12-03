"""Build a pinned Orbital browser closure from canonical source and nine Wosy outputs."""
import argparse
import base64
import hashlib
import json
import os
from pathlib import Path, PurePosixPath
import posixpath
import re
import shutil
import subprocess

SIGNED = '6c1310099ee4f9c175381775930c00e87b3612e8'
LIVE_HOST = 'host-wosy-suit-fallback.276fbadd303f824f.mjs'
LIVE_READY = 'wosy-ready-suit-fallback.51eabfe99c3732bc.mjs'
WASM = { 'menu-presentation.f4c967415d594025.wasm': 'menu', 'flight-session.728e4dce118d9a30.wasm': 'session', 'startup-plaque.bb11a5f1813dd1d6.wasm': 'plaque', 'render-scene.c04beaa0dbb1a826.wasm': 'render_scene', 'menu-presentation.83f0c0f65cb1cd1b.wasm': 'menu', 'apollo-hand.ab6c14221dd2ffbd.wasm': 'apollo_hand', 'orbital-wosy-network.efbf28e3ba41778d.wasm': 'engine','relay-parts.d1287fc490aa10e3.wasm': 'relay_parts', 'relay-parts.8f6f094daef83a09.wasm': 'relay_parts', 'relay-parts.ad231b8e526982c3.wasm': 'relay_parts', 'relay-parts.6a8cf9ec564e4ec5.wasm': 'relay_parts', 'relay-parts.fd0cff5e38779f2f.wasm': 'relay_parts', 'relay-parts.c41e7befc613f5f6.wasm': 'relay_parts', 'relay-parts.3eebae3a8e412a37.wasm': 'relay_parts', 'menu-presentation.64a674c0d633ffe5.wasm': 'menu', 'menu-presentation.a2826818610f1891.wasm': 'menu', 'orbital-wosy-network.e321d845f40e6150.wasm': 'engine', 'flight-session.40a2d7341d6bd059.wasm': 'session', 'flight-session.55c8bc986ac366c2.wasm': 'session', 'audio.071e8601fa8136cf.wasm': 'audio', 'audio.a8fa03ffc354ec52.wasm': 'audio', 'hud-marker.fca0a4bbb98a29fe.wasm': 'marker', 'flight_hud.d8aceeb921d7353b.wasm': 'flight_hud', 'network-warning.e1605647dd09341e.wasm': 'warning', 'startup-plaque.4f150a3c4c263dd6.wasm': 'plaque', 'mission-hud-metrics.1ae0d4210df7cca5.wasm': 'mission', 'menu-presentation.29b452b5cc37bda9.wasm': 'menu', 'menu-presentation.e10e201328356614.wasm': 'menu', 'menu-presentation.362c5de0e7fddd63.wasm': 'menu', 'menu-presentation.aed1cd0b2368426b.wasm': 'menu', 'menu-presentation.63be71441ece0f5d.wasm': 'menu', 'menu-presentation.b3ba4bd069ad5065.wasm': 'menu', 'menu-presentation.eb0d79e028a6d7c3.wasm': 'menu', 'pointer-intent.2b77c6554179e6d1.wasm': 'pointer', 'pointer-intent.839964546bec5923.wasm': 'pointer', 'pointer-intent.06b7e9aa8d66bf78.wasm': 'pointer', 'spacecraft-assembly.63ec94156ef9bea4.wasm': 'spacecraft', 'relay-parts.4df9246f6a47ab68.wasm': 'relay_parts', 'relay-parts.e7256a22eb852fbc.wasm': 'relay_parts', 'relay-parts.3d3549bd06cfa18c.wasm': 'relay_parts', 'relay-parts.2ba7b9d529281f16.wasm': 'relay_parts', 'relay-parts.46b7d7b556f49ed1.wasm': 'relay_parts', 'relay-parts.f571e70a688d9e0f.wasm': 'relay_parts', 'relay-parts.3e263631688440b8.wasm': 'relay_parts', 'contact-layout.9c5fec957b39a970.wasm': 'contact_layout', 'drift-overlay.2f92c2828b94476a.wasm': 'drift', 'apollo-hand.dae94ff6a07b0fa8.wasm': 'apollo_hand', 'apollo-hand.fa889d34095e9d4f.wasm': 'apollo_hand', 'turned-mesh.9ea9efaac1597c50.wasm': 'turned_mesh', 'visor-text.9320a5d0f5566619.wasm': 'visor_text'}
TEXT = {'.mjs', '.css', '.html'}
HASH = re.compile(r'\.[0-9a-f]{16}(?=\.[^.]+$)')
TOKEN = re.compile(r'''(["'])([^"'\s<>?#]+)(\?[^"'\s<>]*)?\1''')
TILES = 'earth-detail/'
def sha(b): return hashlib.sha256(b).hexdigest()
def git(repo,*args): return subprocess.check_output(['git','--git-dir',str(repo),*args])
def write(root,rel,data):
    f=root/rel; f.parent.mkdir(exist_ok=True,parents=True); f.write_bytes(data)
def import_signed(repo,root,manifest,overlay=None):
    rev=git(repo,'rev-parse',SIGNED).decode().strip()
    version={'source_pages':rev}
    entry,ready,host='preview.html',LIVE_READY,LIVE_HOST
    wasm_roles=dict(WASM)
    overrides={}
    if overlay:
        delta=json.loads((overlay/'manifest.json').read_text())
        if delta['base']!=rev:raise ValueError('Wrong base for staged overlay')
        entry=delta['entry']
        for name,digest in delta['files'].items():
            if PurePosixPath(name).name!=name:raise ValueError('Overlay expects flat immutable asset names')
            binary=(overlay/name).read_bytes()
            if sha(binary)!=digest:raise ValueError('Overlay altered: '+name)
            overrides[name]=binary
        ready,=[ref.removeprefix('./') for _,ref,_ in TOKEN.findall(overrides[entry].decode()) if ref.removeprefix('./').startswith('wosy-ready-')]
        host,=[ref.removeprefix('./') for _,ref,_ in TOKEN.findall(overrides[ready].decode()) if ref.removeprefix('./').startswith('host-wosy-')]
        apps=[n for n in overrides if n.startswith('orbital-wosy-network.') and n.endswith('.wasm')]
        if len(apps)>1:raise ValueError('Overlay must supply at most one app artifact')
        if apps:wasm_roles[apps[0]]='engine'
        version.update(source_wosy=delta['source'],overlay=sha((overlay/'manifest.json').read_bytes()))
    files={line.removeprefix('orbital/') for line in git(repo,'ls-tree','-r','--name-only',rev,'orbital/').decode().splitlines()}
    files.update(overrides)
    rows={}
    def visit(name):
        if name in rows:return rows[name]['source']
        ext=PurePosixPath(name).suffix
        logical=('index.html' if name==entry else 'web/host.mjs' if name==host else
                 'wasm/'+wasm_roles[name]+'.wasm' if name in wasm_roles else
                 ('web/' if ext in TEXT else 'assets/')+HASH.sub('', name))
        blob=overrides[name] if name in overrides else git(repo,'show',f'{rev}:orbital/{name}')
        row=dict(source=logical,baseline_sha256=sha(blob),size=len(blob),refs={})
        rows[name]=row
        if name in wasm_roles: row['role']=wasm_roles[name]
        elif ext in TEXT:
            def rewrite(m):
                token=m[2]; ref=token.removeprefix('./')
                if ref==ready:ref=host
                if ref not in files or PurePosixPath(ref).suffix in {'.html','.w','.toml'}:return m[0]
                new=visit(ref)
                relative=posixpath.relpath(new,posixpath.dirname(logical) or '.')
                if not relative.startswith('.'):relative='./'+relative
                row['refs'][relative]=ref
                return m[1]+relative+(m[3] or '')+m[1]
            source=TOKEN.sub(rewrite,blob.decode())
            if "'./"+TILES+"'" in source or '"./'+TILES+'"' in source:
                for tile in sorted(f for f in files if f.startswith(TILES)): visit(tile)
                replacement=posixpath.relpath('assets/'+TILES,posixpath.dirname(logical))+'/'
                source=source.replace('./'+TILES,replacement); row['tile_ref']=replacement
            write(root,logical,source.encode())
        return logical
    visit(entry)
    count=sum(k.startswith(TILES) for k in rows)
    assert count==512 and len(rows)==len({r['source'] for r in rows.values()})
    manifest.write_text(json.dumps({**version,'entry':entry,'files':rows},indent=2,sort_keys=True)+'\n')
def create(root,assets,manifest,out,wasm,original_assets=False):
    data=json.loads(manifest.read_text()); rows=data['files']; done={}; stack=set()
    tiles={k:r for k,r in rows.items() if k.startswith(TILES)}
    tile_prefix=TILES.rstrip('/')+'.'+sha(''.join(r['baseline_sha256'] for _,r in sorted(tiles.items())).encode())[:16]+'/'
    def emit(key):
        if key in done:return done[key]['url']
        if key in stack:raise ValueError('Cycle in browser references: '+key)
        stack.add(key)
        row=rows[key]; logical=row['source']; ext=PurePosixPath(logical).suffix
        if 'role' in row:
            src=wasm[row['role']].read_bytes()
            if not src.startswith(b'\x00asm\x01\x00\x00\x00'):raise ValueError('Invalid Wosy output '+key)
        elif ext in TEXT:
            source=(root/logical).read_text()
            def replace(m):
                if m[2] not in row['refs']: return m[0]
                dep=row['refs'][m[2]]
                return m[1]+'./'+emit(dep)+(m[3] or '')+m[1]
            src=TOKEN.sub(replace,source)
            if key == data['entry']:
                shell=wasm['opening_shell'].read_bytes()
                if not shell.startswith(b'\x00asm\x01\x00\x00\x00'):
                    raise ValueError('Invalid WOSY opening selector')
                if src.count('__WOSY_OPENING_SHELL__') != 1:
                    raise ValueError('Expected a single opening selector slot in the canonical HTML')
                src=src.replace('__WOSY_OPENING_SHELL__',base64.b64encode(shell).decode('ascii'))
            if 'tile_ref' in row:
                src=src.replace(row['tile_ref'],'./'+tile_prefix)
                for tile in sorted(tiles):emit(tile)
            src=src.encode()
        else:
            file=assets/(key if original_assets else logical.removeprefix('assets/'))
            src=file.read_bytes()
            if sha(src)!=row['baseline_sha256']:raise ValueError('Asset digest mismatch '+key)
        digest=sha(src)
        if key==data['entry']: name='preview.html'
        elif key.startswith(TILES): name=tile_prefix+PurePosixPath(key).name
        else:name=PurePosixPath(logical).stem+'.'+digest[:16]+ext
        write(out,name,src); done[key]={'url':name,'sha256':digest,'bytes':len(src),'source':logical}
        stack.remove(key)
        return name
    emit(data['entry'])
    if len(done)!=len(rows):raise ValueError('Unused declared files: '+str(sorted(set(rows)-set(done))))
    modules=[str(out/row['url']) for row in done.values() if row['url'].endswith('.mjs')]
    if modules:
        check=Path(__file__).resolve().with_name('verify-browser-bindings.cjs')
        subprocess.run([os.environ.get('NODE','node'),'--expose-internals',str(check),*modules],check=True)
    index={**{k:v for k,v in data.items() if k not in {'files','entry'}},'files':done,'opening_shell_sha256':sha(wasm['opening_shell'].read_bytes())}
    write(out,'preview-receipt.json',(json.dumps(index,sort_keys=True,indent=2)+'\n').encode())
if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__)
    s=p.add_subparsers(dest='action',required=True)
    i=s.add_parser('import-signed')
    i.add_argument('--overlay',type=Path)
    for arg in ['repo','root','manifest']:i.add_argument(arg,type=Path)
    b=s.add_parser('build')
    for arg in ['root','assets','manifest','out','engine','mission','session','menu','audio','marker','flight_hud','warning','plaque','pointer','spacecraft','relay_parts','contact_layout','drift','apollo_hand','turned_mesh','visor_text','render_scene','opening_shell']:b.add_argument(arg,type=Path)
    b.add_argument('--original-assets',action='store_true')
    a=p.parse_args()
    if a.action=='import-signed':import_signed(a.repo,a.root,a.manifest,a.overlay)
    else:create(a.root,a.assets,a.manifest,a.out,{k:getattr(a,k) for k in set(WASM.values())|{"opening_shell"}},a.original_assets)
