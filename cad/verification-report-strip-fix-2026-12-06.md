# Verification report — thigh-plate strip fix (2026-12-06)

**Verdict: PASS — both plates are printable as delivered.**

Verified independently from source: my own OpenSCAD re-exports
(mesh-identical to the delivered STLs, vertex-set symdiff 0), a
from-scratch re-parse of the vendor STEP
(`sts3215-vendor-step-20200328.stp`, top case solid #9894), my own
point-in-solid probes (robust multi-direction ray casting — the
naive +X ray miscounted on vertices, so I discarded degenerate
rays), my own OpenSCAD mesa-box intersection probes, and frames
from the user's video. Not the builder's log.

## 1. Strip identity — PASS

STEP re-parse (top case solid #9894): the label mesa top face
(#9303) is a PLANE at Y=+7.50, X -15.9327..8.1728 (24.11) by
Z +/-6.7205 (13.44). Main face is Y=+4.90, so the mesa is **+2.60**
tall. From the shaft (X=-25.50) the mesa spans 9.57..33.67, so in
plate coordinates its far end is at plate **Z -33.67** — **0.51 mm**
before the hip far-end web (Z -34.18). The side strips are
27.93 x 4.42 at Y=+6.40 (**+1.50**); the LUOSI bosses are Ø3.8
(r=1.90), Y 4.90..6.15 (**+1.25**), centres at plate
(X +/-10.00, Z -32.75), reaching plate X +/-11.90. The 1.6 mm
pockets clear both (X outer edge +/-12.38 leaves the bosses
0.48 mm; pocket Z reaches -34.665, just covering the boss far
end -34.65 — see note).

The round hole beside the flagged strip is the **Ø3.4 spacer
hole**, not the Ø6 shaft hole: mesh probes give r=1.7 at Z=-39.3
(thigh) and Z=-36 (shin) — void at r=1.6, SOLID at r=1.8 — and
video frame 6 s shows the left hole visibly larger (Ø6 shaft)
than the right hole (Ø3.4 spacer). The flagged strip is the
**hip far-end web (Z -34.18..-37.6)**: the video layout is shaft
hole, hip window, spacer hole left-to-right, and frame 18 s
shows the servo pivoting on the web between the window and the
spacer hole. (Even if it were the knee near-end web instead,
that web was relieved too, so the fix covers both.)

## 2. Slots — PASS

Through-slots at X +/-8.22 in all three webs, each stopping
0.5 mm short of the spacer-hole edge with a solid bridge:

| web | slot (plate Z) | bridge | probes |
|---|---|---|---|
| thigh hip far-end (flagged strip) | -34.18..-37.1 | -37.1..-37.6 | void at -35.9/-36.5/-37.0; SOLID at -37.3/-37.5 |
| thigh knee near-end | -41.5..-44.48 | -41.5..-41.0 | void at -42.7/-43.5/-44.0; SOLID at -41.2/-41.4 |
| shin ankle far-end | -38.2..-44.48 | -38.2..-37.7 | void at -39/-41.1/-43/-44.0; SOLID at -38.0/-37.9 |

Side segments (X +/-8.22..+/-15) stay solid and full
thickness: SOLID at X=+/-8.5 and +/-12 at Y=0 in all three
slots. Window **NOT** widened again: still 16.44 (X) x 25.11
(Z) — probed at Y=+1.0 (above the pockets) all windows are
void at X=+/-8.0 and SOLID at X=+/-8.5; source has
`window_extra_z=0`, `boss_window_l=25.11`, and the vertex
diff shows no window-edge change.

## 3. Fit — PASS

Mesa-box intersections (OpenSCAD, mesa X +/-6.72, Y -1.5..+1.1,
box inset 0.01 mm from every boundary so no face is coplanar):
**all three EMPTY** ("Current top level object is empty") — the
mesa passes straight through each relieved web. The non-inset
probes showed only flat zero-volume faces at the slot boundary
planes (Z=-34.18/-37.10 hip, -41.50 knee, -38.20 ankle) —
coplanar-boundary CSG artifacts, not obstructions. Slots do not
break through to the spacer holes (0.5 mm bridges SOLID) or to
the plate edges (side segments SOLID, 6.78 mm each side).

## 4. Unchanged — PASS

- Counterbore still **Ø10 x 1.0 mm, NOT deepened** (thigh and
  shin): void at r=4.0, Y=+1.0/+1.4; SOLID at Y=0.0 (floor
  +0.5); SOLID at r=5.5. Engagement ~1.40 mm.
- 0.8 mm fillet still on the **outboard thigh plate only**:
  thigh bbox Y +/-1.47, shin bbox Y +/-1.50.
- Inboard plates UNCHANGED: `thigh_plate_in.stl` md5
  f35bfc3b…, `shin_plate_in.stl` md5 a844835e… (match the
  corrected versions).
- Shaft hole (r=3.0), spacer holes (r=1.7) and all 4 shin blind
  horn pilots intact (void at Y=+1.0, SOLID at Y=-1.0, floors
  at -0.5 = 2.0 mm deep).

## 5. Scope — PASS

- Roll cheek byte-identical to the Dec 5 zip
  (`roll_to_pitch.stl` md5 79698786…,
  `roll_to_pitch_r.stl` md5 f5f48c07…).
- `sts3215.scad` (01:09) and `panda-dimensions.scad` (Dec 5)
  untouched; only `leg-brackets.scad` changed — source diff
  vs the corrected baseline (GitHub 7303601f) is **51 added
  lines, 0 removed/changed**: only the two slot blocks.

## 6. Global mesh — PASS

- Thigh: **1088 tris** (was 1068), 538 verts, bbox
  X -14.97..14.97, Y -1.47..1.47, Z -63.12..14.97,
  0 non-manifold edges, 1 component. My re-export is
  mesh-identical to the delivered STL (vertex-set symdiff 0).
- Shin: **892 tris** (was 900), 438 verts, bbox
  X -15.00..15.00, Y -1.50..1.50, Z -93.65..12.51,
  0 non-manifold edges, 1 component. My re-export is
  mesh-identical to the delivered STL (vertex-set symdiff 0).
- Diff vs the corrected STLs is confined to the slots:
  thigh 24 new / 16 removed verts within X +/-8.22,
  Z -44.48..-34.18; shin 8 new / 12 removed verts within
  X +/-8.22, Z -44.48..-38.20. Nothing else changed.

## Notes, not blockers

- The LUOSI boss Z clearance to the pocket far edge is only
  **0.015 mm** at the tangent point (boss far end -34.65 vs
  pocket far edge -34.665). Pre-existing (pocket dims unchanged
  by this fix) and the boss is geometrically inside the pocket,
  but it is essentially tangent. It did not cause this fit
  failure (the mesa catch did); flagging it for the record.
- The builder's log says "the rectangular opening beside it is
  the knee window" — the video shows the opening beside the
  spacer hole on the hip side is the hip window. A slip in the
  log, not in the fix (both webs were relieved).
- The roll cheek still shares the tight 0.5 mm mesa window —
  left untouched per instructions; it needs its window
  widening + pocket check before it is printed.
- The corrected STLs (thigh 1068 tris, shin 900 tris) are now
  SUPERSEDED — the strip-fix files (thigh 1088 tris, shin
  892 tris) must be sent instead. The user prints **ONE thigh
  plate first** and re-tests the fit; shin printing stays on
  hold until the thigh passes. Do not push to GitHub until the
  fit settles.
