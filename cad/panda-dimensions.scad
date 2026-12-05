// panda-dimensions.scad
// Master dimensions for the legged panda robot CAD.
// ALL dimensions in mm. Robot frame: origin at floor centre, X forward,
// Y left, Z up (same handedness as the Open Duck Mini v2 MJCF).
//
// SOURCES (see README.md for the full audit trail):
//   [STS]  Feetech STS3215 datasheet via Core Electronics / PartsPlan,
//          cross-checked against ProtoJoint's model from Feetech outline
//          drawings. VERIFIED 2026-11-30.
//   [MJCF] Open Duck Mini v2 MJCF (apirrone/Open_Duck_Playground, main),
//          joint positions computed from body poses + quats, and
//          cross-checked against the home keyframe (foot lands on the
//          ground) and the print STLs (assembly frame). VERIFIED 2026-11-30.
//   [STL]  Open Duck Mini v2 print STLs (v2 branch), bounding boxes and
//          hole-cluster measurement. VERIFIED 2026-11-30.
//   [LOCK] Design locks from fit-study / mic-lidar study / code plan
//          (see summary). Locked by the user; do not change silently.
//   [BRD]  Board mounting-hole patterns verified against official
//          datasheets / vendor Eagle CAD by research subagent, 2026-11-30.
//
// FLAGGED DISCREPANCIES (do not silently resolve):
//   D1: Link lengths. [MJCF] thigh = shin = 78.65 mm joint-to-joint.
//       The panda physics doc says 55/55 mm. The 55 mm figure is WRONG:
//       with 55 mm links the home keyframe (base z=150, knee 1.368 rad)
//       leaves the foot floating ~20 mm in the air; with 78.65 mm the
//       foot lands on the ground (ankle-to-sole 38.82 mm). Torque numbers:
//       see README D1 for the §B full re-run (35° knee 4.51, 45° 5.73
//       OVER rated, home knee 8.83, hip roll level 7.70 / 10°-list 5.79,
//       CoM ~193 mm). The 1st verification's x1.43/x0.78 scaling is
//       superseded for the poses (the poses were the problem); the
//       7.7 -> ~11 transient scaling is NOT valid (§B5).
//   D2: Total height. With [MJCF] legs + neck, home-pose total is
//       ~390 mm (head top) / ~415 mm (lidar turret top). The locked
//       ~371 mm is NOT achievable without shortening the neck column
//       or standing at max crouch (knee at its 90 deg limit). The
//       skeleton below is built at the verified geometry; total height
//       is a DERIVED number, flagged for the user's decision.
//   D3: Right-leg MJCF anomaly. The upstream MJCF puts the right knee /
//       ankle ~37 mm inboard of the right hip-pitch axis while the left
//       leg is vertical. Treated as a mirroring artifact; the panda
//       legs are built SYMMETRIC (left geometry mirrored). The anomaly
//       extends to the FOOT: the MJCF right foot is a carbon copy of the
//       left, NOT mirrored (right outboard margin 42.70 / inboard 6.54,
//       reversed vs left 5.72 / 43.13) -- a symmetric build must mirror
//       the foot too, not just the link Y positions.
//   D4: Foot size. [STL] assembled foot is 103.93 long (X) x 46.90 wide
//       (Y) x 53.50 tall (Z); sole 92.97 x 27.70, TPU sole 101.93 x 40.73
//       x 8.0, foot_top plate 103.47 x 34.9 (34.9 is the plate only, NOT
//       the foot width). NOT the physics doc's 95 x 55. Sideways
//       single-foot tip margin is 5.72 outboard / 43.13 inboard, not
//       ~17.5 mm. Gait / physics check needs a re-run.
//   D5: Head size. Fit study locks head ~150 wide; the mic/lidar study
//       models the shell as a 104 x 96 x 100 ellipsoid. The K230 board
//       (85 wide) + ear servos need the 150 shell; the mic-port
//       DIRECTIONS from the study are kept, re-projected onto the
//       120 (X, fore-aft) x 150 (Y, lateral) x 115 shell in the head
//       model. (Code frame: X forward, Y lateral; the study's head
//       frame was +X right, +Y forward, so mic directions are
//       converted study (x,y) -> code (y,-x).)

