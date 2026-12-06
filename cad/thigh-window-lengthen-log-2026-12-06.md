# Thigh-plate window lengthen — log 2026-12-06

## What the user said

After the strip fix was sent, the user looked at the file in his slicer
and rejected it: the slots expanded the part too much and left a small
sleeve hanging in the middle. His instruction, in his words: "extend the
area by 1mm only" and "just removing that small protruding part, and
that is." That is ALL. No slots, no bridges, no sleeves, no other changes.

## What was wrong with the strip fix

The strip-fix slots cut through-slots into the far-end webs (thigh hip,
thigh knee, shin ankle). In the slicer preview they read as a big
expansion of the window area plus a floating bridge/sleeve across the
middle of the plate. The user rejected the whole approach, not the
dimensions.

## What was done (one change only)

1. **Reverted the strip-fix slots entirely.** Removed both WEB RELIEF
   blocks from `leg-brackets.scad` (the thigh block: comment + hip
   far-end slot + knee near-end slot; the shin block: comment + ankle
   far-end slot) — 51 lines, the exact amount the strip fix had added
   vs the window-correction baseline (GitHub commit 7303601f). The
   file is back to the window-correction version, plus the one change
   below.
2. **Lengthened the HIP window of the thigh plate by 1.0 mm at its FAR
   end only (in Z).** One through-cut cube added in the thigh
   outboard branch, after the `boss_clearance` calls:
   `translate([-8.22, -plate_t/2-0.5, -35.18]) cube([16.44, plate_t+1, 1.0]);`
   The hip window goes from 16.44 x 25.11 (Z −9.07…−34.18) to
   16.44 x 26.11 (Z −9.07…−35.18). The far-end web goes from 3.42 mm
   to 2.42 mm (Z −35.18…−37.6, still solid, still separating the
   window from the Ø3.4 spacer hole at Z −39.3).

Nothing else changed. No X widening (window stays 16.44). No slots,
bridges, or sleeves. Knee window untouched. Shin plate untouched
(back to the window-correction version). Roll cheek untouched.
Counterbore stays Ø10 x 1.0 mm. Fillet stays. Inboard plates untouched.
`sts3215.scad` and `panda-dimensions.scad` untouched.

## Why this fixes the fit

The label mesa's far end is at plate Z −33.67. Before, the hip window's
far end was at −34.18, leaving only 0.5 mm clearance — on a tilted hand
insertion the mesa's corner caught the far-end web and the servo pivoted
instead of seating flat. Now the window's far end is at −35.18, so the
mesa has 1.5 mm clearance at the far end. The protruding web edge is
moved back 1 mm; nothing else on the plate changes.

## Verification (self-check, Python STL parser + ray-casting probes)

- `thigh_plate.stl`: 1096 tris, 542 verts, 0 non-manifold edges,
  1 component, bbox X ±14.97, Y ±1.47 (fillet on), Z −63.12…+14.97.
- `shin_plate_out.stl`: 900 tris, 442 verts, 0 non-manifold edges,
  1 component, bbox X ±15.00, Y ±1.50, Z −93.65…+12.51 — exactly the
  window-correction version (the strip-fix shin was 892 tris).
- Hip window: VOID at X=0, Y=0 from Z −9.5 through −35.1; SOLID at
  −35.5, −36.0, −37.0, −37.5. Far end at −35.18, far-end web 2.42 mm
  solid. Mesa clearance 35.18 − 33.67 = 1.51 mm.
- Window X width unchanged: at Y=+1.0 (above the pocket floor),
  Z=−20, VOID for |X| < 8.22, SOLID for |X| > 8.22. Same in the
  1 mm extension (Z=−34.5): VOID for |X| < 8.22, SOLID outside.
- Knee window intact (VOID Z −44.48…−69.59); knee near-end web
  SOLID at Z=−43 (no slot). Shin ankle far-end web SOLID at
  Z=−41, −43 (no slot).
- Counterbore still Ø10 x 1.0 mm on both plates (VOID at r=4.0,
  Y=+1.0; SOLID at Y=0.0 below the +0.5 floor; SOLID at r=5.5).
- Inboard plates byte-identical (thigh_plate_in md5 f35bfc3b…,
  shin_plate_in md5 a844835e…).
- No slot geometry remains (no `cube([16.44, plate_t+1, 2.92/2.98/6.28])`,
  no WEB RELIEF comments).

## Files

- Edited: `leg-brackets.scad` only (729 lines; was 768 with slots,
  717 at the window-correction baseline).
- Re-exported (ASCII): `stl/thigh_plate.stl` (1096 tris),
  `stl/shin_plate_out.stl` (900 tris).
- Not pushed to GitHub.

## Next

User prints ONE thigh plate first to re-test the fit. If it seats, print
the second thigh_plate, 2x thigh_plate_in, then the shin plates open
(2x shin_plate_out + 2x shin_plate_in). Roll cheek still shares the
tight 0.5 mm window — left for a later pass.
