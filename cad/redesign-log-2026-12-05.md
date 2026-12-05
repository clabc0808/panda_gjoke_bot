# Bracket redesign log — 2026-12-05

Fixes the label-boss foul that failed independent verification
(`verification-report-fold-in-2026-12-05.md`). The verifier's
recommended fix (pocket + window, dimensioned for +2.60) is
implemented, with two deviations recorded below (both forced by
numbers the verifier's literal form breaks).

Sources: the fold-in verification report (§3, §4.4); Feetech's own
vendor STEP (`sts3215-vendor-step-20200328.stp`, re-parsed this pass
— see §7); `verification-report-3.md` (fix-pass baseline, not
regressed except where stated).

## 1. What was wrong

The servo's top face is not flat. Main face = reference (Z 0); two
side strips stand +1.50; the central label mesa (24.11×13.44) stands
+2.60. The Feetech drawing's 1.5 matches the side strips only, and
its 35 total depth is 0.70 short of the STEP's 35.70. The leg plates
and the roll cheek sit on the Z=0 plane and fouled the mesa by up to
2.60 mm. Moving them outboard breaks spline engagement
(3.4 − 2.6 − 3 = −2.2 mm at the true boss height).

## 2. Changes

### 2.1 Servo model (`sts3215.scad`, `panda-dimensions.scad`)

- Total depth `sts_dep` 35.0 → **35.70** (32 body + 2.60 mesa +
  1.10 bottom boss). Source: vendor STEP (top main face y 4.90,
  mesa y 7.50, large bottom face y −25.60, small bottom protrusion
  lowest y −28.20).
- Top boss remodelled from one 1.5 cube to the real topography:
  mesa box X +9.57..+33.67, Y ±6.72, Z 0..+2.60; two strip boxes
  X +6.23..+34.16, Y ±6.96..±11.38, Z 0..+1.50. New variables
  `sts_boss_mesa_near/far/w`, `sts_boss_strip_near/far/y0/y1`,
  `sts_boss_clear` (0.5) in `panda-dimensions.scad`.
- D25.6 ring clearance extended Z −0.1..+1.6 → **−0.1..+2.7** (it
  clips a sliver of the mesa where the two overlap — mesa near edge
  +9.57 vs circle r 12.80 — harmless; the bracket window is sized
  for the full mesa + clearance). Spline stub (D5.9, Z 0..3.4) is
  NOT cut (inner D6.0 ring, 0.05 radial clearance) — verified in
  the mesh (§5).
- Bottom boss 1.50 → **1.10** (Z −33.10..−32). Back shaft now ends
  at −37.20 (was −37.6); back horn shifted to match (outer face
  flush with the shaft end, 1.0 clear of the bottom boss). Envelope
  Z −37.6..6.3 → **−37.20..6.3** (43.5 tall).
- Full servo volume 38,105.2 → **38,358.8 mm³**; body alone
  37,008.5 mm³.
- The bottom boss is still modelled as a full-length cube (a
  simplification: the real STEP bottom has a large face at −30.50
  and only a small 2.84×5.5 protrusion reaching −33.10). The full
  cube is conservative for clearance and is kept.

### 2.2 Boss clearance in the outboard plates (`leg-brackets.scad`)

New helper `boss_clearance(shaft_z, sgn)` + parameters
(`boss_pocket_depth` 1.6, `boss_window_l` 25.11, `boss_window_w`
14.44, `boss_window_zc` 21.62, `boss_strip_pocket_l` 28.93,
`boss_strip_pocket_w` 5.42, `boss_strip_pocket_zc` 20.20,
`boss_strip_pocket_xc` 9.17). The window is the mesa (24.11×13.44)
+ 0.5 clearance all round; the pockets are the strips
(27.93×4.42) + 0.5 clearance. Window shaft-side clearance is
exactly 0.5 (the max allowed): its near edge sits 9.07 from the
shaft, 0.67 clear of the nearest pilot edge (8.4).

Applied to:
- `thigh_plate(outboard=true)` — hip servo (shaft Z 0, far end
  −Z) and knee servo (shaft Z −78.65, far end +Z). The knee
  window/pockets are clipped by the plate's flat bottom (−63.15);
  the mesa/strips below −63.15 are beyond the plate and cannot
  foul it. `thigh_plate()` gains an `outboard` parameter;
  `thigh_plate.stl` is now the OUTBOARD (pocketed) plate and a new
  `thigh_plate_in.stl` is the INBOARD (plain) plate. STL count
  16 → 17.
- `shin_plate(outboard=true)` — knee servo (shaft Z 0, far end
  +Z) AND ankle servo (shaft Z −78.65, far end +Z). The knee
  window/pockets are clipped by the plate's rounded top (+15). The
  shin plate overlaps the knee mesa over Z +9.57..+15, so the knee
  clearance is required here too (the knee body is clamped by the
  thigh plates above AND the shin plates below the knee axis).
- `roll_to_pitch_l()` cheek — roll servo (shaft Z 0, far end −Z).
  The cheek spans Z −12..+20, so only the top ~3–6 mm of the
  window/pockets lie on it (window clipped to Z −12..−9.07,
  pockets to Z −12..−5.73); the rest is beyond the cheek.

The INBOARD plates (`thigh_plate_in`, `shin_plate_in`) stay plain
— no pocket, no window. The bottom boss at −33.10 clears the
inboard plate (−35) by 1.90, so no inboard pocket is needed.

### 2.3 DEVIATION 1 — pocket is two strip recesses, not a solid 28×23 rectangle

The verifier specified a solid 1.6-deep pocket over the full proud
region (28×23). That breaks the M3 blind horn pilots: pocket
(1.6 deep from the inner face) + pilot (2.0 deep from the outer
face on the shin plate, 2.5 deep on the roll cheek) = 3.6 / 4.1 mm
in a 3.0 mm plate. The shin outboard plate's (0,+7) knee-horn
pilot and the roll cheek's (0,−7) pilot both fall inside the
solid-rectangle footprint. The pocket is therefore cut as TWO
strip recesses only (each 28.93 long × 5.42 wide, at plate
X ±6.46..±11.88, 1.6 deep). The strips are the only +1.50
feature; the low centre (main face, Z 0) is left at full
thickness, which also preserves the pilots. The mesa is cleared
by the through-window, not by the pocket. This is a deliberate
deviation from the verifier's literal rectangle; the next
verifier should adjudicate it. The thigh plates have no horn
pilots, so they are unaffected by this deviation (their pockets
are the same two strips, for consistency).

### 2.4 DEVIATION 2 / STOP-CONDITION — sandwich gap and centre UNCHANGED

The task specified growing the gap 35 → ≥35.70 + clearance and
re-centring the sandwich (mis-centred 1.5 mm per the fold-in
model; 2.25 mm per the corrected STEP-derived body, whose centre
is −15.25 vs the gap centre −17.5). This is NOT implementable by
moving the plates, and is left unchanged (`plate_inner_gap` = 35,
`plate_centre_y` = −17.5) — a stop-condition decision, not a
silent skip:
- The outboard plate must stay at Y 0..+3 to preserve 0.40 mm
  spline engagement (spline tip +3.4, plate outer face +3.0).
  Any outboard move > 0.40 mm makes engagement negative.
- Growing the gap to ≥35.70 centred on the true body span
  (−33.10..+2.60, centre −15.25) would put the outboard inner
  face at +3.10, giving −2.70 mm engagement.
- Growing and re-centring are mutually exclusive of each other,
  and moving only the inboard plate inboard makes centring worse.
- The pocket/window make the body fit WITHOUT moving the plates,
  so the gap does not need to grow. The bottom protrusion
  (−33.10) is 1.90 clear of the inboard plate (−35) and needs no
  pocket once the sandwich is not re-centred.

### 2.5 Small fixes (from the verification report)

- `skeleton-front.png` re-rendered with an explicit front camera:
  `--camera=600,0,214,12,0,214 --viewall` (eye on +X, the face
  side — the eyes are on the +X face — looking at the robot
  centre). It is now a true front view (symmetric, both eye lenses
  visible), no longer a byte-identical duplicate of
  `skeleton-angle.png` (old md5 366e903666aee7758bbf7fa32cb14a9c;
  new front md5 958c5c896292af093b49191059e377e8, angle
  fc6120d8a5be79a54fd5effba1cd56ec). A side-view candidate
  (`--camera=0,-600,214,0,0,214`) was rendered and rejected — it
  shows the robot from the side, legs overlapping.
- `trunk-mount-plate.scad`: Pi port edge comment "(X=-12)" →
  "(X=-9.9)". The 9.1 mm clearance is correct and unchanged.
- README: trunk-top clearance "0.93 mm" → **1.07 mm**; ankle∩foot
  overlap "~7,335 mm³" → **~7,307 mm³** (fold-in verification
  figure); servo case depth 35 → 35.70, envelope Z −37.6 → −37.20,
  servo volume 38,105.2 → 38,358.8; the label-boss item in "Known
  problems" is now marked RESOLVED; the STL list gains
  `thigh_plate_in.stl` and the renders row records the front
  camera. The head plate renders in preview mode (no `--render`):
  the 2021.01 AppImage rejects `--render` for that file's command
  line (prints usage); the render itself is current.

### 2.6 What was NOT changed

- The five fold-in items (CR3520 bosses 42×24 holes 18×38 D1.0;
  IP2326 31.2×18.1×1.0 holes 15×28.5 D1.0; INA226 21.5×25 holes
  18.5 apart D2.0; K230 holes D3.0 spacing 78×49 outline 88×55;
  STS3215 rects top 20.70×20.50 bottom 24.45×20.50, 8.30 from
  axis, M2 D1.6 pilots). The re-exported shelf STLs are
  byte-identical in volume to the fold-in set (mid 31,674.2,
  upper 31,802.3 mm³).
- MG90S ear lugs (still DO NOT PRINT). No Phase C/D work. D1.0
  holes unchanged (reaming note stands). Bottom case-screw size
  (drawing PA3.0×5 vs STEP M2) left alone.

## 3. Bug caught during this pass

`boss_clearance()` first computed the cutter's Z origin as
`shaft_z + sgn*(zc − l/2)`. For `sgn = −1` (hip servo, roll
servo) that is wrong by the cutter length: the cube runs the
wrong way and cuts the plate top. The first thigh-plate export
showed Z max 13.13 instead of 15.00 (the window slot cut the
rounded top; the remaining circle at the window edge X ±7.22
reaches Z = sqrt(15² − 7.22²) = 13.15). Fixed to
`shaft_z + sgn*zc − l/2` (the cube's Z origin is its MINIMUM
end). Re-exported; thigh plate Z max is back to 15.00 and the
hip window/pockets sit at Z −34.17..−9.07 / −34.66..−5.73 as
designed. The roll cheek used the correct form from the start
(`−(zc + l/2)`) and was unaffected.

## 4. Mesh verification (exported STLs, ray-cast probes)

Probe method: a ray along the plate thickness at a chosen (X,Z)
(or (Y,Z) for the cheek); the returned intervals are the material
present. Exact-centreline probes (X = 0) sometimes return empty
on a solid plate — a ray-casting artifact where the ray runs along
a mesh edge/vertex (confirmed: the fold-in STLs show the same
pattern at the same points). Off-centre probes (±0.1–0.5 mm) are
used to confirm those points.

### 4.1 Thigh outboard plate (`thigh_plate.stl`, 372 tris, 4,007.2 mm³)

- Hip window centre (0, −21.62): no material — through ✓
- Hip strip pockets (±9.17, −20.20): material Y 0.1..1.5 — 1.6-deep
  pocket, floor at +0.1 ✓
- Knee window centre (0, −57.03): no material — through ✓
- Knee strip pockets (±9.17, −58.45): material Y 0.1..1.5 ✓
- Full thickness outside pockets (13, −20.20) and (13, −57.03):
  Y −1.5..1.5 ✓; between the windows (0, −36) and (0, −42):
  Y −1.5..1.5 ✓; just above the hip window (0, −8): Y −1.5..1.5 ✓
- Bbox X ±15, Y ±1.5, Z −63.15..15.00 ✓ (top restored after §3 fix)
- Pocket + window removed 2,623.7 mm³ vs the plain inboard plate
  (6,630.9 mm³, 256 tris — geometrically identical to the fold-in
  thigh plate).

### 4.2 Shin outboard plate (`shin_plate_out.stl`, 780 tris, 7,075.6 mm³)

- Knee window centre (0, +12): no material — through ✓ (clipped
  by the rounded top; Z max is 13.13, the window legitimately
  cutting the top — the remaining circle at X ±7.22 reaches 13.15)
- Knee strip pockets (9.17, +10): material Y 0.1..1.5 ✓
- Knee pilot (0, +7): material Y −1.5..−0.5 — the 2.0-deep blind
  pilot is INTACT (1.0 mm of material remains); the window did NOT
  break into it ✓
- Window-to-pilot wall: probes (0, +8.7), (0, +8.8), (0, +8.9),
  (0, +9.0) all full thickness Y −1.5..1.5 — the 0.67 mm wall
  between the pilot edge (8.4) and the window edge (9.07) is
  present ✓
- Ankle window centre (0, −57.03): no material — through ✓
- Ankle strip pockets (9.17, −58.45): material Y 0.1..1.5 ✓
- (0, −7) pilot: exact-centre probe returns empty (ray-caster
  artifact — the fold-in STL shows the same); off-centre probes
  (±0.5, −7) and (1, −7) give Y −1.5..−0.5, confirming it is
  intact ✓
- Pocket + window removed 1,897.7 mm³ vs the plain inboard plate
  (8,973.3 mm³, 500 tris — unchanged from the fold-in).

### 4.3 Roll cheek (`roll_to_pitch.stl`, 796 tris, 21,227.2 mm³)

Ray along X, probes as (Y, Z):
- Window centre (0, −10.5): no material — through ✓
- Strip pockets (±9.17, −8.86): material X 1.65..3.05 — 1.6-deep
  pocket from the inner face (0.05), floor at 1.65 ✓
- Pilot (0, −7): material X 0.05..0.55 — the 2.5-deep blind pilot
  is INTACT (0.5 mm remains); the window did NOT break into it ✓
- Full thickness (0, +10): X 0.05..3.05 ✓
- Bbox X −48..3.05, Y −12..85.15, Z −13..20 ✓

### 4.4 Servo model (`sts3215.scad`, full assembly 2,296 tris, 38,358.8 mm³)

Ray along Z, probes as (X, Y):
- Mesa centre (21.62, 0): Z −33.10..+2.60 — mesa top at +2.60 ✓
- Strip centres (20.20, ±9.17): Z −33.10..+1.50 — strips at +1.50 ✓
- Main face (−8, 11): Z −29.0..0.0 — main face at Z 0, output-end
  step 29 deep ✓
- Spline (0.5, 0), (1, 0), (2, 0): Z −37.20..+3.40 — spline stub
  intact to +3.40, back shaft to −37.20 ✓ (exact-centre probes at
  X = 0 give a short interval — the X = 0 block-boundary artifact;
  off-centre probes confirm the spline)
- Mesa at (15, 0): Z −33.10..+2.60 ✓
- Full-assembly bbox Z −37.20..+6.30 (back horn to horn-screw head) ✓

### 4.5 Clearances (derived, assembly frame)

- Strips (+1.50) vs pocket floor (+1.60): **0.10 mm clear**.
- Mesa top (+2.60) vs plate outer face (+3.0): **0.40 mm below**
  (the mesa sits inside the through-window).
- Spline engagement: spline tip +3.4 − plate outer face +3.0 =
  **0.40 mm** (unchanged — the plates did not move).
- Sandwich gap: `thigh_link` / `shin_link` span Y −38..+3
  (outboard plate 0..+3, inboard −38..−35) — inner faces 0 and
  −35, gap **35**, centre **−17.5**, both unchanged.
- Bottom protrusion (−33.10) vs inboard plate (−35): **1.90 clear**.

### 4.6 Skeleton (`skeleton-home.stl` 20,664 tris, 4,020,409.0 mm³;
`skeleton-zero.stl` 20,672 tris, 4,020,418.4 mm³)

