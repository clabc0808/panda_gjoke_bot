# Thigh-plate strip fix — 2026-12-06

## What was wrong

The user printed the corrected `thigh_plate.stl` (1068 tris, window
16.44 x 25.11) and the motor still could not fit: the servo tilts and
stops instead of seating flat. The same thin vertical strip he flagged
in fit round 2 is still blocking it. The v2 window widening (X only)
did not fix it.

## Which strip (identified, not assumed)

The round hole in the photo is the **Ø3.4 spacer hole**, not the Ø6
shaft hole: photo hole 55x55 px vs window 490x215 px; at the measured
Z scale (~16 px/mm) the hole width matches Ø3.4, and the rectangular
opening beside it is the knee window (a shaft hole would have the
plate's rounded hip end beside it, not a window). Video frame confirms
the layout (Ø6 shaft hole on the left, hip window, Ø3.4 spacer hole
on the right).

The flagged strip is the **far-end web of the HIP window**:
plate **Z -34.18...-37.6, 3.42 mm thick, full thickness (Y 0...+3),
full width (X ±15)**. Confirmed by STL point-in-solid probe: solid at
(X=0, Y=0, Z=-35.9) and solid at all X -14...+14 at that Z; window
open at Z=-21.6; knee near-end web solid at Z=-42.7.

## What motor feature hits it

The **label mesa's far end**. From the vendor STEP:
mesa 24.11 x 13.44, **+2.60 tall**, X ±6.72, servo-X 9.57...33.67,
so in plate coordinates the mesa ends at plate Z **-33.67** — only
**0.5 mm** before the web (Z -34.18). On a tilted hand insertion the
mesa's corner catches on the web and the servo pivots on it instead of
seating flat (a ~1.2° tilt over the mesa's 24 mm length already
exceeds the 0.5 mm clearance). The X widening (1.5 mm/side) did not
help because the catch is in **Z**, not X. The strips (+1.50) and the
LUOSI bosses (+1.25) are cleared by the 1.6 mm pockets; the mesa is
the only feature tall enough (+2.60) to foul a full-thickness web.

An ideal-CAD collision probe (`intersection()` of the servo body +
LUOSI bosses with the outboard thigh plate) is **EMPTY** in the ideal
seated position — the mesa sits fully inside the window, strips/LUOSI
inside the pockets. So the foul is a tilt/insertion catch (plus print
tolerance on the 0.5 mm Z clearance), not a seated-position overlap.

## The fix — relieve the strip itself (not the window)

A through-slot is cut in the flagged web, at the window's X width,
so the mesa passes straight through the web instead of catching on it.
The slot is the same width as the window (X ±8.22), so the mesa now
has 1.5 mm/side X clearance in the slot as well. The web's side
segments (X ±8.22...+15) stay solid, so the plate keeps its
left/right stiffness; only the centre strip the mesa travels through
is opened.

Three slots were cut in `leg-brackets.scad` (outboard plates only):

| Plate | Web | Slot (plate Z) | Length |
|---|---|---|---|
| Thigh outboard | hip far-end web (the flagged strip) | -34.18...-37.1 | 2.92 mm |
| Thigh outboard | knee near-end web (same 0.5 mm mesa catch, knee servo) | -41.5...-44.48 | 2.98 mm |
| Shin outboard | ankle far-end web (same catch, ankle servo) | -38.2...-44.48 | 6.28 mm |

Each slot stops **0.5 mm short** of the neighbouring spacer-hole edge
(hip -37.6, knee -41.0, ankle -37.7), leaving a 0.5 mm bridge of
material. The bridge is far beyond where the mesa can reach (mesa far
end -33.67; even a tilted insertion only reaches ~-34.2), and it
keeps the slot's end face off the spacer-hole cylinder — a slot end
exactly tangent to the hole leaves a non-manifold edge (found and
fixed during this pass; see below).

NOT relieved, deliberately:
- **Hip near-end web** (Z -5...-9.07): sits against the counterbore
  rim; the mesa's near end is at the insertion pivot, so it does not
  catch there.
- **Shin knee near-end web** (Z +5...+9.07) and **ankle near-end web**
  (Z -69.59...-75.65): both at an insertion pivot / against the
  counterbore or shaft; the mesa does not reach them.

## What did NOT change

- Counterbore still **Ø10 x 1.0 mm** on the outer face (verified by
  mesh vertices: counterbore floor at Y=+0.5, rim at Y=+1.473; the
  0.03 mm is the same fillet faceting as the v2 files).
- 0.8 mm minkowski edge fillet still on the outboard thigh plate.
- Inboard plates byte-identical (thigh_plate_in md5 f35bfc3b...,
  shin_plate_in md5 a844835e...).
- `sts3215.scad` and `panda-dimensions.scad` untouched.
- Window stays 16.44 x 25.11 (NOT widened again).

## Verification (self-check; independent verification still owed)

Re-exported ASCII STLs from `leg-brackets.scad`:
- `stl/thigh_plate.stl`: 1068 -> **1088 tris**
- `stl/shin_plate_out.stl`: 900 -> **892 tris**

Manifoldness: **0 non-manifold edges on both** (the first re-export
had 2 (thigh) + 1 (shin) non-manifold edges, all at X=0 at the
slot/spacer-hole tangent planes Z=-37.6/-41.0/-37.7; each shared by
4 triangles. Cause: the slot's end face was exactly coplanar with
the spacer-hole cylinder's tangent point. Fixed by stopping each slot
0.5 mm short of the hole edge, as described above; re-exported and
re-checked to 0). Both meshes single component. No OpenSCAD warnings
on export. Bboxes unchanged in substance (thigh X ±14.97, Y ±1.47,
Z -63.12...14.97; shin X ±15, Y ±1.50, Z -93.65...12.51).

Relief slots confirmed open (point-in-solid probes, False = void):
- Thigh: X=0 open at Z=-35.9, -36.5 (hip slot) and Z=-42.7, -43.5
  (knee slot); side segments X=±12 solid at all four Z.
- Thigh bridges intact: X=0 solid at Z=-37.3, -37.5 (hip bridge)
  and Z=-41.2, -41.4 (knee bridge).
- Shin: X=0 open at Z=-39, -41.1 (ankle slot); side segments
  X=±12 solid. Bridge intact at Z=-38.0 (X=0 solid).
- Intact checks pass: thigh near-end web (Z=-7) solid, hip window
  (Z=-21.6) open, knee window (Z=-54) open; shin knee near-end web
  (Z=+7) solid, knee window (Z=+12) open, ankle window (Z=-57)
  open, ankle near-end web (Z=-72) solid.

Mesa clearance (OpenSCAD `intersection()` probes):
- A mesa-sized box (X ±6.72, Y -1.5...+1.1, i.e. full 2.60 mesa
  height) placed entirely inside the thigh slot (Z -35.0...-36.5)
  has **EMPTY** intersection with the plate — the mesa passes
  through the relieved web.
- Same for the shin slot (box Z -40...-42): **EMPTY**.
- (A first probe with the mesa box shifted -0.5 mm in Z showed a
  0.338 mm³, 0.01 mm-thick sliver at exactly Z=-34.18, the
  window/slot junction plane — a coplanar-boundary CSG artifact,
  not a real obstruction; the box-inside-slot probes above confirm
  the slot itself is fully open.)

## Roll cheek

Checked, NOT changed. The roll cheek shares the tight 0.5 mm mesa
clearance (its window is clipped to Z -12...-9.07; the roll servo's
mesa overlaps the cheek only at its near end, Z -9.57...-12.0, and
the window's near edge (-9.07) is 0.5 mm from the mesa's near end).
Its web (roll axis to window, Z -3...-9.07) is interrupted by the
4x blind horn pilots on the 14 mm PCD, and the mesa overlap with
the cheek is minimal (2.43 mm). Left for the later roll-cheek pass
as instructed — the roll cheek still needs its window widening +
pocket check before it is printed.

## Files changed

- `leg-brackets.scad` (relief slots added to `thigh_plate` and
  `shin_plate` outboard modules only).
- `stl/thigh_plate.stl` (1088 tris), `stl/shin_plate_out.stl`
  (892 tris) — re-exported ASCII.
- This log. Probe harnesses (`probe_collision.scad`,
  `probe_mesa.scad`, `probe_mesa2.scad`, `probe_mesa3.scad`)
  deleted after use.

## Next step

Independent verification (same build -> verify -> deliver process),
then deliver the new `thigh_plate.stl` and `shin_plate_out.stl`.
The user prints **ONE thigh plate first** and re-tests the fit
(the mesa should now pass through the relieved web). Shin printing
stays on hold until the thigh passes. Do not print the roll cheek
until it gets its window widening + pocket check. Do not push to
GitHub until the fit settles.
