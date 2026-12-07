# Orbital host migration

## Current boundary status

The inventory below is historical. The two authored runtime files are now `web/host.mjs` and `web/browser-boundary.mjs`, but this is not closure: both still contain Orbital-specific binding or orchestration. For example, the Apollo adapter maps contact and joint layouts before invoking the WOSY pose solver, and the host assembles the flight-scene frame and HUD. These are not browser API requirements. Browser imports are required for DOM, WebGL, audio, asynchronous fetch and input; those imports should carry explicit WOSY-issued operations rather than encode Orbital policy.

The old compiler-dependent growable contact roster mentioned below is no longer a hold. Typed growth and release now live in `components/pointer/src/contact_roster.w` (see `wosy-boundary-audit.md`). Neither this change nor a two-file inventory certifies a generic, minimal bridge or a validated full preview.

Baseline for the next ports: runtime `web/*.mjs` contains 28 files, both at e080782 and at this candidate. Each appears once below. These are working classifications, not exemptions. The historical `host-inventory.json` has 30 entries including the HTML entry and two component verifiers; it omits the existing `suit-loading.mjs` adapter and was not expanded by this pass.

| Count | Next ownership question | Modules (suffix .mjs) |
| ---: | --- | --- |
| 12 | Authored rendering or scene math: recover typed WOSY inputs, separate actual GPU programs, and move CPU decisions. | apollo-woven-suit, apple-physical, cargo-interaction-mix, coolant-cartridge-recessed, drift-projection, earth-detail, equipment-pick, exterior-sky-airglow, field-debris-drawing, power-module-drawing, reentry-glow, relay-effects-continuous |
| 8 | Mixed behavior and native API calls: split rule/state from effect. | audio_device, contact-ink-cargo-cycle, hologram-controls-held, host, pointer-intent, rig-wosy-apple-cradle, visor-holograph-thin, wosy-wall-plaque-wosy |
| 8 | Candidate ABI adapters: inspect each conditional, cache and default before calling it a pure adapter. | audio_bridge, hologram-interface-layout, relay-parts-bridge, scene-render-policy, spacecraft-art, suit-loading, turned_mesh_bridge, visor-boot-lidar-wosy |

## Browser boundary
The pinned WOSY compiler emits Wasm/WASI and explicit `extern wasm` imports, not DOM or WebGL bindings from WebIDL. Wasm cannot call browser APIs without a host binding. A binding may create handles, borrow typed views, translate native events and submit decoded commands. It may not decide which game command to execute, choose a render path based on gameplay state or manufacture replacement state. The current handwritten adapters are not automatically acceptable. Any proposed generator needs declarative ABI inputs and must not conceal authored JS policies in templates. Moving GLSL text into a WOSY string is also not a port.

## Completed on this branch
- Pointer and wheel gesture classification live in pointer WOSY. WOSY owns native mouse and fixed joystick identifiers/origins. Only the unbounded free-touch contacts map remains in host code. The growable WOSY contact table is incompatible with the pinned runtime and remains out of the shipped path pending a defensive upstream repair. Do not add fixed contact limits or substitute another JS rule.
- Visor departure state, held telemetry placement and physical pixel scale are WOSY receipts. DOM application remains in the host.
- WOSY resolves the current secondary action for keyboard or compares the exact displayed receipt for pointer activation. The browser applies refresh only to a successful receipt.

- Shadow depth bias is selected by WOSY; the browser only submits the numeric polygon-offset arguments to WebGL.

## Independent work after baseline closure
- Animation and input: `avatar_kinematics.w`, `camera_gesture.w`, pointer component. Sky: `sky_art.w` and `globe_tiles.w`. Materials and LOD: `station_material.w` and `render_budget.w`.
- One integration owner for `render_scene.w`, `host.mjs` and the asset graph. Move ownership without visual redesign first. Validate the exact package through Kestrel, Cooling, Relay and Power before treating it as playable.

## Toolchain boundaries
Pinned stock compiler: fdb9c219e292d961ae3efa8349e5116eb6c0a28e. The browser builders currently link LLVM Wasm artifacts with explicit exported function names, and the browser supplies explicit import functions. A generated adapter could use the artifact import/export names and a declared ABI schema for callback argument meanings, typed array element types, ownership and view lifetime. A Wasm function signature alone does not tell a generator which i32 is a DOM handle, byte offset or count. First prove one generated binding has identical typed calls and does not take over game policy. Do not assume this generator exists in the pinned CLI.