// ------------------------------------------------------------------
// Global
// ------------------------------------------------------------------
wall_t = 3;            // printed shell wall thickness
insert_d = 4.2;        // clearance hole for M3x5x5 heat-set insert boss OD 4.2
insert_boss_d = 6.5;   // boss outer diameter around an M3 insert
m3_clear = 3.4;        // M3 clearance hole
m2_clear = 2.2;        // M2 clearance hole
m25_clear = 2.8;       // M2.5 clearance hole
layer_h = 0.2;         // print layer height (for reference)

// ------------------------------------------------------------------
// STS3215-C001 servo  [STS] VERIFIED
// ------------------------------------------------------------------
sts_len = 45.23;       // case length (along local X; the output-shaft
                       // axis is local Z, NOT along the length)
sts_wid = 24.73;       // case width  (across, X of servo)
sts_dep = 35.70;       // case depth over the label MESA on top (+2.60)
                       // + bottom boss (1.10) [VERIFIED 2026-12-05,
                       // vendor STEP: top main face y 4.90, mesa y 7.50,
                       // large bottom face y -25.60, small bottom
                       // protrusion lowest y -28.20; total 35.70.
                       // The Feetech drawing's 35 is 0.70 short.]
sts_dep_body = 32.0;   // case depth between the two bosses
sts_dep_shaft = 29.0;  // case depth around the output shaft
// TOP-FACE TOPOGRAPHY [VERIFIED 2026-12-05, vendor STEP, shaft-relative]:
//   main top face (spline area) = reference (Z 0 in the servo model).
//   side strips stand +1.50; label mesa stands +2.60. The drawing's
//   1.5 matches the side strips ONLY. Bracket plates (3 mm, inner face
//   on Z 0) foul the mesa by up to 2.60 unless pocketed/windowed
//   (leg-brackets.scad, redesign 2026-12-05).
sts_boss_mesa_near = 9.57;   // mesa near edge, from shaft axis (along case)
sts_boss_mesa_far  = 33.67;  // mesa far edge, from shaft axis
sts_boss_mesa_w    = 13.44;  // mesa width across the case
sts_boss_strip_near = 6.23;  // strips near edge, from shaft axis
sts_boss_strip_far  = 34.16; // strips far edge, from shaft axis
sts_boss_strip_y0   = 6.96;  // strip inner edge (from case centreline)
sts_boss_strip_y1   = 11.38; // strip outer edge (from case centreline)
sts_boss_clear = 0.5;        // clearance added around mesa/strips for
                             // the bracket window / strip pockets
sts_axis_from_output_end = 10.11; // output axis from the output end of the case
sts_mass = 55;         // grams
sts_stall_kgcm = 19.5;
sts_rated_kgcm = 5.0;
sts_gear = 345;        // gear ratio 1/345
// horn: 25-tooth spline, OD 5.9
sts_horn_d = 19.95;
sts_horn_t = 4.5;
sts_horn_holes_d = 3.0;      // 4x M3 holes on a 14 mm circle
sts_horn_holes_pcd = 14.0;
sts_horn_screw = "M3x6";     // head stands 1.8 mm above horn face
sts_horn_screw_head_h = 1.8;
// top-face mounting holes: 4x M2 self-tapping, rectangle 20.7 (along case) x 20.5
//   [VERIFIED 2026-12-05 against Feetech's own vendor STEP
//   (ST3215-20200328-to-customer.stp, file
//   sts3215-vendor-step-20200328.stp): the mounting holes are the
//   D1.6 self-tap PILOTS at (-17.20, +/-10.25) and (+3.50, +/-10.25)
//   in the top-case frame; rect 20.70 x 20.50, near pair 8.30 from
//   the shaft axis. The D2.0 holes at the case ends (-32.60, +/-9.35
//   and +7.25, +/-10.00) are the CASE-SCREW clearances, NOT mounting
//   holes -- do not use them as bracket holes.]
sts_top_holes_l = 20.7;
sts_top_holes_w = 20.5;
sts_top_holes_near_axis = 8.3; // pair nearer the output shaft is 8.3 from its axis
                       // [VERIFIED -- vendor STEP, see above]
