# Existing Orbital model custody

This source-only checkpoint contains no new artwork or compiled output.
The original local assets came from the authorized existing preview:
https://github.com/wosyai/demos-preview.git at 0a2b73b1dd077c9532a678b3a86debe7a8cd4490.
Recover by the normal project Git workflow and verify SHA-256 before building.
From `orbital/`, run `python3 tools/recover-source-models.py /path/to/demos-preview`.
The local checkout must contain the documented commit. The command uses the
package catalog to check both models and never replaces an existing file.

| Preview path | Local package path | SHA-256 |
|---|---|---|
| orbital/apollo-body.glb | orbital/assets/apollo-body.glb | eb11bcc9a7c4817035dddc5cb6f85e979e4ea2cce9f283761e03f6a6012c79c1 |
| orbital/art/kenney-apple.glb | orbital/assets/art/kenney-apple.glb | 80617eb699d267f4bc377415aff8e5397de4184b88d43974501b11bc3b5f33a1 |

Keep orbital/art/apollo-LICENSE and orbital/art/apollo-NOTICE unchanged.
CC0 applies to the rig, not to the underlying NVIDIA mesh, materials and
textures. No public redistribution permission is inferred. Other packaged
assets are already tracked in the demos base. The standard library is pinned
in orbital/wosy.lock. Qualification used compiler
e905e4f0a448f71da57a8f9df7b735933d88d4da with LLVM 18 WASI tooling, Node's
DOM/WebGL-command harness, and Linux EGL, not a production browser or device.
