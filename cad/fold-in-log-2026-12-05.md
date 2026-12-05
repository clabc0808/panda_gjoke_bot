# CAD fold-in log — bench measurements, 2026-12-05

Fold-in of the five bench measurements that closed 2026-12-05 (see
`~/workspace/goals/p4-face-tracking-pan-tilt-head/files/panda-bench-measurement-sheet-2026-12-04.md`)
into the Phase A CAD. Scope was exactly these five items; nothing else
was redesigned. MG90S ear lugs were NOT touched (measurement skipped
2026-12-05 — they stay flagged DO NOT PRINT). No Phase C/D work.

Baseline: the fix-pass deliverable (`panda-cad-phase-a-fixed-2026-12-03.zip`;
STL/render measurements below are "old" = that baseline, "new" = this
fold-in). All 16 STLs re-exported as ASCII (matching the delivered set)
and all 8 renders re-rendered with `--viewall`. Mesh volumes/bboxes
measured from the exported STLs with an own parser (signed-tetrahedron
volume), not eyeballed.

## 1. CR3520 buck — bosses DRAWN (were omitted entirely)

Source: physical unit measured 2026-12-05. Board 42x24 confirmed;
holes EXIST: 4x D1.0, rect 38 (along the 42 edge) x 18 (along the 24
edge), insets 2.0 / 3.0 from the edges.

- `panda-dimensions.scad`: `cr3520_hole_d` 3.0 (guess) -> **1.0**;
  rect 36x18 -> **38x18**; `cr3520_hole_xy` [[3,3],[39,3],[3,21],
  [39,21]] -> **[[2,3],[40,3],[2,21],[40,21]]**.
- `trunk-mount-plate.scad`: bosses drawn on both shelves (D6 bosses,
  `board_standoffs` / `board_standoffs_rot90`).
  - Buck #2 (mid shelf, rotated 90°): lower-left **(-43,12)**.
    The placeholder (-49,13) put a standoff at (-46,53), 3.16 mm
    from the rear-left corner hole (-45,50) — too close for D6+D3.4
    (needs 4.7 mm) — so the buck moved 6 mm right; corner clearance
    now 5.39 mm. Clearance to the Pi's far-right port edge (X=-12)
    is 9.1 mm (was 15.1). One 0.05 mm tangent touch: the (-40,14)
    standoff disc edge meets the amp board's top edge (Y=11.05) at
    Z=9 — face-to-face, within print tolerance, not an overlap;
    check it on the print.
  - Buck #1 (upper shelf, unrotated): lower-left **(-42,-52)**.
    The placeholder (-45,-52) put a standoff at (-43,-49), 2.24 mm
    from the corner hole (-45,-50) — so the buck moved 3 mm right;
    corner clearance now 5.10 mm. Clearance to the Flex standoff
    at (-41,-22) is 9.06 mm; 2 mm gap to the Flex board edge.
  - NOTE: D1.0 holes are at the FDM print limit — drill/ream after
    printing if the printer cannot hold a 1.0 mm hole.
- Mesh: mid shelf 31,024.7 -> **31,674.2 mm³** (+649.5; 4 standoffs,
  matches the faceted-geometry expectation of ~648); tris 1532 ->
  2044. Upper shelf 31,107.8 -> **31,802.3 mm³** (+694.5; 4 buck
  standoffs ~648 + INA226 hole shrink D3.0->D2.0 ~49; matches the
  ~697 expectation within 0.3%); tris 2212 -> 2724. Bboxes unchanged
  (100x110x9 both). Standoff centres verified in the new meshes:
  mid (-40,14), (-40,52), (-22,14), (-22,52); upper (-40,-49),
  (-2,-49), (-40,-31), (-2,-31).

## 2. IP2326 charger — placeholder replaced with the real board

Source: physical unit measured 2026-12-05. The **31.2x18.1 variant**
(of the four conflicting values). PCB 31.2 x 18.1 x 1.0 thick;
overall length 32 with the USB-C overhang (~0.8 past the PCB end).
Holes: 4x D1.0, rect 28.5 x 15, insets 1.35 / 1.55.