// bottom-face mounting holes: 4x M2, rectangle 24.45 x 20.5
//   [VERIFIED 2026-12-05, same vendor STEP: D1.6 pilots at
//   (-17.20, +/-10.25) and (+7.25, +/-10.25) in the bottom-case
//   frame; rect 24.45 x 20.50, near pair 8.30 from the shaft axis.
//   The bottom case ALSO carries D1.6 pilots at (-32.60, +/-9.35)
//   and (+7.25, +/-10.00) -- those are the case-screw pilots, NOT
//   mounting holes.]
//   Screw size: the drawing says PA2.0 (top) vs PA3.0X5 (bottom).
//   The user directed 2026-12-05 to trust the drawing (bottom =
//   PA3.0x5) over his own eyeball readings (~1 mm, first said 2 mm,
//   set aside as unreliable, no calipers). NOTE: the vendor STEP
//   shows M2 case-screw holes (D2.0 clearance top, D1.6 pilot
//   bottom), which conflicts with the drawing's 3 mm -- UNRESOLVED,
//   but it does not affect the bracket (which screws into the
//   mounting holes, not the case screws). Revisit in a later pass.
sts_bot_holes_l = 24.45;
sts_bot_holes_w = 20.5;
sts_bot_holes_near_axis = 8.3; // [VERIFIED -- vendor STEP, see above]
// two 3-pin bus sockets in the bottom face (power/data daisy chain)
// NO side mounting holes on the STS3215.

// ------------------------------------------------------------------
// MG90S ear servo (TowerPro) -- body VERIFIED (official product page
// + datasheet drawing); mounting-hole spacing/diameter are GUESSES
// (convergent secondary figures, clones vary -- measure the units).
// ------------------------------------------------------------------
mg90_len = 22.8;   // body length [VERIFIED]
mg90_wid = 12.2;   // body width  [VERIFIED]
mg90_dep = 28.5;   // body depth  [VERIFIED] (35.5 overall incl. horn)
mg90_mass = 13.4;  // grams [VERIFIED]
mg90_tab_span = 32.1; // mounting-ear tip-to-tip = TowerPro dimension E [VERIFIED]
// (32.5 is dimension A, height incl. shaft boss -- NOT the tab span)
mg90_hole_spacing = 27.5; // centre-to-centre [GUESS - 27.0/27.5/27.8 seen]
mg90_hole_d = 2.2;        // clearance [GUESS - 2.0-2.2 seen, M2 screws]

// ------------------------------------------------------------------
// Skeleton -- joint positions, ZERO pose, relative to trunk origin
// (trunk origin = hip-roll height). [MJCF] VERIFIED.
// Legs are symmetric; left side is the reference, right mirrored.
// ------------------------------------------------------------------
hip_yaw_y = 35;        // hip yaw/roll axes at Y = +/-35 (70 mm apart)
hip_yaw_x = -19;       // yaw axis 19 mm behind trunk origin
hip_yaw_z = 45.94;     // yaw axis 45.94 above trunk origin
hip_roll_x = 0.05;
hip_roll_z = -0.07;    // roll axis essentially at trunk origin height
hip_pitch_x = -35.06;  // pitch axis 35.06 behind, 74.15 outboard of roll axis
hip_pitch_y = 109.15;  // pitch/knee/ankle axes at Y = +/-109.15 (218 apart)
hip_pitch_z = -0.07;
link_thigh = 78.65;    // hip pitch -> knee  [MJCF] (physics doc 55 is WRONG, D1)
link_shin  = 78.65;    // knee -> ankle      [MJCF]
ankle_to_sole = 38.82; // ankle axis to sole bottom, print STLs [STL].
                       // (Was 28.3: measured to the foot-origin plane /
                       // sole TOP, ignoring the 3 mm sole below it.)