The demo ships GLSL ES 3.00 programs through WebGL. The pinned WOSY outputs are native/WASI and do not include GLSL or WGSL. GPU loops, interpolation, samplers and precision rules are distinct from the CPU scheduling, topology, visibility and parameter calculation that can already move to WOSY. A shader target must prove equivalent shader semantics and actual browser compilation separately; keep the original working shader code meanwhile.

## Implementation pass to review
- Session boot, exercise entry, trusted pointer capture, diagnostic sampling and trace rank are selected in WOSY. Browser events, DOM copy and Blob output remain native.
- Render epoch and dirty-shadow state, click precedence, frame publication, and station texture admission/layout are selected in WOSY. Typed snapshots, GPU calls and shader sources are separate from those rules.
- Earth array texture layout, Apple admission and fallback, suit pose ordering, visor typography, and audio activation/mute/PCM sequence come from the independent patches. Browser promises report completion rather than decide the effect.
- Whole integrated candidate has not been built or validated yet. Independent source fidelity review precedes the single consolidated validation.

## Verified coverage by port
These are scoped checks, not exemptions for every line of the listed files. The module partition above accounts for 28 runtime JS modules; the separate historic budget tracks 30 entries, not the full current surface.

| Port | JS surfaces changed | Verified evidence on stock Wasm |
| --- | --- | --- |
| Presented frame publication | host, scene-render-policy; frame-transport.mjs deleted | WOSY selects the staging slot and only publishes a completed drawable frame. Native buffers carry snapshots without mutating the displayed frame; tests cover memory growth, rejected captures and slot reuse. |
| Flight HUD publication | host; standalone flight_hud_browser.mjs removed | WOSY decides redraw invalidation and the contact/signal presentation flags. Browser decodes text and applies visibility/classes only. |
| Relay asset readiness | host; standalone relay-load.mjs removed | WOSY owns readiness, retry deduplication and the permission queried by mission inputs. Browser adapter performs the load/commit and reports failure; the unused browser launch/pending facade is gone. |
| Startup options and diagnostics | host; standalone game-entry-default-wosy.mjs deleted | WOSY combines URL facts with the initial shell state and owns the diagnostic sampling windows. WOSY also chooses background vs normal suit load, requires the stock helmet for the branded scene, and owns its wait budget. Native promise and procedural-to-baked effects remain browser work. Inline HTML still paints the loading shell before Wasm can load; its presentation decision is not exempt. |
| Physical keyboard mapping | host; standalone keyboard_transport.mjs deleted | WOSY compares exact UTF-16 code lanes and decides Alt/Ctrl/Meta suppression. Legacy flight, mission and Escape parity uses the actual host encoder and compiled Wasm. |
| Input routing and pick receipt | host, pointer-intent, equipment-pick | 960 wheel cases, 192 press cases, 1,600 motion cases, 77 pixel coordinates, 1,536 pick receipts, plus 18 capture, 8 desktop hints, 116 real engine camera transition comparisons and 19 presented-frame checks. 236 full ticks across four layouts, 12 taps, five ID boundaries, two fixed stick controls and mouse displacement/cancellation; unbounded free-touch ownership remains held. Pause toggling and gesture-change/effect selection are atomic engine operations; the browser only projects the returned effects. |
| Visor display and hologram control recipes | host, hologram-controls-held | 403,200 display receipts, 28 density cases, 8,832 control recipes, 686 raster pairs; separate fixture comparisons: 5,880 menus, 6,720 visor layouts, 10,976 direction cues. |
| Visor atlas and six-zone composition | host, visor_art_bridge, visor-holograph-thin | 2,688 combinations across desktop/mobile widths, safe insets, directions and visibility; three atlas UV rectangles. Hidden zones reset phase and are excluded by off-screen geometry. |
| Visor texture/cache lifecycle | visor-holograph-thin, visor_art_bridge | 8,192 deterministic operations: 4,044 plans, 3,287 acknowledged uploads, 501 retirements, 940 allocations, 1,550 unacknowledged transfers retried; separate Canvas/WebGL command simulation. |
| Secondary action | host; standalone secondary_action.mjs deleted | Stock availability truth table, stale and hidden receipt rejection, exact keyboard consume/drop once. The older synthetic 49-pair adapter test is superseded by actual Wasm engine checks. |
| Mission touch capture | host; standalone network-touch-host.mjs deleted | 24,636 priority/caption cases, 14 dispatch cases, 10 keyboard routes plus five native pointer ID boundary sequences, two-button isolation and forced/stale receipt handling. |
| Shadow and Relay stroke preparation | host, scene-render-policy, relay-effects-continuous | Two shadow profiles, 48 stroke widths, eight visibility combinations and four depth/cull restoration combinations. GPU shader text unchanged. |
| Suit audio output | audio_device, audio_bridge | Historical PCM at 44.1/48 kHz; trusted-event admission, mute/active/dispose, suspended-context suppression, Arc buffer reuse and voice cancellation on the actual WOSY-connected device. Browser-native audio node state is input; WOSY chooses the effects. The browser keeps only native Promise settlement and storage; WOSY owns activation, muting, and sound identity. |
| Earth fallback packaging and sky requests | host, scene-render-policy; earth-photographic-fallback.mjs removed | WOSY selects optional initial low-photo and sky-map requests. The image itself is unchanged bytes embedded in the existing stylesheet, not a WOSY code port or an additional network asset. |
| Earth photo upload | host | 80 dimension/capacity pairs, five source arrival sequences, residency regression and complete mission replay. |
| Suit grip arbitration | apollo-woven-suit, rig-wosy-apple-cradle | WOSY distinguishes absent/disabled/explicit rail contact, selects object versus ambient carry, and decides mounted controller and rail effects. Mesh traversal and GPU uploads remain native. |
| Apollo glove profiles | apollo-woven-suit, rig-wosy-apple-cradle, relay-parts-bridge | 462 name comparisons; ordered/reordered, missing, duplicate, near-match and per-side isolation; 240 held poses using the real asset. |
| Apollo procedural mesh draw ranges | apollo-woven-suit, rig-wosy-apple-cradle | 84 stock groups, 14,342 unique vertices, 54,996 indices, four packed ranges, 18 canonical/edge fixtures and 12 draw selections match legacy exactly; present shaders unchanged. |

