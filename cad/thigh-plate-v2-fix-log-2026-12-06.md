# Thigh-plate v2 fix — log 2026-12-06

The user printed the fixed `thigh_plate` (500 tris: counterbore + widened
pockets) and it still does not fit, and a corner broke off on removal.
Two photos: the first shows the plate held flat, window left, shaft hole
right, with a rectangle around a thin vertical strip (between the window
and the shaft hole) and an arrow at the top edge near the hip end; the
second (clarification) shows the plate's inner face, window in the middle,
with a white line down the LEFT side strip and an arrow at the lower-left
where it catches. A third message then corrected the counterbore: do NOT
deepen it, keep the original 1.0 mm.

Three items, all on the outboard thigh plate. Independent verification
still owed before the files go to the user.

## 1. Blocking strip — window widened 1.0 mm per side

### What it is (measured, not guessed)

The motor's label mesa is 13.44 wide (X) x 24.11 long (Z), +2.60 proud
(vendor STEP, verified 2026-12-05). The plate's mesa window was 14.44 x
25.11, i.e. 0.5 mm clearance per side. That is too tight for FDM: the
mesa catches on the window's side strips (the white line in the second
photo, left and right strips flanking the window) and on the near-end web
(the rectangle in the first photo). The user clarified it is NOT about
depth ("deep??") — the strips need 1 mm more clearance sideways.

Fix: a `window_extra` parameter on `boss_clearance()` (default 0),
expanding the window by that amount on EACH side in BOTH X and Z,
centred on the mesa centre. The thigh plate (hip + knee servos) and the
shin outboard plate (knee + ankle servos) pass `window_extra=1.0`. The
window is now **16.44 (X) x 27.11 (Z)**, so the mesa has **1.5 mm
clearance per side**. The roll cheek does not call `boss_clearance()`
(its window is cut inline) and is untouched.

### Dimension clarification (the 25.11 / 1.44 mm confusion)

`boss_window_l` (25.11) is the window's length ALONG the case (plate Z);
`boss_window_w` (14.44) is its width ACROSS the case (plate X, the 30 mm
plate width). So a 27.11 window does NOT leave 1.44 mm side walls in the
30 width — the X side walls are (30-16.44)/2 = **6.78 mm**. The limiting
walls after widening are:
- near-end web to the counterbore: window near edge 8.07 from the shaft,
  counterbore edge at 5.0 -> **3.07 mm** wall, full 3 mm thick;
- far-end web to the M3 spacer hole: window far edge -35.17, spacer hole
  at -39.3 (Ø3.4) -> **2.43 mm** wall.
Both are acceptable. The window overlaps the strip pockets more in X
(edge +/-8.22 vs pocket inner edge +/-6.46), but that is harmless: where
they overlap the window (through) clears the strips, and the pocket still
covers the strips' outer part — the strips stay clear (verified by probes
below). The LUOSI bosses (+1.25, to |X|=11.90) stay under the pockets
(to +/-12.38, 0.35 clearance); the window widening does not change the
pocket outer edge.

### Shin plate shares the foul

The shin outboard plate has the same 14.44 x 25.11 windows and the same
mesa, so it would catch the same way. It is unprinted, so the same
`window_extra=1.0` was applied there too (knee + ankle servos). Its
counterbore stays at 1.0 mm (not deepened). The shin file sent to the user
earlier (2026-12-06 14:23) is now SUPERSEDED — the new
`shin_plate_out.stl` must be re-sent after verification. `shin_plate_in`
is plain (no windows) and unchanged.

## 2. Brittle corner — 0.8 mm perimeter edge fillet (outboard thigh plate only)

The sharp 3 mm perimeter edge chipped at the hip end when the user pulled
the print off the bed (first photo, arrow). Fix: a 0.8 mm edge fillet on
the outboard thigh plate's blank, done as a `minkowski()` sum with a
sphere (r=0.8, $fn=12) on the shrunk blank, BEFORE the holes/window/
pockets are cut — so the holes stay sharp and their dims are exact. The
blank is shrunk by the fillet radius first, so the outer dims are
nominally unchanged (30 x 3 x 78.15). The inboard plate keeps the sharp
blank (unchanged; md5-verified identical to the pre-fix file). The shin
plate was NOT filleted (scope: the fillet is for the thigh plate that
broke; the shin shares the sharp edges — a known item, not changed here).

## 3. Counterbore — UNCHANGED at Ø10 x 1.0 mm (user correction)

The counterbore stays at **Ø10 x 1.0 mm deep**. An earlier follow-up asked
to deepen it to 1.5 mm; the user then corrected that — the original 1.0 mm
is correct, do NOT deepen it. Nothing was changed here (the 1.5 mm was
never cut; the file was still at 1.0 mm).

Note for the user: the counterbore IS in the file. He could not find it in
his comparison photo because that photo shows the INNER face (pockets
visible); the counterbore is on the OUTER face around the shaft hole,
where the horn's Ø9 boss seats. Engagement stays 0.40 -> ~1.40 mm.

## Files changed

- `leg-brackets.scad` ONLY (`boss_clearance()` gains `window_extra`;
  `thigh_plate()` gains the fillet blank + `window_extra=1.0`;
  `shin_plate()` gains `window_extra=1.0`; comments updated).
  `sts3215.scad`, `panda-dimensions.scad` untouched. Roll cheek
  untouched (re-exported and compared: same 796 tris, same bbox;
  md5 differs only from export non-determinism). Nothing pushed to
  GitHub.
