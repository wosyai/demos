"""Reject direct allocation, internal raw memory and unreviewed extern WASM calls."""
from collections import Counter
from pathlib import Path
import argparse
import json
import re

ROOT = Path(__file__).resolve().parents[1]
CATALOG = ROOT / 'tools' / 'wosy-boundary-receipts.json'
TOKEN_CONTENT = re.compile(r'"(?:\\.|[^"\\])*"|\#[^\n]*', re.DOTALL)
EXTERN = re.compile(r'\b([a-z_]\w*)\s*=\s*extern\s+wasm\s+\s*\{([^{}]*)\}')
EXPORT = re.compile(r'\bunsafe\s+[^;{}]*?\)\s+([a-z_]\w*)\s*;')
BLOCK = re.compile(r'\bunsafe\s*\{([^{}]*)\}')
PRIMITIVE = re.compile(r'\bcore\s*\.\s*(?:alloc|free|free_all|rebind|invalidate|load|store|offset)\b')
CALL = re.compile(r'([a-z_]\w*\.[a-z_]\w*)\s*\((.*)\)\s*', re.DOTALL)
CAST = re.compile(r'\bcore\s*\.\s*pointer_cast\s*<\s*\*\s*\?\s*u8\s*>')
NATIVE_ADDRESS = re.compile(r'&\s*\?|\.data\b')


def source_files():
    return sorted((ROOT/'src').rglob('*.w')) + sorted((ROOT/'components').glob('*/src/**/*.w'))


def inventory():
    catalog = {}
    for path in source_files():
        name = path.relative_to(ROOT).as_posix()
        source = TOKEN_CONTENT.sub(lambda match: re.sub(r'[^\n]', ' ', match[0]), path.read_text())
        if PRIMITIVE.search(source):
            raise SystemExit(f'Application allocator or raw memory primitive: {name}')
        declarations = set()
        allowed_syntax = []
        for extern in EXTERN.finditer(source):
            prefix, body = extern.groups()
            allowed_syntax.append(extern.span())
            declarations.update(f'{prefix}.{match[1]}' for match in EXPORT.finditer(body))
        blocks = Counter()
        for block in BLOCK.finditer(source):
            allowed_syntax.append(block.span())
            calls = [stmt.strip() for stmt in block[1].split(';') if stmt.strip()]
            if not calls:
                raise SystemExit(f'Empty or unnecessary unsafe block: {name}')
            for call in calls:
                statement = CALL.fullmatch(call)
                if statement is None or statement[1] not in declarations:
                    raise SystemExit(f'Unsafe is not a direct declared native transfer in {name}: {call}')
                args = statement[2]
                if 'pointer_cast' in CAST.sub('', args):
                    raise SystemExit(f'Non-byte pointer conversion in {name}: {call}')
                if not NATIVE_ADDRESS.search(args) and not re.search(r'\b(?:data|p)\b', args):
                    raise SystemExit(f'Unsafe call does not transfer a byte span in {name}: {call}')
                blocks[re.sub(r'\s+', '', call)] += 1
        for token in re.finditer(r'\bunsafe\b|&\s*\?|\bcore\s*\.\s*pointer_cast\b', source):
            if not any(start<=token.start()<end for start,end in allowed_syntax):
                raise SystemExit(f'Raw access outside a declared external transfer: {name}:{source.count(chr(10),0,token.start())+1}')
        if blocks or declarations:
            catalog[name] = {'declared': sorted(declarations), 'transfers': dict(sorted(blocks.items()))}
    return dict(sorted(catalog.items()))


def verify():
    actual = inventory()
    expected = json.loads(CATALOG.read_text())
    if actual != expected:
        changed = [path for path in sorted(set(expected)|set(actual)) if expected.get(path)!=actual.get(path)]
        raise SystemExit('Unreviewed WOSY native transfer change: ' + ', '.join(changed))
    print(f'WOSY allocation/unsafe guard: {len(actual)} boundary files; '
          f'{sum(sum(row["transfers"].values()) for row in actual.values())} synchronous native transfers')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--inventory', action='store_true', help='display the review inventory (does not approve changes)')
    if parser.parse_args().inventory:
        print(json.dumps(inventory(), indent=2))
    else:
        verify()