// zero-pose (legs straight down) heights relative to trunk origin:
sole_z_rel = -(link_thigh + link_shin + ankle_to_sole); // -196.12
// home pose (Duck home keyframe: hip pitch -0.63, knee 1.368, ankle -0.784):
//   Duck keyframe trunk height 150 leaves the sole ~16 mm BELOW the floor
//   in full 3D FK (lowest sole point -16.27/-16.83). Feet-flat trunk height
//   is 164.4-166.8 (full 3D FK, checklist A3); 165 is used here, which puts
//   the skeleton's own lowest sole point ~0.1 mm below the floor (its
//   planar FK gives the same ~165). The -2.62 deg foot tilt (keyframe angle
//   sum -0.046 rad) is NOT corrected here -- see skeleton.scad.
home_trunk_z = 163.62; // trunk origin (hip roll) height above floor, home pose
                       // (flat placeholder foot; re-derived 2026-12-03 -- see skeleton.scad)
// neck -- [MJCF] VERIFIED (relative to trunk origin, zero pose):
neck_pitch_x = 1;  neck_pitch_y = 19.15; neck_pitch_z = 90;    // servo 30
head_pitch_x = 1;  head_pitch_y = 19.15; head_pitch_z = 156;   // servo 31
head_yaw_x = 1;    head_yaw_y = 0.1;    head_yaw_z = 213;      // servo 32
head_roll_x = 41.95; head_roll_y = 0.1; head_roll_z = 193.85;  // servo 33
// NOTE: head roll sits 19.15 BELOW head yaw and 40.95 FORWARD of it.
// The neck column (trunk origin -> head yaw) is 213 mm. This is the
// dimension that makes the ~371 mm total unachievable (D2). It is NOT a
// named variable: the value lives in head_yaw_z above, which is the
// single place a neck-shortening decision changes it.

// joint ranges (rad, from MJCF):
// hip yaw +/-0.524, hip roll +/-0.436, hip pitch -1.222..0.524 (left),
// knee +/-1.571, ankle +/-1.571, neck pitch -0.349..1.134,
// head pitch +/-0.785, head yaw +/-2.793, head roll +/-0.524.

// ------------------------------------------------------------------
// Trunk  [LOCK] 110 fore-aft (X) x 120 lateral (Y) x 95 tall (Z)
// (Code frame X forward / Y lateral: the lock is 120 LATERAL, so the
// code reads trunk_x=110, trunk_y=120. Do NOT "fix" this back to 120/110.)
// Trunk origin at hip-roll height; trunk top +21, floor -74.
// (Panda redesign lock -- NOT the Duck: the Duck shell is 200 x 110 x 143,
// top +107.89, floor -35.11. The old "(Duck: +21)" annotation was wrong.)
// ------------------------------------------------------------------
trunk_x = 110;
trunk_y = 120;
trunk_h = 95;
trunk_top_rel = 21;    // trunk top above trunk origin
trunk_bot_rel = trunk_top_rel - trunk_h; // -74
trunk_back_rounded = true; // back is rounded (approved 2026-11-17)

// ------------------------------------------------------------------
// Head shell  [LOCK] 150 lateral (Y) x 120 fore-aft (X) x 115 tall (Z)
// (Code frame X forward / Y lateral: the lock is 150 LATERAL, so the
// code reads head_x=120, head_y=150. Do NOT "fix" this back to 150/120.)
// Head centre = head-roll axis (joint 33). Head slimmer front-to-back
// by slimming the BACK only; 70 mm stereo eye baseline kept.
// ------------------------------------------------------------------
head_x = 120;
head_y = 150;
head_z = 115;
head_roll_above_crown = 46; // roll joint 46 below crown, 69 above chin
// (parametric: moving this trades total height vs yaw/pocket clearance, D2)
eye_baseline = 70;      // stereo eye baseline, lenses at Y = +/-35
eye_lens_d = 20;        // GC2093 lens barrel approx
eye_patch_w = 34;       // black eye patch width (look master, approx)
eye_patch_h = 52;       // black eye patch height (look master, approx)

