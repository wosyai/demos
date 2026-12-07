# Browser port acceptance, not a file-count check

Baseline: source 9fa9978 has 1,766 lines in `web/host.mjs` and 2,720 in
`web/browser-boundary.mjs`. Two files do not prove a completed migration.
Neither smaller archives nor reorganized or generated application-specific
JavaScript count as progress. Count authored code across the entire shipped
closure, including HTML module scripts, and separately report each domain
adapter that still exists. Shader code remains authored GLSL until WOSY has a
GPU target; it is not JS and cannot be used to hide CPU responsibilities.

## Boundary rule

The browser may convert actual native observations to typed inputs and
implement native operations unavailable to Wasm, including URL/fetch,
requestAnimationFrame/clock, HTML events/DOM measurements, WebGL, Canvas,
WebAudio and storage. It may own native object identity, API lifetimes and
resource handles, not game states or the rules for which operation is due.
No CPU game/vision/layout code may be dispatched as a JS callback, and the
same game facts must drive the same command, independent of native handle
implementation.

Define one primitive vocabulary per browser API. There is no opcode
`drawApollo`, `loadNebula`, `selectEquipment`, or `paintVisor`; those are
domain operations produced by WOSY. Registries are data supplied with logical
resource IDs and program shaders, not one native handwritten adapter per
mission feature. The browser does not read typed game structs, reconstruct
poses, validate a game asset schema, compute presentation bounds, or branch
on game-specific bits to decide native operations. A per-resource resource
ID mapping is legitimate; an action-specific JS closure that resolves a
game rule is not. Native API rejection is returned as a fact; it cannot
choose a fallback. No change to the browser default access or existing
GPU/CPU target boundaries.

The first shared submissions exercise ordered WebGL native records with
both direct camera and orbit/view state plus equipment selection. Current
records are scalar, synchronous Wasm imports with operation, slot and four
values. The host attaches an allowlisted WebGL operation implementation
and native handles; the WOSY producer owns the operation sequence, uniform
arguments and whether to submit the requested draw settings. Use numeric
opcodes only for bounded typed operations. Where slicing larger payloads is
necessary, replace repeated individual crossings with typed owned buffers;
consume synchronously or copy before an asynchronous API. No raw allocator
or pointer arithmetic should be exposed to game code.

## Scope not implied by these first records

- Scene: move render prepass/color/overlay/effect construction and packet
  composition behind reusable graphics submission. Retain shadow/depth,
  current selection, picking, shader and visual ABI exact start-to-finish.
- Assets and poses: move GLB structure/geometry decisions and every bespoke
  pose import path to WOSY. Native texture/image decoding may remain; the
  browser receives resolved extents, upload instructions and handles.
- Input and simulation: ensure native keyboard/pointer/touch, capture and
  timing are translated to primitive observations with no gesture, phase,
  mutation or game event ordering in JS.
- HUD, visor, opening and accessibility: create standard DOM and canvas
  effects and metrics, with text/layout/visibility/caching determined in
  WOSY. An inline boot script cannot implement game choices.
- Audio and storage: browser creates hardware nodes and stores bytes from
  commands; WOSY chooses buffers, gain, playback, timers, cache, recovery,
  preferences and consent decisions.
- Shared transport: once all handlers use typed records, delete every
  bespoke adapter/duplicated native view and keep one bridge plus an entry
  only if required. If an existing language defect blocks a valid port,
  pin a compiler fixture and fix there, not by inventing a JS exception.

## Review and qualification

Read both complete source modules and the authored inline content. Inventory
all JS conditionals, persistence, loops, native methods and dependencies
against the boundary rule above. A valid implementation has no per-feature
JS orchestrator, no duplicate host state or alternate fallback
implementation, and at most two generic runtime modules. Validate on the
exact candidate: source/asset closure, contacts and controls, exact draw
sequence/bytes against WOSY receipts, Kestrel/Cooling/Relay/Power, real
opening/visor/font/audio/pointer/shadow/equipment behavior, and both native
and mobile presentation. Label native/Linux isolated results and actual
browser/device results separately; a capability or user direction that
prevents browser verification does not turn a Linux replay into one.

Current status: protocol work in progress. The current two modules are not
thin, and this document tracking the remaining choices is not a review pass.

## Current resource and document boundary

- The WOSY opening shell declares the logical addresses of modules, binary
  art, every shader and the tile directory. The packager resolves only
  validated addresses to content-addressed files or the tile directory.
  Neither authored JS file may contain an application asset/shader path.
  Loading still follows the original eager/lazy routes.
- Flight/mode visibility, menu element identities and copy, secondary action
  and retry labels, the flight HUD, mission touch buttons and the native
  warning use bounded document effects supplied by WOSY. The DOM adapter
  carries strings, optional row spans, attributes, style values and handles;
  it does not map a game prompt or button ID on its own.
- The independent scientific-plot fixture exercises the same document,
  resource lookup, stylesheet, WebGL and visual asset functions without
  changing those browser bindings. It does not yet use the entire entry
  module; qualification still requires the exact two shipped modules on
  that unrelated application.

Remaining source ownership includes bootstrap and cross-module topology,
rendering adapters and shader bindings, pointer/audio lifecycle transport,
plaque construction/placement, and asset/rig command dispatch. Explicitly
verify each per-feature adapter is gone rather than relying on the number of
files, path count or a green deterministic replay. Use original fixtures for
native API parity, then the complete fresh package and Linux gameplay gate.
