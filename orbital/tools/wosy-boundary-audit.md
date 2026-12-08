# Orbital WOSY memory and native-transfer audit

Orbital application code selects the standard allocator through ordinary typed
bindings. The owner releases its storage at scope end, or transfers ownership
with the plain array/record it stores or returns. There is no application
allocator, raw allocation or free, raw memory load/store, offset helper,
pointer arithmetic, or unsafe game logic. Geometry, text, index assembly,
normalization, state tracking, and access to typed scratch are ordinary WOSY
expressions. The compiler remains responsible for ownership and bounds
semantics. Invalid input is still rejected by the existing admission rules.
Exhaustion in ordinary allocations takes the standard allocator's normal
SystemPanic path rather than attempting to construct a partially usable
packet.

## Owned application storage

| WOSY owner | Lifetime and purpose |
| --- | --- |
| Boot mesh, Turned Mesh, plaque mesh, suit batch | Typed numeric fields live for one complete assembly/upload. Checked writer and cursor mutate the owner; callbacks receive only a documented initialized prefix. Temporary detail variants do not outlive the upload. |
| Apple GLB source/output/UV, sky anchors | Exact admitted source extents, typed aligned staging, and checked traversal. Apple packs little-endian words only for the external typed-array wire; padding bytes are never read by the browser. Sky data expands before synchronous GPU upload. |
| Relay asset plan | Per-plan byte map is allocated and initialized once for the admitted image set, and used only for deduplication; it never crosses the boundary. |
| Visor text | Owned byte buffers, checked UTF-8 offsets/copy, and independent scratch for wrapping/ellipsis. Offset views are logical start positions, not interior raw pointer values; the host receives the already selected span. |
| Menu observation and plaque CSS | Existing accepted/pending committed cache groups retain independent arrays. Comparison borrows prior storage; replacement moves the new storage and releases the displaced storage. |
| Opening diagnostics and pointer roster | Retained typed rows grow on demand. Copy populated rows only, release displaced storage after move, and preserve logical history and contact membership. The contact table releases storage when empty. |

The default-array-field experiment retained by Dev2 compiles, then incorrectly
lowers an erased-length array moved into a record: the pinned compiler emits a
zero-sized record and gives the host an unaligned F32 address. Its direct
typed-local control passes 1,024 uploads on the same compiler. Do not alter
these owners or use browser storage to conceal that defect. Validate the
complete checked design only on verified descriptor/owner lowering.

## Approved unsafe calls

`wosy-boundary-receipts.json` gives the exact declaration, byte-span call,
argument expression, multiplicity and file. Unsafe is required here only by
the extern WASM byte-pointer ABI: checked references and language array
descriptors do not cross into this browser port. WOSY selects the span and
protocol; the declared native callback may view it only for the synchronous
copy/read/write/upload, and cannot reenter the mutating producer from inside
that callback. The callback must neither keep the Wasm-backed view nor queue
asynchronous work using it. Javascript snapshots, decoded strings, and
WebGL uploads may outlive the return; Wasm-backed views of local allocations
may not.

| Boundary source | Exact purpose and scope |
| --- | --- |
| Flight HUD, marker, warning, menu and control ink | Decode selected immutable UTF-8 text synchronously. The menu surface keeps fixed descriptors of authored static literals, never an allocated text address; each selected span is decoded synchronously without keeping a Wasm view. |
| Flight Session trace and opening observation | Copy trace text bytes or decode the typed row's exact selected lanes with the finite presence mask. Neither callback uses retained Wasm views. |
| Menu visor art and plaque | Copy typed mesh/draw packets, or decode immutable label, color, style and action spans. The copy precedes releasing temporary owners. |
| Spacecraft | Fill exact fixed typed asset sections from the current asset, and copy only the emitted indexed mesh prefix. |
| Suit audio | Decode caption, copy the declared PCM chunk into native audio storage, and synchronously decode the WOSY-selected persisted preference key and value. |
| Turned mesh, plume, suit batch, contact art, indexed pack | Copy typed mesh/index/vertex packet or upload the indicated prefix directly to WebGL before returning. Inline browser decisions are not part of these transfers. |
| Apollo equipment/hierarchy/palette/hand and arm pose | Exchange fixed matrix/pose packets and the already chosen joint-name spans. Hierarchy temporary views are scoped to each copy. Palette bank and arm wire receipts retain addresses only for named module-lifetime typed arrays; later synchronized use creates a fresh view against the current WebAssembly memory buffer. No heap/local address uses that exception. |
| Apple GLB and sky | Fill owned typed input spans from admitted asset bytes and synchronously copy or upload output; the native typed-array type/stride comes from the packet wire. |
| Avatar rig, engine, entry, globe, station material, render budget and Render Scene | Copy simulation/visual/render data or synchronously fill fixed pose staging. Data retained after return is copied, not a borrowed engine view. The current station contact uses a module-owned fixed record; only a draw that also consumes the suit pose receives the 16 lanes synchronously. |
| Contact layout, Earth residency and Relay Parts | Decode admitted overlay/theme text, the selected Earth key, canonical glTF attribute names, or copy the fixed neutral texel. Do not retain original WASM views. |
| Mission display and touch | Decode immutable text and indexed source spans. WOSY supplies start/length, native only maps them to a byte view and decodes it immediately. |
| Visor text and canvas panel | Fill the owned text span or decode exactly the requested rectangle's text and measure/draw it in canvas before the owner can end. |

Both standard preview build and packaging from pinned WASM artifacts invoke
the source guard. Updating the receipt list is a code review decision;
`--inventory` only displays current occurrences.
