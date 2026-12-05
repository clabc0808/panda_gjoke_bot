# Panda robot CAD — FINAL CHECKLIST (Phase A re-verification)

**Date:** 2026-11-30/12-01 (overnight)
**Purpose:** the last check before anything goes to the user. Four independent
passes, all run in parallel, all from primary sources, all skeptical of every
inherited number:
1. **Measurement pass** — dimension stack re-derived from the upstream MJCF
   (fetched fresh, commit `1842c8f4`), Duck print STLs, Feetech/Slamtec
   datasheets, Pi 5 / K230 / Adafruit / Seeed / Waveshare / TowerPro /
   DFRobot official sources.
2. **Physics pass** — leg physics re-run from scratch with the corrected
   geometry (old 2026-11-19 doc used only as a method reference; all its
   inputs were wrong).
3. **CAD review pass A (geometry/legs)** — `panda-dimensions` / `sts3215` /
   `skeleton` / `leg-brackets` + STLs, own mesh measurements, own FK,
   own re-exports.
4. **CAD review pass B (layout/boards)** — head/trunk plates, board patterns,
   layout, renders, own mesh measurements, own re-exports.

**No CAD file was modified by any pass. Nothing here is ready to print.**

## 0. Overall verdict — NOT READY TO PRINT, and the physics verdict changed