- Home bbox Z 0.00..428.77 — foot tilt fix holds (Z min exactly
  0.00), turret top 428.77 unchanged from the fold-in.
- Volume +2,282 mm³ vs the fold-in (4,018,127.0) — net of the
  servo-model growth (mesa +2.60, strips) minus the pocket/window
  removal.
- The ankle∩foot overlap (~7,307 mm³, fold-in verification) was
  NOT re-measured here; the redesign moves neither the ankle
  servo nor the foot, so the figure stands pending the verifier.

## 5. Files changed

- `panda-dimensions.scad` — `sts_dep` 35.0 → 35.70; new
  `sts_boss_*` topography variables.
- `sts3215.scad` — mesa/strips/bottom-boss remodel, ring
  clearance to +2.7, back shaft/horn to −37.20, envelope to
  −37.20, comments corrected.
- `leg-brackets.scad` — `boss_clearance()` helper + parameters,
  `thigh_plate(outboard)`, shin-plate knee+ankle clearance, roll
  cheek pocket/window, `thigh_plate_in` part; header and cheek
  conflict notes rewritten as RESOLVED.
- `trunk-mount-plate.scad` — Pi port edge comment X −12 → −9.9.
- `README.md` — §2.5 items.
- `stl/` — all 17 STLs re-exported (ASCII); new
  `thigh_plate_in.stl`.