The complete Wasm mission replay is `--deflect --power` (18,619 ticks). It is not a browser smoke test or permission to replace the frozen candidate.

## Review remaining authority, not just file count
| Scope | Source locations to inspect | Native boundary |
| --- | --- | --- |
| Input/camera | host event routing, pointer-intent free contacts, pointer component | DOM coordinates, event capture, pointer lock. The two-contact span and raw displacement math now run in ordinary WOSY. The unbounded browser roster is still JS and remains an explicit compiler-dependent hold, not a waiver. The abandoned unsafe growable path is not used. |
| User-facing HUD and plaque | hologram-controls-held, visor-holograph-thin, wosy-wall-plaque-wosy, menu and plaque components | Canvas drawing calls, DOM projection, focus/hover facts. Look specifically for local paint/cache/visibility rules and string composition. |
| Pose and rendered scene | apollo-woven-suit, rig-wosy-apple-cradle, render_scene, host | Mesh/asset ingestion, callbacks, typed snapshots, GPU draw/copy. Look for the remaining pose sequencing, joint fallback and render orders; shader backend is outside this CPU port. |
| Resources | earth-detail, apple-physical, turned_mesh_bridge, relay-parts-bridge, host | Fetch/bitmap/promise effects and WebGL uploads. Look for authored readiness, fallback, texture layout and cache thresholds. |
| Audio | audio_device, audio_bridge, suit_audio | Web Audio resource handles, browser user activation and promise settlement. Look for any remaining independent UI or playback authority in JS. |
| Boot shell | index.html, host, flight_session | Canonical packaging inlines the narrow compiled WOSY opening selector before browser first paint; the runtime session imports that same source function. Review exact entry and suit route parity; static HTML only calls the selector and projects the result. |

The visor copy path now gets trim bounds, exact UTF-16 equality, contact ink and propulsion receipts from WOSY; the browser supplies Unicode case conversion and Canvas. The former standalone visor art transport is consolidated into the browser host, not counted as another policy port.

