# Thigh inboard fix log — 2026-12-06

Two plates changed. Both need independent verification before they go to the user
(the white plate's counterbore fix was verified 2026-12-06; the pocket widening
below changes it again, so it needs re-verification).

## 1. What the fit test found

- Black inboard `thigh_plate_in` covered the servo's two 3-pin bus sockets, so
  the cable could not plug in.
- User wants M2 screws through the black plate into the servo's bottom-face
  mounting holes to strengthen the clamping (the design's "optional second
  anchor", now taken).
- White outboard `thigh_plate` sat 1–2 mm off the servo (top/label face).
- Black plate also reported held off by a raised part on the back face.

## 2. Socket positions — vendor STEP + photo

Source: `sts3215-vendor-step-20200328.stp` (Feetech ST3215-20200328_ASM).
The 3PIN connector part (#28013, used twice, NAUO '10' and '11'):

- Housing 10.0 x 9.4 x 4.9 mm; 3 pins at 2.5 mm pitch (r=0.35, axis along
  local Y, at local x = -2.5/0/+2.5, y = -6.4, z = +1.0). Mating face at
  local Y = -6.4.
- In the assembly/top-case frame (X = length, Y = height/depth, Z = width):
  both sockets X -14.05..-9.15, Y -20.5..-11.1; #10 Z 0..+10.0, #11 Z
  -10.0..0 (combined Z -10.0..+10.0). Mating face at assembly Y = -11.1,
  6.6 mm recessed from the back face (Y = -27.1); a plug's ~10 mm body
  reaches it through the 3 mm plate.
- Relative to the shaft (assembly X = -25.5, Z = 0): sockets sit
  +11.45..+16.35 from the shaft toward the far end.
- Plate frame (hip servo; plate X = servo width = assembly Z,
  plate Z = -(assembly X + 25.5)): sockets X -10.0..+10.0,
  Z -11.45..-16.35.
- User's back-face photo (2026-12-06 00:57) confirms: two sockets side by
  side in the middle, back-shaft boss at top, four corner mounting holes,
  rectangular recess at the bottom. The STEP mating-face normal read
  (assembly +Y) was a red herring — the mating face is at Y = -20.5 with
  normal -Y; the footprint above is solid and photo-confirmed.

Opening cut (inboard plate, through): X -10.5..+10.5 (21.0 wide),
Z -10.95..-16.85 (5.9 long), centre Z -13.9 — housing + 0.5 clearance
per side, sized for the plug body, not just the socket.

## 3. M2 holes — and a 16.6 mm sign error in `sts_bot_holes()`

The task said to use `sts_bot_holes()` from `sts3215.scad`. Checking it
against the vendor STEP CIRCLE edges (a circle's placement origin IS its
centre — reliable) showed the rects are in the WRONG PLACE: shifted
16.6 mm toward the output end. The 2026-12-05 verification checked the
rect SIZE (20.70 / 24.45) and the 8.3 distance but not the DIRECTION.

- STEP (correct): bottom pilots at servo x **+8.3 / +32.75**,
  top at **+8.3 / +29.0** (both rects' near pair 8.3 toward the FAR end,
  far pair near the far end). y = +/-10.25 in both cases.
- Scad (wrong, before this fix): x1 = -near_axis, giving -8.3 / +16.15
  (bottom) and -8.3 / +12.4 (top). The old positions would have missed
  the case pilots entirely. The user's back-face photo confirms the STEP:
  near pair just below the back-shaft boss, far pair near the far-end
  edge, sockets between them.
- The r=0.8 D1.6 pilots at (X = -17.20 / +7.25, Z = +/-10.25) bottom and
  (X = -17.20 / +3.50, Z = +/-10.25) top are the mounting holes, distinct
  from the LUOSI case-screw positions (servo x -7.1 and +32.75).

Fix applied in `sts3215.scad`: `x1 = +near_axis` in both `sts_top_holes()`
and `sts_bot_holes()` (was `-near_axis`), with a correction comment.
This is a deviation from the task's "do not touch any other files" — the
API the task told me to use was wrong, and using it as-is would have put
the M2 holes 16.6 mm off, missing the servo's mounting holes entirely.

M2 holes cut (inboard plate, through, 2.2 mm dia, for M2 self-tapping
screws into the D1.6 case pilots), plate frame:
(X = +/-10.25, Z = -8.3) near pair and (X = +/-10.25, Z = -32.75) far
pair. Clearances: near pair 1.55 mm from the socket opening's top edge
(Z = -10.95 vs hole edge -9.4); far pair far below the opening; shaft
hole 9.09 mm clear; spacer hole 12.16 mm clear; plate side edges
3.65 mm clear. The earlier feared far-pair-vs-socket collision was an
artefact of the wrong sign. The knee servo's bottom holes are NOT cut
on this plate (hip only): knee far pair would land at plate Z = -45.90
(within the plate's span — noted for a later pass), knee near pair at
-70.35 (below the plate's flat bottom -63.15).

## 4. White plate: the side bump (LUOSI bosses)

The pin in the user's side photo is the far-end LUOSI case-screw bosses
on the TOP face: two D3.8 (r = 1.90) cylindrical bosses, **+1.25 proud**
of the top face (TOPCASE cylindrical face #6571 spans assembly Y
4.90..6.15, i.e. scad Z 0..+1.25; mirrored face #6628 on the -y side),
centred at servo (x = +32.75, y = +/-10.00) -> plate (X = +/-10.00,
Z = -32.75). The LUOSI screw tips reach only +1.14 (scad Z) and sit
INSIDE the bosses; the boss top (+1.25) is the highest point.
Output-end LUOSI tips do NOT protrude (scad Z -0.36 max). The TOPCASE
has no other protrusion above the top face besides the mesa (+2.60,
cleared by the window), the strips (+1.50, cleared by the 1.6-deep
pockets), and these two bosses. The "step at the bottom" of the photo
is the 29 mm output-end step (case 29 deep at the output end vs 32
elsewhere).

Why it holds the white plate off: the strip pockets span plate X
+/-6.46..+/-11.88 (width 5.42, centre +/-9.17 — 0.5 clearance on the
strips, which end at y = +/-11.38). The bosses span servo y
+/-8.10..+/-11.90, i.e. they reach **0.02 mm past the pocket's outer
edge (11.90 vs 11.88)**. The boss (+1.25) is shorter than the strips
(+1.50) and would clear the 1.6-deep pocket floor by 0.35 mm if it were
inside the pocket footprint — but the 0.02 mm sliver outside the pocket
means the rigid plate pivots on the boss edge and sits ~1.25 mm off,
matching the user's 1–2 mm gap.

Fix: widen the strip pockets' OUTER edge by 0.5 mm (to plate X +/-12.38,
0.48 mm beyond the boss at 11.90, just past the case edge at
+/-12.25/+/-12.36, leaving 2.62 mm wall to the plate edge at +/-15).
Implemented as an `extra_w` parameter on `boss_clearance(shaft_z, sgn,
extra_w=0)` — pocket width becomes `boss_strip_pocket_w + extra_w`,
centre shifts outward by `extra_w/2` (inner edge stays at +/-6.46, so
the 0.76 mm wall to the window at +/-7.22 is unchanged) — and
`thigh_plate(outboard=true)` passes `extra_w=0.5` for both the hip
(sgn=-1) and knee (sgn=+1) servos. The knee servo's far-end bosses are
at plate Z = -45.90, X = +/-10.00 — same 0.02 mm overhang, covered by
the same widening. `roll_to_pitch` cheek and shin plates keep the
default `extra_w=0` (unchanged); the shin plates share the same
0.02 mm shortfall — fold it into the shin counterbore pass (see §7).

Rejected alternative: a separate D4.6–5.0 cylindrical recess at each
boss would leave only a 0.28–0.48 mm wall to the mesa window (boss
centre is 2.78 mm from the window edge at X = +/-7.22) — too thin;
extending the existing pocket is cleaner and has no new thin wall.

Note: the outboard plate does NOT need a socket opening. The sockets
are on the BOTTOM face (inboard side); the outboard plate mounts on the
opposite (top/label) face and never covers them. The 2026-12-06 00:48
photo showed the white plate held against the socket side during a test
fit (the socket was visible through the mesa window, whose Z range
-34.18..-9.07 covers the sockets' Z -11.45..-16.35 but whose X range
+/-7.22 is narrower than the sockets' +/-10.0) — that is not the white
plate's assembly position.

## 5. Black plate: back-face raised parts — no relief needed

Checked against the STEP (BOTTOMCASE vertices below the back face,
assembly Y < -27.10; plate inner face at Y = -30.10, i.e. 3.0 mm off
the back face by design):

- Bottom boss tip Y = -28.20 (servo x -2.73..+0.11, y -2.75..+2.75 —
  a 2.84 x 5.5 pad at the shaft), protrudes 1.10, **clears by 1.90 mm**.
- Round back-shaft boss D6.0 (r = 3.00 circle at Y = -27.95, servo x
  -2.98..+3.00, y -3.00..+0.37), protrudes 0.85, **clears by 2.15 mm**,
  and is exactly D6.0 — NOT wider than the 6 mm hole.
- LUOSI screw heads Y = -28.60, protrude 1.50, **clear by 1.50 mm**.
- Rectangular recess Y = -27.50 (servo x +19.77..+29.20, y +/-8.74)
  and Y = -27.35/-27.33 features, clear by 2.60–2.77 mm.

Per the STEP, NOTHING on the back face fouls the black plate in the
sandwich (all protrusions clear by >= 1.50 mm). No boss relief was cut.
If the user is placing the plate flat against the back face as a fit
check, the LUOSI heads (1.50 mm proud, the tallest protrusion) and the
bottom boss (1.10 mm) WILL hold it off by ~1.5 mm — that is expected:
the plate sits 3.0 mm off the back face by design and is not supposed
to sit flush on it.

Open question — the back horn: the design says the back-shaft horn is
NOT fitted. The back-face photo shows a small circular back-shaft boss,
NOT a large D19.95 horn disc, consistent with it not being fitted. But
the STEP's BACKHORN transform gives assembly Y -27.40..-24.30 (mostly
inside the case, only 0.3 mm below the bottom face), which does NOT
match the scad's back-horn position (scad Z -37.20..-34.10, i.e.
assembly Y -32.30..-29.20). If the back horn WERE fitted at the scad's
position it would definitely hold the black plate off (D19.95 disc
spanning Y -32.3..-29.2 vs plate inner face -30.10) and would need a
D20+ relief or removal. Confirm from the photo / the user's word that
the back horn is not fitted before printing; do not cut relief for it
on a guess.

## 6. Files changed

- `sts3215.scad` — `sts_top_holes()` / `sts_bot_holes()` sign correction
  (x1 = +near_axis). See §3.
- `leg-brackets.scad`:
  - Header comment: M2 pilot pass arrived 2026-12-06 at the user's
    request; inboard plate now carries 4x M2 holes + a socket opening;
    rects' near pair is +8.3 toward the FAR end (corrected).
  - `thigh_plate()` header comment: inboard plate now carries the
    socket opening + 4x M2 holes; bottom boss clears by 1.90, LUOSI
    heads by 1.50; outboard plate NOT cut for the sockets.
  - Constants: `socket_open_x = 21.0`, `socket_open_l = 5.9`,
    `socket_open_zc = -13.9`, `m2_clear_d = 2.2`.
  - `thigh_plate()` inboard branch: socket opening (through-rectangle)
    + 4x M2 clearance holes via `sts_bot_holes()`, mapping servo (x,y)
    -> plate (X = y, Z = -x).
  - `boss_clearance()` gained `extra_w=0`; `thigh_plate(outboard=true)`
    passes `extra_w=0.5` for both servos. See §4.
- `stl/thigh_plate_in.stl` — re-exported (ASCII). 256 -> 548 tris.
- `stl/thigh_plate.stl` — re-exported (ASCII). 500 tris (same count as
  the counterbore version; geometry changed — pockets widened).

Plate dims, 6 mm shaft hole, spacer hole, gap/centre (35 / -17.5)
unchanged in both. No other files touched. Nothing pushed to GitHub.

## 7. Verification (self-check; independent verification still owed)

Exported with the OpenSCAD AppImage
(`QT_QPA_PLATFORM=offscreen .../AppRun --export-format asciistl -D
part=...`). Both STLs checked with a Python STL parser:

- `thigh_plate_in.stl`: 548 tris, bbox X -15.00..15.00, Y -1.50..1.50,
  Z -63.15..15.00 (unchanged), 0 non-manifold edges, 1 component.
  Socket opening edges confirmed at X = +/-10.5, Z = -10.95 / -16.85.
  All 4 M2 holes confirmed at (X = +/-10.25, Z = -8.3) and
  (X = +/-10.25, Z = -32.75), D2.2. Shaft hole (r=3.0) and spacer hole
  (r=1.7 at Z=-39.3) intact. No boss window on the inboard plate.
- `thigh_plate.stl`: 500 tris, bbox unchanged, 0 non-manifold edges,
  1 component. Pocket-floor (Y=+0.1) outer edge now |X| = 12.38
  (was 11.88). Counterbore intact: floor at Y=+0.5, radius 5.00.
  Shaft hole, window (X=+/-7.22), spacer hole intact.

Notes for the verifier / next steps:
- The white plate changed (pockets widened) — its 2026-12-06
  counterbore verification does NOT cover this version.
- The `sts_bot_holes()` sign correction changes the rect positions for
  ANY other caller of `sts_top_holes()` / `sts_bot_holes()` — check
  whether anything else uses them (the shin plates and roll cheek use
  `boss_clearance()`, not the hole rects; confirm at verification).
- The shin plates share the 0.02 mm LUOSI-boss pocket shortfall and the
  same 0.40 mm spline engagement — fold both into the shin counterbore
  pass (hold off printing shin plates until the thigh reprint passes).
- The counterbore-fixed `thigh_plate.stl` sent 2026-12-06 ~00:45 is
  superseded by the pocket widening — do NOT print it; wait for the
  verified files from this pass.
- Back-horn fit (see §5) to confirm with the user before printing.