- `renders/` — all 8 PNGs re-rendered; `skeleton-front.png` is
  now a true front view.

## 6. Open items for the verifier

1. Adjudicate DEVIATION 1 (two strip recesses vs the solid 28×23
   pocket): is the strip-only pocket acceptable, or is a
   full-rectangle pocket with a pilot island required?
2. Confirm the gap/centre decision (DEVIATION 2): is leaving the
   sandwich at 35 / −17.5 acceptable given the pocket/window
   clear the body, or is a plate move (with a different
   engagement solution) required?
3. Re-measure the ankle∩foot overlap (~7,307 mm³) against the
   corrected servo model (bottom boss 1.10).
4. The pocket floor clearance over the strips is 0.10 mm
   (1.60 − 1.50) — tight but positive; confirm it is enough for
   print tolerance, or deepen the pocket (max 1.6 keeps a 1.4 mm
   web; deeper eats the web and approaches the pilots).

## 7. STEP re-check (this pass)

A fresh parser (balanced-paren, multi-line safe; the earlier
session's scripts were gone from /tmp) read the vendor STEP
(80,367 entities). Top case (shell 9893) Y-levels: 4.90 (main),
6.40 (strips, +1.50), 7.35, 7.50 (mesa, +2.60) — confirming the
verifier's heights independently. Bottom case lowest Y −28.20
(→ −33.10 in the model frame) and large bottom face −25.60
(→ −30.50) confirm the 35.70 total. Note: a face-vertex
extraction returned SMALLER footprints than the verifier's
(16×11 at Y 7.50 vs the verifier's 24.11×13.44 mesa; 22.70×2.00
strips vs 27.93×4.42) — likely arc-boundary under-measurement
in my extraction, not a real difference. The redesign uses the
verifier's LARGER (conservative) footprints, as the task
specifies; undersizing the window/pockets would risk a fit
failure, while oversizing only costs plate material and the
0.67 mm pilot wall (verified present in §4.2).
