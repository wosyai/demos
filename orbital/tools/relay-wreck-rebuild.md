# Rebuild the relay wreck from its R54 archive

`verify-relay-wreck-geometry.mjs` compares the generator's first model to
the checked-in archive. To verify **the entire seven-model archive** and the
real packer, use its original input, not the generated archive as a seed.
Run from the `orbital` directory in a checkout containing the game assets.
Set `PREVIEW` to an authorized Git checkout of `wosyai/demos-preview` and
`WOSY` to the absolute path of the compiler under review. The artifact
builder requires Clang and wasm-ld 18.1.8.

```sh
set -eu
out=$(mktemp -d)
git -C "$PREVIEW" show \
  0a2b73b1dd077c9532a678b3a86debe7a8cd4490:orbital/relay-debris.54c98ae1f0fa324d.mesh \
  > "$out/r54.mesh"
printf '%s  %s\n' 54c98ae1f0fa324d7ff24aad6f98e1e23fd816141496ed3ed53a2570c520fbcd \
  "$out/r54.mesh" | sha256sum -c -
# Build committed sources in a fresh directory, without a previous .wosy cache.
root=$(git rev-parse --show-toplevel)
commit=$(git rev-parse HEAD)
printf 'demo source: %s\n' "$commit"
git -C "$root" archive -o "$out/component.tar" "$commit" -- orbital/components/relay_wreck
tar -xf "$out/component.tar" -C "$out"
(cd "$out/orbital/components/relay_wreck" && "$WOSY" build app)
wasm="$out/orbital/components/relay_wreck/.wosy/artifacts/app/dev/main/main"
sha256sum "$WOSY" "$wasm"
node tools/verify-relay-wreck-geometry.mjs "$wasm"
node tools/pack-relay-wreck.mjs "$out/r54.mesh" "$wasm" "$out/rebuilt.mesh"
cmp "$out/rebuilt.mesh" assets/relay-debris.mesh
sha256sum "$out/rebuilt.mesh"
```

The packer validates the R54 digest before instantiating the Wasm. It replaces
model 1 (the radiator wreck) and checks that the other models are unchanged.
The final comparison checks all 126,712 output bytes against the canonical
archive, SHA-256 `d177323c7df79a7801dd007e1377ed026394629716fa24070aa3f28f8934891d`.
This verifies packaging, not rendering in the browser.