- `stl/thigh_plate.stl` — re-exported (ASCII). 500 -> 1052 tris.
- `stl/shin_plate_out.stl` — re-exported (ASCII). 908 -> 888 tris
  (fewer tris: the wider window removes some pocket/window
  intersection features; the mesh is valid, see below).
- `stl/thigh_plate_in.stl` — NOT re-exported; byte-identical to the
  pre-fix file (md5 f35bfc3bd454c4687434c03e47d45501).
- Pre-fix STLs saved at `/tmp/thigh_plate_v1.stl`,
  `/tmp/shin_plate_out_v1.stl`, `/tmp/thigh_plate_in_v1.stl`.

Plate dims, gap (35) / centre (-17.5), shaft holes, spacer holes,
M2 holes / socket opening (inboard plate) unchanged.

## Verification (self-check; independent verification still owed)

Exported with the OpenSCAD AppImage
(`QT_QPA_PLATFORM=offscreen .../AppRun --export-format asciistl
-D 'part="thigh_plate"'` / `'part="shin_plate_out"'`). Both STLs
checked with a Python STL parser + point-in-solid ray casting.

### thigh_plate.stl (new)

- 1052 tris, 1 component, 0 non-manifold edges.
- Bbox X -14.97..+14.97, Y -1.47..+1.47, Z -63.12..+14.97
  (29.94 x 2.94 x 78.09). The 0.03 mm undersize is the minkowski
  sphere faceting ($fn=12; undershoot r*(1-cos 15°) = 0.027 mm),
  negligible for FDM — the nominal dims from the CAD parameters are
  unchanged. The counterbore/shaft/spacer holes are cut after the
  fillet, so their dims are exact.
- Volume 3489.71 (was 3957.07), Δ -467.36. Breakdown: window
  widening ~240 + fillet ~56 + faceting inset ~159 (the 0.03 mm
  uniform undersize over the large face area). The faceting inset
  is cosmetic; raising the sphere $fn would reduce it but is not
  needed for a 0.03 mm effect.
- Window: X edges at +/-8.22 (105/104 verts), hip Z edges at -8.07
  (63 verts) and -35.17 (44 verts), knee Z near edge at -43.48.
  Mesa clearance 1.50 per side in X and Z.
- Counterbore: floor at Y=+0.5 (184 verts at r=5.0), rim at Y=+1.473
  (187 verts at r=5.0) — depth 0.97 mm, i.e. 1.0 mm within the
  0.03 mm faceting inset. NOT deepened. Shaft hole r=3.0 intact
  (301 verts); spacer hole at Z=-39.3 intact (128 verts).
- Fillet: 796 verts on the rounded perimeter.
- Probes (ray casting): mesa centre / near-left / far-right corners
  EMPTY; strips L/R at Y=-0.5 EMPTY; strip near end EMPTY; LUOSI
  bosses L/R EMPTY; web between window and counterbore (0,0,-6.5)
  SOLID; knee window (0,0,-55) EMPTY; knee pocket strip EMPTY;
  counterbore void EMPTY; shaft hole EMPTY.
- Vertex diff old-vs-new: 458 added / 182 removed, spread over the
  whole perimeter (the fillet touches every outer edge) plus the
  window region — expected, not confined to one spot.

### shin_plate_out.stl (new)

- 888 tris, 1 component, 0 non-manifold edges.
- Bbox X -15.00..+15.00, Y -1.50..+1.50, Z -93.65..+12.51 (was
  -93.65..+13.13). The Z max drops 0.62 mm because the wider window
  clips the rounded top more (window X +/-8.22 cuts further into the
  semicircle). Cosmetic: the top edge is lower, the knee servo is
  still covered; the window now clears the mesa by 1.5 mm.
- Volume 6760.29 (was 6974.35), Δ -214.06 (window widening only;
  no fillet on the shin).
- Window: X edges at +/-8.22 (109/108 verts); knee Z near edge at
  +8.07 (104 verts); ankle Z edges at -43.48 (46) and -70.59 (59).
- Knee counterbore: rim Y=+1.5 (194 verts at r=5.0), floor Y=+0.5
  (184) — exactly Ø10 x 1.0, NOT deepened. 4x blind horn pilots
  at (+/-7,0),(0,+/-7) intact (126-144 verts each at r=1.4).
- Probes: ankle mesa / strip / LUOSI boss EMPTY; knee counterbore
  and shaft hole EMPTY; shin solid at (0.3,0,-30) and (0.3,0,-75)
  SOLID.
- Vertex diff old-vs-new: 32 added / 42 removed, confined to the
  window regions (X +/-8.22, Z -70.58..+12.51).

### Notes for the verifier

- The 0.03 mm bbox undersize on the thigh plate is the minkowski
  sphere faceting, not a dimensional change — confirm the nominal
  dims from the CAD parameters and judge whether $fn=12 is
  acceptable (it is 0.03 mm, well inside FDM tolerance).
- The shin Z max (12.51 vs 13.13) is the wider window clipping the
  rounded top — confirm it does not affect the knee servo fit
  (the window is supposed to clear the mesa; the top edge is not
  a bearing surface).
- The roll cheek still shares the tight 0.5 mm window (and the
  0.40 mm roll-stub engagement, deliberately accepted there) —
  left untouched per instructions; it will need the same window
  widening in a later pass if the user prints it.
- The counterbore depth on the thigh plate measures 0.97 mm
  (rim Y=1.473, not 1.5) because the outer face is inset 0.03 mm
  by the fillet faceting — confirm 0.97 vs 1.0 is acceptable
  (it is the same 0.03 mm faceting effect, not a design change).
