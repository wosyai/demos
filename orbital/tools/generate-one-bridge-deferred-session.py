"""Generate typed WOSY interlinks from canonical Flight Session declarations."""
from pathlib import Path
import re

root = Path(__file__).resolve().parents[1]
canonical = (root / "components/flight_session/src/session.w").read_text()
trace_sources = [root / "components/flight_session/src" / name for name in ("trace.w", "opening_trace.w")]
canonical += "".join(source.read_text() for source in trace_sources)
groups = {"flight_runtime": 0, "flight_menu": 1, "flight_relay": 2, "flight_trace_view": 3}
roles = {}
for name, slot in groups.items():
    body = " ".join(re.findall(r'extern wasm "' + name + r'"\s*\{([^}]+)\}', canonical))
    roles[slot] = [
        (kind, args.replace("*?u8", "i32"), symbol)
        for kind, args, symbol in re.findall(r"(i32|f32|f64|unit)\(([^)]*)\)\s*([a-z_][a-z_0-9]*);", body)
    ]

lines = ['%%start', 'std=namespace std "bootstrap.w";', 'io=namespace orbital "browser_device.w";',
         'wasi=extern wasm "wasi_snapshot_preview1" { unit(i32) proc_exit; };',
         '# SOURCE: Generated from the four canonical Flight Session import namespaces.',
         '# SOURCE: Like the original deferred exports, calls before attachment fail.',
         'i32[4] models=[0,0,0,0];',
         'i32() complete=fn{if(models[0]>1&&models[1]>1&&models[2]>1&&models[3]>1){1}else{0}};']
for slot, funcs in roles.items():
    labels = ",".join('"' + name + '"' for _, _, name in funcs)
    lines += [f'std.utf8[{len(funcs)}] names_{slot}=[{labels}];',
              f'bool(i32,u64) check_{slot}=fn(node,index){{',
              f' if(index=={len(funcs)}){{true}}else{{',
              f'  i32 item=io.get(node,names_{slot}[index]);bool valid=item>1;io.release(item);',
              f'  valid&&check_{slot}(node,index+1)',
              ' }', '};']
lines += ['i32(i32,i32) attach=fn(kind,model){',
          ' if(kind<0||kind>=4||model<=1){0}else{',
          '  u64 slot=core.int_extend<u64>(kind);',
          '  bool valid=if(kind==0){check_0(model,0)}else{if(kind==1){check_1(model,0)}else{if(kind==2){check_2(model,0)}else{check_3(model,0)}}};',
          '  if(models[slot]>1||!valid){0}else{models[slot]=io.retain(model);1}',
          ' }',
          '};', 'i32(u64) require=fn(slot){',
          ' i32 model=models[slot];',
          ' if(model<=1){wasi.proc_exit(86);};model',
          '};']
for slot, funcs in roles.items():
    for result, params, name in funcs:
        types = params.split(",") if params else []
        args = [f"a{i}" for i in range(len(types))]
        def as_arg(kind, arg):
            if kind == "i32":
                return f"io.scalar(core.sint_to_float<f64>({arg}))"
            if kind == "f32":
                return f"io.scalar(core.float_extend<f64>({arg}))"
            assert kind == "f64"
            return f"io.scalar({arg})"
        values = ",".join(as_arg(kind, arg) for kind, arg in zip(types, args))
        call = f'io.call{len(args)}(require({slot}),"{name}"' + ("," + values if values else "") + ')'
        signature = f'{result}({params}) {name}=fn' + ('(' + ','.join(args) + ')' if args else '') + '{'
        lines.append(signature)
        if result == "unit":
            lines.append(f" io.release({call});")
        else:
            cast = {"f64": "value", "f32": "core.float_trunc<f32>(value)", "i32": "core.float_to_sint_trunc<i32>(value)"}[result]
            lines += [f" i32 out={call};", " f64 value=io.numeric(out);io.release(out);", " " + cast]
        lines.append("};")
lines.append("%%end")
output = "\n".join(lines) + "\n"
(root / "src/single_browser_deferred_session.w").write_text(output)