The source-only checks above do not qualify as integrated validation. Package closure, the original end-to-end mission trace and browser smoke are separate from the independent source fidelity pass.

### Canonical package
Run python3 tools/package-preview.py build ROOT PINNED_ASSETS tools/browser-assets.json OUT WOSY_BINARY from the frozen source commit. The packager builds the declared targets, reads browser dependencies directly from the source imports, checks pinned binary asset digests, and emits one receipt including the source revision and the embedded entry selector's digest. The browser source tree is not a separate runnable release before this step.


### Open full-policy audit after the published baseline

The public 9307b94 reviewer established sampled fidelity, not zero residual policy. This source pass is not the public preview.
- WOSY now returns the fixed-input alpha, gates camera stepping, and selects first-frame publication or ordinary rendering. The browser's rAF, WebGL completion check and pointer lock are native effects.
- WOSY owns atlas allocation, raster progression and gear/pivot/mount addressing. The browser still executes Canvas/ImageBitmap/WebGL calls and transfers rows to typed buffers.
- The visor observer mask, dirty-layer policy, plaque page/action layout and procedural pose sequence are owned by WOSY in the integrated source.

- WOSY owns mission prompt column order and optional separator, pause-return focus target, reset/normal exercise start, and the gesture consequences for lens update, badge, and HUD. The interface also receives title/copy mode, panel draw admission, control geometry admission and Relay asset load deadline from WOSY.
- Relay pose outputs its complete matrix axes, plus separate ownership for suit gear, pivot and mount. The WOSY mesh supplies the vertex counts and stride for Power and the coolant cartridge.

Not yet certified: read through boot/pause events, audio activation and all remaining host/standalone rendering code for any authored policy not described here. Shader sources and browser orchestration need separate ownership classifications. Do not treat authored JS packaged in a browser-native string or table as migrated.

### Per-module audit for full-policy review

The table lists the live entry points and the highest remaining risk, not an exemption based on the file extension. An independent review must close the gaps before a consolidated build.

