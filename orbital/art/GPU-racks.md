# Exterior GPU rack panels (isolated experiment)
The bake changes only casing records 111–113 (Cooling), 218/222 (Relay)
and 311 (Power). Cooling has repeating wide graphite trays, side manifolds and teal status;
Relay keeps its existing mast/reflector and adds compact blue diagnostic bays;
Power keeps its PV wings and gets a copper-bussed blue/green central stack.
No control, docking, collision, damaged/steered dish record, or material ID
of the interactable meshes is modified. The WOSY simulation still owns placement.

Rebuild the experiment asset from the pinned original mesh:
```sh
git show 0bf99ed:orbital/assets/spacecraft-art.mesh >/tmp/orbital-review-base.mesh
python3 tools/bake-rack-faces.py /tmp/orbital-review-base.mesh /tmp/orbital-gpu-rack.mesh
```
The generator preserves record stride, vertex/index offsets and bounds, and
checks all new vertices fit the original registered casing envelope. Its input
digest deliberately rejects any other baseline.

Four blue/green diagnostic groups use dedicated art material slots 1.11–1.14.
WOSY owns their deterministic time, phases, and a frustum test for the six rack records only; the host
passes the mask to GLSL. LEDs render dim when off; there is no full-screen glow
or change to the amber/cyan interaction cues. Offscreen satellites do not cause
an otherwise idle frame to redraw. This is art-source evidence, not browser
or visual-device sign-off.

The canonical package replays the pinned recipe, checks the generated output
against the catalog digest and records its recipe and source commit separately
from inherited preview assets. It does not require a modified mesh in Git.

## Dimensional rack revision

The two exposed faces of each registered casing now have deep recesses,
independent GPU tray fronts and top surfaces, structural rails, and visible
power and signal leads joining selected trays to the side bus. Crossing strips give the power leads
thickness at oblique angles. Tray depths, cable routing and positions are
prebaked art geometry, not JavaScript or a modification to WOSY gameplay.
The asset keeps its existing triangle count, record table, and bounds.