- `panda-dimensions.scad`: `ip2326_x/y/h` 32/18/5.5 (placeholder)
  -> **31.2 / 18.1 / 1.0**; added `ip2326_len_usb = 32`,
  `ip2326_hole_d = 1.0`, rect 28.5x15, `ip2326_hole_xy`
  [[1.35,1.55],[29.85,1.55],[1.35,16.55],[29.85,16.55]].
- `trunk-mount-plate.scad`: comments updated (lower-shelf note +
  header). NO bosses drawn — the charger mounts on the trunk REAR
  WALL, which is Phase C; there is no rear wall in Phase A. Dims-only
  update, no geometry change (lower shelf mesh identical).

## 3. INA226 (CJMCU-226) — real variant, real hole positions

Source: physical unit measured 2026-12-05. Board is **21.5 x 25** —
NEITHER the 20x27 variant NOR the blue 21.2x19.08 / D3.25 variant.
Mounting holes are the 2 SMALL corner holes: **2x D2.0, 18.5 apart**,
on the long centreline, 3.25 from each short end (18.5 + 2x3.25 = 25).
WARNING (in the code and README): the 2 LARGE gold holes beside V+
and V- are the CURRENT TERMINALS — live, part of the shunt path.
NEVER put a metal screw through them; only the 2 small corner holes
take screws.

- `panda-dimensions.scad`: `ina226_x/y` 20/27 -> **21.5 / 25**;
  `ina226_hole_d` 3.0 -> **2.0**; `ina226_hole_xy` [[10,3.1],
  [10,23.9]] (guess ±1 mm) -> **[[10.75,3.25],[10.75,21.75]]**.
- `trunk-mount-plate.scad`: upper-shelf placement unchanged
  (lower-left (-45,27)); standoffs now at (-34.25,30.25) and
  (-34.25,48.75) — verified in the new mesh (old: (-35,30.1),
  (-35,50.9)). Corner-hole clearance 10.82 mm; Flex standoff
  clearance 10.5 mm. The old ±1 mm slot idea is moot now the
  positions are measured (removed from the comment).

## 4. K230 board — confirmed, outline corrected

Source: physical board measured 2026-12-05. Holes **D3.0**, spacing
**78x49** — the CAD already matched, confirmed and kept. Board
outline measured **88x55** (the drawing said 85x56) — harmless, the
head plate is 140 wide.

- `panda-dimensions.scad`: `k230_x/y` 85/56 -> **88 / 55**;
  `k230_hole_d` marked VERIFIED (was UNVERIFIED guess). Hole
  positions unchanged (78x49 spacing is the verified figure; the
  insets are now 3.5 left/bottom vs 6.5 right / 2.5 top — noted in
  the comment, the spacing is what matters).
- `head-mount-plate.scad`: `k230_x0` 27.5 -> **26** (auto, from the
  88 outline); board top at Y=69 (was 70), 6 mm clear of the
  ear-pocket bottom (75). Standoff centres verified in the new mesh:
  X 29.5 / 107.5 (old 31 / 109), Y 17.5 / 66.5. Head-plate volume,
  bbox and tri count UNCHANGED (46,974.2 mm³, 1100 tris — the same
  standoffs, just moved 1.5 mm inward). No pocket conflict (K230 top
  corners stay below the pockets in Y).
- NOTE: a comment-only edit to the K230 header line initially
  dropped the `//` markers on two continuation lines and broke the
  parse (OpenSCAD "syntax error, line 14"). Caught by the export
  (the head-plate STL was stale), fixed, re-exported. The lesson is
  recorded here, not hidden: the export failure was the check that
  caught it.

## 5. STS3215 servo model + leg brackets — hole rects VERIFIED, boss picture CORRECTED

Source: Feetech's own vendor STEP (`ST3215-20200328-to-customer.stp`,
re-parsed 2026-12-05 with a rebuilt parser) + the bench session's
boss correction + the Feetech drawing (bottom screws, user-directed).