| Runtime file | Routine and current ownership |
| --- | --- |
| apollo-woven-suit | `ApolloPose.solve` and `ProceduralPose.solve`: pose/arm route recipes and WOSY math; leg joint order and stock helmet anchor are WOSY receipts. `renderAvatar` submits WebGL and original GLSL. |
| apple-physical | `openApple`, `initApple` decode file format, report readiness and apply WOSY admission/fallback. `uploadApple` is buffer/texture plumbing and vertex/fragment programs. |
| audio_bridge | `bindAudio` transfers PCM and WOSY sound IDs without a duplicate label table. `bindSwitch` owns native Promise and storage effects; WOSY supplies both mute state and after-unmute activation receipt. |
| audio_device | `unlock`, `emit`, `setArc` use WOSY output receipts; context/node lifetimes and cache handles are Web Audio. The unused arcade storage shim is removed: the only runtime constructor supplies no storage, and bindSwitch still owns the Orbital preference. |
| cargo-interaction-mix | Only a shared GLSL lighting expression; no CPU game logic. |
| contact-ink-cargo-cycle | `bindContactLayout` transfers receipt rows; `createContactInk` issues Canvas text/WebGL draws. WOSY publishes font tokens, palette, atlas dimensions and paint commands. |
| coolant-cartridge-recessed | `initCartridgeArt` binds WOSY mesh pose/fill and WebGL; authored shader remains for metal/glass. |
| drift-projection | `bindDriftPolicy` supplies a WOSY trajectory packet; `createDriftProjection` submits point shaders. GPU trail/impact drawing math remains explicit. |
| earth-detail | `load`, `pump`, `update` are bitmap/queue/GL effects from WOSY admission, freshness and residency. Mip target sizing is WOSY; resize quality is a static ImageBitmap option. |
| equipment-pick | `bindEquipment` gets material tags, epsilon, enable and rail cue from WOSY. `equipmentPicker` is offscreen draw and pixel read; the shared shader only compares that WOSY packet. |
| exterior-sky-airglow | Generates GLSL with WOSY celestial parameters. GPU sky shading algorithm is not a WOSY port. |
| field-debris-drawing | `initRelayDebris` runs the fetch with WOSY deadline, decodes WOSY meshes, submits poses/GLSL. |
| hologram-controls-held | `createControlInkTransport` applies ordered Canvas opcodes; `createHologramControls` transfers thumb geometry and texture cache. Thumb visibility check is shader code; cover the native cache snapshot and payload ABI separately. |
| hologram-interface-layout | `createHologramLayout` transports rectangles generated by WOSY layout; JavaScript only reconstructs row arrays. |
| host | `animate`, `render`, `bindMenu`, `prepareHologramInterface`, and `gesture` use typed WOSY decisions. Boot now awaits the selected suit before enabling controls. An Apollo failure stops instead of substituting procedural/baked arms. Also review browser setup and GL/DOM lifecycle around boot. Inline shaders are GPU code. |
| pointer-intent | `createPointerContacts` tracks native contact IDs and relays registration, coordinates and receipts. WOSY owns two-touch span/displacement and pointer action; unbounded roster remains native (no excluded growable WOSY path). |
| power-module-drawing | `createPowerModuleArt` submits WOSY mesh and count, applies native WebGL state, leaves authored GLSL intact. |
| reentry-glow | `reentryGlow` uploads WOSY shell/pose and submits GL state; shader effects are GPU code. |
| relay-effects-continuous | `initRelaySparks` sends WOSY knots, intensity and line width; shading and per-fragment expansion are GLSL. |
| relay-parts-bridge | `bindRelayParts` transfers geometry, full pose axes and separate gear/pivot/mount as distinct WOSY effects. Asset/schema decoding and view lifetime are native. |
| rig-wosy-apple-cradle | `bindApolloHandPolicy`, `bindAvatarRig` bind WOSY opcodes to typed rows and native arrays. WOSY emits segment recipe extent, copy and draw spans, and right-controller fit. The native rig wire and glTF input representation remain ABI shapes to review. |
| scene-render-policy | `bindSceneRenderPolicy` borrows WOSY rows and translates exported names; camera-transfer bit only applies the returned effect. |
| spacecraft-art | `bindSpacecraftArt` parses byte lengths/borrows arrays; surface visibility selection is WOSY, JavaScript applies the per-range result. |
| turned_mesh_bridge | `bindTurnedMesh` allocates using WOSY model count/stride and copies WOSY mesh vertices, rotations and poses. |
| visor-boot-lidar-wosy | `createVisorBoot` issues WebGL draws for WOSY mesh/reveal; WOSY chooses regeneration/reuse from native geometry snapshot equality. |
| visor-holograph-thin | `contents`, `prepare`, `render`: WOSY typography, visibility, palette, dirty layers and observer keys; native Canvas text measurer/drawing. Audit remaining text/color/path constants rather than using Canvas as a blanket exemption. |
| wosy-wall-plaque-wosy | `initWosyWall` and `paint/poll/observe` submit HTML paint and occlusion-query receipts. WOSY owns page/accessibility copy and separators, deadlines, palette, action tones and capture admission. HTML and declarative CSS box/shader programs remain explicit. |

For the Apollo suit and pick occluder, WOSY chooses the four trigonometric argument/lanes. The narrow Wasm import uses the same browser scalar `Math.cos` and `Math.sin` operations as the previous renderer, not the WOSY presentation polynomial. The polynomial is available but not proven bit-equivalent at GLSL upload precision. The paired snapshot preserves original f64 yaw/pitch and hands the same scalar results to `gl.uniform4f`. There is no browser-side formula or fallback.

### Consolidated review and validation handoff

| Boundary | Source disposition |
| --- | --- |
| Engine, mission, controls and camera | WOSY receives browser facts and issues transition, selection and gesture receipts. Badge keyframes, suit view, raw plaque position deltas and secondary action admission are WOSY. |
| Presentation and resources | WOSY owns contact and visor atlas sizes, palettes, text composition, equipment surface tags and redraw admission. The browser applies the specified WebGL, Canvas and DOM effects. |
| Pose and audio | WOSY owns pose programs, palette ranges, sound IDs and activation/mute outcomes. Native audio and exact scalar math are API imports. The removed Arcade storage shim was never reachable from the only runtime device constructor; Orbital retains its own preference. |
| Generated adapters | The existing render bridge already enumerates scene-prefixed exports. The current packager fingerprints files and tracks the closure; it does not generate typed DOM or WebGL bindings. Do not replace live typed bridges with a generated-looking copy of their decisions. |
| Intentional change from R55 | The requested suit and opening asset must load before boot continues: no automatic alternate arm, apple reserve art or plaque bypass. The explicitly requested procedural suit remains a separate unbranded mode; tests must cover the stock success path and visible stop on failure. |
| GPU source | The authored GLSL target is preserved. Equipment policy moved to WOSY data where the GPU need only compare emitted tags. No shader backend parity is claimed. |
| Ratchet | Existing source budgets are unchanged; some source byte sizes still exceed their historical entries, including host and rig. Do not hide this by changing limits or minifying names. |

