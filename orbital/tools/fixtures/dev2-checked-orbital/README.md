# Orbital checked WOSY compiler blockers

Each `.w` is a separate minimal Wasm32 `Main` program. Run it as the only
source of the normal WOSY app target (use the usual LLVM/WASM builder; no
dependencies). The expected results below follow spec
`b94ae9c5aabc450407fda64ccb7e56b5cb272a89`, not the compiler's current
rejection. No Orbital renderer dependency or allocator shim is needed.

The preserved Dev2 CLI with SHA-256
`cb0ef4408758a5324aaa1f94934ec05e4bb5430e6dec7f751cba0cde13ad2daf`
rejects these isolated inputs:

| Fixture | Expected | Actual | Orbital users |
| --- | --- | --- | --- |
| borrowed_array_field | Shared checked dereference, field selection and typed indexing return 3. | B0003 cannot dereference value / value has no field. | Flight Session, menu, plaque, visor text, sky, Apollo, Apple. |
| mutable_array_field | Read the same checked aggregate field that can be written; test returns 1. | B0003 on the read of the borrowed array field. | Relay image deduplication. |
| borrowed_ffi_array_field | Browser receives the address of the initialized floating-point lane and count 1; main returns 0. Raw address is confined to the native transfer. | B0003 cannot dereference value / value has no field. | Opening observation, suit element transfer, visor canvas spans. |
| array_of_copy_records | Copy the fully typed record into its checked array element; main returns 31. | B0003 assignment place requires a scalar leaf type. | Pointer contacts, retained opening observations. |
| erased_array_literal | Context provides `u64`, literals provide their fixed extents (three and zero), both widen into `u64[]`; main returns 1. | B0003 array literal requires a fixed array context, even for the spec's nonempty example. | Pointer contacts, opening history and presentation caches. |
| array_length | `core.array_len(&samples)` observes the runtime extent; main returns 2. | B0001 unknown callable name. | Pointer and opening-history growth. |
| typed_integer_comparison | Typed i64 left operands determine the integer arithmetic and literal context; conjunction returns 1. | B0003 expression type does not match expected type. | Apple accessor checking and Relay image initialization. |

Spec references: `docs/base-language.md`, Places, References, and
Assignment (including `(*user).name`); Arrays and Runtime-Length Arrays
(lines 1515–1597, fixed widening and `core.array_len`); Operators and
Expressions (lines 1704–1769, typed numeric expressions and arithmetic);
`docs/allocator-model.md` lines 123–158 (checked/default owners and
allocation transfer). The direct local standard-allocation upload control
and the independently reproduced unaligned erased-field lowering failure
should continue as separate runtime controls, not be conflated with these
front-end diagnostics.

## Follow-up controls for actual runtime custody

- `stable_reborrow_after_branch.w`: both arms preserve a reference's parent
  identity; the mutation is through a temporary mutable reborrow only. Expect
  53. The a9146a8e CLI rejected the post-join shared reborrow with B0003 even
  in the control whose conditional did not read or consume the reference.
- `module_storage_reference.w`: the same module-storage identity persists
  across replacement, can be lent to an ordinary function and can be returned
  from either branch. Expect 75. The baseline rejected even the isolated direct
  `read_packet(&first)` with B0003 missing resolved binding.
- `runtime_array_move_and_resize.w`: ordinary replacement must carry the
  currently installed array's extent (2, then 0, then 4) and release each retired
  backing exactly once; expect 49. A literal's original zero is not the current
  extent. Nothing accesses the empty instance.
- `owned_array_field_upload.w`: a real default-allocator owner moves into an
  aggregate; the browser import sees one aligned span of four lanes (0.5, 1.5,
  2.5, 3.5) while that owner is live. The later scope exit releases it once.
  Expect main to return 1; the separate preserved Linux case on cb0ef44
  emitted a zero-size aggregate and handed the WebAssembly host a misaligned
  address. The direct local allocation control and this aggregate case must
  both pass, independently.

The later a9146a8e Linux CLI (SHA-256
`8b303562c5ad2fad6d61621db0c03da797614075f86898c7e1546644f1c6f7fc`)
parsed all four follow-up fixtures. The first retained B0003 for its
post-join reborrow, the second retained two B0003 module binding errors, and
the third retained three B0001 extent-intrinsic errors. The fourth linked
normally; the Node/WASM import received pointer 66575 (not divisible by 4),
count 4, and lanes `[3.5, 0, 2.425605042272943e-38, 0]` instead of
`[0.5, 1.5, 2.5, 3.5]`. Successful linking or return value 1 does not
count as passing this test.

`moved_mutable_reference.w` is a separate **compile-only negative**. A
normal call consuming `*!Packet` moves the reference per the base-language
Copy And Move rule. The caller cannot then borrow through that moved binding.
The a9146a8e toolchain advanced this invalid source to the builder in a
sentinel test; do not execute it. The corresponding positive is
`stable_reborrow_after_branch.w`: the caller lends `&!(*packet)` instead of
moving its original reference.

For the four follow-up positives, build each ordinary WASM fixture with an
explicit `result = "observed_result"` export. Leave the reserved `main` name to the initializer. Link the ordinary `tools/start.ll` for
the module initializers and export `_start`, then put its output at
`ARTIFACT_DIR/FIXTURE.wasm`. Preserve the ordinary memory export for the
checked field upload. Then run:

```sh
node tools/verify-checked-orbital-regressions.mjs ARTIFACT_DIR
```

Pass fixture names after the directory to run a subset. The moved mutable
reference negative is intentionally not runnable by this command.
