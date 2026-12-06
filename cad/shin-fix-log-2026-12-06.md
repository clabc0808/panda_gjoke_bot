# Shin plate fix log — 2026-12-06

Two fixes, same as the thigh plates (2026-12-06), applied to the SHIN
plates only. Independent verification still owed before the files go to
the user. The roll cheek (`roll_to_pitch` / `roll_to_pitch_r`) was NOT
touched — it shares both shortfalls and is left for a later pass.

## 1. Which plates carry what — measured, not guessed

From `leg-brackets.scad` and the pre-fix meshes:

- `shin_plate_out.stl` (780 tris, pre-fix) is the ONLY shin plate with
  boss clearance: it calls `boss_clearance()` for the knee servo
  (shaft Z 0, far end +Z) and the ankle servo (shaft Z -78.65, far
  end +Z). Mesh check: pocket floor (Y=+0.1) outer edge at |X|=11.88,
  4x blind horn pilots at (±7,0),(0,±7), window edge |X|=7.22.
- `shin_plate_in.stl` (500 tris) is PLAIN: mesh check finds zero
  vertices at Y=+0.1 and only Y=±1.5 present — no pockets, no window,
  no pilots. It is unchanged by this fix (md5-verified identical to
  the pre-fix file) and was not re-exported.

So only ONE STL changed: `shin_plate_out.stl` (780 -> 908 tris).

## 2. Fix 1 — knee-axis counterbore (spline engagement 0.40 -> 1.40)

Same failure as the thigh plate's hip axis: the spline stub is 3.4
tall, the plate is 3 thick, so only 0.40 mm engages the knee horn
recess. Fix: Ø10 x 1.0 mm-deep counterbore on the OUTER face of the
shin OUTBOARD plate only, centred on the Ø6 knee-axis shaft hole
(Z=0). The horn's Ø9 boss seats 1 mm deeper; engagement 0.40 ->
~1.40 mm. The inboard plate is NOT counterbored (the back-shaft
pivot needs no counterbore).

Clearances — measured from the source values (`sts_horn_holes_pcd`
= 14.0, pilots Ø2.8; `sts_boss_*` in `panda-dimensions.scad`) and
confirmed in the mesh by point-in-solid probes:

- Blind horn pilots: nearest pilot edge at 7.0 - 1.4 = 5.6 from the
  axis; counterbore edge at 5.0. **0.6 mm wall, full 3 mm thick** —
  the counterbore does NOT break into the pilots. (The "~2 mm"
  estimate in the task brief is the distance from the counterbore
  edge to the pilot CENTRES, 7.0 - 5.0 = 2.0; the edge-to-edge wall
  is 0.6 mm. Thin, but positive, and consistent with the design's
  existing 0.67 mm window-to-pilot wall.) Probes at r=5.3 toward all
  four pilots, at Y=+1.0, 0.0 and -1.0, all read SOLID; probes inside
  the counterbore void, the pilot holes and the shaft hole all read
  EMPTY; a probe below a pilot bottom (Y=-1.0) reads SOLID.
- Boss window (knee servo): shaft-side edge 9.07 from the axis;
  counterbore edge at 5.0 — **4.07 mm clear**.
- Strip pockets (knee servo): nearest point (X=±6.46, Z=+5.735) is
  8.64 from the axis; counterbore edge at 5.0 — **3.64 mm clear**.
- Spacer holes (Z=-22, -36) and ankle shaft hole (Z=-78.65) are far
  from the counterbore. No interaction.

## 3. Fix 2 — strip pockets widened 0.5 on the outer edge

Same 0.02 mm shortfall as the thigh plate: the far-end LUOSI
case-screw bosses (Ø3.8, +1.25 proud of the top face, at servo
y=±10.00) reach |X|=11.90, 0.02 past the stock pocket edge 11.88.
Fix: `extra_w=0.5` on both `boss_clearance()` calls in
`shin_plate(outboard=true)` — pockets now to ±12.38, **0.48 mm clear**
of the bosses. Inner edge stays ±6.46, so the 0.76 mm wall to the
window (±7.22) is unchanged; plate edge is ±15, leaving a 2.62 mm
wall.

Which servo actually needs it — measured:

- ANKLE servo: its far-end bosses sit at plate Z = -78.65 + 32.75 =
  **-45.90**, X=±10.00 — inside the ankle pocket span
  (Z -72.92..-43.99). This is the shortfall that matters.
- KNEE servo: its far-end bosses sit at plate Z = 0 + 32.75 =
  **+32.75** — beyond the plate's rounded top (+15) and never meet
  it. Its widening is the same call for consistency (as the thigh
  plate did for both its servos). Side effect, measured: the knee
  pocket already breaks through the plate's rounded edge where the
  plate narrows (Z > +9.16 for the old 11.88 edge); widening moves
  that break-through down to Z=+8.47 — a 0.7 mm longer notch at the
  top, with the 1.4 mm web under the pocket intact. Harmless.