Frozen inputs for the one integrated run after review:
- Semantic baseline: R55 39ad29d06981a4498aabe9dec1d58f27a479c52d. Do not label a more recent browser preview R55.
- Compiler source fdb9c219e292d961ae3efa8349e5116eb6c0a28e; Linux binary SHA-256 b2625783a8ead8983cc178d3a285d81718d9a88fb0c2a2a34d7f4c786ad41a87, LLVM 18.
- Browser asset catalog SHA-256 5d2d14c9b33b17952b12dcc232cd4267429aa0a04e73bac04980781835705be3. All 529 asset keys matched the recovered public closure pinned at demos-preview@95670724bf27c2d193b0bf2cd0ea7def3f85f967. Verifies inputs, not a new build.
- Completed mission reference from 9307b94: use the exact 18,619-tick --deflect --power path and compare pose SHA-256 a1eb881c50b0eb318d127063f1025aeec1fb7a925943fe90e938316a979f33c5. If a separate R55 execution diverges, record its exact hash and first divergence, not a historical result as a rerun.
- Use the normal 19-target packager. Derive dev and release from the same artifact set; verify receipts, opening routes, equipment surface/pick, scene plan, WOSY PCM and Apollo pose against the existing fixtures. The mission replay now defaults to the actual audio app target.
- Real-browser confirmation is separate: fresh Linux browser, normal autoplay, first native click/touch and real audio playback, continuous inverted small pinch (one finger leaves first, one settle, no equipment tap). Keep the genuine renderer and pick path. The historical EGL/GLES runner is not in the current Linux sources; do not invent a substitute or call a Node replay a browser check.
- Freeze the exact candidate and obtain independent review before running. Do not publish this branch or touch another checkout. Account for disk space without deleting shared evidence.

The resumed source pass routes the plaque focus winner, mission touch visibility/reset, suit wrist source/handedness/palette destination and the shared HUD/Canvas presentation packet through WOSY. Native focus/hover and DOM styling are outputs or input facts, not a source of visor text or burn state.

Hologram visibility and secondary/retry dispatch also share the producer receipts. The deleted data-secondary shim had no remaining reader. The stock hand's direction precedence (contact, explicit grip, then head) shares the WOSY pose binding.

### Source pass from e080782

This pass is source-only until the complete candidate is frozen for one independent read-through. Existing historical validation receipts above do not cover this candidate.

| Boundary | WOSY authority / host effect |
| --- | --- |
| Entry before first paint | `index.html` decodes the compiled `opening_shell.w` selector from the canonical package and synchronously reflects its mode into DOM attributes/title. The inline error listener reports missing host module or package. Static document copy and CSS are not another game selector. |
| Session/HUD | `opening_options` owns branded, quality, timing, sky and material modes. `opening_copy` emits runtime branded copy. `flight_activity(7)`, `flight_visibility` and `flight_ink_passes` own play admission, visibility-initiated input release and pause-sensitive visor/contact dispatch. Browser event and focus plumbing remain in `host.mjs`. |
| Render upload | `scene_upload_batch` emits the destination batch, `scene_upload_actuator` identifies a partial update; the browser verifies physical ranges before issuing a buffer update. `scene_mesh` emits color-cull vs aggregate draw. Shadow and pick keep the aggregate path. `scene_quality` selects the next setting; the DOM form and history update are native effects. |
| Suit loading | `suit-loading.mjs` binds a promise deadline provided by `opening_suit`. No authored deadline or alternate geometry is chosen in that module. |
| Apollo / visor / plaque | See the integrated Apollo WOSY recipes, `visor_panel` and `plaque_art` in source. Inspect whether their receipts fully specify action order, language, layout and style. DOM, Canvas metrics and WebGL resource management are separate API effects. |

