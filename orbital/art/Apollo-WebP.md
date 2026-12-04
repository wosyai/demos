# Apollo packed-material download experiment

Replace only the delivered 1024×512 Apollo PNG with a lossless WebP.
The canonical packager encodes the pinned original from Git with Pillow
13.0.0/libwebp 1.6.0; the output and recipe hashes are verified. No new
binary is checked in, and the original PNG remains the authoring input.
RGBA must be byte-identical after decode; green/blue hold normal-map
components and alpha holds roughness/trim data, not simple appearance.

The browser still uses its existing image loader, decoder, and RGBA8
two-layer upload. There is no compressed-GPU path, decoder dependency
in runtime, alternate format selector, or fallback. The file is 334,966 B
instead of 379,116 B (44,150 B or 11.65% smaller). Linux native GLES
confirmed the two decoded layers and all ten mip levels are byte-identical.
Browser decode/appearance was not tested.

The separate station JPEG→AVIF 4:4:4 comparison is not activated here.
