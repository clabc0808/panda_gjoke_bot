# Verification report — thigh-window correction (2026-12-06)

**Verdict: PASS — both plates are printable as delivered.**

Verified independently from source: my own OpenSCAD re-exports
(mesh-identical to the delivered STLs, vertex-set symdiff 0) and a
from-scratch re-parse of the vendor STEP
(`sts3215-vendor-step-20200328.stp`) — not the builder's log.

## 1. Window is left/right ONLY — PASS

Window measured 16.44 (X) x 25.11 (Z) on all four windows:

| window | X edges | Z edges | size |
|---|---|---|---|
| thigh hip | +/-8.22 | -9.07 .. -34.18 | 16.44 x 25.11 |
| thigh knee | +/-8.22 | -44.48 (near; far clipped at plate bottom -63.15) | 16.44 x 25.11* |
| shin knee | +/-8.22 | +9.07 (near; far clipped at plate top +12.51) | 16.44 x 25.11* |
| shin ankle | +/-8.22 | -44.48 .. -69.59 | 16.44 x 25.11 |

*Knee windows are clipped by the plate ends, so their far edge is not
directly measurable in the mesh; the 25.11 length is confirmed in the
source (`boss_window_l + 2*window_extra_z`, `window_extra_z=0`) and by
the two fully visible windows (hip, ankle), which both measure 25.11.

STEP re-parse (top case solid #9894, from scratch): the label mesa is
exactly 24.11 (X, along case) x 13.44 (Z, across case) at Y=+7.50,
+2.60 above the main face (+4.90). The side strips are 27.93 x 4.42
at Y=+6.40, +1.50 proud, at plate X +/-(6.96..11.38). The LUOSI
bosses are Ø3.8 (r=1.90), Y 4.90..6.15 (+1.25 proud), reaching
plate X +/-11.90. So in the 16.44 x 25.11 window the mesa has
**1.5 mm clearance per side in X and 0.5 mm per end in Z**.
Probes confirm the mesa, strips and LUOSI bosses all clear (hip
window centre/corner EMPTY; ankle window EMPTY; knee window at
+10/+11 EMPTY). Pocket outer edge +/-12.38 leaves the LUOSI bosses
0.48 mm clear.

## 2. Webs — PASS

- Near-end web to the counterbore: window near edge -9.07, counterbore
  edge at -5.0 = **4.07 mm**, back to the original (was 3.07 in v2).
  Probed SOLID at (0,0,-7.0), full thickness [-1.473, +1.473].
- Far-end web to the spacer hole: window far edge -34.18, spacer hole
  near edge -37.6 = **3.42 mm** (was 2.43 in v2). Probed SOLID at
  (0,0,-35.9), full thickness.

## 3. Unchanged from v2 — PASS

- Counterbore still **Ø10 x 1.0 mm, NOT deepened**: thigh measured
  depth 0.973 mm (rim 1.473, floor 0.5 — the 0.03 mm is the minkowski
  faceting inset, not a design change); shin exactly 1.0 mm
  (rim 1.5, floor 0.5). Engagement 1.37 mm vs 1.40 nominal — negligible.
- 0.8 mm fillet still on the **outboard thigh plate only**: bbox
  29.94 x 2.94 x 78.09 (0.03–0.06 undersize from sphere faceting,
  negligible for FDM, touches only the outer perimeter). Hole dims
  exact (shaft r=3.0, spacer r=1.7). Shin bbox is exact
  (30.00 x 3.00), confirming no fillet there.
- Inboard plates UNCHANGED: `thigh_plate_in.stl` byte-identical to
  the v2 file (md5 f35bfc3b…); `shin_plate_in.stl` md5 a844835e…
  matches the earlier verified value.
- Shaft hole (r=3.0, 48 verts), spacer hole (r=1.7 at Z=-39.3,
  24 verts) and all 4 shin blind horn pilots intact (cardinal
  angles 0/90/180/270 on the Ø14 PCD, 24 verts each, floors at
  -0.5 = 2.0 mm deep). The 0.6 mm counterbore-to-pilot wall probes
  SOLID at full thickness.

## 4. Scope — PASS

- Roll cheek byte-identical to the Dec 5 zip (`roll_to_pitch.stl`
  md5 79698786…, `roll_to_pitch_r.stl` md5 f5f48c07…).
- `sts3215.scad` (modified 01:09) and `panda-dimensions.scad`
  (Dec 5) untouched; only `leg-brackets.scad` changed (18:14).
  The corrected hole rects (+8.3/+32.75 bottom, +8.3/+29.0 top)
  are still in place — and my STEP re-parse independently confirms
  the top M2 pilots at +8.30/+29.00 from the shaft, Z +/-10.25.

## 5. Global mesh — PASS

- Thigh: 1068 tris, 530 verts, bbox X -14.97..14.97,
  Y -1.47..1.47, Z -63.12..14.97, 0 non-manifold edges, 1 component.
- Shin: 900 tris, 442 verts, bbox X -15.00..15.00, Y -1.50..1.50,
  Z -93.65..12.51, 0 non-manifold edges, 1 component.
- My re-exports are mesh-identical to the delivered STLs
  (vertex-set symdiff 0). (OpenSCAD's export summary reports
  "Volumes: 2"; the mesh itself is a single connected component —
  that count is a CGAL reporting quirk, not a second piece.)
- Diff vs the v2 STLs (`/tmp/thigh_plate_v2.stl`,
  `/tmp/shin_plate_out_v2.stl`): thigh 56 changed verts, shin 62,
  confined to X +/-8.22, Z -44.48..-8.07 (thigh) and Z -70.58..+9.07
  (shin) — exactly the window Z edges that moved. The X widening
  (+/-8.22) is preserved; nothing else changed.

## Notes, not blockers

- The roll cheek still shares the tight 0.5 mm window — left
  untouched per instructions; it will need the same X-only widening
  in a later pass if printed.
- Shin Z max 12.51 (was 13.13 pre-v2) is set by the window X edges
  (+/-8.22) clipping the rounded top, not by the window Z length,
  so the Z revert does not restore it. Cosmetic; the knee servo
  (at Z=0) is still covered by the plate.
- The v2 STLs sent to the user on 2026-12-06 17:28 (thigh 1052
  tris, shin 888 tris) are now SUPERSEDED — the corrected files
  (thigh 1068 tris, shin 900 tris) must be sent instead.
