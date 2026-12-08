# Single browser bridge
The deliverable is one readable app-independent JavaScript file, at most 100 lines. Browser objects and platform calls go through its generic WASM import table. WOSY owns the game state, startup, scenes, resources, render scheduling, input, effects, and application-level failures. The candidate here is not the shipped Orbital entry.

- WOSY supplies platform method names, operation arguments, callback IDs, and their lifetime. JavaScript does not know their meaning to the game.
- Handles 0–3 denote undefined, null, false, and true; other handles have explicit release. Callback values are borrowed until the callback returns unless the WOSY consumer explicitly retains them.
- A Wasm buffer view is for a synchronous native call; a snapshot must be requested before asynchronous use or memory growth.
- The WASI entry loads from the game origin. This adapter assumes trusted same-origin application WASM; it is not a security sandbox for arbitrary WASM modules.
- The final package gate verifies the authored bridge byte-for-byte, one file within the cap, no inline scripts, and a local WASI entry. Tests and the old preview are not part of that package.

The first fixture compiles with WOSY and uses this exact bridge to set a document field and consume a native event. It does not certify migrated Orbital gameplay, full device support, or the replacement preview.

The independently built fixtures separate four acceptance claims:

| Fixture | What it proves | What it does not prove |
| --- | --- | --- |
| Browser ABI | A compiled WOSY entry receives DOM events and calls platform capabilities through the authored bridge. | Orbital integration. |
| Provider graph | A compiled WOSY entry selects and wires imports from actual separately compiled WASM providers. | The full Orbital provider graph. |
| Isolated engine | The genuine Orbital engine produces geometry and frame receipts, and matches its existing 38-lane flight output through 64 frames with a normal desktop DOM key press and release. | Opening UI, physical device input, or actual presentation. |
| Procedural sky | The one-bridge WASI package selects the sky draw; the exact packaged shader renders at both tested viewport sizes, including front, zoom and rear. | A published build or user visual acceptance. |

No legacy JavaScript is part of these fixtures. The legacy preview remains separate until a complete replacement passes integration.

The combined private world fixture runs native animation scheduling, real Orbital simulation, normal desktop KeyA events, and actual stock mesh submissions and indexed draws behind the same generic bridge. Its station GLSL is diagnostic, not final material parity. It never enters the protected opening flow and its WebGL command checks use a headless recorder; only shader execution/compilation is independently checked on Linux EGL.