Still in the active source sweep: asset residency and audio lifetime adapters; signed import/export command shapes for the integrated pose, visor and plaque changes; and every host fallback/default that can choose gameplay or visual behavior instead of carrying an explicit receipt. The unchanged free-touch Map is the unbounded native pointer roster, not a license to add any gesture policy to it. The excluded growable runtime path is not part of the candidate.

### Integrated review matrix: WebP baseline to this source branch

This matrix covers the 28 live mjs files plus the inline script in index.html. The real dynamic imports from host are suit-loading, wosy-wall-plaque-wosy and apple-physical; they are included along with the static closure. No runtime module was deleted relative to e080782. It is a map for a single independent source review, not a verdict or a build receipt. The file-size ratchet is not proof of ownership; neither shader strings nor the native browser adapters are counted as successful ports.

| Browser source | Rule moved here or prior WOSY owner | Remaining browser work |
| --- | --- | --- |
| index.html | Compiled opening_shell selector chooses the branded or Orbital entry before first paint. | Decode embedded artifact, HTML/CSS and browser startup error event. |
| apollo-woven-suit | Hand policy owns stock/procedural pose sequence, typed arm/leg and reach recipes, culling and draw flags. | Load and interpret GLB, bind palettes and WebGL. No alternate suit on stock load failure. |
| apple-physical | Relay Parts owns asset shape, UV policy, normalization and motion. | Read GLB, decode supplied images and bind declared material. A null texture declaration is valid untextured GLTF; a missing required texture is an error. |
| audio_bridge | Suit Audio owns persisted mute value, switch and activation effects. | localStorage, Promise settlement and forwarding PCM/native output. |
| audio_device | Suit Audio owns native gesture acceptance, master/voice gain and requested node lifecycle effects. | Web Audio graphs, buffers, browser gesture/context facts and onended callbacks. |
| cargo-interaction-mix | No CPU behavior; shared GLSL expression. | Shader source. |
| contact-ink-cargo-cycle | Contact Layout owns text, palette, atlas shape/capacity, presented layout and painted slots. | Text decoding, native Canvas opcodes and WebGL texture/vertex transfer. |
| coolant-cartridge-recessed | Turned Mesh and Relay Parts own shape and motion; scene plan chooses the draw pass. | WebGL and metal/glass shader. |
| drift-projection | Drift WOSY decides active trajectory, impact, tint, count and origin. | Shader receives the packet and draws WebGL points. |
| earth-detail | Earth Residency owns chosen cells, request admit/retire, atlas promotion, sizes and mip/resize choice. | Image, ImageBitmap and WebGL allocation, Promise and stale receipt transfer. A lower-resolution initial level is policy, not a replacement for a failed mandatory image. |
| equipment-pick | Render Scene supplies IDs/tags and selection precedence; Pointer owns sampled pixel and hit. | Submit depth/readback passes and bind the unmodified GPU pick shader. |
| exterior-sky-airglow | Engine WOSY supplies celestial coefficients, texture availability and color pass mode. | Format typed coefficients into GLSL and leave native GPU interpolation, texture sampling and shaders intact. |
| field-debris-drawing | Relay Parts chooses model roster, pose/visibility and the browser request receipt/deadline. | Fetch/decode, map emitted model IDs to GL handles, upload matrices and draw. |
| hologram-controls-held | Menu Presentation owns caption/style, layout, density, dirty/visibility and Canvas commands. | Compare native snapshots, execute drawing commands, copy pixel data and bind WebGL. |
| hologram-interface-layout | Menu Presentation emits complete viewport/zone/placement metadata. | Capture DOM rects/insets and reassemble typed results. |
| host | Flight Session, Menu, Marker, engine and Render Scene own launch/quality/timing, live input, HUD/copy/motion, geometry routes, pick, passes and publication. Plaque owns click acceptance. | Receive DOM events, focus/timers, decode Wasm rows, allocate/fetch/upload assets, issue native effects and the fixed render shaders. |
| pointer-intent | Pointer WOSY owns gestures/delta/settle, active thresholds, and action admission. | Map of native IDs and positions only. Peer coordinates are consumed by WOSY only with exactly two contacts; no capped or excluded growable path. |
| power-module-drawing | Turned Mesh WOSY supplies shape/pose and Scene supplies visibility receipt. | GL buffer and shader calls. |
| reentry-glow | Engine WOSY supplies shell/pose, Scene supplies active pass. | Shader compilation and GL draw. |
| relay-effects-continuous | Relay Parts supplies knots and intensity; Render Scene supplies width/detail. | GLSL and restoration of native GPU state after draw. |
| relay-parts-bridge | Relay Parts owns model routing, pose axes, loading/residency receipts and Apollo hierarchy matrix operations. | Typed views/memory, asset/model wire format and native factual matrix input callbacks. |
| rig-wosy-apple-cradle | Apollo Hand emits leg/arm layout, dispatch order, grip and pose choices. | Bind callbacks to named GLB joints and typed palette allocations. |
| scene-render-policy | Render Scene owns passes, readiness, quality choice, culling and camera transfer. | Enumerate Wasm exports, copy typed memory and pass raw renderer facts or native polygon offset. |
| spacecraft-art | Spacecraft WOSY owns model, packed slices, per-instance color visibility and rack redraw admission. | Borrow typed asset memory and fill requested GPU ranges. |
| suit-loading | Flight Session supplies deadline and required route. | Promise race with native timer; does not substitute an asset. |
| turned_mesh_bridge | Turned Mesh determines counts, geometry and local transforms. | Typed arrays for vertex payloads and WebGL transport. |
| visor-boot-lidar-wosy | Menu Presentation supplies geometry and reuse/reveal rules; Session supplies launch/overlay schedule. | GL shader/draw and viewport comparison; no alternate program binding. |
| visor-holograph-thin | Visor Text emits panel/language/layout commands and Menu Presentation owns visibility/cache/layout packets. | Canvas TextMetrics, native Unicode and UTF-8 operations, and GL transfers. |
| wosy-wall-plaque-wosy | Plaque WASM emits layout, styles, pages, art commands and click/gesture admission. | DOM and Canvas/TexImage execution, native projection and GL occlusion-query facts. |