- **Does 390 mm work? YES, but only as a dynamic machine with no static
  margin anywhere.** Height itself is not a binding constraint — 390 mm
  head top / 404–415 mm turret is what the MJCF geometry gives, and the
  371 mm lock is unachievable. What changed vs the old verdict ("yes, with
  margin"): the robot does **not** stand in the 35° crouch the old doc
  priced. It stands at ~73–78° knee flex (the MJCF home keyframe), where
  the single-leg knee carries **8.8–9.3 kg·cm = 177–187% of the 5.0 rated**
  (45–48% of stall). Hip roll is **over rated in every realistic
  single-support pose** (7.7 level, 5.8 at 10° list; ~14° list needed to
  reach rated, not "a few degrees"). Sideways single-support has **no
  static margin at all** (5.7 mm outboard foot margin; CoM 67 mm outside
  the single-foot polygon at level pelvis). This is consistent with the
  Duck Mini v2 precedent (2.107 kg walks on the same servos) — the servos
  survive these torques transiently with ~2× stall headroom — but there is
  **no room for mass creep, deep-stance walking, or 6 V operation** without
  policy-level care. See §B.
- **CAD: NOT READY TO PRINT.** The skeleton joint core is sound and all
  STLs are watertight, but the first verification's three blocking clusters
  are all confirmed, and this round found **more**: the leg-bracket
  sandwich is misplaced 17.5 mm in Y as well as too narrow; the
  `roll_to_pitch` horn holes are void too; the ear pockets are a definite
  misfit (not "unclear") with both top bosses destroyed by the plate
  corner holes; the battery cradle has **zero clearance**; the amp capture
  lip doesn't touch the amp. The parent's recommended Waveshare side-wall
  mount is **not viable as stated** — corrected recommendation in §D.
- **Numbers corrected this round** (first verification → this round):
  C1 scan plane 398.85/387.35 → **403.65/392.15** (laser height is 29.8 mm,
  not 25); 55 mm-link float ~26 mm → **~20 mm** (full 3D FK); feet-flat
  trunk ~165 → **164.4–166.8 mm**; FIT0538 dims "unconfirmed" →
  **VERIFIED** (DFRobot's own page); "C1 hip roll ~7.2" → **irreproducible,
  unverified**; CoM ~167 mm → **~181–210 mm** (model/pose dependent).
- **Decisions (§D) are recommendations only** — none is confirmed by the
  user yet. One recommendation changed in this round: D8.

---

## A. Verified dimension table

Every number below was recomputed from the primary source named. "1st verif."
= the 2026-11-30 verification report; agreement with it is stated, not assumed.

### A1. Duck Mini v2 skeleton (MJCF `open_duck_mini_v2.xml`, commit `1842c8f4`, own FK)

| Quantity | Value | Source / method | vs 1st verif. |
|---|---|---|---|
| Thigh (hip pitch→knee), left | **78.65 mm** | MJCF FK | agree |
| Shin (knee→ankle), left | **78.65 mm** | MJCF FK | agree |
| Thigh, right (straight-line) | **86.92 mm** (diagonal — D3) | MJCF FK | agree |
| Shin, right | **78.65 mm** | MJCF FK | agree |
| Hip yaw/roll Y | **±35** (70 apart) | MJCF FK: (−19, ±35, 45.94) | agree |
| Hip pitch Y | **±109.15** (218 apart) | MJCF FK: (−35.06, ±109.15, −0.07) | agree |
| Knee Y (left) / ankle Y (left) | **109.05 / 108.95** | MJCF FK (0.10/0.20 inboard of pitch axis) | agree (±0.1–0.2) |
| Neck pitch (servo 30) | **(1, 19.15, 90)** | MJCF FK | agree |
| Head pitch (servo 31) | **(1, 19.15, 156)** | MJCF FK | agree |
| Head yaw (servo 32) | **(1, 0.1, 213)** | MJCF FK | agree |
| Head roll (servo 33) | **(41.95, 0.1, 193.85)**; rel. yaw +40.95 fwd, −19.15 below | MJCF FK | agree |
| Neck column (trunk origin→head yaw) | **213 mm** | MJCF FK | agree |
| Home keyframe | base z 0.15; L −0.63/1.368/−0.784 (yaw 0.002, roll 0.053); R 0.635/1.379/−0.796 (yaw −0.003, roll −0.065) | `scene_flat_terrain_backlash.xml`, verbatim | agree |
| D3: right knee/ankle inboard offset | **+37.00 / +36.90 mm**; left −0.10/−0.20 (vertical) | MJCF FK + body definitions | agree |
| D3: which leg is correct | **LEFT.** Every other link body uses `pos (0, −0.07865, 0.0001)`; the right knee body alone uses `(0, +0.07865, 0.037)` — a Y-sign flip **plus** a Z typo. Left leg internally consistent; right leg's parts disagree with each other. | MJCF body definitions | agree, with the proof |
| D3 extends to the FOOT (NEW) | MJCF right foot assembly is a carbon copy of the left, **not mirrored**: at home pose right foot outboard margin **42.70 mm**, inboard only **6.54 mm** — reversed vs left (5.72/43.13). Symmetric build must mirror the foot too. | MJCF geom transforms | **NEW finding** |

### A2. Foot (Duck print STLs, assembled with MJCF geom transforms; print set is the build authority)

| Quantity | Value | Source / method | vs 1st verif. |
|---|---|---|---|
| Assembled length × height × width | **103.93 × 53.50 × 46.90 mm** | print STLs | agree |
| Sole (PLA) | **92.97 × 27.70 mm** | print STLs | agree exact |
| TPU sole | **101.93 × 40.73 × 8.0 mm** | print STLs | agree |
| foot_top plate | **103.47 × 34.9 mm**, vertical extent 46.0 | print STLs (34.9 is the plate only; 46 is the plate's extent, not foot height) | agree |
| Ankle-to-sole | **38.82 mm** (TPU bottom at foot-Y −38.82) | print STLs | agree (builder's 28.3 wrong) |
| Ankle-to-top | **14.67 mm** | print STLs | agree |
| Ankle offset in foot | **41.90 inboard / 5.00 outboard** (zero pose) | print STLs | agree |
| Tip margin at home (left, mirrored build) | **5.72 outboard / 43.13 inboard** | print STLs + FK | agree (~5.7/~43) |
| Foot forward/back of ankle | **+64.34 fwd / −39.59 back** | print STLs | **NEW** (fills the physics pass's open item; old doc's 38 mm heel was carried, unverified) |
| Source conflict (minor) | MJCF *asset* foot meshes differ slightly from *print* files (assembled 104.82 × 55.90; TPU 102.98 × 41.27). Print set matches the 1st verification exactly; asset set is a coarser/different revision. | both STL sets | **NEW — noted, print wins** |

### A3. Home pose, floor penetration, feet-flat height (full 3D FK, print foot meshes)

| Quantity | Value | Source / method | vs 1st verif. |
|---|---|---|---|
| Left / right ankle z at home (trunk 150) | **24.44 / 26.58 mm** | full 3D FK (builder's planar 28.4 ignores hip roll) | agree |
| Lowest sole point, left / right | **−16.27 / −16.83 mm** (floor penetration ~16–17 mm) | full 3D FK | agree (±0.4) |
| `left_foot` site z | **−10.7 mm** | MJCF site pos | agree |
| Feet-flat trunk height | **164.4–166.8 mm** (164.38 flat-foot reading; 166.27 L / 166.83 R by lowest-point lift) | full 3D FK | corrected from single "~165" to a range |
| "Foot lands exactly on the ground" | **FALSE** in full 3D FK (~16 mm penetration; MuJoCo resolves on contact) | full 3D FK | agree |
| 55 mm-link float | Lowest sole **+20.28 (L) / +19.53 (R)**; ankle 61.00 | full 3D FK | **CORRECTED from ~26 mm** (1st verif. used the planar value, ignoring hip roll). Builder's ~37 mm doubly wrong. D1's core (55 mm is wrong) still stands. |
| Skeleton's own foot (coded 28.3) | Home STL Z min **−4.57 mm** (92 vertices below 0; heel corners); zero-pose Z min −3.07; foot tilt **−2.62°** (keyframe angle sum −0.046 rad). Root cause: the 3 mm neoprene sole is unaccounted — `ankle_to_sole=28.3` is measured to the foot-origin plane (sole top) while the sole hangs 3 mm below it, so even a perfectly flat foot sits 3.07 mm below the floor. | skeleton-home.stl mesh + FK | **CORRECTS fix item 13**: penetration is 4.57 mm max, not ~1.6 mm (1.6 was only the tilt increment over the already-sunk plane) |

### A4. Height stack

| Quantity | Value | Source / method | vs 1st verif. |
|---|---|---|---|
| Head-roll z (trunk origin 150) | **343.85 mm** | MJCF FK | agree |
| Head top (roll + 46) | **389.85 ≈ 390 mm** | MJCF FK | agree |
| Pocket floor (head centre +30, roll-axis reading) | **373.85 mm** | MJCF FK | agree |
| Turret top (roll-axis reading) | **415.15 mm** | MJCF FK (matches home STL Z max 415.15) | agree |
| Turret top (geometric-centre reading: shell 115 tall, roll 46 below crown → centre 11.5 below roll axis) | **403.65 mm** | MJCF FK — this is where the 404–415 range comes from | agree |
| **C1 scan plane** | **403.65 mm** (roll-axis) / **392.15 mm** (geometric) | MJCF FK + C1 datasheet laser height 29.8 mm | **CORRECTED from 398.85/387.35** — the 1st verification used the builder's assumed 25 mm; the datasheet says 29.8 |
| Locked 371 / 360 | **Not achievable** | MJCF FK | agree |
| At feet-flat trunk 166.3: head top / turret top / scan plane | **406.1 / 431.4 / 419.9 mm** (roll-axis) | MJCF FK | **NEW** — add ~16.3 mm to all heights if home must be feet-flat |
| Whole-body CoM (MJCF inertials, 2.107 kg) | **194.0 mm** above floor at home; **210.3 mm** at feet-flat trunk | MJCF inertials | **NEW** — corroborates the physics pass (~193), refutes ~167 |
| Split vs fit-study 350 baseline | ~30 mm legs (hip 150 vs ~120) + ~14–16 mm neck/head-stack | MJCF FK | agree approx. |
| Overrun vs the 371 lock | **+19 mm (head) / +44 mm (turret)** | MJCF FK | agree |

### A5. Slamtec RPLIDAR C1 (datasheet v1.0, Waveshare-hosted Slamtec PDF, 20 pp.)

| Quantity | Value | vs 1st verif. |
|---|---|---|
| Overall size | **55.6 × 55.6 × 41.3 mm** (base 23.1, top 18.2 ref) — Fig 4-1 | VERIFIED |
| Weight | **110 g typical** (spec table) | VERIFIED |
| Range | **0.05–12 m white (70%), 0.05–6 m black (10%)** | VERIFIED |
| Accuracy / resolution / sample rate / scan rate | **±30 mm; 15 mm; 5 kHz; 8–12 Hz (10 typ); 0.72°**; IP54; 40,000 lux; 230 mA typ | VERIFIED |
| **Scan-plane height above base** | **29.8 mm** ("Laser Receiving and Emitting Height", Fig 4-1) | **CORRECTS builder (25 → 29.8)** and the 1st verification's scan-plane heights (+4.8 mm) |
| Mounting (NEW) | **4× M2.5, 43×43 pattern, max 4 mm screw depth** (Fig 4-1 + note 1) | **NEW — needed for the crown pocket** |

### A6. Feetech STS3215 (spec Ed. A/0, 2020-04-10, Core Electronics PDF, 8 pp.)

The drawing's views are **not to a common scale** — pixel measurement finds
X-scale 0.0447 mm/px vs Y-scale 0.0546 mm/px in the top view (~22%
anisotropic), so all scaled values carry ~±1 mm error bars.

| Quantity | Value | Status |
|---|---|---|
| Case 45.23×24.73×35; 32 between bosses; 29 at shaft | dimensioned p.6 (table §6: 45.2×24.7×35; drawing 45.23/24.73) | VERIFIED |
| Output axis 10.11 from output end | scaled ~10.2, cross-checked against the drawing's own dimensioned 12.5 | VERIFIED (scaled) |
| 12.5 dimension | **shaft-to-case-step**, NOT a hole distance — do not confuse | VERIFIED |
| Horn Ø19.95 / 4.5 thick; 4× M3 on Ø14 PCD | dimensioned p.7 (disc 2.5 + Ø9 boss = 4.5 total; centre hole Ø3.2; 25T/Ø5.9 spline) | VERIFIED |
| Back-shaft horn Ø19.95 / Ø14 / 4-M3 / 2.1 disc / 3.1 total / Ø6.05 centre | dimensioned p.7 | VERIFIED |
| Shaft stub 3.4 above top face; back shaft 4.1; total incl. shafts 36.5 | dimensioned p.6 | VERIFIED |
| Mass 55 g; stall 19.5 kg·cm; rated 5.0; gear 1/345 | §6 table (mass 55±1 g) | VERIFIED |
| Top holes 20.7×20.5; bottom 24.45×20.5; both 8.3 from axis | **NOT dimensioned anywhere.** Scaled estimates: top along-length ~20.7–20.9 (consistent with 20.7); across-width method-dependent **17.5–21.7**; shaft-to-near-hole **~8.8** (1st verif. ~7.7, claim 8.3). The spread *is* the error bar. | **UNVERIFIED — needs a physical unit** |
| Mounting holes "M2 self-tapping" | **CONFLICT on the drawing itself**: top face `8-PA2.0 自攻螺丝` (PA2.0 self-tap); bottom face has a `PA3.0X5的自攻螺丝` leader at a bottom hole — possibly Ø3.0 there. Self-tap pilots, not M3 clearance. | **CONFLICT — needs a physical unit** |
| No side holes; shaft 25T OD 5.9; M3×6 horn screw | — | VERIFIED |
| Bosses 1.5 mm each side; horn screw head 1.8 above horn | drawing gives only totals (35 vs 32); head height not on drawing | UNVERIFIED |

### A7. Board patterns (official sources parsed directly)

| Board | Value | Status |
|---|---|---|
| Raspberry Pi 5 | 85×56, 4× D2.7, rect 58×49, holes 3.5 from edges | VERIFIED (drawing RP-008347-DS) |
| 01Studio CanMV K230 | 85.0×56.0, corner R3.0; holes 3.5 from edges → rect **78×49** (bottom dims 3.5+…+29.0 = 81.5; 81.5−3.5 = 78.0); **no diameter callout anywhere**; accessory page confirms **M2.5 screws** (scaled drill ≈2.8–3.0) | Positions VERIFIED; diameter UNVERIFIED |
| Waveshare Bus Servo Adapter (A) 25514 | 42×33, mounting hole D2.5 (wiki spec table) | Dims + dia VERIFIED; rect 37×28 **not dimensioned on the official wiki** — but BerryBase, OpenElab and JW-Tech spec tables all list *"Mounting hole spacing: 37.00 × 28.00 mm"* (convergent secondary sources). Low risk. Two resellers (Botland, Laskakit) list 42×28, self-evidently wrong (42 = board length). |
| Adafruit BNO055 STEMMA QT 4646 | 25.4×20.32, 4× D2.5, rect 20.32×15.24 (holes at (2.54,2.54), (22.86,2.54), (2.54,17.78), (22.86,17.78)) | VERIFIED exactly (Eagle `.brd` parsed) |
| Adafruit MAX98357A 3006 | 17.78×19.05, exactly 2× D2.5 at (2.54,16.51), (15.24,16.51) → 12.70 apart, 2.54 from one edge, nothing on other edges | VERIFIED exactly (Eagle `.brd` parsed) |
| Seeed ReSpeaker Flex XVF3800 core | 70.5×52.2, 4× D3.3 (M3), rect 62.5×44.2, holes 4.0 from edges | VERIFIED exactly (official DXF parsed) |
| MG90S | Body 22.8×12.2×28.5, 13.4 g; TowerPro table A=32.5, B=22.8, C=28.4, D=12.4, E=32.1, F=18.5; A = height incl. shaft boss, **E = tab tip-to-tip** | Body VERIFIED; **tab span is E=32.1, not 32.5** — `.scad` label wrong. Spacing 27.5 / dia D2.2 still GUESS. TowerPro's own page is internally inconsistent by 0.1–0.2 (C=28.4 vs spec 28.5; D=12.4 vs 12.2). |
| INA226 CJMCU-226 | 20×27, 2× D3 ("20mm x 27mm (with 3mm fixed holes)") | Dims + count/dia VERIFIED; positions still GUESS (±1 mm); blue variant 21.2×19.08/D3.25 unconfirmed; other INA226 variants exist at ~20×21 and 18×19.4 |
| IP2326 charger | **FOUR-WAY CONFLICT:** 31×15 (Sigmanortec, Evakw — layout table says "Mounting holes: Board fixing", holes exist, positions not given) vs **31.2×18.1** (AliExpress/YouTube listing) vs **~30×20** (Daraz) vs **32×18×6** (fit-study). Builder's 32×18×5.5 unverified; thickness 5.5 unverified anywhere. Multiple PCB variants exist. | **CONFLICT — needs the physical unit** |
| 18650 holder, DFRobot FIT0538 class | **77.9 × 40.11 × 21.41 mm**, DC 2.1 jack, 15.5 g | **VERIFIED** (DFRobot's own page + RobotShop, Arrow, element14) — corrects the 1st verification, which could not retrieve the page. No-holes remains inference (plain ABS tray in photos). |
| HW-391 BMS | Plan **48×20** verified (manual: "48mm x 20mm x 3mm"); **thickness CONFLICTS: 3 vs 3.4 vs 4** (likely PCB-only vs assembled); fit-study lists 48×20×4. No-holes = inference, consistent. | Plan VERIFIED; thickness CONFLICT |
| CR3520 buck | No "CR3520" fixed-5V buck module exists in search — only unrelated parts (LTC3520 IC, CR3520 adhesive, mains PSU 3520); one result mentions a 3D-printed shell for a "CR3520 buck module" (PD input), proving the module class exists but giving no dims/holes. | **Nothing verifiable exists; 42×24 given-only; hole guess high-risk** |

### A8. Duck trunk shell (NEW conflict — not checked by the 1st verification)

Assembling the Duck trunk shell (`body_front/back/middle_top/middle_bottom/
trunk_top/trunk_bottom`, both STL sets agree exactly) with the MJCF geom
transforms gives **200.0 (X) × 110.0 (Y) × 143.0 (Z)**, spanning X −154…+46,
Y ±55, Z −35.11…+107.89. `panda-dimensions.scad` says "trunk top +21 (Duck:
+21), floor −74" — **wrong as a Duck statement** (Duck shell top is +107.89,
floor −35.11). The panda's 120×110×95 trunk is a redesign and fine as a lock,
but the "(Duck: +21)" attribution is incorrect and must not be used to justify
trunk-shell decisions in Phase C.

### A9. D7 — 6804ZZ seats (NOT confirmed, with evidence against the Ø22 premise)

- In `print/trunk_bottom.stl`, around the hip-yaw axes (raw x=0, y=±35):
  **zero vertices at r<13 mm**; clean stepped rings at **r 13–14 (Ø27,
  3.5 tall)** and **r 16–17 (Ø33, ~5.5–7.3 tall)** at the part's bottom face.
  **No Ø22 (r=11, 608ZZ OD) seat exists there.** The only clean circular
  feature near the yaw axis is a **Ø33 pocket**, closer to a 6804ZZ (32 OD)
  seat than a 608ZZ one, but its function is not established.
- The upstream *asset* STLs (`trunk_bottom.stl`, `trunk_top.stl`, main branch)
  are 104-tri MuJoCo collision meshes with no measurable bore — the printable
  geometry lives in the Onshape document (`.part` files are 379-byte JSON
  Onshape references).
- **Verdict: the "Duck used 608ZZ seats" premise is NOT confirmed.** The
  Phase C flag (rework seats for 6804ZZ) remains reasonable as a precaution;
  the premise behind it is unproven. Phase C must check the Onshape source
  or the Duck print files, not the asset meshes.

---

## B. Physics verdict — does 390 mm work?

Method: old doc's planar statics (torque = Σ m·g·horizontal lever),
re-derived from scratch in Python, cross-checked two ways (above-knee vs
below-knee free body, which must agree). Mass model explicit: assembly-design
budget, feet-flat pose, hip 165 mm; thigh group 0.21 kg ea, shank/foot 0.19 kg
ea, hip yaw/roll servos 0.12 kg ea, trunk 0.589 kg (~195 mm), neck 0.31 kg
(~320 mm), head no lidar 0.235 kg (360 mm). Servos: STS3215-C001, stall 19.5 /
rated 5.0 kg·cm @ 7.4 V (16.5 / 4.0 @ 6.0 V); Kt 7.8 kg·cm/A; rated 0.65 A;
stall 2.5 A; no-load 52 RPM @ 7.4 V.

### B1. CoM is ~193 mm, NOT ~167 mm (both independent routes agree)

- Physics mass model: **193 mm** feet-flat (2.20 kg, no lidar); home pose
  181 mm; with C1 **203 mm**; T-Mini 197 mm.
- MJCF inertials (2.107 kg Duck model): **194.0 mm** at home, **210.3 mm**
  at feet-flat.
- The ~167 mm claim is **refuted**: it would require leg CoM ≈ 60 mm, i.e.
  the old 55 mm links with hip at ~122 mm. With 78.65 mm links and hip at
  150–165 mm, leg CoM alone is ~116 mm and the above-leg mass CoM is
  ~263 mm (98 mm above the hip) — 167 mm is arithmetically impossible under
  the assembly mass budget. Exact CoM is model-dependent (±~10–15 mm); use
  **~185–210 mm** for planning. Consequence: the old doc was optimistic on
  balance too (lower CoM flatters both capture point and tip angles).

### B2. The 25/35/45° poses are not where the robot stands

Symmetric crouch at knee flex φ has hip–ankle vertical = 157.3·cos(φ/2), so
hip height above ground = that + 38.83 mm: 25° → 192 mm, 35° → 189 mm,
45° → 184 mm. But home is 150–160 mm and feet-flat is 165 mm, which
corresponds to **knee flex ≈ 73–78°** (MJCF home keyframe: hip −36.1°, knee
78.4°, ankle −44.9°; FK gives knee 46.3 mm ahead of the hip–ankle line, hip
160.5 mm). The old doc's poses are hypothetical shallow stances. **The
torques at the actual standing pose are roughly double the 35° numbers.**

### B3. Knee torque, single-leg, balanced

Knee lever = L·sin(φ/2), corrected for the thigh mass sitting halfway out the
lever. **The ankle offset does NOT change the knee lever** — it is pure link
geometry. Ankle-to-sole 38.83 mm changes hip-ground height, foot CoP range
and ankle torque, not the knee moment arm. Double support ≈ half these values.

| Pose | 2.20 kg | 2.31 kg (C1) | 2.40 kg | % rated (2.20) | % stall (2.20) |
|---|---|---|---|---|---|
| Crouch 25° | 3.24 | 3.43 | 3.58 | 65% | 17% |
| **Crouch 35°** | **4.51** | **4.77** | **4.98** | **90%** | **23%** |
| Crouch 45° | 5.73 | 6.06 | 6.34 | **115% — OVER rated** | 29% |
| Feet-flat 73.3° | 8.95 | 9.46 | 9.89 | 179% | 46% |
| **Home keyframe 78.4°** | **8.83** | **9.34** | **9.75** | **177%** | **45%** |

Check on the 1st verification: its scaled balanced numbers are **confirmed**
— 3.2×1.43 = 4.58 vs 4.51; 4.0×1.43 = 5.72 vs 5.73 (45° essentially exact).
The scaling was right for the balanced poses; **the problem is the poses,
not the factor.**

### B4. Hip-roll torque, single-leg (trunk free-body model)

τ = M_trunk·(3.5 cm − h_above_roll·sinθ) + 0.40 kg·7.0 cm·cosθ, where M_trunk
is mass above both hip rolls (1.40 kg @2.20; 1.51 @2.31 C1), h_above_roll is
trunk-CoM height above the roll axis (77 mm @2.20; 88 mm @C1), and the second
term is the swing leg's weight acting at the opposite hip joint.

| Pelvis list | 2.20 kg | 2.31 kg (C1) | 2.245 kg (T-Mini) | 2.40 kg | % rated / % stall (2.20) |
|---|---|---|---|---|---|
| 0° level | 7.70 | 8.09 | 7.86 | 8.40 | 154% / 39% |
| 6° | 6.56 | 6.68 | 6.61 | 7.15 | 131% / 34% |
| 10° | 5.79 | 5.74 | 5.77 | 6.31 | 116% / 30% |

- List angle needed to reach rated 5.0 at 2.20 kg: **≈14°** — a large list,
  not a "few degrees".
- **Model note (important):** the old doc's list benefit was overstated ~2×.
  It used h = 160 mm (CoM height above *ground*) as the list lever arm, i.e.
  it treated list as a whole-body lean about the ankle. Pelvis list is
  rotation about the roll axis, so the correct arm is trunk-CoM height
  *above the roll axis*, ~77 mm. A second, cruder model (all supported mass
  lumped at the centreline, old method, corrected inputs) gives level 6.30 /
  6.69 / 7.00 and 10°-list 0.27 — far more optimistic, because it also ignores
  the swing leg hanging at the opposite hip (+2.8 kg·cm). The trunk free-body
  numbers above are the physically grounded ones for the servo.
- **The 1st verification's "C1 ~7.2" is reproduced by *neither* model**
  (centred 6.69, trunk free-body 8.09) — treat it as **unverified**.

### B5. The unbalanced transient — honest recompute

The old 7.7 kg·cm rested on a **stipulated** 3.5 cm CoM excursion
(2.2 kg × 3.5 cm). It is an input, not a derivation, and scaling it ×1.43 to
~11 is **not valid** — the excursion is not a link-derived quantity. In home
geometry the knee offset itself (53 mm) already puts 8.8 kg·cm on the knee
with the CoM balanced. Knee torque vs CoP offset D from the ankle axis
(home pose, 2.20 kg):

| CoP position D (fwd + from ankle) | Knee τ | % stall |
|---|---|---|
| −39.59 mm (heel edge, measured) | ~19.5 | **~100%** |
| −20 mm (mild backward recovery) | 15.55 | 80% |
| 0 (CoP at ankle) | 11.15 | 57% |
| +10.6 mm (balanced home) | 8.82 | 45% |
| +20 mm | 6.75 | 35% |
| +30 mm | 4.55 | 23% |
| +53 mm (CoP under knee) | ~0 | 0% |

- **Derived (not assumed):** the knee offset (53 mm at home) and the
  torques above. **Assumed (labelled):** how far the CoP travels during a
  step/recovery — the foot's fore-aft range is heel −39.59 to toe +64.34 mm
  from the ankle (measured this round, §A2).
- A realistic backward-recovery excursion of 20 mm behind the ankle gives
  **15.6 kg·cm (80% of stall)**; at the heel edge it saturates the servo
  (100% of stall at 7.4 V, over the 16.5 kg·cm stall at 6 V). With a ×1.25
  dynamic factor the −20 mm case reaches **19.4 kg·cm ≈ stall**. The old 7.7
  understated the transient because it implicitly used the 35°-crouch knee
  offset (23.6 mm), not the home offset (53 mm).

### B6. Hip pitch and ankle

- Symmetric crouch 25/35/45°: hip pitch ≈ 0, ankle ≈ 0 (CoM over the
  hip–ankle line) — the old doc's 0.2–0.4 is confirmed for these poses.
- Home pose: hip pitch ≈ 0.0–0.3 (body CoM sits over the hip axis);
  **ankle 2.34 kg·cm** (CoP is 10.6 mm ahead of the ankle axis because the
  forward-swinging thigh/shank masses pull total CoM ahead of the hip) —
  larger than the old 0.2–0.4, but still small.
- Ankle *authority* (max CoP shift): forward 14.4 kg·cm (toe +64.34 mm),
  backward 8.4 kg·cm (heel −39.59 mm). The ankle's real job is correction,
  and its authority is ample fore-aft.

### B7. Balance with the corrected foot

CoM height 193 mm (2.20) / 203 mm (C1). ω₀ = √(g/h) = **7.13 rad/s**
(2.20) / 6.93 (C1); period 0.88/0.91 s; half-period 0.44/0.45 s → natural
cadence ~2.3/2.2 steps/s (planned 1.5–2 is slower than the free-fall rate, so
the policy must actively brake the fall each step).

| Quantity | Value |
|---|---|
| Capture point @ 0.10 m/s | 14.0 mm (14.4 C1) vs toe margin 64.34 mm → **4.6×** |
| Capture point @ 0.20 m/s | 28.1 mm (28.8 C1) vs toe → **2.3×**; vs heel 39.59 mm → **1.4×** |
| Static tip, forward / backward | 18.7° / 11.1° (old: 20°/14°) |
| Static tip, sideways, **two feet** | 30.6° (support −114…+114 mm, CoM at 0; old: 25°) |
| Static tip, sideways, **one foot, CoM over ankle** | **1.5–1.7° outboard** / 12.2° inboard (old: 10°) |

- The old 10° sideways single-support figure is wrong by ~5× outboard — and
  the framing matters more than the number: **with the pelvis level, CoM at
  the centreline is 67 mm inboard of the stance foot's inboard edge, i.e.
  already outside the single-foot support polygon.** Static single support
  is impossible; the robot must dynamically shift its CoM ~67–109 mm
  laterally onto the foot every step. Sideways, any drift > ~4 cm/s in
  single support exceeds the 5.7 mm outboard margin (v = ω₀·5.7 mm). There
  is no static sideways margin at all — stepping is the only defence, and
  the ankle has no roll DOF to help. Fore-aft balance is comfortable
  (2.3–4.6× capture margin); **sideways is the binding balance constraint.**

### B8. Joint speed, current/heat

- Footfall spacing at ±20° swing: **86 mm** (feet-flat leg) / 103 mm
  (35° crouch) → speed at 2 steps/s = **0.17 / 0.21 m/s**. The old doc's
  0.08–0.10 m/s was halved (it treated footfall spacing as stride length);
  at the planned 0.10 m/s only ~±11–12° swing is needed.
- Peak hip swing speed: 20.9 RPM @ 2 steps/s, 15.7 @ 1.5. Knee fold 40°/0.25 s
  = 26.7 RPM. Loaded speed available @7.4 V: hip ~39–47 RPM, knee at home
  torque (8.8) 25 RPM, knee swing ~50 RPM — all inside limits at 7.4 V. At
  6 V the stance knee has only ~16 RPM available (still OK, stance knee
  motion is slow) and swing margins thin out.
- Current (Kt 7.8 kg·cm/A, rated 0.65 A): knee home 1.13 A (**174% rated,
  ~3.0× rated copper heat while in stance**, ~50% duty → ~1.5× average);
  hip roll level 0.99 A (152%, 2.3× heat); knee 35° 0.58 A (89%, under
  rated); ankle home 0.30 A.
- Whole-bus while walking: **~4–6 A typical, 7–9 A peaks** during
  double-support transfer (old: 3–5 A / 8 A — revised up). Inside the 20 A
  BMS and 30 A-class cells. A stalled joint draws 2.5 A; a fall with several
  joints saturated can spike toward the BMS limit briefly.

### B9. Weigh-in gate (C1 vs YDLIDAR T-Mini Plus)

| | Knee 35° | Knee home | Hip roll level | Hip roll 10° | CoM |
|---|---|---|---|---|---|
| 2.20 (no lidar) | 4.51 | 8.83 | 7.70 | 5.79 | 193 mm |
| 2.245 (T-Mini, +45 g) | 4.61 | 9.03* | 7.86 | 5.77 | 197 mm |
| 2.31 (C1, +110 g) | 4.77 | 9.34 | 8.09 | 5.74 | 203 mm |
| 2.40 (creep) | 4.98 | 9.75 | 8.40 | 6.31 | ~205 mm |

*interpolated. The C1's extra 65 g vs the T-Mini costs only **+0.16 kg·cm on
the 35° knee, +0.31 on the home knee, +0.23 on hip roll level** — and
*reduces* hip roll slightly at 10° list (taller trunk CoM → more list
benefit). The knee-35° crosses rated at **total mass 2.41 kg**, so C1 at
2.31 kg does *not* flip it (95% of rated); mass creep to 2.41 does. The gate
as stated (base ≤ 2.29 kg → C1, total ≤ 2.40 kg) is **sound as a mass cap,
but be clear what it guards: the 35°-crouch knee margin only.** Hip roll is
already over rated at 2.20 kg in every pose, and the home knee is already at
177% of rated at 2.20 kg — **no lidar choice fixes those.**

### B10. Height verdict

- **Height itself is not a binding constraint:** 390 mm head / 404–415 mm
  turret is what the MJCF geometry gives; the 371 mm lock is unachievable
  without shortening the 213 mm neck column (~19 mm) and/or standing deeper
  (worse). Shortening the neck would lower CoM ~10 mm and help tip angles
  slightly, but would not fix either torque problem (knee depends on crouch,
  not height; hip roll depends on spacing and trunk CoM above the roll axis).
- **Binding constraint 1 — knee at the real standing pose:** 8.8–9.3 kg·cm
  single-leg (177–187% rated, 45–48% stall). What breaks first if mass creeps
  to 2.40 kg or the gait stands deeper than 35°: a backward recovery at home
  crouch hits stall (19.5 kg·cm at the heel edge, statically; ~19.4 with
  dynamics at only −20 mm excursion). At 6 V (16.5 stall) it saturates sooner.
- **Binding constraint 2 — hip roll:** 7.7 level / 5.8 at 10° list, over rated
  in every realistic single-support pose; ~14° list needed to reach rated.
  Second thermal concern after the knee (sustained ~1.0 A vs 0.65 A rated).
- **Binding constraint 3 — sideways stability:** 5.7 mm outboard margin,
  ~2° tip once over the ankle, CoM 67 mm outside the single-foot polygon at
  level pelvis. No static margin; the gait must catch every step.
- **Overall: the robot works only as a dynamic, transient machine, not as a
  statically-margined one.** The old verdict ("yes, with margin — tightest
  joint hip roll, balanced poses under rated") is overturned on all three
  counts: balanced poses are under rated only at a crouch the robot doesn't
  stand in; hip roll never reaches rated at realistic list; and the old CoM
  (158) and tip angles (10° sideways) were both optimistic. This is consistent
  with the Duck Mini v2 precedent (2.107 kg walks on the same servos) — the
  servos survive these torques transiently with 2–2.2× stall headroom — but
  the design has **no room for mass creep, deep-stance walking, or 6 V
  operation** without policy-level care (shallow stance where possible, fast
  weight transfer, temperature telemetry on knees and hip rolls, and never
  dwelling in single support at home crouch).

---

## C. CAD re-review verdict

Two independent passes (geometry/legs; layout/boards), each with its own mesh
measurements, FK and re-exports. **Both agree: NOT READY TO PRINT.**

### C1. Verified good

- **Skeleton joint core is sound.** Joint positions, link lengths (78.65),
  hip spacing and neck column reproduce the upstream MJCF exactly, as coded
  *and* as exported (zero-pose STL: yaw Y ±35, yaw Z rel. 45.94; pitch
  X −35.06 / Y ±109.15 / Z rel. −0.07; pitch→knee 78.65; knee→ankle 78.65;
  ankle rel. trunk −157.37; neck pitch Z rel. 90). D2 heights from code:
  head top 389.85, turret 415.15 (matches home STL Z max).
- **All STLs watertight, single component** (printable parts); skeleton
  assemblies legitimately 18 components, volumes agreeing to 0.13 mm³ between
  poses (pure re-pose).
- **Re-exports are mesh-equivalent to the shipped STLs** (volumes identical
  to 0.0000 mm³, bboxes identical, watertight). **BUT the 1st verification's
  "byte-identical" claim is REFUTED**: re-exported `link_plate` /
  `roll_to_pitch` / `cross_spacer` differ by 3,112 / 558 / 253 bytes, all in
  cylindrical-hole-wall triangles at rotated tessellation phase (same r=10.5
  circle, different facet start angle); the plate STLs differ only in ASCII
  float formatting (vertex sets identical). Byte-identity is not a stable
  property of this exporter — **mesh comparison is the right check**. The
  shipped STLs faithfully reflect the source; the defects are in the source.
- **Board patterns verified in §A7** (Pi 5, K230 positions, Flex, BNO055,
  MAX98357A exact; Waveshare dims/dia; FIT0538 dims now verified).
- **`trunk_z` variable collision is fixed** (`trunk_h` vs `trunk_origin_z`);
  no other same-name/different-meaning reuse found across the four files.
- **Renders:** ghost shells are visible and their STL bboxes match the render
  — no renderer-hidden-part issue for the ghosts. Roll servos are invisible
  because they sit inside the trunk ghost volume (correct occlusion, verified
  numerically). Armature character (short legs, big flat feet) matches the
  look masters.

### C2. Still blocking print (ranked)

1. **Head/trunk axes swapped** (`panda-dimensions.scad` L147–148, L159–160).
   Fit-study locks head 150 LATERAL × 120 fore-aft, trunk 120 LATERAL × 110
   fore-aft; the code has `head_x=150, head_y=120`, `trunk_x=120,
   trunk_y=110` in a frame where X is forward and Y is lateral (its own
   comment calls X "wide", which is wrong in this frame). Consequences
   measured: 140 mm head plate cannot fit the shell as drawn (shell lateral
   120 → inner 114 < 140, misses by 26 mm; corrected inner 144 fits with
   2 mm/side); 100×110 trunk shelves cannot fit (interior lateral as drawn
   104 < 110, misses by 6 mm; corrected: interior fore-aft 104, lateral 114
   → fits with 2 mm/side both ways); skeleton ghosts rotated 90° in plan.
   Eye lenses (±35 in Y) and the symmetric crown pocket/C1 survive the swap.
   Look ratio as drawn 120/110 = **1.09** (too narrow-headed); corrected
   150/120 = **1.25** vs look-master front ~1.30 (1.33 with ears).
2. **Leg anchoring needs rework, not a tweak.**
   - Link plates cannot bolt to any horn: the 4× M3 holes on the 14 mm PCD
     (r=7, outer edge 8.7) sit entirely inside the 21 mm horn hole (r=10.5)
     — **mesh-measured: min vertex radius 10.500 exactly, zero vertices
     r<10.5, zero triangles in the r 5–9 annulus, 64 triangles per joint are
     the Ø21 wall only** (control: spacer-screw holes *do* exist, min vertex
     r 1.700). The Ø6 centre hole is likewise swallowed. As exported the
     plates have **no bolt holes at all at the joints — just 21 mm clearance
     holes**.
   - Plate gap 30 mm cannot contain the servo (depth 32 between bosses / 35
     over bosses; the across-gap dimension is servo **depth**, not the 24.73
     width the L8–9 comment cites). **AND the sandwich is misplaced in Y
     (NEW, major):** plates sit at ±16.5 about the link origin (the
     joint-axis point, pitch axis Y=109.15), but the servo body spans
     Y −35…0 relative to that point — so the **inboard plate cuts straight
     through the servo body** and the **outboard plate floats 10.5 mm clear
     of the horn tip** (horn face at 0, tip at +4.5). Gap→35 works only if
     the link origin's Y is the servo **body centre** (rel. −17.5) — a
     placement that exists nowhere in the code, and `leg_link` is **never
     instantiated in the robot frame at all** (`skeleton.scad` doesn't place
     it). Likely provenance: ProtoJoint's STS3215 bracket sandwiches across
     the **width** (24.7 mm gap, horn past the open end); the builder carried
     that gap logic into a Duck-style depth sandwich.
   - Cross-spacers: **thigh link — both clash** (spacer −22 inside pitch
     body, −56 inside knee body; only 8.41 mm free between servo ends).
     **Shin link — the −22 spacer is CLEAR** (knee body extends only 10.11
     below the knee axis, ankle body starts at −43.53, leaving a 33.42 mm
     free span); only −56 clashes. The 1st report's blanket claim is true
     for the thigh only. Only **one** Ø8 spacer fits in the thigh link,
     centred z≈−39.3, with **0.41 mm total clearance — practically
     unbuildable**; a Ø6 spacer (or a redesign) is the sane choice. "Same
     plate serves thigh and shin" already breaks on spacer placement.
   - `roll_to_pitch` full redesign: plate (X −25…+25, Y 0…74.15, Z ±1.5)
     and gusset intersect the roll servo body (X −34.95…+0.05, Y 22.6…47.4,
     Z −35.12…+10.11); the Ø21 vertical "horn hole" cannot clear the roll
     horn (disc vertical, YZ plane, Ø19.95, X 0.05…4.5). Roll-horn holes are
     in the wrong plane (roll shaft along X → horn disc in YZ plane, M3
     holes along X; bracket holes are vertical on an XY-plane PCD — only
     the 2 positions at (0,±7) coincide in plan, and even those cannot
     engage). **The roll-horn M3 holes are void too (NEW):** zero triangles
     with centroid in the r 5.3–8.7 annulus around (0,0); min vertex radius
     10.46. Pitch end misses the pitch axis by **35.11 mm in X** (axis at
     X=−35.11; plate reaches only −25; clearance hole at X=0; mounting holes
     at X=±10.25, Y=66.15 — those two holes *do* exist in the mesh, min
     vertex r 1.70, just in the wrong place). A horizontal plate cannot bolt
     to the pitch servo — its horn/top face is vertical (normal ±Y) and the
     upward face is the blank output-end face (24.73×35, no holes); M3
     clearance (3.4) into PA2.0 self-tap pilots is the wrong fastener. **The
     1st report's suggested fix coordinates are wrong:** "move holes to
     −35.11±10.25, Y≈65.85" is geometrically meaningless — the 8.3 mm is
     along the case length (world Z for the pitch servo), not along Y, and
     all four top holes lie in the vertical plane Y=109.15. The pitch end
     needs a vertical cheek/clamp, not repositioned holes in a horizontal
     plate. **Only one handedness exists (NEW, minor):** README says "2
     total (L/R mirror). Print 2" but there is one `roll_to_pitch.stl` and
     no mirror code.
3. **Head-plate ear mounts — definite misfit, not "unclear".**
   - Orientation resolved: TowerPro table A=32.5, B=22.8, C=28.4, D=12.4,
     E=32.1, F=18.5 — the **28.5 mm dimension is the shaft-axis height**
     (C≈28.4), 22.8 the tab-axis length, 12.2 the thickness. Fit-study §5.7
     confirms the intended installation (22.8 vertical, shafts out through
     the side panels). In the pocket that means X needs **28.5**, Y 22.8,
     Z 12.2. The pocket is 23×24.8: Y ✓, **X short by 5.5 mm** (9.5 mm if
     the A=32.5 shaft boss must clear). The ghost `[21, 22.8, 12.2]` has
     X=21 — the "21 mm footprint" is unsourced and wrong; X should be 28.5.
     The servo body overhangs the pocket's inboard edge by 5.5 mm into the
     K230 zone — a **3 mm clash with the K230 board corner** (servo
     X 2..30.5 vs K230 from X=27.5, Y-overlap 77.2..94).
   - Ear bosses are wrong three ways: (i) tab holes run parallel to the
     shaft (X), so bosses must be **horizontal along X**, not vertical;
     (ii) the tabs are at the servo's **base (inboard −X end)**, opposite the
     shaft/horn — the code puts the bosses at the **outer/shaft edge**, the
     wrong side; (iii) only the 27.5 mm Y-spacing is correct (tab span is
     along the vertical 22.8 axis). The `mg90_boss_h=9` comment misplaces
     the tabs at mid-body height; real tabs sit at the base flange.
   - **Both top ear bosses are destroyed by the plate corner M3 holes (NEW,
     blocking):** boss centres (4,103.35)/(136,103.35) sit **1.06 mm** from
     the corner holes (5,103)/(135,103); hole radii sum 1.1+1.7 = 2.8 >
     1.06, so the holes merge; the corner hole breaks through the boss outer
     wall (−0.26 mm; 64° of the boss outer circle lies inside the corner
     hole, verified numerically and in the mesh — top-boss vertices span
     z 0..13 with the corner-hole cut visible). Both upper bosses are
     unusable as drawn. Pocket top walls are also nicked. Bottom bosses are
     intact.
   - K230 itself fits (x0 27.5..112.5, y0 38..94). Minor: the K230 hole
     pattern is symmetric (78×49), so nothing enforces the README's "CSI
     connectors face the eyes" orientation — add an orientation mark. The
     three ghosts use inconsistent Z bases (K230 plate+9, amp plate+7, ears
     plate+3) — cosmetic, but it hid the ear-protrusion error.
4. **BNO055 standoff over the cable channel — confirmed, worse than stated.**
   Standoff (37.86,34.54) (r=3, disc x 34.86..40.86) sits almost entirely
   over the slot (x 35..50, y −45..45): only a **0.14 mm-wide circular
   segment** west of x=35 connects it — area **≈0.16 mm²**. Mesh check: the
   only vertices with x<35 in that disc are the single chord point
   (34.86,34.54). The screw hole (d=2.5, x 36.61..39.11) lies **entirely
   over the void** — a screw through it goes into air. The BNO055 board
   itself overhangs the channel by 5.4 mm in X, so the board ends up
   effectively on 3 standoffs. The other standoff (37.86,49.78) is clear.
   **Fix bound corrected: the 1st verification's "move BNO055 to x ≤ 12" is
   wrong** — at x=12 the rightmost standoff centre is 34.86 and its disc
   still reaches 37.86 (2.86 mm into the slot). Fully clear needs board
   lower-left **x ≤ 9.14**; recommend **x ≤ 8** for ≥1 mm clearance. At x=8
   the board still clears the Pi (4 mm Y-gap) and CR3520 #2. Side note: CAD
   puts the BNO at front-**left** (+X, +Y); the fit-study lock (§3) says
   mid-plate **front-right** corner.
5. **Pi cooler plenum 5.3 mm, not the claimed 15 mm** (both shelf-Z
   conventions give 5.3: spacing 30 − Pi stack 21.7 (6+2+13.7) − 3 upper
   plate). Fit-study §3 requires ≥10 mm ("Keep ≥ 10 mm of clear plenum
   above the cooler fan"). **Fix:** shelf spacing 30→35 mm (≥34.7). Preferred:
   move the **upper shelf to −3** (mid stays −38) — trunk height budget is
   unaffected (shelves internal; trunk stays 95 tall, Z −74..+21): upper
   top becomes 0, leaving 21 mm to the trunk top, Flex/CR3520 ghosts top
   out at +16 — still clear. Alternative (mid to −43) shrinks the
   holder-top-to-mid-shelf gap from 7.59 mm to **2.59 mm**. A Pi-stack-only
   fix cannot work (standoffs 6→3 saves 3 mm → 8.3 mm, still short; cooler
   13.7 and board 2 are fixed). Note: the upper shelf is a solid plate
   directly above the fan — even at 10 mm plenum there is no vent/perforation
   in the shelf itself. Phase C needs the fit-study exhaust path (slots high
   on front/back panels) plus, ideally, perforation of the upper shelf above
   the cooler.
6. **Waveshare homeless (D8)** — see §D (the side-wall recommendation is
   corrected there).
7. **Battery cradle zero clearance (NEW, blocking).** Mesh vertex values show
   inner gaps of exactly 77.9 × 40.11 mm = holder size in both axes. The
   README's "1 mm clearance" is false — 1.5 mm is the wall *thickness*, not
   clearance. The holder will not drop in. Fix: +1 mm per side (pocket
   79.9×42.11). Cradle walls (10 tall) retain only the bottom 10 mm of the
   21.41 mm holders; the retaining strap is unmodelled (README discloses this).
8. **Amp capture lip non-functional (NEW).** Lip top is Z=6 (mesh-verified,
   x 63.11..76.89, y 5..7) while the amp board bottom is Z=7 (plate 3 +
   standoff 4) — a **1 mm gap**; the lip overlaps the board 1 mm in Y but
   never touches it in Z. Fix: lip height 3→4 mm (or standoff 4→3). Amp
   standoff holes are 2.8 mm (hardcoded `m25_clear`) vs 2.5 needed — harmless.
9. **Foot/home-pose corrections (from §A3):** re-derive `home_trunk_z` with
   the corrected ankle-to-sole (38.82) *and* the 3 mm sole thickness
   (feet-flat trunk 164.4–166.8); fix the −2.62° foot tilt; **ankle servo +
   horn intersect the skeleton foot blocks (NEW):** ankle servo + foot are
   **one component** in `skeleton-zero.stl` (vol 144,347.7), ~8,177 mm³
   overlap — the "ankle horn pocket" is a solid cube, not a cut. The Phase D
   foot **must** have a real recess for the ankle servo's lower 10.11 mm +
   horn sweep. (The skeleton foot is a placeholder; this is a placeholder
   defect, but the skeleton cannot be used as a foot-design reference as drawn.)
10. **Servo model fidelity** (needed before the bracket redesign can be
    dimensioned correctly): model the 29 mm step at the output end
    (`sts_dep_shaft` defined but unused; uniform 32-deep box overstates depth
    3 mm over the output-end 10.11 mm); horn centre hole d=6.0 → Ø3.2 (and
    the Ø6.0 through-hole fails on the model's own Ø5.5 screw-head number —
    correct form is a stepped bore: Ø3.2 through + spline recess underneath
    for the 5.9 spline); horn disc 2.5 + Ø9 boss to 4.5 total (not a uniform
    4.5 disc); shaft stub h=3 → 3.4; model the back-shaft horn; wire in or
    delete the unused `sts_top_holes()` / `sts_bot_holes()` and
    `sts3215_envelope()` (the envelope was never used — **no collision
    checking was ever run with it**); delete dead variables (`home_ankle_z`,
    `knee_z_rel`, `ankle_z_rel`, `sts_axis_centred_w`, `neck_column` — the
    README's named D2 variable, but `skeleton.scad` uses `head_yaw_z`
    directly). Minor: `panda-dimensions.scad` L62 comment says case length is
    along the "output-shaft axis direction = Z" — wrong; length is local X,
    the shaft axis is local Z.

### C3. New findings not in the 1st verification (consolidated)

| # | Finding |
|---|---|
| M-N1 | C1 scan-plane height 29.8 mm (not 25) → scan plane 403.65/392.15 (§A5) |
| M-N2 | C1 mounting 4× M2.5, 43×43, max 4 mm screw depth — needed for the crown pocket |
| M-N3 | Duck trunk shell is 200×110×143; "(Duck: +21)" trunk annotation in `panda-dimensions.scad` is wrong (§A8) |
| M-N4 | D3 extends to the foot: MJCF right foot not mirrored (outboard 42.70 / inboard 6.54 reversed) — symmetric build must mirror the foot too (§A1) |
| M-N5 | MJCF asset vs print foot mesh conflict (104.82×55.90 vs 103.93×53.50) — print is the authority (§A2) |
| M-N6 | 55 mm-link float ~20 mm, not ~26 mm (§A3) |
| P-N1 | CoM ~193 mm, not ~167 mm — corroborated by MJCF inertials 194.0 mm (§B1) |
| P-N2 | Home-pose knee 8.83 kg·cm (177% rated) — the real standing pose, not the 35° crouch (§B3) |
| P-N3 | Hip-roll list benefit overstated ~2× in the old doc; ~14° list needed for rated (§B4) |
| P-N4 | Sideways single-support: no static margin; CoM 67 mm outside the single-foot polygon at level pelvis (§B7) |
| P-N5 | Old speed halved — 0.17/0.21 m/s at 2 steps/s, not 0.08–0.10 (§B8) |
| P-N6 | "C1 hip roll ~7.2" irreproducible from any consistent model — unverified (§B4) |
| G-N1 | Leg-link sandwich misplaced in Y (inboard plate through servo body; outboard floats 10.5 mm); `leg_link` never placed in the robot frame (§C2.2) |
| G-N2 | `roll_to_pitch` roll-horn holes void too; only one handedness, no mirror code (§C2.2) |
| G-N3 | Ankle servo + horn intersect the skeleton foot blocks (~8,177 mm³ overlap); Phase D foot needs a real recess (§C2.9) |
| G-N4 | Re-export "byte-identical" claim refuted; mesh-equivalence is the check (§C1) |
| G-N5 | Dead code: `sts3215_envelope()` never used (no collision checking ever run); dead variables incl. `neck_column` (§C2.10) |
| L-N1 | Top ear bosses destroyed by plate corner M3 holes (§C2.3) |
| L-N2 | Battery cradle zero clearance (§C2.7) |
| L-N3 | Amp capture lip 1 mm short in Z, non-functional (§C2.8) |
| L-N4 | FIT0538 "VERIFIED" is correct; the 1st verification wrongly flagged it (§A7) |
| L-N5 | Waveshare 37×28 spacing confirmed via reseller spec tables (§A7) |
| L-N6 | D8 root cause: Pi rotated 90° vs the fit-study lock; **Wago 221 junctions have no home anywhere in CAD**; holders pushed rear vs lock's pushed-front + floor-level rear power strip; BNO055 front-left vs lock's front-right (§D, D8) |
| L-N7 | IP2326 dims conflict is four-way (§A7) |
| L-N8 | v2 renders misframed and unusable as fit evidence (`head-plate-v2.png`, `trunk-lower-shelf-v2.png` crop the parts mostly out of frame). `trunk-upper-shelf-v2.png` usable; `trunk-mid-shelf.png` visibly shows the BNO055 ghost overhanging the channel slot — visual confirmation of §C2.4. Re-render with a correct camera before using renders as fit evidence. |
| L-N9 | Mid-shelf comment "shelf leaves 5 mm clear at the +X edge" for the Pi USB overhang is wrong — the +X edge *is* the 15 mm channel slot; the +3.9 mm USB/Ethernet overhang hangs over the void. Harmless, but misleading. |
| L-N10 | INA226 upper-shelf standoff at (−35,50.9) sits 1.1 mm from the shelf edge (boss r3 → 53.9 vs edge 55); the INA board's top edge is 1 mm from the shelf edge. Tight — check on print. |
| L-N11 | Cradle walls (10 tall) retain only the bottom 10 mm of the 21.41 mm holders; retaining strap unmodelled (§C2.7) |
| L-N12 | Look masters (front/angle/back viewed): head shell ≈1.25–1.3× trunk width with big round ears at the top corners and a very short neck — consistent with the corrected 150/120 = 1.25 ratio and with the ear servos belonging at the head's top corners. No *plate-level* look defect beyond the swap; the long bare neck column is a D2 geometry issue. The back master confirms the charge port on the back of the head (Phase B item). |

### C4. Non-blocking / Phase C integration items (must not be lost)

- **TinyF pocket vs front cable channel — CONFIRMED, with a caveat.** Pocket
  36×17×14 blocks the channel's central 36 mm of its 90 mm Y-length, leaving
  **two side passages of 27 mm each**. Over/under is not an alternative: the
  inter-shelf gap is 27 mm and the 17 mm pocket leaves only ~5 mm above/below
  — the ~13 mm bundle fits neither. The bundle must S-jog ~18 mm+ sideways
  through a 27 mm passage — real, designed routing, not a blocker. **Caveat:**
  no TinyF pocket geometry exists in any `.scad` (only `tinyf_slot_w/h` in
  the dimensions file) — this is a Phase C design constraint, not a Phase A
  geometry defect; the 1st verification's wording overstates it as if placed.
- **Neck gap — CONFIRMED 69 mm axis-to-top; refined to 33.9 mm of unsupported
  span** (neck-pitch body hangs to Z = 90−35.12 = 54.88). Phase C must bridge
  33.9 mm with a neck-base housing that carries the floating neck-pitch servo
  (45.23 long, 35 deep) while keeping the 14 mm cable channel clear. Note the
  fit-study §5.3 "servo 30 hangs to 54 mm" is a stale pre-MJCF stack figure —
  in the MJCF geometry servo 30 sits entirely above the trunk, so there is no
  servo-30-vs-Pi clash in the CAD geometry and Phase C should not design to
  the 54 mm figure.
- **D7 — UNVERIFIED** (see §A9). Phase C must check the Onshape source or the
  Duck print files.
- **Neck channel (14 mm) vs wire count — 19 is right, 14 mm holds it with no
  margin.** The code plan's "15 wires + Flex FPC" is pre-lidar and stale; the
  mic-lidar study §5.2 reconciles it exactly (15 = servo 3 + K230 4 + speaker
  2 + charge 2 + ears 4; +4 lidar = **19 wires + 1 ribbon**). By area the
  14 mm channel (154 mm²) holds 19×28 AWG (~21.5 mm²) + FPC (~6 mm²) at ~18%
  fill — but the FPC is ~12 mm wide flat, so FPC + wire bundle side-by-side
  needs ~13–14 mm across: **zero margin**, and the FPC needs its S-loop
  across the yaw axis. It does **not** hold 19+FPC+4 I2S. Also note: no Phase
  A part actually implements the 14 mm neck channel — it is a keep-out /
  reservation (the trunk shelves' 15 mm slot feeds it).
- **Doc drift — CONFIRMED.** Code plan Phase 3 says "15 wires + Flex FPC";
  mic-lidar study §5.2 says 19 wires + 1 ribbon. The builder followed the mic
  study — align the code plan.
- **Docs to fix:** remove/correct the D8 option-(a) note (cooler top ≈ −13.3,
  not −23; a shelf AT the cooler top would have 0 mm clearance, not 7 mm);
  downgrade the README IP2326 "VERIFIED (32 x 18 x 5.5)" line (keep the
  FIT0538 "VERIFIED" line — it is correct); fix the stale trunk shelf headers
  (mid "Pi 5 + Waveshare adapter + BNO055 (all VERIFIED)", lower "holders +
  HW-391 + IP2326", upper "PLACEHOLDERS") and the inner `mid_shelf()` comment
  claiming the Waveshare "lives on the upper shelf", which directly contradicts
  the D8 note below it; correct the README's "15 mm air above" (plenum is
  5.3 mm); correct `mg90_tab_span` 32.5 → 32.1; correct the "(Duck: +21)"
  trunk annotation; correct the "1 mm clearance" cradle claim.
- **Lower shelf + skeleton STLs were not re-exported this round** (1st round
  re-exported `link_plate` only; this round covered `link_plate`,
  `roll_to_pitch`, `cross_spacer`, head plate, mid shelf, upper shelf — all
  mesh-equivalent). Re-export the lower shelf and both skeletons in the next
  round.
- **Speaker (31×28 class), IM73D122 mic modules ×4, rocker switch, SS-10 foot
  switches, C1 lidar, 6804ZZ bearings** have no home in Phase A (all deferred
  to B/C/D, as disclosed) — they must stay on an explicit list so none is
  silently dropped. The **Wago 221 junctions have no home anywhere** (new).

---

## D. Decisions — RECOMMENDED, awaiting the user's confirm

None of these is confirmed by the user yet. Each is a recommendation with its
reasons; the user says yes or corrects it.

### D2 — Height: RECOMMEND ACCEPT ~390 mm

- Verified: head top **389.85 mm**, turret top **404–415 mm** (403.65
  geometric-centre reading / 415.15 roll-axis reading), scan plane
  **403.65 / 392.15 mm**. At feet-flat trunk: head **406.1**, turret
  **431.4**, scan plane **419.9 mm**. Locked 371/360 is not achievable.
- Why accept: height itself is **not** a binding constraint (§B10).
  Shortening the neck column (~19 mm) would lower CoM ~10 mm and help tip
  angles slightly, but would not fix either torque problem (knee depends on
  crouch, not height; hip roll depends on spacing and trunk CoM above the
  roll axis) — and it re-works the neck servos and the head plate's cable
  run, and moves away from the locked look. Standing at max crouch is worse
  (knee at its 90° limit, bad gait margin, higher torques).
- Note for the user: the heights depend on what "home" means — 390/415 at
  trunk-origin 150 mm, 406/431 if home must be feet-flat (trunk ~165 mm).

### D6 — Amp location: RECOMMEND TRUNK (fit-study lock)

- **Attribution corrected:** the head-plate placement was the main agent's
  brief suggestion, **not** the user's instruction (REVIEW-phase-a.md §3,
  corrected 2026-11-30 ~23:30). The fit-study is explicit (§5.7): *"The
  MAX98357A amp does **not** go in the head: it moves to the trunk mezzanine
  (§3), next to the Pi whose I2S pins drive it, and a single 2-core speaker
  lead runs up the neck. Short I2S, dumb speaker wires across the joint —
  the right way round."*
- Engineering: I2S BCLK runs up to ~3 MHz (48 kHz/32-bit stereo). 213 mm of
  unshielded jumper, bundled with the servo bus, UART and power, flexing
  through the neck yaw/pitch/roll joints, is a crosstalk/ringing risk with no
  error correction — audible pops. The trunk run is ~30–50 mm from the Pi
  GPIO pins. Neck crowding: 19 wires + FPC already fills the 14 mm channel
  with zero margin; a head amp adds 4 more conductors (BCLK/LRCLK/DIN/GND)
  → 23 wires + ribbon, which the channel does **not** hold. A trunk amp
  instead sends the 2-wire speaker pair, already counted in the 19. Head
  weight/space: the head has a ≤250 g budget and the amp + I2S loom + strain
  relief sit at the top of a 213 mm neck. A 2-wire analog class-D speaker
  output (~3 W, low impedance) is robust over 213 mm on twisted pair —
  standard practice. Service: trunk amp is reachable when the trunk splits;
  head amp needs head disassembly.
- If the user insists on the head: require twisted/shielded I2S, 16 kHz mono
  (BCLK 512 kHz) to cut edge rates, and a bench pop-test through full neck
  motion before committing.
- Consequence for the CAD: the head plate's amp standoffs + capture lip come
  off (the lip is non-functional as drawn anyway, §C2.8); the amp moves to
  the trunk mezzanine — see D8, whose fix restores that mezzanine.

### D8 — Waveshare home: RECOMMENDATION CORRECTED — rotate the Pi 90°, restore the fit-study rear-strip mezzanine

- **The parent's earlier recommendation (vertical mount on the trunk side
  wall) is NOT viable as stated — corrected here on engineering grounds.**
  Trunk interior after the axis swap is 114 lateral (Y ±57) × 104 fore-aft
  (X ±52) × 89 tall. Free inter-shelf heights are 29 / 27 / 23 mm — a
  **33 mm-tall vertical board fits in none of them**, so any vertical wall
  mount crosses ≥1 shelf level and needs a shelf-edge notch. The hip-roll
  servos occupy X −17.45..+17.55, Y out to ±47.4, Z −35.12..+10.11; a
  side-wall board (6 mm standoffs + board + servo plugs ≈ 15–18 mm proud of
  the wall at y=57, inner face y≈39–42) overlaps the roll servo in Y
  wherever X/Z overlap. The X-bands clear of the servo are only 34.55 /
  34.45 mm wide — the board's 42 mm side fits in neither; its 33 mm side
  fits the rear band with 1.55 mm spare, but then its 42 mm vertical span
  crosses two shelf levels (two notches) or the low band (clash with the
  battery cradle). Screw access would be horizontal, reachable only with the
  trunk split open (already required). Cable routing is the one good part
  (Pi USB is a short run from the mid shelf).
- **The clean fix (recommended):** the fit-study lock (§3) already homes the
  Waveshare: *"Power mezzanine (rear strip, Pi level): Bus Servo Adapter
  (42 × 33), INA226, buck, MAX98357A — combined footprint ≈ a 100 × 40 mm
  zone; the rear strip offers 114 × 48."* The CAD's root cause for D8 is that
  the **Pi is rotated 90° from the lock**: CAD runs the Pi's 85 mm dimension
  fore-aft (X −45..40), eating the whole mid shelf; the lock runs 85 lateral
  × 56 fore-aft at the front, leaving a 44-deep rear strip. **Rotating the Pi
  to the lock orientation restores the mezzanine with no notches and no servo
  conflict.** Packing is tight (naive row 42+27+25+18 = 112 vs 110 lateral,
  ~2 mm over) — resolvable by keeping the INA226 on the upper shelf as CAD
  already does (42+25+18 = 85). Consequence: the BNO055 loses its mid-plate
  corner; its viable refuge is the upper shelf front strip, rotated
  (20.32 deep × 25.4 wide fits the X 25.5..50 × Y −26..26 free zone).
  This also restores the D6 trunk-amp home in the same mezzanine.
- **Fallback (if the Pi is not rotated):** a **rear-wall** vertical Waveshare
  (42 Y × 33 Z, e.g. Y +8..+50, Z −41..−8) is feasible with exactly **one
  notch** in the mid shelf's rear edge and no servo conflict — but the rear
  wall is getting crowded (BMS 48×20 + IP2326 32×18 + USB-C slot + Wagos,
  which currently have no home anywhere in CAD). Bracket spec if any wall
  mount is chosen: a printed wall plate with 4× M2.5 bosses on the 37×28
  rect, board ~6 mm off the wall, plus a cable-tie point for the servo loom.
  No bracket exists in Phase A — correctly, while D8 is undecided.
- Option (a) (4th half-shelf at Z=−23) is **dead as stated** (cooler top is
  −13.3, not −23; a plate at −23 would intersect the cooler; a shelf AT the
  cooler top would have 0 mm clearance, not 7 mm). Option (c) (move Flex to
  the mid shelf) does not fit beside the Pi (70.5 wide vs 27 mm bands).
- **Do not print bosses for the Waveshare anywhere until D8 is decided.**

### Head yaw: RECOMMEND KEEP (14 STS3215)

- Keep the left-right head servo. Face tracking without it means the whole
  body shuffling to look at things; navigation alone does not need it, but
  looking is what it is for. Dropping it saves one 55 g servo from a head
  budget that is already over (345 g vs 250 g) — 345−55 = 290 g is still
  over, so dropping it does not fix the budget. The neck code should still
  be written so the yaw servo is one line to remove.
- **Honest flag:** head yaw was **not** independently re-verified in this
  round (no pass was tasked with it); this recommendation rests on the
  earlier reasoning, not on a fresh check.

---

## E. Bench measurements still needed from the user (before any printing)

Measure centre-to-centre hole distances in mm, plus hole diameter, with
calipers/ruler on the physical units. Nothing in this list can be settled by
more web searching.

| # | Unit | What to measure | Why / what it blocks |
|---|---|---|---|
| 1 | **CR3520 buck** | Overall dims (42×24 given-only — confirm); **do the mounting holes exist at all, and if so their positions + diameter** | Highest-risk guess in the CAD. Many modules of this class have NO holes. The mid/upper-shelf bosses are wrong if it has none. **Do not print bosses until measured.** |
| 2 | **IP2326 charger** | Which variant (dims: 31×15 vs 31.2×18.1 vs ~30×20 vs 32×18); thickness; hole positions + diameter ("Board fixing" confirms holes exist on at least one variant) | Four-way dims conflict; Phase C rear-wall mount cannot be drawn without it. |
| 3 | **MG90S ear servos (×2)** | Mounting-hole spacing (27.5 guess) + diameter (2.2 guess); confirm C/D (28.4/12.4 vs 28.5/12.2) | Ear bosses are wrong three ways already (§C2.3); the spacing guess is provisional. Clones vary by a few tenths of a mm. |
| 4 | **INA226 (CJMCU-226)** | Hole positions (±1 mm photo-guess: ~3.1 from each short end, ~20.8 apart — confirm); confirm it is the 20×27 variant, not the blue 21.2×19.08 / D3.25 variant | Bosses are the riskiest printed geometry after the CR3520 ones — consider slotting or omitting until measured. |
| 5 | **K230 board** | Mounting-hole diameter (D3.0 guess; M2.5 screws confirmed) | Low risk (head-plate standoff holes are hardcoded 2.8 mm; an M2.5 screw passes either way), but confirm while the board is out. |
| 6 | **STS3215 servos** | Top hole rect (20.7×20.5 claimed) and bottom hole rect (24.45×20.5 claimed); distance from shaft axis to near holes (three-way spread: 7.7 / 8.3 / 8.8); bottom-face screw size (PA2.0 vs PA3.0X5 — the drawing contradicts itself); boss split (1.5/1.5 assumed); horn-screw head height (1.8 assumed) | The bracket redesign cannot be dimensioned correctly without these; the Feetech drawing does not dimension any of them and its views are not to a common scale (±1 mm error bars). |
| 7 | **C1 lidar** | **Weight** — he weighed it 2026-11-27 and said "quite heavy" but never gave the number (spec 110 g) | Feeds the head budget (345 g vs 250 g) and the weigh-in gate. Also confirm the 4× M2.5 / 43×43 mounting pattern is present on his unit. |
| 8 | **Whole robot (weigh-in)** | Total mass and **CoM height** (balance-rod check) once assembled | Physics CoM is model-dependent (181–210 mm); the torque margins in §B scale directly with mass. The 2.29 kg gate needs the real number. |
| 9 | **Waveshare adapter** | Hole rect 37×28 (reseller-confirmed, not on the official wiki) | Low priority — convergent secondary sources agree; confirm while the board is out. |
| 10 | **HW-391 BMS** | Thickness (3 vs 3.4 vs 4 mm conflict) | Phase C rear-wall mount; minor. |

---

## F. Remaining unknowns — every uncertainty, explicitly listed

1. **Dynamic torques:** no MuJoCo/policy run was done in any pass; the ×1.25
   dynamic factor in §B5 is an assumption. Real peaks need a simulation on
   the corrected model (and note: the sim policy was trained on the crooked
   right leg — right hip-pitch→knee 86.92 mm diagonal, §A1).
2. **Servo temperature rise in °C:** no thermal-resistance data for the
   STS3215 in this mounting; only the I²R heating ratios can be stated
   (knee ~3× rated copper heat in stance, hip roll ~2.3×; §B8).
3. **Actual list angle the policy will use** — whether it lists ~14° or
   relies on dynamic falling; this sets the real hip-roll operating point
   between 5.8 and 7.7 kg·cm (§B4).
4. **Neck/head servo torques** — not computed in detail (estimated small,
   ~0.5–1 kg·cm for head pitch with C1 at ~390 mm).
5. **D7 premise** — "Duck used 608ZZ seats" is NOT confirmed; the print file
   shows a Ø33 pocket near the yaw axis (closer to 6804ZZ), the asset files
   show no bore at all (collision meshes). Check the Onshape source or the
   Duck print files in Phase C (§A9).
6. **MJCF asset vs print foot revision conflict** (104.82×55.90 vs
   103.93×53.50) — print set taken as the authority; the asset set may be a
   different revision (§A2).
7. **Exact CoM** — ±10–15 mm, model-dependent (physics mass model 181–193 mm
   vs MJCF inertials 194–210 mm); needs the real weigh-in (§B1, §E.8).
8. **6 V operation margins** — at 6 V the stance knee has only ~16 RPM
   available and the stall drops to 16.5 kg·cm, so the heel-edge recovery
   saturates sooner (§B5, §B8). The design assumes 7.4 V.
9. **K230 hole rect** — verified by the measurement pass from the size
   drawing, but the layout pass could not re-confirm it (drawing not
   text-readable in its search). Minor; the measurement pass's reading
   (3.5+…+29.0 = 81.5; 81.5−3.5 = 78.0) stands.
10. **Lower shelf + skeleton STLs not re-exported this round** (§C4).
11. **Head-yaw recommendation not independently re-verified this round**
    (§D).
12. **C1 weight** — spec 110 g; his own weighing (2026-11-27) never gave the
    number (§E.7).
13. **01Studio image boot failure** (pre-existing open item, not CAD): the
    01Studio CanMV v1.8 image fails at SPL with `k230_mmc_init fail: -2` on
    two cards while Kendryte's own image boots; cause unproven. Revisit
    before the firmware freeze.
14. **Waveshare 37×28 rect** — reseller-confirmed, not officially dimensioned
    (§A7, §E.9).

---

## G. Consolidated fix list (1st verification §11 + this round's verdicts)

Blocking (must be fixed before printing anything):

| # | Fix | 2nd-round verdict |
|---|---|---|
| 1 | `panda-dimensions.scad` — swap head/trunk axes (head 120/150, trunk 110/120); re-check dependents | CONFIRMED by both CAD passes + measurement (fit-study re-read) |
| 2 | `leg-brackets.scad` — plate gap 30 → ~35; correct the L8–9 comment; spacers 30 → 35 | CONFIRMED real but **INSUFFICIENT as written** — also needs the sandwich centred on the servo body centre (Y rel. −17.5), and `leg_link` placed in the robot frame (G-N1) |
| 3 | `leg-brackets.scad` — remove the 21 mm horn holes (6 mm shaft hole instead); horn outside the plate, bolted to the plate face, as the Duck does; model the back-shaft horn | CONFIRMED real (mesh proof; back horn missing from code) |
| 4 | `leg-brackets.scad` — cross-spacers: both Ø8 pass through solid servo bodies; redesign | CONFIRMED for thigh; **REFINED**: shin −22 is clear; only one Ø8 fits in the thigh (0.41 mm clearance — use Ø6 or redesign); layouts must differ per link |
| 5 | `leg-brackets.scad` — `roll_to_pitch` redesign: (i) plate/gusset intersect roll servo; (ii) roll-horn holes in wrong plane; (iii) pitch end misses pitch axis by 35.11 mm in X; (iv) horizontal plate cannot bolt to pitch servo | CONFIRMED real (C/D/E re-measured) **plus** void roll-horn holes (G-N2) **and the suggested fix coordinates are wrong** — needs a vertical cheek/clamp, not moved holes in a horizontal plate; add the mirror |
| 6 | `trunk-mount-plate.scad` — BNO055 standoff clash | CONFIRMED, worse (screw hole over void, ~0.16 mm² attachment). **Fix bound corrected: move BNO055 to x ≤ 8, not ≤ 12** |
| 7 | `trunk-mount-plate.scad` — Pi cooler plenum 5.3 mm, not 15 mm; fit-study requires ≥10 mm | CONFIRMED. Fix: spacing 30→35 (upper shelf to −3 preferred); correct README "15 mm" |
| 8 | `trunk-mount-plate.scad` — D8 option (a) note wrong (cooler top ≈ −13.3) | CONFIRMED wrong; remove/correct; pursue the lock's rear-strip mezzanine (Pi rotated 90°) or a notched rear-wall mount — **not side-wall as stated** |
| 9 | `panda-dimensions.scad` — `mg90_tab_span` 32.5 → 32.1 | CONFIRMED (E=32.1) |
| 10 | `trunk-mount-plate.scad` — do not print CR3520 bosses until the unit is measured; same caution for INA226 (±1 mm) and MG90S ear bosses | CONFIRMED |
| 11 | `README.md` — downgrade two "VERIFIED" lines (IP2326, FIT0538) | IP2326 **CONFIRMED** must be downgraded. FIT0538 **REFUTED** — the line is correct, keep it |
| 12 | Correct foot/ankle numbers everywhere: ankle-to-sole 28.3 → **38.82**; foot width 34.9 → **46.9** assembled; foot height 46 → **53.5**; tip margin ~17.5 → **~5.7 outboard / ~43 inboard**; 55 mm-link float ~37 → **~20**; `home_trunk_z` 150 → **~164–167 if home must be feet-flat** | CONFIRMED present-and-wrong in code; corrected values now verified by the measurement pass |
| 13 | Home-pose foot tilt | CONFIRMED, with correction: tilt 2.62°, floor penetration **4.57 mm max** (skeleton foot), not ~1.6 mm; root cause is the unaccounted 3 mm sole. Full-3D MJCF penetration ~16–17 mm (§A3). |
| 14 | `sts3215.scad` — model fidelity (29 mm step; horn bore/boss profile; 3.4 stub; back-shaft horn; wire in or delete unused hole functions) | CONFIRMED on all five sub-items, **plus** the unused `sts3215_envelope()` (G-N5) |
| 15 | `panda-dimensions.scad` — mark servo mounting-hole rects provisional (top 20.7×20.5 / bottom 24.45×20.5 / 8.3 from axis not on the drawing; bottom-face screw size ambiguous PA2.0 vs PA3.0X5) | Measurement pass: scaled estimates spread (top across-width 17.5–21.7; shaft-to-near-hole ~8.8 vs claim 8.3 vs 1st verif. ~7.7) — **needs a physical unit** (§E.6) |
| 16 | `head-mount-plate.scad` — ear pockets: resolve MG90S orientation before Phase B | CONFIRMED and **escalated**: orientation resolved (28.5 X / 22.8 Y / 12.2 Z); pocket 5.5 mm short in X; bosses wrong side and orientation; top bosses destroyed (L-N1). **Full ear-mount redesign.** |
| 17 | `trunk-mount-plate.scad` — fix stale header comments | CONFIRMED (all three shelf headers + inner mid-shelf Waveshare comment) |
| 18 | D1 torque numbers — correct the scaled values (3.2 → 4.58, 91.5%; 4.0 → 5.72 OVER rated; 7.7 → ~11 is **not** a derived scaling) | **Superseded by the full re-run (§B):** 35° 4.51 (90%), 45° 5.73 (115% OVER); honest transient recomputed (§B5); the real standing pose is 8.83 (177%). The 1st verification's scaled balanced numbers are confirmed; the poses were the problem. |

New blocking items from this round (see §C3 for detail): G-N1 (sandwich
Y-misplacement), G-N2 (void roll-horn holes + no mirror), G-N3 (ankle servo
intersects foot blocks), L-N1 (top ear bosses destroyed), L-N2 (battery cradle
zero clearance), L-N3 (amp capture lip non-functional). Plus D8's corrected
recommendation (§D).

Phase C integration notes (not Phase A fails, must not be lost): TinyF
side-passage routing (two ~27 mm passages; over/under impossible); the 33.9 mm
neck-base bridge (keeping the 14 mm channel clear); D7 seat confirmation from
Onshape/print files; Wago 221 homes (none exist yet); BNO055 corner
(front-right per lock); upper-shelf venting above the cooler; K230 orientation
mark; doc drift (code plan "15 wires" → 19); "(Duck: +21)" annotation wrong;
D3 foot mirroring (mirror the foot, not just the link Y positions).

---

## H. Method & sources

- **Measurement pass:** MJCF fetched fresh from `apirrone/Open_Duck_Playground`
  commit `1842c8f4` (`playground/open_duck_mini_v2/xmls/open_duck_mini_v2.xml`,
  `scene_flat_terrain_backlash.xml`); foot/trunk STLs from both the Playground
  assets and the `apirrone/Open_Duck_Mini` v2-branch print files; FK by own
  Python script (MuJoCo convention); STLs by own binary-STL parser; Feetech
  PDF (Core Electronics copy) and Slamtec C1 datasheet v1.0 read as rendered
  pages; Pi 5 drawing, 01Studio K230 size drawing, Adafruit Eagle `.brd`
  files, Seeed Flex DXF, Waveshare wiki, TowerPro page, DFRobot product page
  all fetched and parsed directly. Work in `/tmp/panda-verify/`; no workspace
  files modified.
- **Physics pass:** old doc's planar statics re-derived from scratch in Python
  (scripts in `/tmp/panda_physics_rerun.py`, `/tmp/panda_physics_fix.py`); two
  bugs in the agent's own first script run caught by cross-checking the knee
  torque two ways and fixed; corrected values reported. Mass model from the
  assembly-design budget (§3). No project files modified.
- **CAD pass A (geometry/legs):** own Python mesh parser, own FK code,
  re-exports with the project OpenSCAD AppImage (scratch `/tmp/meshcheck.py`,
  `/tmp/fkcheck.py`; re-exports in `/tmp/reexp/`). No files modified.
- **CAD pass B (layout/boards):** own mesh measurements and source checks;
  re-exports to `/tmp/reexport/` only. No files modified.
- **What was NOT re-verified this round:** MuJoCo simulation (no simulator
  run in any pass — MJCF numbers come from FK recomputation); D7's premise
  (see §A9); dynamic torques and servo temperatures (§F); head yaw (§D);
  lower shelf + skeleton STL re-exports (§C4); the 1st verification's §3b/§5/§7
  claims about brackets, STL manifoldness and layout were out of scope for the
  measurement pass (they were re-checked by the two CAD passes instead).

**Bottom line for the user:** the skeleton core and the height are sound, the
390 mm height works, but Phase A is not printable — the leg anchoring needs a
redesign (not a tweak), the ear mounts need a redesign, the trunk layout needs
three fixes, and the physics says the robot will live at 177% of rated knee
torque in its standing pose with no sideways static margin. That is the Duck
precedent working as designed, not a reason to stop — but it is a reason to
keep the mass down, keep 7.4 V, and let the policy (not the hardware) carry
the balance. No more surprises are known at this point; the unknowns that
remain are listed in §F, and the bench measurements in §E are the only things
standing between this checklist and a fix pass.
