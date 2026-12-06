# Thigh-plate window correction — log 2026-12-06

The v2 fix widened the mesa window on ALL FOUR sides (16.44 x 27.11).
The user corrected it: ONLY the left and right sides, NOT the top and
bottom. This correction reverts the window's Z (length) to the original
25.11 while keeping the X (width) widening at 16.44. Independent
verification still owed before the files go to the user.

## What was wrong

`boss_clearance()` took a single `window_extra` that expanded the
window uniformly in X and Z. The v2 fix passed `window_extra=1.0`,
so the window went from 14.44 (X) x 25.11 (Z) to 16.44 x 27.11.
The user wants the mesa to have 1 mm more clearance on the left and
right sides only (the white line in his photo); the top/bottom (Z)
clearance stays at the original 0.5 mm per end.

## The fix

`window_extra` is split into `window_extra_x` and `window_extra_z`
in `boss_clearance()` (leg-brackets.scad). The window cube now uses
`boss_window_w + 2*window_extra_x` for X and
`boss_window_l + 2*window_extra_z` for Z. All four call sites pass
1.0 as the 4th positional argument, which now binds to
`window_extra_x`; `window_extra_z` defaults to 0. So the window is
**16.44 (X) x 25.11 (Z)**: mesa (13.44 x 24.11) clearance **1.5 mm
per side in X, 0.5 mm per end in Z**. Applied to the thigh plate
(hip + knee windows) and the shin outboard plate (knee + ankle
windows). The roll cheek does not call `boss_clearance()` (its
window is cut inline) and is untouched.

Everything else from v2 is unchanged: the 0.8 mm minkowski fillet
on the outboard thigh plate, the counterbore at Ø10 x 1.0 mm (NOT
deepened, per the user's correction), the inboard plates, the
strip-pocket widening (`extra_w=0.5`), gap (35) / centre (-17.5),
shaft holes, spacer holes, M2 holes / socket opening.

## Files changed

- `leg-brackets.scad` ONLY (the `boss_clearance()` split, the
  `window_extra_x`/`window_extra_z` comments, and the call-site
  comments; the four call sites themselves are unchanged in form).
  `sts3215.scad`, `panda-dimensions.scad` untouched. Roll cheek
  untouched. Nothing pushed to GitHub.
- `stl/thigh_plate.stl` — re-exported (ASCII). 1052 -> 1068 tris
  (slightly more: the shorter window re-triangulates the webs).
- `stl/shin_plate_out.stl` — re-exported (ASCII). 888 -> 900 tris.
- `stl/thigh_plate_in.stl` — NOT re-exported; byte-identical to
  the v2 file (md5 f35bfc3bd454c4687434c03e47d45501).
- Pre-correction STLs saved at `/tmp/thigh_plate_v2.stl`,
  `/tmp/shin_plate_out_v2.stl`, `/tmp/thigh_plate_in_v2.stl`.

## Verification (self-check; independent verification still owed)

Exported with the OpenSCAD AppImage
(`QT_QPA_PLATFORM=offscreen .../AppRun --export-format asciistl
-D 'part="thigh_plate"'` / `'part="shin_plate_out"'`). Both STLs
checked with a Python STL parser + point-in-solid ray casting.

### thigh_plate.stl (corrected)

- 1068 tris, 1 component, 0 non-manifold edges.
- Bbox X -14.97..+14.97, Y -1.47..+1.47, Z -63.12..+14.97
  (29.94 x 2.94 x 78.09) — same as v2; the 0.03 mm undersize is the
  minkowski sphere faceting ($fn=12), not a dimensional change.
- Window: X edges at +/-8.22 (76/73 verts); hip Z edges at -9.07
  (63 verts, near) and -34.18 (60 verts, far); knee Z near edge at
  -44.48 (59 verts). Window is 16.44 (X) x 25.11 (Z) — Z reverted.
- Webs back to original thickness: near-end web to the counterbore
  4.07 mm (window near edge 9.07 from the shaft, counterbore edge
  at 5.0; was 3.07 mm in v2) and far-end web to the spacer hole
  3.42 mm (window far edge -34.18, spacer hole near edge -37.6;
  was 2.43 mm in v2). Both full 3 mm thick; probes at (0,0,-7.0)
  and (0,0,-35.9) read SOLID.
- Counterbore: floor at Y=+0.5 (184 verts at r=5.0), shaft hole
  r=3.0 intact (301 verts), spacer hole at Z=-39.3 intact.
  Still Ø10 x 1.0 mm, NOT deepened.
- Probes (ray casting): mesa centre / near-left / far-right
  corners EMPTY; strips L/R at Y=-0.5 EMPTY; LUOSI bosses L/R
  EMPTY; counterbore void and shaft hole EMPTY; knee window
  (0,0,-55) EMPTY; solid bands at (0,0,-36) and (0,0,-42.5) SOLID.
  (One probe in the first run, (0,0,-50), read EMPTY against a
  SOLID expectation — that point is inside the knee window
  (Z -44.48..-63.15, X +/-8.22), so EMPTY is correct; the probe
  point was wrong, not the mesh. Re-probed with corrected points.)

### shin_plate_out.stl (corrected)

- 900 tris, 1 component, 0 non-manifold edges.
- Bbox X -15.00..+15.00, Y -1.50..+1.50, Z -93.65..+12.51.
  Z max stays 12.51 (was 13.13 pre-v2): it is set by the window X
  edges (+/-8.22) clipping the rounded top, not by the window Z
  length, so the Z revert does not restore it. Cosmetic.
- Window: X edges at +/-8.22 (98/95 verts); knee Z near edge at
  +9.07 (77 verts, was +8.07 in v2); ankle Z edges at -44.48
  (61 verts) and -69.59 (59 verts, were -43.48/-70.59 in v2).
  Window is 16.44 (X) x 25.11 (Z) — Z reverted.
- Knee counterbore: rim Y=+1.5 (194 verts at r=5.0), floor Y=+0.5
  (184) — exactly Ø10 x 1.0, NOT deepened. 4x blind horn pilots
  intact (not re-counted here; unchanged from v2).
- Probes: ankle mesa / strip / LUOSI boss EMPTY; knee counterbore
  and shaft hole EMPTY; shin solid at (0.3,0,-30) and (0.3,0,-75)
  SOLID.

### Notes for the verifier

- Confirm the window is 16.44 (X) x 25.11 (Z) on all four windows
  (thigh hip + knee, shin knee + ankle) and that the Z revert did
  not disturb the X widening, the fillet, or the counterbore.
- The shin Z max (12.51) is set by the window X width clipping
  the rounded top — confirm it is cosmetic and the knee servo is
  still covered.
- The roll cheek still shares the tight 0.5 mm window (and the
  0.40 mm roll-stub engagement) — left untouched per instructions;
  it will need the same X-only window widening in a later pass if
  the user prints it.
- The v2 STLs sent to the user on 2026-12-06 17:28 (thigh 1052
  tris, shin 888 tris) are now SUPERSEDED — the corrected files
  (thigh 1068 tris, shin 900 tris) must be sent instead after
  verification.