- Mounting holes are the **M2 self-tapping pilots (D1.6)**:
  top rect **20.70 x 20.50**, bottom rect **24.45 x 20.50**, shaft
  axis to nearest hole pair **8.30 mm on both faces**. The CAD values
  already equalled the STEP values exactly — NO geometry change to
  the rects; only the PROVISIONAL flags became VERIFIED (source:
  vendor STEP 2026-12-05). The D2.0 holes at the case ends are the
  CASE-SCREW clearances, NOT mounting holes — they are not in the
  bracket API and must never be used as bracket holes. The brackets
  cut NO M2 body-bolt holes at all (unchanged).
- Boss picture CORRECTED: the raised part is the **LABEL boss
  (~1.5 mm proud)**; the circular area around the spline sits LOW
  at body level. The bracket plate bears on the flat label boss and
  the low spline area is clearance, not a foul — only the spline
  itself needs the shaft hole.
  - `sts3215.scad`: label boss cube moved from Z -1.5..0 (flush,
    inside the body) to **Z 0..+1.5 (proud)**, with a **D25.6
    clearance** (vendor STEP r=12.80) cut around the shaft so the
    boss is the flat plateau OUTSIDE the circle only. The clearance
    is a RING (outer D25.6, inner D6.0) — a solid D25.6 cylinder
    would wrongly cut the spline stub's lower 2 mm (caught during
    this fold-in: the first attempt did exactly that and was fixed;
    the spline is verified intact, Z 0..3.4, in the body-only
    export). Top mounting-hole pilots extended from Z -5..+0.5 to
    **Z -5..+2.0** to cut through the proud boss. Modelled body is
    now **35 deep overall** (was 33.5 with the boss flush).
  - Servo model volume 37,599.8 -> **38,105.2 mm³** (+505.4);
    bbox UNCHANGED (X -10.11..35.12, Y ±12.36, Z -37.60..6.30 —
    the boss at +1.5 is inside the horn/screw envelope).
  - Bottom case screws: **PA3.0x5 per the Feetech drawing** (user
    direction 2026-12-05 — "trust their drawing, mine might be
    measured wrongly"; his eyeball readings ~1 mm / 2 mm set aside).
    NOTE: the vendor STEP shows M2 case-screw holes (D2.0 clearance
    top, D1.6 pilot bottom), which conflicts with the drawing's
    3 mm — UNRESOLVED, but it does not affect the bracket (which
    screws into the mounting holes, not the case screws). Do not
    redesign anything around it.
  - Horn-screw head height: kept at 1.8 (the drawing value); the
    user's ~2 mm estimate is noted in the comment — 0.2 mm on the
    envelope, within eyeball error, and the task did not direct a
    change.
- **KNOWN CONFLICT — bracket geometry UNCHANGED, reported not fixed
  (stop-condition):** the leg plates and the roll_to_pitch cheek sit
  on the Z=0 plane (the body top). With the boss proud, the plates
  as drawn WILL foul the label boss on the physical servo. Moving
  the plates outboard 1.5 mm to bear on the boss top breaks the
  spline engagement: spline 3.4 - boss 1.5 - plate 3 = **-1.1 mm**
  (the spline no longer reaches the horn; it already relies on the
  4x M3 screws for torque, the spline only locates it
  concentrically — and the roll cheek has the same 0.4 mm
  engagement). A bracket redesign is OWED before these plates fit
  the physical servo (counterbore the plates for the horns, pocket
  them for the boss, or thinner plates). The comments in
  `leg-brackets.scad` (header + roll_to_pitch fit-checks) and
  `sts3215.scad` (frame note) now state the conflict plainly; the
  plate/cheek GEOMETRY was left unchanged in this fold-in. The
  bracket STLs are geometrically identical to the fix-pass set
  (same vertices, only triangle order differs on re-export).
  - STEP note (unresolved, for the verifier): the vendor STEP's
    highest top-face rectangle sits **+2.60** above the main top
    face (y 7.50 vs 4.90 in the STEP frame), with side strips at
    +1.50 (y 6.40). The 1.5 mm used here is the Feetech drawing
    value (35 = 32 + 1.5 + 1.5) and the task value. If the real
    label boss is 2.6, not 1.5, the plates sit 1.1 low even after
    a redesign for 1.5. Measure the physical unit's boss height
    (calipers — he owns one now) before treating 1.5 as final.

## Skeleton (affected by item 5 only)

- `skeleton-home.stl`: 17,812 -> **20,304 tris**; volume
  4,013,550.5 -> **4,018,127.0 mm³** (+4,576.5); bbox UNCHANGED
  (X -81.25..105.95, Y ±132.60, Z 0.00..428.77).
- `skeleton-zero.stl`: 17,820 -> **20,312 tris**; volume
  4,013,559.9 -> **4,018,136.3 mm³** (+4,576.4); bbox UNCHANGED
  (X -74.65..105.95, Y ±132.60, Z -3.07..461.27).
- The +4,576 delta is LESS than the naive 14 x 505.4 = 7,076 —
  expected: the skeleton is a union, and boss material that lands
  inside already-occupied space (notably the neck-servo pile-up,
  ~24,314 mm³) is counted once. The tri-count rise (+2,492 ≈ 14 x
  178) confirms the boss geometry is present on all 14 servos.

## Files changed

- `panda-dimensions.scad` — items 1–5 (values + VERIFIED flags).
- `sts3215.scad` — item 5 (label boss proud + D25.6 ring clearance,
  top pilots extended, comments).
- `trunk-mount-plate.scad` — items 1, 2, 3 (buck bosses drawn at
  (-43,12) / (-42,-52), INA226 + IP2326 comments).
- `head-mount-plate.scad` — item 4 (K230 outline 88x55, comments).
- `leg-brackets.scad` — item 5 (comments only: rects VERIFIED,
  label-boss conflict recorded; NO geometry change).
- `README.md` — folded-in values, STL list, board-pattern section,
  known-problems (label-boss conflict), next-steps.
- `stl/` — all 16 re-exported (ASCII). Changed: skeleton-home,
  skeleton-zero, trunk-mid-shelf, trunk-upper-shelf,
  head-mount-plate (standoffs moved). Geometrically identical to
  the fix-pass set: all 10 bracket/spacer parts + trunk-lower-shelf
  (same vertices; triangle order only differs on re-export).
- `renders/` — all 8 re-rendered with `--viewall`. NOTE: both
  skeleton renders now use the default camera — the front-view
  camera was never recorded in the fix pass, so `skeleton-front.png`
  is the same view as `skeleton-angle.png` until someone re-renders
  it with an explicit front camera. (Two explicit-camera attempts
  during this fold-in produced a wrongly-framed view and were not
  used.) leg-assembly, roll-to-pitch and trunk-lower-shelf renders
  are byte-identical to the fix-pass set, as expected (geometry
  unchanged).

## NOT changed (out of scope, per the task)

- MG90S ear lugs — still flagged DO NOT PRINT (measurement skipped
  2026-12-05). Hole spacing 27.5 PROVISIONAL, dia 2.2 GUESS.
- No Phase C/D work (trunk shell, arms, feet, ankle recess,
  through-range sweep, neck-servo orientation redesign).
- No other verified dimension from the fix pass was altered.

## Open items for the verifier / next pass

1. **Label-boss bracket redesign** (see item 5 above) — the plates
   and roll cheek need a decision (counterbore / pocket / thinner
   plates) before they fit the physical servo. Do not print the
   plates as a final assembly until that decision is made.
2. **Label-boss height: 1.5 vs 2.6 mm** (STEP discrepancy, item 5) —
   measure the physical unit with calipers.
3. **Skeleton-front render camera** — re-render with an explicit
   front camera when the angle is decided; currently a duplicate of
   the angle view.
4. Bottom case-screw size (drawing PA3.0x5 vs STEP M2) — unresolved,
   does not affect the bracket.
