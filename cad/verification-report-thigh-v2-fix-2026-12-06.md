# Verification report — thigh-plate v2 fix (2026-12-06)

**Verdict: PASS — both plates are printable as delivered.**

Independent verification from source. I re-exported `thigh_plate` and
`shin_plate_out` myself from the current `leg-brackets.scad` (OpenSCAD
AppImage, quoted `-D` form) and measured the delivered STLs directly with
my own Python STL parser, surface sampling and point-in-solid ray casting
— not the builder's log. I also re-parsed the vendor STEP
(`sts3215-vendor-step-20200328.stp`) from scratch (TOPCABINETCASE solid,
269 faces) to confirm the motor features the window must clear.

## 1. Window widening — PASS

- **Thigh window measured:** X edges ±8.22, Z edges −8.07 / −35.17 →
  **16.44 × 27.10** (was 14.44 × 25.11). Knee window near edge −43.48,
  clipped by the flat bottom at −63.15 as designed.
- **STEP (independent):** label mesa top face at Y=+7.50 is exactly
  **24.11 (X) × 13.44 (Z)**, centre 21.62 from the shaft; side strips
  are **27.93 × 4.42 at Y=+6.40** (+1.50 above the +4.90 main face).
  So the window gives the mesa **1.5 mm clearance per side** in X and Z.
- **Probes (ray casting, off-axis where needed):** mesa centre and both
  corners EMPTY; strips L/R EMPTY; LUOSI boss positions EMPTY (pocket
  void); knee window and knee strips EMPTY. The window overlaps the
  strip pockets more in X (±8.22 vs pocket inner edge ±6.46) with no ill
  effect — where they overlap the through-window clears the strips, and
  the pocket still covers the strips' outer part.
- **Webs intact, full thickness** (probed at y=+1.2 and y=−1.2):
  near-end web to the counterbore **3.07 mm** (window −8.07 to
  counterbore edge −5.0); far-end web to the M3 spacer hole **2.43 mm**
  (window −35.17 to hole edge −37.6). **X side walls 6.78 mm**
  ((30−16.44)/2), solid full thickness outside the pockets.
- **All-four-sides widening:** the builder widened the window in Z as
  well as X (the user named left/right only). No problem results — the
  lengthwise widening is what produces the 3.07 / 2.43 mm webs above,
  both adequate, and the window does not break into the counterbore,
  spacer hole, shaft hole or plate edges.
- **Shin plate:** same widening — ankle window X ±8.22, Z −43.48 /
  −70.58; knee window near edge +8.07. Ankle mesa/strip/LUOSI probes
  EMPTY; ankle side wall and web SOLID.

## 2. Brittle corner — fillet — PASS

- `thigh_fillet_r = 0.8` minkowski (sphere $fn=12) on the outboard
  thigh plate blank only, before the holes are cut.
- **Hole dims exact:** shaft hole r=3.0 (wall verts y −1.47..+0.5);
  spacer hole r=1.7, through (wall y −1.47..+1.47); window edges
  exact (±8.22, −8.07, −35.17); counterbore Ø10 (see §3).
- **Bbox undersize:** 29.95 × 2.95 × 78.10 vs nominal 30 × 3 × 78.15
  — a uniform 0.03–0.05 mm inset from the minkowski sphere faceting
  ($fn=12; undershoot r·(1−cos 15°) = 0.027 mm). **Negligible for
  FDM:** an order of magnitude below FDM tolerance and below one
  0.2 mm layer; it touches only the outer perimeter, never a hole.
- **Inboard plate unchanged:** `thigh_plate_in.stl` md5
  `f35bfc3bd454c4687434c03e47d45501`, identical to the pre-fix copy.

## 3. Counterbore UNCHANGED at 1.0 mm — PASS (user correction honoured)

- **Thigh:** rim Y=+1.473, floor Y=+0.5 → measured depth **0.973 mm**,
  i.e. 1.0 mm within the same 0.03 mm faceting inset (the rim, not the
  floor, carries the inset; the floor is exact at +0.5). **NOT
  deepened to 1.5 mm.** Engagement 0.40 + 0.973 = 1.37 mm vs 1.40
  nominal — negligible difference.
- **Shin:** rim Y=+1.5, floor Y=+0.5 → depth **exactly 1.0 mm**,
  unchanged from v1. Four blind horn pilots intact (floors at −0.5).
- My re-exports are mesh-identical to the delivered STLs
  (vertex-set symdiff 0; md5 differs only by facet ordering).

## 4. Shin plate — PASS

- `shin_plate_out.stl`: 888 tris (was 908), vol 6760.29 (was 6974.35),
  1 component, 0 non-manifold edges. Bbox X ±15.00, Y ±1.50,
  Z −93.65..+12.51.
- **Z max 12.51 (was 13.13): cosmetic, not a regression.** The wider
  window clips the rounded top further; the knee servo is still
  covered and the top edge is not a bearing surface. Counterbore,
  pilots and shaft holes intact.
- `shin_plate_in.stl` unchanged (md5 identical to the Dec 5 zip).

## 5. Scope — PASS

- Roll cheek (`roll_to_pitch`, `roll_to_pitch_r`): byte-identical
  md5 to the Dec 5 zip, 796 tris each, same bboxes — untouched.
- `sts3215.scad` (mtime 01:09) and `panda-dimensions.scad`
  (Dec 5 21:41) untouched; only `leg-brackets.scad` changed (17:16).
  Corrected hole rects (+8.3/+32.75 bottom, +8.3/+29.0 top) still
  in place in `sts3215.scad`.
- Vertex diffs: thigh 458 added / 182 removed (whole perimeter from
  the fillet + window region, as expected); shin 32 added / 42
  removed, confined to the window regions.

## 6. Global mesh — PASS

- Thigh v2: 1052 tris, vol 3489.71, 1 component, 0 non-manifold.
- Shin v2: 888 tris, vol 6760.29, 1 component, 0 non-manifold.
- Only changes vs the pre-v2 STLs are the window widening and
  (thigh only) the fillet.

## Notes (not blockers)

- The 0.03 mm bbox undersize and the 0.973 mm counterbore depth are
  the same faceting effect; raising the minkowski sphere $fn would
  reduce it, but 0.03 mm needs no fix.
- My ray-casting probes hit degenerate cases on exact symmetry axes
  (rays grazing faceted-cylinder vertices); off-axis probes and direct
  surface sampling confirmed every point. Not a mesh defect.
- The roll cheek still shares the tight 0.5 mm window (and the
  0.40 mm roll-stub engagement) — left untouched per instructions;
  it will need the same window widening in a later pass if printed.
- **The shin file sent to the user on 2026-12-06 14:23 is now
  SUPERSEDED** — the new `shin_plate_out.stl` (888 tris) must be
  sent instead, once this report is accepted.