// ------------------------------------------------------------------
// Crown lidar pocket  [LOCK] C1 in a sunk crown pocket.
// Pocket floor at head z +30 (head centre = head-roll axis).
// ------------------------------------------------------------------
c1_w = 55.6; c1_d = 55.6; c1_h = 41.3;   // RPLIDAR C1 body [LOCK]
c1_mass = 110;                            // spec grams (his weighing: "quite heavy", figure outstanding)
crown_pocket_floor_rel = 30;              // above head centre
crown_pocket_d = 62;                      // pocket bore (C1 55.6 + 3.2 clearance each side)
crown_pocket_wall = 3;
// scan plane 29.8 mm above the C1 base ("Laser Receiving and Emitting
// Height", C1 datasheet Fig 4-1 -- NOT 25 as previously assumed):
c1_scan_above_base = 29.8;
// DERIVED (home pose): pocket floor z, scan plane z, turret top z.
// (computed in skeleton.scad / head-shell files, not hard-coded here)

// ------------------------------------------------------------------
// Mic ports -- front tetra [LOCK]. Directions from the mic/lidar study;
// re-projected onto the 120 (X) x 150 (Y) x 115 shell in the head model (D5).
// Study coordinates (study head frame: +X right, +Y forward, 104x96x100
// ellipsoid model):
//   M1 (-35,+27,+24) M2 (+35,+27,+24) M3 (0,-42,+23) M4 (+24,+36,-23)
// Converted to the code frame (X forward, Y left): (x,y) -> (y,-x).
// Each port is a 3 mm shell hole.
// ------------------------------------------------------------------
mic_port_d = 3;
mic_dir = [
  [ 27, 35, 24],   // M1 above left eye patch
  [ 27,-35, 24],   // M2 above right eye patch
  [-42,  0, 23],   // M3 rear-top centre
  [ 36,-24,-23],   // M4 low right cheek
];
mic_m4_fallback_dir = [-38, 0, -25]; // rear-low, if bench tests clip

// ------------------------------------------------------------------
// TinyF forward ranger  [LOCK] inside trunk, behind 20x10 slot in
// tummy front panel, module <=5 mm behind the panel.
// ------------------------------------------------------------------
tinyf_slot_w = 20;
tinyf_slot_h = 10;
tinyf_behind_panel = 5; // max

// ------------------------------------------------------------------
// Neck channel  [LOCK] 19 wires + 1 Flex FPC ribbon; bundle ~12-14 mm.
// ------------------------------------------------------------------
neck_channel_d = 14;

// ------------------------------------------------------------------
// Bearings  [LOCK] 3x 6804ZZ (20x32x7). NOTE: the "Duck used 608ZZ
// seats" premise is NOT confirmed (§A9) -- no Ø22 seat exists in the
// print file; the only clean feature is a Ø33 pocket (closer to
// 6804ZZ). Check the Onshape source / Duck print files in Phase C.
// The panda needs 6804ZZ (32 mm OD); seat geometry is Phase C work.
// ------------------------------------------------------------------
brg_6804_id = 20; brg_6804_od = 32; brg_6804_w = 7;

// ------------------------------------------------------------------
// Foot  [STL] assembled 103.93 long (X) x 46.90 wide (Y) x 53.50 tall (Z).
// (physics doc 95x55 is WRONG, D4; the old 103.5 x 34.9 was the foot_top
// PLATE only, not the assembled foot.) Sole (PLA) 92.97 x 27.70; TPU sole
// 101.93 x 40.73 x 8.0; foot_top plate 103.47 x 34.9, vertical extent 46.0.
// Ankle-to-sole 38.82, ankle-to-top 14.67. Ankle offset in the foot:
// 41.90 inboard / 5.00 outboard (zero pose); foot +64.34 fwd / -39.59
// back of the ankle. Tip margin at home (mirrored build): 5.72 outboard /
// 43.13 inboard. Sole = soft grippy sheet, 3 mm neoprene recommended,
// user sources it. NOTE: the MJCF asset foot meshes differ slightly
// (104.82 x 55.90); the PRINT set is the build authority.
// ------------------------------------------------------------------
foot_l = 103.93;
foot_w = 46.90;
foot_sole_l = 92.97;
foot_sole_w = 27.70;
foot_tpu_l = 101.93;
foot_tpu_w = 40.73;
foot_tpu_h = 8.0;
foot_top_l = 103.47;
foot_top_w = 34.9;
foot_h = 53.5; // assembled foot height [STL]
foot_heel = 39.59; // ankle to heel (foot extends +64.34 fwd of the ankle)