The output-end LUOSI bosses (servo x=-7.1, plate Z=-7.1 for the knee
servo) do NOT protrude (scad Z -0.36 max, per the thigh log) — no
clearance issue there.

## 4. `sts3215.scad` — NOT touched

The corrected hole positions from the thigh pass are already in
place (`x1 = +near_axis` in `sts_top_holes()` / `sts_bot_holes()`:
bottom +8.3/+32.75, top +8.3/+29.0). The shin plates do not call
`sts_bot_holes()` / `sts_top_holes()` at all — the only caller in
`leg-brackets.scad` is the thigh inboard plate's M2 holes. No new
error was found, so nothing was changed. No reintroduction of the
old sign error.

## 5. Files changed

- `leg-brackets.scad`:
  - `boss_clearance()` comment: default `extra_w=0` now applies to
    the roll cheek only; thigh + shin outboard plates pass 0.5.
  - `shin_plate()` header comment: counterbore + pocket widening
    noted; inboard plate unchanged.
  - `shin_plate(outboard=true)`: knee-axis counterbore added
    (Ø10, 1.0 deep, outer face); `boss_clearance(0, +1, 0.5)` and
    `boss_clearance(-link_shin, +1, 0.5)`.
- `stl/shin_plate_out.stl` — re-exported (ASCII). 780 -> 908 tris.
- `stl/shin_plate_in.stl` — NOT re-exported; byte-identical to the
  pre-fix file (md5 a844835e4e9cac304526f4f3331ce45c).
- Roll cheek, thigh plates, `sts3215.scad`, `panda-dimensions.scad`
  untouched. Nothing pushed to GitHub.

Plate dims, 6 mm shaft holes, spacer holes, gap/centre (35 / -17.5)
unchanged.

## 6. Verification (self-check; independent verification still owed)

Exported with the OpenSCAD AppImage (`QT_QPA_PLATFORM=offscreen
.../AppRun --export-format asciistl -D 'part="shin_plate_out"'`).
Note: `-D part=shin_plate_out` WITHOUT quotes sets part to undef
and renders an empty object — the value must be a quoted string.
Pre-fix STLs saved at `/tmp/shin_plate_out_prefix.stl` /
`/tmp/shin_plate_in_prefix.stl` for the diff. Both STLs checked
with a Python STL parser + point-in-solid ray casting:

- `shin_plate_out.stl`: 908 tris, bbox X -15.00..15.00, Y
  -1.50..1.50, Z -93.65..13.13 (unchanged — Z max 13.13, not 15,
  because the mesa window clips the rounded top, as before),
  0 non-manifold edges, 1 component. Volume 6974.35 (was 7075.61),
  Δ -101.26 mm³ vs analytic -100.94 (counterbore π×(25-9)×1.0 =
  50.27 + pocket widening 50.67: ankle 2×0.5×1.6×28.93 = 46.29,
  knee 2×0.5×1.6×2.74 = 4.38) — within faceting.
- Counterbore confirmed: r=5.0 vertices at Y=+0.5 (floor) and
  Y=+1.5 (rim); shaft hole r=3.0 intact at Z=0 and Z=-78.65.
- Pilots confirmed: 4x Ø2.8 at (±7,0),(0,±7), Y -0.5..+1.5
  (blind, 2 mm deep), all present with the wall probes SOLID (§2).
- Pocket floor outer edge now |X|=12.38 (was 11.88), inner edge
  still ±6.46. Probes at X=12.0/12.2, Z=-50 changed SOLID -> EMPTY
  (the widened strip); X=11.5 unchanged EMPTY; X=13.0 SOLID.
- Window edge |X|=7.22 intact; spacer holes r=1.7 at Z=-22/-36
  intact.
- Vertex diff old-vs-new: 106 added / 42 removed, all inside the
  counterbore + pocket regions (X ±12.38, Z -72.92..+9.13). The
  8 changed vertices near r=5.0-5.6 are the counterbore's own
  rim/floor vertices at 45° (r=5.00), not the wall — the wall
  probes (§2) confirm it is solid.

Notes for the verifier:
- The 0.6 mm counterbore-to-pilot wall is the thinnest new feature;
  confirm it reads as a real wall in the mesh (probes above say
  yes) and judge whether 0.6 mm is acceptable for FDM alongside
  the design's existing 0.67 mm window-to-pilot wall.
- The knee pocket's top notch extension (+9.16 -> +8.47) is the
  only geometric side effect of widening a pocket the knee servo
  does not strictly need.
- The roll cheek still shares both shortfalls (0.40 mm engagement
  on its roll stub — deliberately accepted there, the 4x M3 screws
  carry the torque — and the 0.02 mm pocket shortfall); left for
  a later pass as instructed.
- Shin plates stay on hold for printing until the thigh reprint
  passes, per the existing plan — this fix does not change that.