Final review should compare exact e080782 semantics except explicitly corrected missing required resources and admitted user fixes. When the integrated source passes, the one validation uses the normal WOSY target closure followed by the named existing fixture suite, the Kestrel→Cooling→Relay→Power replay and canonical dev/release package. Browser remains a separate explicit capability and must not be inferred from source, Wasm or EGL.

### Integrated receipt corrections after 37d5f0a

- Opening visual state is owned by the Flight Session `opening_intro` receipt, which also drives the HTML attribute. Rendering and diagnostics do not read the attribute back.
- Render Scene emits all five grip shader values from the existing WOSY rig packet. Even the inactive shader values come from that receipt. The browser does not decide contact shading or retain an implicit material radius.
- HUD, hologram and plaque reuse presentation receipts for visibility, copy, thumb displacement and pointer capture projection. DOM measurements, focus/hover and CSS writes are native effects, not a second state authority.
- Earth publishes residency after the complete native WebGL upload receipt; Visor Text emits full scrim RGBA. Missing or partial WebGL operations do not count as success.

### Opening and timing receipt follow-up

- The inline selector publishes its numeric WOSY result directly; branded HTML attributes are presentation only. The module download error event is bound to the actual entry element, not a CSS state marker.
- Gameplay pause reads the WOSY interface state, not the dialog element. The browser still performs focus, modal and native cancel effects.
- WOSY classifies the diagnostic renderer, rounds the recorded timing lanes, and emits a P90 decimal precision or an em dash. The browser captures native timing and serializes the resulting number or presentation text.

### Independent route and native upload completion

Flight Session independently confirms the route from the canonical URL facts and its WOSY selector, never by conditioning the decision on the prior receipt. Missing, malformed and contradictory opening receipts report an explicit entry error. The two valid modes still share the selector source.

WebGL completion precedes publication of the required Earth, star and Moon textures, the material atlas and maps, indexed scene data, plaque paint and visor/HUD caches. The existing Scene Render bridge exposes the shared native error/context-loss check; there is no new runtime module and no change to WOSY shade/render policy. The overlay uses its existing Canvas/WOSY data and only acknowledges the actual successful transfer.