// ------------------------------------------------------------------
// Board mounting holes  [BRD] VERIFIED 2026-11-30 unless flagged.
// Origin = board lower-left corner, x along long edge, y along short.
// ------------------------------------------------------------------
// Raspberry Pi 5 -- VERIFIED (official drawing RP-008347-DS).
pi5_x = 85; pi5_y = 56;
pi5_hole_d = 2.7;             // M2.5 screws
pi5_hole_rect_x = 58; pi5_hole_rect_y = 49;
pi5_hole_xy = [[3.5,3.5],[61.5,3.5],[3.5,52.5],[61.5,52.5]];
pi5_cooler_x = 63.5; pi5_cooler_y = 42.5; pi5_cooler_h = 13.7; // above board top
pi5_cooler_pin_xy = [[3.5,9.5],[61.5,46.5]]; // 2x D3 push-pin holes
// 01Studio CanMV K230 -- positions VERIFIED (01Studio wiki size drawing);
// hole DIAMETER VERIFIED 2026-12-05 on the physical board (D3.0, M2.5
// screws); hole spacing 78x49 CONFIRMED matching the CAD the same day.
// Board outline MEASURED 88x55 (not the drawing's 85x56) -- harmless,
// the head plate is 140 wide. NOTE: with the 88 outline the hole
// insets are 3.5 (left/bottom) vs 6.5 (right) / 2.5 (top); the 78x49
// SPACING is the verified figure, the insets follow from the outline.
// Do NOT use the Pi 5's 58x49 pattern.
k230_x = 88; k230_y = 55; k230_h = 15;
k230_hole_d = 3.0;            // [VERIFIED 2026-12-05, physical board]
k230_hole_rect_x = 78; k230_hole_rect_y = 49;
k230_hole_xy = [[3.5,3.5],[81.5,3.5],[3.5,52.5],[81.5,52.5]];
// Waveshare Bus Servo Adapter (A) SKU 25514 -- VERIFIED (Waveshare docs).
waveshare_x = 42; waveshare_y = 33;
waveshare_hole_d = 2.5;
waveshare_hole_rect_x = 37; waveshare_hole_rect_y = 28;
waveshare_hole_xy = [[2.5,2.5],[39.5,2.5],[2.5,30.5],[39.5,30.5]];
// Adafruit BNO055 STEMMA QT 4646 -- VERIFIED (Adafruit Eagle CAD).
// NOTE: 25.4 x 20.32, NOT ~25.6 x 22.7 as in the earlier brief.
bno055_x = 25.4; bno055_y = 20.32;
bno055_hole_d = 2.5;
bno055_hole_rect_x = 20.32; bno055_hole_rect_y = 15.24;
bno055_hole_xy = [[2.54,2.54],[22.86,2.54],[2.54,17.78],[22.86,17.78]];
// Adafruit MAX98357A 3006 -- VERIFIED (Adafruit Eagle CAD).
// WARNING: only TWO holes, on ONE edge (12.70 apart). No holes on the
// bottom edge: mount as 2 screws + header/terminal-block capture, or
// add a clip for the free end. Do not assume 4 corner holes.
max98357_x = 17.78; max98357_y = 19.05;
max98357_hole_d = 2.5;
max98357_hole_spacing = 12.70;
max98357_hole_xy = [[2.54,16.51],[15.24,16.51]];
// Remaining boards -- mounting patterns verified 2026-11-30 by the
// second research subagent (see README), PLUS the 2026-12-05 bench
// measurements (see the fold-in log): CR3520 / IP2326 / INA226 are
// now VERIFIED from the physical units. Flex VERIFIED from Seeed's
// official 2D DXF; HW-391 / FIT0538 dims VERIFIED. MG90S spacing is
// still a GUESS (flagged) -- its measurement was skipped 2026-12-05.
// Seeed ReSpeaker Flex XVF3800 core -- VERIFIED (official DXF).
flex_x = 70.5; flex_y = 52.2;
flex_hole_d = 3.3;            // M3 clearance
flex_hole_rect_x = 62.5; flex_hole_rect_y = 44.2;
flex_hole_xy = [[4.0,4.0],[66.5,4.0],[4.0,48.2],[66.5,48.2]];
// CR3520 fixed-5V buck -- VERIFIED 2026-12-05 on the physical unit:
// 42x24 confirmed, mounting holes EXIST: 4x D1.0, rect 38 (along the
// 42 edge) x 18 (along the 24 edge) -- insets 2.0 / 3.0 from the edges.
// Bosses are now drawn on both shelves (fold-in 2026-12-05). NOTE:
// D1.0 holes are at the FDM print limit -- drill/ream after printing
// if the printer cannot hold a 1.0 mm hole. Screws are tiny (M1 class
// / small self-tappers); the board is 14 g, the D6 bosses are ample.
cr3520_x = 42; cr3520_y = 24;
cr3520_hole_d = 1.0;          // [VERIFIED 2026-12-05, physical unit]
cr3520_hole_rect_x = 38; cr3520_hole_rect_y = 18; // [VERIFIED]
cr3520_hole_xy = [[2.0,3.0],[40.0,3.0],[2.0,21.0],[40.0,21.0]]; // [VERIFIED]
// HW-391 2S 20A balanced BMS -- dims VERIFIED (48x20x3); holes: NONE
// (inferred -- no spec or photo shows any). Mount by printed clip /
// retainer or foam tape, NOT screws.
hw391_x = 48; hw391_y = 20; hw391_h = 3;
// IP2326 USB-C 2S charger -- VERIFIED 2026-12-05 on the physical unit:
// the 31.2x18.1 variant (of the four conflicting values). PCB 31.2 x
// 18.1 x 1.0 thick; overall length 32 with the USB-C overhang (the
// connector protrudes ~0.8 past the PCB end). Holes: 4x D1.0, rect
// 28.5 (along the 31.2 edge) x 15 (along the 18.1 edge) -- insets
// 1.35 / 1.55 from the edges. Rear-wall mount is Phase C; NO bosses
// are drawn in Phase A (there is no rear wall yet). The old 32x18x5.5
// placeholder is GONE.
ip2326_x = 31.2; ip2326_y = 18.1; ip2326_h = 1.0; // PCB thickness, VERIFIED
ip2326_len_usb = 32;          // overall length incl. USB-C overhang
ip2326_hole_d = 1.0;          // [VERIFIED 2026-12-05, physical unit]
ip2326_hole_rect_x = 28.5; ip2326_hole_rect_y = 15; // [VERIFIED]
ip2326_hole_xy = [[1.35,1.55],[29.85,1.55],[1.35,16.55],[29.85,16.55]]; // [VERIFIED]
// INA226 current sensor, CJMCU-226 class -- VERIFIED 2026-12-05 on the
// physical unit: board is 21.5 x 25 -- NEITHER the 20x27 variant NOR
// the blue 21.2x19.08 / D3.25 variant. Mounting holes are the 2 SMALL
// corner holes: 2x D2.0, 18.5 apart, on the long centreline, 3.25 from
// each short end (18.5 + 2x3.25 = 25). WARNING: the 2 LARGE gold holes
// beside V+ and V- are the CURRENT TERMINALS -- live, part of the
// shunt path. NEVER put a metal screw through them; only the 2 small
// corner holes take screws.
ina226_x = 21.5; ina226_y = 25;
ina226_hole_d = 2.0;          // [VERIFIED 2026-12-05, physical unit]
ina226_hole_xy = [[10.75,3.25],[10.75,21.75]]; // [VERIFIED]
// 18650 2-cell holder, DFRobot FIT0538 class -- dims VERIFIED
// (77.9 x 40.11 x 21.41); mounting: NONE (inferred -- plain ABS tray,
// no ears/holes/posts). Mount by printed cradle/clip/strap, NOT screws.
// Connects by a wired DC 2.1 plug, not PCB pins.
holder_x = 77.9; holder_y = 40.11; holder_h = 21.41;
