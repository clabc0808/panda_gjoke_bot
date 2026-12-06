// leg-brackets.scad -- servo anchoring brackets for the panda legs.
// Phase A fix pass: builder B1 (link plates + cross-spacers) and B2
// (roll_to_pitch redesign + mirror, coordinator-built after the B2
// builder agent failed on output size -- see fix-notes-b2.md).
//
// How a link works (Duck-style, re-dimensioned from the VERIFIED
// STS3215 geometry -- not copied from the Duck STLs):
//   * Two side plates sandwich the servo bodies ACROSS THEIR DEPTH
//     (the 35.70 true depth, NOT the 24.73 width). Inner faces 35
//     apart, centred on Y rel. -17.5 from the joint-axis point:
//     outboard plate Y 0..+3, inboard Y -38..-35. The true body
//     spans -33.10..+2.60 (STEP), centre -15.25, so the sandwich
//     is 0.70 narrower than the body and its centre sits 2.25
//     inboard of the body centre -- the gap and centre are
//     deliberately UNCHANGED by the 2026-12-05 redesign (see the
//     boss-clearance note below): the outboard plate must stay at
//     Y 0..+3 to keep 0.40 spline engagement, and the pocket +
//     window clear the proud mesa/strips without moving the
//     plates. The old 30 mm gap, centred on the joint axis, cut
//     the inboard plate through the servo body and left the
//     outboard plate floating 10.5 mm clear of the horn tip
//     (checklist §C2.2, G-N1).
//   * THIGH and SHIN plates are DIFFERENT parts (the "same plate
//     serves thigh and shin" assumption is broken, §C2.2):
//     the thigh plate ends flat 15.5 above the knee axis so it never
//     meets the shin plate's rounded top around the knee axis;
//     the shin plate is a full capsule (rounded ends at both joints).
//   * At each joint the plate has a 6 mm shaft hole ONLY. The horn
//     sits OUTSIDE the plate, bolted to the plate face: the spline
//     stub (5.9 dia, 3.4 tall) passes through the 6 mm hole and the
//     horn disc bears on the plate's outer face. The 4x M3 holes on
//     the 14 mm PCD are NOT through-holes in the plate -- the old
//     ones were void inside the 21 mm horn hole (mesh-proven), and a
//     through-hole here would need a nut on the servo side, where
//     there is no room. Where a horn bolts to a leg plate (knee horn
//     to the shin outboard plate only) the plate carries 4x BLIND
//     2.8 mm pilots, 2 mm deep from the outer face, for M3
//     self-tapping screws through the horn.
//   * The BACK-SHAFT horn is NOT fitted: its shaft (4.1 long) cannot
//     reach outside the inboard plate, and a 21 mm clearance hole
//     for it would void the bolt circle the same way. The back shaft
//     instead acts as a pivot pin in the inboard plate's 6 mm hole.
//     (Back horn modelled in sts3215.scad; deliberately unused here.)
//   * Which horn bolts where (torque path -- a horn is always rigid
//     to the PARENT link, the servo body to the CHILD link's plates):
//     hip-pitch horn -> roll_to_pitch bracket; knee horn -> shin
//     outboard plate; ankle horn -> foot (Phase D). The thigh plates
//     bolt to NO horn; they clamp the hip-pitch + knee servo bodies.
//     The shin plates bolt to the knee horn at the top joint and
//     clamp the ankle servo body.
//   * Cross-spacers clamp the sandwich and tie the plates together.
//     THIGH: ONE spacer only, 6 mm dia at z=-39.3 (midpoint of the
//     8.41 mm free span between the servo end faces at -35.12 and
//     -43.53; a 8 mm spacer leaves 0.41 mm total clearance --
//     unbuildable). SHIN: TWO 8 mm spacers at z=-22 (clear -- 33.42
//     mm free span) and z=-36 (moved from -56, which sat inside the
//     ankle servo body).
//   * The servo bodies are located by the sandwich clamping (spacer
//     tension + plate faces bearing on the bosses). The mounting-hole
//     rects (20.7x20.5 / 24.45x20.5, 8.3 from axis) are VERIFIED
//     2026-12-05 against Feetech's vendor STEP (sts_top_holes() /
//     sts_bot_holes() are the API; the D2.0 case-screw holes at the
//     case ends are NOT mounting holes -- see panda-dimensions.scad).
//     The M2 pilots were an optional second anchor for a later pass;
//     that pass arrived 2026-12-06 at the user's request: the INBOARD
//     thigh plate now carries 4x M2 clearance holes (2.2 dia) at the
//     hip servo's bottom-face rect, plus a socket opening (see
//     thigh_plate() and thigh-inboard-fix-log-2026-12-06.md).
//     CORRECTED 2026-12-06: the rects' near pair is +8.3 toward the
//     FAR end, not -8.3 toward the output end (sign error in the
//     2026-12-05 verification -- see sts3215.scad). Hip servo only;
//     the knee servo's far pair (plate Z -45.90) is left for later.
//   * FIT RISKS (check on the physical unit / first print): the
//     spline stub is 3.4 tall and the plate is 3 thick, so only
//     0.4 mm of spline engages the horn recess -- the physical fit
//     test 2026-12-06 confirmed the horn cannot grip it, so the
//     outboard thigh plate now carries a 10 mm dia x 1.0 deep
//     counterbore on its outer face at the hip axis (engagement
//     0.40 -> 1.40; see thigh-counterbore-log-2026-12-06.md).
//     V2 2026-12-06 (thigh-plate-v2-fix-log-2026-12-06.md): the
//     0.5 mm mesa clearance is too tight for FDM -- the mesa
//     catches on the window sides/near-end web, so the thigh +
//     shin outboard windows are widened 1.0 per side in X ONLY
//     (16.44 x 25.11, mesa clearance 1.5 per side in X, 0.5 per
//     end in Z -- corrected 2026-12-06: the user wants left/right
//     only, NOT top/bottom; the v2 all-four-sides 27.11 was wrong).
//     The counterbore stays at 1.0 (user correction: do NOT deepen
//     to 1.5). The outboard thigh plate's perimeter edges are
//     filleted r=0.8 (the sharp edge chipped at the hip end on
//     removal).
//     The 6 mm shaft holes are 0.05 radial clear of the 5.9 shafts --
//     ream/drill to fit. The thigh spacer's M3 insert seats leave
//     0.9 mm walls in the 6 mm spacer -- print it solid.
//   * BOSS CLEARANCE (redesign 2026-12-05; the fold-in's KNOWN
//     CONFLICT is now RESOLVED, not just noted): the servo's top
//     face is not flat (vendor STEP): side strips stand +1.50, the
//     label mesa +2.60. The OUTBOARD plate carries, for each servo
//     it overlaps, a 1.6-deep pocket over the strips (two strip
//     recesses, NOT one solid 28x23 rectangle -- a solid rectangle
//     1.6 deep + the 2.0/2.5-deep blind horn pilots = 3.6/4.1 mm
//     in a 3 mm plate, so it breaks through at the pilots; the
//     two strips leave the low centre -- and the pilots -- at full
//     thickness) PLUS a through-window over the mesa (24.11x13.44
//     + 0.5 clearance = 25.11x14.44). The mesa top (+2.60) then
//     sits 0.40 below the plate outer face (+3.0) and the 0.40
//     spline engagement is kept. The window's shaft-side clearance
//     is 0.5 (the max allowed): its near edge sits 9.07 from the
//     shaft, 0.67 clear of the nearest pilot edge (8.4) -- verify
//     in the mesh. The INBOARD plate stays plain (no pocket: the
//     bottom boss at -33.10 clears it by 1.90). The sandwich gap
//     (35) and centre (-17.5) are UNCHANGED -- growing the gap to
//     >=35.70 and re-centring would need the outboard plate at
//     +3.10, giving -2.70 spline engagement; the pocket/window
//     make the body fit without moving the plates (stop-condition
//     decision -- see the redesign log). The same pocket/window
//     is cut in the roll_to_pitch cheek (see below). A caliper
//     check of the physical unit's mesa height (+2.60) is cheap
//     confirmation, not a blocker -- the redesign is dimensioned
//     on the vendor STEP.
//
// Local frame for a link plate: origin at the UPPER joint axis,
// X forward, Z UP (the lower joint is at z=-78.65), Y outboard.
// The plate is drawn in the XZ plane and extruded 3 mm in Y.
include <panda-dimensions.scad>
include <sts3215.scad>

plate_t = 3;
thigh_fillet_r = 0.8;      // outer perimeter edge fillet, outboard thigh plate only (fix 2026-12-06 v2 -- the sharp 3 mm edge chipped at the hip end on removal)
plate_inner_gap = 35;      // inner faces 35 apart (servo depth over bosses)
plate_centre_y = -17.5;    // sandwich centre rel. the joint-axis point
plate_w = 30;              // plate width (X, fore-aft): servo 24.73 + margin
plate_end_r = 15;          // rounded end radius (= plate_w/2)
shaft_hole_d = 6;          // shaft/spline clearance at each joint axis
horn_pilot_d = 2.8;        // blind M3 self-tap pilot (NOT a through-hole)
horn_pilot_depth = 2;      // pilot depth from the plate outer face
spacer_screw_d = 3.4;      // M3 clearance for the cross-spacer screws
// thigh: one 6 mm spacer only (8 mm leaves 0.41 mm total clearance)
thigh_spacer_d = 6;
thigh_spacer_z = -39.3;    // midpoint of the -35.12..-43.53 free span
// shin: two 8 mm spacers (22 clear; 36 moved from 56, inside the body)
// (values are positive distances below the upper axis; use -z in loops)
shin_spacer_d = 8;
shin_spacer_z1 = 22;
shin_spacer_z2 = 36;
// thigh plate flat bottom: 15.5 above the knee axis, 0.5 clear of the
// shin plate's rounded top (tangent at -63.65)
thigh_plate_bot_z = -63.15;
// inboard thigh plate: 3-pin bus socket opening (fix 2026-12-06).
// Housing footprint from the vendor STEP (3PIN solid): plate X
// -10..+10, Z -11.45..-16.35 (servo x +11.45..+16.35, y -10..+10).
// Opening = housing + 0.5 clearance per side so the plug passes
// through and the cable can exit. 1.55 mm wall to the nearest M2
// hole (Z -8.3), 4.5 mm to the plate side edges.
socket_open_x = 21.0;    // X -10.5..+10.5
socket_open_l = 5.9;     // Z -16.85..-10.95
socket_open_zc = -13.9;  // centre Z
m2_clear_d = 2.2;        // M2 clearance hole diameter (through)
// (The old 21 mm horn hole and its M3 holes were void -- removed in the
// B2 roll_to_pitch redesign; the new design uses shaft_hole_d,
// horn_pilot_d and m3_clear instead.)

// ---- boss clearance (redesign 2026-12-05) ---------------------------
// Source values are the sts_boss_* variables in panda-dimensions.scad
// (vendor STEP, shaft-relative along the case). The pocket/window are
// cut in the OUTBOARD plate only, for each servo the plate overlaps.
// Plate frame: X across the case (servo Y), Z along the case (servo
// X), the shaft at plate Z = 0, the far end at +Z or -Z per servo.
boss_pocket_depth = 1.6;   // pocket depth from the plate inner face
boss_window_l = sts_boss_mesa_far - sts_boss_mesa_near
              + 2*sts_boss_clear;      // 25.11 (mesa 24.11 + 0.5 each end)
boss_window_w = sts_boss_mesa_w + 2*sts_boss_clear; // 14.44 (13.44 + 1.0)
boss_window_zc = (sts_boss_mesa_near + sts_boss_mesa_far)/2; // 21.62
boss_strip_pocket_l = sts_boss_strip_far - sts_boss_strip_near
                    + 2*sts_boss_clear; // 28.93 (strips 27.93 + 1.0)
boss_strip_pocket_w = (sts_boss_strip_y1 - sts_boss_strip_y0)
                    + 2*sts_boss_clear; // 5.42 (strips 4.42 + 1.0)
boss_strip_pocket_zc = (sts_boss_strip_near + sts_boss_strip_far)/2; // 20.20
boss_strip_pocket_xc = (sts_boss_strip_y0 + sts_boss_strip_y1)/2;     // 9.17

// Cut the boss clearance (two strip pockets + mesa window) for ONE
// servo whose shaft is at plate-Z `shaft_z` and whose far end points
// in direction `sgn` (+1 = far end toward +Z, -1 = toward -Z).
// The plate is drawn in the XZ plane, extruded in Y (module-local Y
// -1.5..+1.5); the pocket is on the inner face (Y -1.5), the window
// goes through. Call ONLY inside an outboard plate's difference(),
// where the inner face is the servo side. The window's shaft-side
// edge sits 9.07 from the shaft (0.5 clearance on the mesa's 9.57
// near edge); the nearest pilot edge is at 8.4, leaving a 0.67 wall.
// `extra_w` widens the strip pockets on the OUTER side only (inner
// edge and window wall unchanged). Used by the thigh plate (0.5):
// the far-end LUOSI case-screw bosses (D3.8 rings on the top face
// around the screw holes, +1.25 proud, at servo y +-10.00) reach
// y=+-11.90, 0.02 past the 11.88 pocket edge, and hold the plate
// 1.25 off the servo -- see thigh-inboard-fix-log-2026-12-06.md.
// Default 0 (roll cheek only) leaves its pockets as verified; the
// thigh plate and the shin outboard plate pass 0.5 -- the shin
// plate's ankle servo has the same 0.02 shortfall (its far-end
// bosses sit at plate Z -45.90, inside the pocket span); the knee
// servo's far-end bosses are beyond the plate top, so only the
// ankle pocket functionally needs it. See
// `window_extra_x` widens the mesa window in X (ACROSS the case,
// the left/right the user named) by that amount on EACH side, and
// `window_extra_z` does the same in Z (ALONG the case), both centred
// on the mesa centre. Fix 2026-12-06 (v2): the 0.5 mm mesa clearance
// is too tight for FDM -- the mesa catches on the window's side
// strips (user photo: white line down the left strip, arrow at the
// lower-left). CORRECTION 2026-12-06: the user wants ONLY left/right
// (X) widened, NOT top/bottom (Z) -- the v2 all-four-sides widening
// (16.44 x 27.11) was wrong. window_extra_x=1.0, window_extra_z=0
// makes the window 16.44 (X) x 25.11 (Z): mesa clearance 1.5 mm per
// side in X, original 0.5 mm per end in Z. NOTE on dimensions:
// boss_window_l (25.11) is the window's length ALONG the case
// (plate Z); boss_window_w (14.44) is its width ACROSS the case
// (plate X, the 30 mm plate width). The X side walls are
// (30-16.44)/2 = 6.78 mm. With Z reverted, the limiting webs are
// back to their original thickness: near-end web to the counterbore
// 4.07 mm (window near edge 9.07 from the shaft, counterbore edge
// at 5.0) and far-end web to the spacer hole 3.42 mm (window far
// edge -34.18, spacer hole near edge -37.6), both full 3 mm thick.
// The window overlaps the strip pockets more in X (edge +/-8.22 vs
// pocket inner edge +/-6.46), but that is harmless: where they
// overlap the window (through) clears the strips, and the pocket
// still covers the strips' outer part -- the strips stay clear.
// Default 0/0 leaves the window as verified; thigh + shin outboard
// plates pass window_extra_x=1.0 (4th positional arg) with
// window_extra_z defaulting to 0. The roll cheek does not call this
// module (its window is cut inline) and is untouched.
module boss_clearance(shaft_z, sgn, extra_w=0, window_extra_x=0, window_extra_z=0) {
    // mesa window (through): (25.11+2*window_extra_z) long x
    // (14.44+2*window_extra_x) wide, centred on the mesa centre.
    // The cube's Z origin is its MINIMUM end, i.e. shaft_z +
    // sgn*zc - l/2 (NOT sgn*(zc - l/2) -- that is wrong for sgn=-1,
    // where the cube would run the wrong way and cut the plate top).
    translate([-(boss_window_w + 2*window_extra_x)/2, -plate_t/2-0.5,
               shaft_z + sgn*boss_window_zc
                     - (boss_window_l + 2*window_extra_z)/2])
        cube([boss_window_w + 2*window_extra_x, plate_t+1,
              boss_window_l + 2*window_extra_z]);
    // two strip pockets (1.6 deep from the inner face), one per side
    for (sx = [-1, 1])
        translate([sx*(boss_strip_pocket_xc + extra_w/2)
                       - (boss_strip_pocket_w + extra_w)/2,
                   -plate_t/2-0.5,
                   shaft_z + sgn*boss_strip_pocket_zc
                         - boss_strip_pocket_l/2])
            cube([boss_strip_pocket_w + extra_w, boss_pocket_depth+0.5,
                  boss_strip_pocket_l]);
}

// ---- thigh side plate: rounded top at the hip axis, FLAT bottom ----
// Spans Z +15..thigh_plate_bot_z (-63.15). The flat bottom stops 15.5
// above the knee axis so this plate never meets the shin plate's
// rounded top around the knee axis (tangent at -63.65, 0.5 clearance).
// Only ONE joint hole: 6 mm at the hip axis (drive shaft outboard,
// back-shaft pivot inboard). Outboard plate: 10 mm dia x 1.0 deep
// counterbore on the outer face at the hip axis (fix 2026-12-06,
// spline engagement 0.40 -> 1.40; KEPT at 1.0, user correction).
// Outboard plate (v2 2026-12-06, corrected same day): window
// widened 1.0 per side in X ONLY (16.44 x 25.11) and perimeter
// edges filleted r=0.8 (see
// thigh-plate-v2-fix-log-2026-12-06.md). The knee servo body is clamped by the
// plates over its upper ~20 mm (z -43.53..-63.15); its output end is
// located by the knee shaft pivoting in the shin plates.
// `outboard=true` cuts the boss clearance (strip pockets + mesa
// window) for the hip servo (shaft Z 0, far end -Z) and the knee
// servo (shaft Z -78.65, far end +Z). The knee window/pockets are
// clipped by the plate's flat bottom (-63.15): the mesa/strips below
// -63.15 are beyond the plate and cannot foul it. The inboard plate
// (outboard=false) carries the 3-pin socket opening + 4x M2 holes
// for the hip servo (fix 2026-12-06); the bottom boss clears it by
// 1.90 and the LUOSI screw heads (1.5 proud of the bottom face) by
// 1.50. The outboard plate is NOT cut for the sockets: they sit on
// the opposite (bottom) face, and the outboard plate mounts on the
// top/label face. See thigh-inboard-fix-log-2026-12-06.md.
module thigh_plate(outboard=false) {
    difference() {
        // Blank: the outboard plate gets a 0.8 mm edge fillet
        // (minkowski) -- fix 2026-12-06 (v2): the sharp 3 mm
        // perimeter edge chipped at the hip end when the user pulled
        // the print off the bed (first photo, arrow). The fillet
        // rounds the outer perimeter edges; the holes/window/pockets
        // are cut after, so they stay sharp. The blank is shrunk by
        // the fillet radius first, so the outer dims are unchanged
        // (30 x 3 x 78.15). The inboard plate keeps the sharp blank
        // (unchanged).
        union() {
            if (outboard) {
                minkowski() {
                    union() {
                        translate([-(plate_w/2 - thigh_fillet_r),
                                   -(plate_t/2 - thigh_fillet_r),
                                   thigh_plate_bot_z + thigh_fillet_r])
                            cube([plate_w - 2*thigh_fillet_r,
                                  plate_t - 2*thigh_fillet_r,
                                  -thigh_plate_bot_z - thigh_fillet_r]);
                        translate([0, plate_t/2 - thigh_fillet_r, 0])
                            rotate([90,0,0])
                            cylinder(d=plate_w - 2*thigh_fillet_r,
                                     h=plate_t - 2*thigh_fillet_r, $fn=48);
                    }
                    sphere(r=thigh_fillet_r, $fn=12);
                }
            } else {
                translate([-plate_w/2, -plate_t/2, thigh_plate_bot_z])
                    cube([plate_w, plate_t, -thigh_plate_bot_z]);
                translate([0, plate_t/2, 0]) rotate([90,0,0])
                    cylinder(d=plate_w, h=plate_t, $fn=48);
            }
        }
        // 6 mm shaft hole at the hip axis
        translate([0, plate_t/2+0.5, 0]) rotate([90,0,0])
            cylinder(d=shaft_hole_d, h=plate_t+1, $fn=24);
        // cross-spacer screw hole (M3, through)
        translate([0, plate_t/2+0.5, thigh_spacer_z]) rotate([90,0,0])
            cylinder(d=spacer_screw_d, h=plate_t+1, $fn=12);
        // boss clearance (outboard plate only): hip servo + knee servo.
        // extra_w 0.5 widens the strip pockets' OUTER edge (to
        // y=+-12.38) to clear the far-end LUOSI bosses (D3.8, +1.25
        // proud, reach y=+-11.90 -- 0.02 past the stock 11.88 edge;
        // the pin in the user's side photo). Inner edge and window
        // wall unchanged. See thigh-inboard-fix-log-2026-12-06.md.
        if (outboard) {
            // Window widened 1.0 per side in X ONLY (fix 2026-12-06
            // v2, corrected same day -- the 0.5 mm mesa clearance
            // is too tight for FDM; the mesa catches on the
            // window's side strips. The user wants left/right only,
            // NOT top/bottom). window_extra_x=1.0 (4th arg),
            // window_extra_z=0 -> window 16.44 (X) x 25.11 (Z),
            // mesa clearance 1.5 per side in X, 0.5 per end in Z.
            // See boss_clearance().
            boss_clearance(0, -1, 0.5, 1.0);
            boss_clearance(-link_thigh, +1, 0.5, 1.0);
            // WEB RELIEF (fix 2026-12-06, strip fix -- see
            // thigh-strip-fix-log-2026-12-06.md): the X widening did
            // NOT fix the fit -- the motor still cannot seat. The
            // label mesa (+2.60, X +/-6.72) has only 0.5 mm Z
            // clearance to the full-thickness webs at each window
            // end, so on a tilted hand insertion the mesa's corner
            // catches on a web and the servo pivots on it instead of
            // seating flat. The flagged strip (user photo, white
            // rectangle) is the HIP window's FAR-END web
            // (Z -34.18..-37.6, 3.42 thick, between the window and
            // the spacer hole). Cut a through-slot in each web at
            // the window's X width (+/-8.22) so the mesa passes
            // through the web: the web's side segments
            // (X +/-8.22..+/-15) stay full thickness and tie the
            // rails together. This is a relief of the blocking
            // strip, NOT a window widening -- the window stays
            // 16.44 x 25.11. The hip near-end web (Z -5..-9.07) is
            // NOT relieved: it sits against the counterbore rim and
            // the mesa's near end is at the insertion pivot, so it
            // does not catch.
            // Hip far-end web (the flagged strip). The slot stops
            // 0.5 short of the spacer-hole edge (Z -37.6) so its
            // end face is not tangent to the spacer-hole cylinder
            // (a tangent end leaves a non-manifold edge); the 0.5
            // bridge is far beyond where the mesa can reach.
            translate([-8.22, -plate_t/2-0.5, -37.1])
                cube([16.44, plate_t+1, 2.92]);
            // Knee near-end web (same 0.5 mm mesa catch, knee servo).
            // Slot stops 0.5 short of the spacer-hole edge (Z -41.0).
            translate([-8.22, -plate_t/2-0.5, -44.48])
                cube([16.44, plate_t+1, 2.98]);
            // hip-axis spline counterbore: 10 mm dia x 1.0 deep from
            // the OUTER face, centred on the 6 mm shaft hole (fix
            // 2026-12-06 -- the horn could not grip the 0.40 spline
            // engagement; engagement 0.40 -> 1.40). KEPT at 1.0 mm
            // (user correction 2026-12-06: the original 1.0 depth is
            // correct, do NOT deepen to 1.5). Clears the widened
            // boss window (near edge 8.07 from the shaft; counterbore
            // edge at 5.0 -- 3.07 wall) and the M3 spacer hole
            // (z=-39.3). No horn pilots on the thigh plate. Inboard
            // plate untouched (the back-shaft pivot needs no
            // counterbore).
            translate([0, plate_t/2+0.5, 0]) rotate([90,0,0])
                cylinder(d=10, h=1.5, $fn=32);
        }
        // inboard plate only: 3-pin bus socket opening + M2 body-bolt
        // holes for the HIP servo (fix 2026-12-06 -- physical fit
        // test: the plain inboard plate covered the sockets, and the
        // user wants M2 screws into the bottom-face pilots as a
        // second anchor). See thigh-inboard-fix-log-2026-12-06.md.
        // The sockets are on the BOTTOM face, so only the inboard
        // plate needs the opening; the outboard plate sits on the
        // opposite (top/label) face and never covers them.
        if (!outboard) {
            // Socket opening (through): the hip servo's two 3-pin bus
            // sockets sit on the bottom face at servo x +11.45..+16.35
            // (length) and y -10..+10 (width) -- vendor STEP 3PIN
            // housings, confirmed by the user's back-face photo
            // (sockets side by side in the middle, between the
            // near-pair holes below the back-shaft boss and the
            // far-pair holes near the far-end edge). Plate frame:
            // X -10..+10, Z -11.45..-16.35. Opening is the housing
            // + 0.5 clearance per side so the plug passes through
            // and the cable can exit. (The mating face is 6.6
            // recessed from the back face; the plug's ~10 mm body
            // reaches it through the 3 mm plate.)
            translate([-socket_open_x/2, -plate_t/2-0.5,
                       socket_open_zc - socket_open_l/2])
                cube([socket_open_x, plate_t+1, socket_open_l]);
            // M2 clearance holes (2.2 dia, through) at the bottom-face
            // mounting rect from sts_bot_holes() (servo-frame [x,y];
            // plate X = servo y, plate Z = -servo x -- the hip
            // servo's far end points -Z). Hip servo only; the knee
            // servo's far pair (plate Z -45.90) is left for a later
            // pass. The rect is +8.3 / +32.75 (corrected 2026-12-06,
            // see sts3215.scad) -- the old -8.3 / +16.15 missed the
            // case pilots by 16.6 mm.
            for (p = sts_bot_holes())
                translate([p[1], plate_t/2+0.5, -p[0]]) rotate([90,0,0])
                    cylinder(d=m2_clear_d, h=plate_t+1, $fn=16);
        }
    }
}

// ---- shin side plate: full capsule, rounded ends at both joints -----
// Spans Z +15..-93.65. 6 mm shaft holes at the knee axis (z=0) and the
// ankle axis (z=-link_shin). `outboard=true` adds the 4x BLIND M3
// pilots on the 14 mm PCD around the KNEE axis only -- the knee horn
// bolts to this plate's outer face -- AND the boss clearance for the
// knee servo (its body is clamped by the thigh plates above AND the
// shin plates below the knee axis; the plate overlaps the knee mesa
// over Z +9.57..+15) and the ankle servo. (No pilots at the ankle:
// that horn bolts to the foot, Phase D. No M3 through-holes anywhere:
// they would need nuts on the servo side, where there is no room.)
// The knee window/pockets are clipped by the plate's rounded top
// (+15): the mesa/strips above +15 are beyond the plate.
// FIX 2026-12-06 (shin-fix-log-2026-12-06.md): the outboard plate
// carries a 10 mm dia x 1.0 deep counterbore on the outer face at
// the knee axis (spline engagement 0.40 -> 1.40 -- the same fix as
// the thigh plate's hip axis, same 0.40 failure) and the strip
// pockets are widened 0.5 on the outer edge (to +-12.38) to clear
// the far-end LUOSI bosses (the ankle servo's bosses at plate Z
// -45.90; the knee servo's are beyond the top). The inboard plate
// is unchanged (plain: no pockets, no counterbore).
module shin_plate(outboard=false) {
    difference() {
        union() {
            translate([-plate_w/2, -plate_t/2, -link_shin])
                cube([plate_w, plate_t, link_shin]);
            translate([0, plate_t/2, 0]) rotate([90,0,0])
                cylinder(d=plate_w, h=plate_t, $fn=48);
            translate([0, plate_t/2, -link_shin]) rotate([90,0,0])
                cylinder(d=plate_w, h=plate_t, $fn=48);
        }
        // 6 mm shaft holes at both joint axes
        for (z=[0, -link_shin])
            translate([0, plate_t/2+0.5, z]) rotate([90,0,0])
                cylinder(d=shaft_hole_d, h=plate_t+1, $fn=24);
        // cross-spacer screw holes (M3, through)
        for (z=[-shin_spacer_z1, -shin_spacer_z2])
            translate([0, plate_t/2+0.5, z]) rotate([90,0,0])
                cylinder(d=spacer_screw_d, h=plate_t+1, $fn=12);
        // knee-horn bolt pilots: blind, from the OUTER face only.
        // Plus the knee-axis spline counterbore (fix 2026-12-06 --
        // the same 0.40 mm engagement failure as the thigh plate's
        // hip axis: the horn could not grip). 10 mm dia x 1.0 deep
        // from the OUTER face, centred on the 6 mm knee shaft hole:
        // the horn's 9 mm boss seats 1 mm deeper, engagement
        // 0.40 -> 1.40. Clears the blind horn pilots (nearest edge
        // 5.6 from the axis; counterbore edge at 5.0 -- a 0.6 mm
        // wall, full 3 mm thick; 2.0 mm to the pilot centres), the
        // boss window (shaft-side edge 9.07 from the axis) and the
        // strip pockets (nearest point 8.64 from the axis). Inboard
        // plate untouched (the back-shaft pivot needs no
        // counterbore). See shin-fix-log-2026-12-06.md.
        if (outboard) {
            for (a=[0:90:270])
                translate([sts_horn_holes_pcd/2*cos(a),
                           plate_t/2+0.5,
                           sts_horn_holes_pcd/2*sin(a)]) rotate([90,0,0])
                    cylinder(d=horn_pilot_d, h=horn_pilot_depth+0.5, $fn=12);
            translate([0, plate_t/2+0.5, 0]) rotate([90,0,0])
                cylinder(d=10, h=1.5, $fn=32);
        }
        // boss clearance (outboard plate only): knee servo (shaft Z 0,
        // far end +Z) + ankle servo (shaft Z -78.65, far end +Z).
        // extra_w 0.5 widens the strip pockets' OUTER edge (to
        // y=+-12.38) to clear the far-end LUOSI bosses (D3.8, +1.25
        // proud, reach y=+-11.90 -- 0.02 past the stock 11.88 edge;
        // same fix as the thigh plate 2026-12-06). The ANKLE servo
        // is the one that needs it (its far-end bosses sit at plate
        // Z -45.90, inside the pocket span); the KNEE servo's
        // far-end bosses (plate Z +32.75) are beyond the plate's
        // rounded top (+15) and never meet it -- its widening is
        // the same call for consistency, and only extends the
        // already-clipped pocket notch at the top by 0.7 mm in Z.
        // Inner edge and window wall unchanged.
        // See shin-fix-log-2026-12-06.md.
        if (outboard) {
            // Window widened 1.0 per side in X ONLY (fix 2026-12-06
            // v2, corrected same day -- same 0.5 mm mesa clearance
            // foul as the thigh plate; the shin shares it,
            // unprinted). window_extra_x=1.0 (4th arg),
            // window_extra_z=0 -> window 16.44 (X) x 25.11 (Z),
            // mesa clearance 1.5 per side in X, 0.5 per end in Z.
            boss_clearance(0, +1, 0.5, 1.0);
            boss_clearance(-link_shin, +1, 0.5, 1.0);
            // WEB RELIEF (fix 2026-12-06, strip fix -- see
            // thigh-strip-fix-log-2026-12-06.md): same mesa-catch
            // as the thigh plate -- the ankle mesa (+2.60) has only
            // 0.5 mm Z clearance to the far-end web of the ankle
            // window, so on a tilted hand insertion it catches and
            // the servo pivots instead of seating flat. Cut a
            // through-slot in that web at the window's X width
            // (+/-8.22): ankle far-end web (Z -37.7..-44.48, 6.78
            // thick, between the Z=-36 spacer hole and the ankle
            // window). Side segments (X +/-8.22..+/-15) stay full
            // thickness. The knee near-end web (Z +5..+9.07) and
            // the ankle near-end web (Z -69.59..-75.65) are NOT
            // relieved: both sit at an insertion pivot / against
            // the counterbore or shaft, so they do not catch.
            // Ankle far-end web. The slot stops 0.5 short of the
            // spacer-hole edge (Z -37.7) so its end face is not
            // tangent to the spacer-hole cylinder (a tangent end
            // leaves a non-manifold edge).
            translate([-8.22, -plate_t/2-0.5, -44.48])
                cube([16.44, plate_t+1, 6.28]);
        }
    }
}

// ---- cross-spacer: plate_inner_gap long, M3 insert each end --------
// `d` is the spacer diameter: 6 for the thigh (only one fits), 8 for
// the shin. Insert seats (M3x5x5, boss OD 4.2) modelled as 4.2 holes;
// the real inserts are pressed in after printing. NOTE on the 6 mm
// thigh spacer: the seats leave 0.9 mm walls -- print it solid.
module cross_spacer(d=8) {
    difference() {
        cylinder(d=d, h=plate_inner_gap, $fn=24);
        translate([0,0,-0.5]) cylinder(d=4.2, h=6, $fn=16);
        translate([0,0,plate_inner_gap-5.5]) cylinder(d=4.2, h=6, $fn=16);
    }
}

// ---- one complete link, in the link frame ---------------------------
// Plates centred on the sandwich centre (Y rel. -17.5): outboard plate
// centre Y=+1.5 (spans 0..+3), inboard plate centre Y=-36.5 (spans
// -38..-35). Spacers centred on the same -17.5 (span Y -35..0).
// Thigh: one 6 mm spacer at z=-39.3. Shin: two 8 mm spacers at -22/-36.
module thigh_link() {
    translate([0, plate_centre_y + plate_inner_gap/2 + plate_t/2, 0])
        thigh_plate(outboard=true);
    translate([0, plate_centre_y - plate_inner_gap/2 - plate_t/2, 0])
        thigh_plate(outboard=false);
    translate([0, 0, thigh_spacer_z]) rotate([90,0,0])
        cross_spacer(d=thigh_spacer_d);
}

module shin_link() {
    translate([0, plate_centre_y + plate_inner_gap/2 + plate_t/2, 0])
        shin_plate(outboard=true);
    translate([0, plate_centre_y - plate_inner_gap/2 - plate_t/2, 0])
        shin_plate(outboard=false);
    for (z=[-shin_spacer_z1, -shin_spacer_z2])
        translate([0, 0, z]) rotate([90,0,0])
            cross_spacer(d=shin_spacer_d);
}

// ---- robot-frame placement (zero pose, verification only) ------------
// One leg's thigh + shin links in the robot frame: trunk origin at
// zero-pose height (-sole_z_rel = 196.12 above the floor), hip-pitch
// axis at (hip_pitch_x, +/-hip_pitch_y, hip_pitch_z). Left leg (s=0)
// is drawn as modelled (outboard = +Y); the right leg (s=1) is the
// mirror. The links hang straight down (zero pose -- no joint angles).
module leg_links(s) {
    ysgn = s == 0 ? 1 : -1;
    translate([0, 0, -sole_z_rel])
    translate([hip_pitch_x, ysgn*hip_pitch_y, hip_pitch_z]) {
        if (s == 0) {
            thigh_link();
            translate([0, 0, -link_thigh]) shin_link();
        } else {
            mirror([0,1,0]) {
                thigh_link();
                translate([0, 0, -link_thigh]) shin_link();
            }
        }
    }
}

// Both legs, for the collision / fit check render.
module leg_assembly() {
    leg_links(0);
    leg_links(1);
}

// ---- hip roll-to-pitch bracket (REDESIGNED, fix pass B2) ---------------
// Connects the ROLL horn to the HIP-PITCH horn. Torque path: the roll
// servo body is fixed to the trunk (via the yaw horn); its HORN drives
// this bracket; the bracket carries the pitch horn; the pitch servo body
// (clamped by the thigh plates, B1) pitches relative to it.
// The old design (flat horizontal plate + gusset) was broken four ways
// (checklist §C2.2, §G.5): it intersected the roll servo body, its
// roll-horn holes were void AND in the wrong plane, its pitch end missed
// the pitch axis by 35.11 mm in X, and a horizontal plate cannot bolt to
// the pitch servo (its horn/top face is vertical). The 1st verification's
// suggested fix coordinates were wrong -- not used.
// Local frame: origin at the ROLL axis, X forward, Y outboard, Z up.
// Pitch axis in this frame: X = hip_pitch_x - hip_roll_x (-35.11),
// Y = hip_pitch_y - hip_yaw_y (74.15), Z = 0.
// Structure (one rigid printed part, left leg; s=1 mirrors it):
//   * ROLL CHEEK: vertical YZ plate at X 0.05..3.05 (just outboard of the
//     roll servo body's top-face plane), Y -12..+12, Z -12..+20. The roll
//     horn sits on its outer face (B1 pattern): 6 mm stub hole + 4x blind
//     2.8 mm pilots, 2.5 deep, on the 14 mm PCD for M3x4 screws through
//     the horn. Spline engagement is only 0.4 mm (stub 3.4 vs 3 mm
//     cheek) -- acceptable here because the 4x M3 screws carry the roll
//     torque in shear at r=7 and the spline only locates the horn
//     concentrically. (A counterbore was considered and rejected: the
//     19.95 mm horn disc cannot enter a 10 mm pocket, so it would not
//     increase engagement.) Horn clocking: its holes must sit on the
//     axes, (Y,Z) = (+/-7,0),(0,+/-7) -- a build instruction.
//   * SPINE: vertical XZ plate at Y 82.15..85.15, X -48..+3, Z -13..+20.
//     Its pitch end IS the pitch cheek: the pitch horn bears on nothing
//     here -- instead 4x 2.8 mm dowel pins protrude inboard from its
//     inner face (Y 82.15 -> 77.65, 2.0 mm inside the horn's 3.0 mm
//     PCD holes) and one M3x12 centre screw passes through the cheek
//     (3.4 clear) and the horn's centre bore into the pitch shaft end.
//     The pins carry only the small pitch torque (~0.3 kg-cm) in
//     shear; the screw carries axial retention. A 6 mm x 1.5 counterbore
//     in the spine's inner face clears the horn centre screw's head
//     (D5.5 x 1.8), which otherwise hits the spine (0.5 gap). (Why
//     pins, not screws into blind pilots: the thigh outboard plate
//     occupies Y 74.15..77.15 between the servo body and the horn, so
//     no plate can sit between body and horn here; a cheek outboard of
//     the horn can only be fastened from the outboard side -- pins +
//     centre screw. The 0.5 mm nominal gap to the horn boss face
//     (81.65) closes on tightening.)
//   * TOP PLATE: horizontal plate Z 17..20, X -48..+3, Y -12..+85.15,
//     tying the roll cheek to the spine. It clears the thigh plates'
//     sweep (r=15 about the pitch axis) by ~2 mm and the pitch body's
//     swept top corners (~16.0 max) by ~1.0 mm -- tight, see notes.
//   * FIT CHECKS (verify on the physical unit / first print):
//     BOSS CLEARANCE (redesign 2026-12-05; the fold-in's KNOWN
//     CONFLICT is now RESOLVED): the roll cheek's inner face is
//     flush with the roll body's top-face plane, and the label
//     mesa stands +2.60 proud of that plane (strips +1.50). The
//     cheek carries the same pocket + window as the leg plates:
//     two 1.6-deep strip pockets (Y +/-6.46..+/-11.88, Z
//     -34.66..-5.73, clipped by the cheek's Z -12 bottom) + a
//     through-window over the mesa (Y +/-7.22, Z -34.17..-9.07,
//     clipped to Z -12..-9.07). The window's shaft-side edge sits
//     9.07 from the roll axis, 0.67 clear of the (0,-7) pilot
//     edge (8.4). The roll servo's far end points DOWN (-Z), so
//     the pocket/window run down from the roll axis; only their
//     top ~3-6 mm lie on the cheek (Z -12..+20) -- the rest is
//     beyond the cheek and cannot foul it.
//     The spine clears the pitch horn boss face by 0.5 mm nominal.
//     The bracket passes through the trunk side wall (Y rel. 25) --
//     Phase C must slot the wall.
//     The pitch horn must be clocked with its holes on the axes.
rtp_pitch_x = hip_pitch_x - hip_roll_x; // -35.11
rtp_pitch_y = hip_pitch_y - hip_yaw_y;  // 74.15
rtp_roll_cheek_x0 = 0.05;   // inner face, flush with roll body top-face plane
rtp_roll_cheek_t = 3;
rtp_roll_cheek_y = 12;      // half-width (horn D19.95 + ~2 margin)
rtp_roll_cheek_z0 = -12;
rtp_roll_cheek_z1 = 20;     // meets the top plate
rtp_spine_y0 = 82.15;       // inner face (0.5 clear of pitch horn boss face 81.65)
rtp_spine_t = 3;
rtp_spine_x0 = -48;
rtp_spine_x1 = 3;
rtp_spine_z0 = -13;
rtp_spine_z1 = 20;          // meets the top plate
rtp_top_z0 = 17;
rtp_top_z1 = 20;
rtp_pin_d = 2.8;            // dowel pins into the pitch horn's 3.0 holes
rtp_pin_len = 4.5;          // protrude from the spine inner face; tips
                            // 0.5 clear of the horn disc's back face, so
                            // 2.0 mm pin-in-hole engagement
rtp_pin_pcd_r = 7;          // 14 mm PCD

module roll_to_pitch_l() {
    difference() {
        union() {
            // roll cheek (YZ plate)
            translate([rtp_roll_cheek_x0, -rtp_roll_cheek_y, rtp_roll_cheek_z0])
                cube([rtp_roll_cheek_t, 2*rtp_roll_cheek_y,
                      rtp_roll_cheek_z1 - rtp_roll_cheek_z0]);
            // spine (XZ plate, pitch cheek at its outboard end)
            translate([rtp_spine_x0, rtp_spine_y0, rtp_spine_z0])
                cube([rtp_spine_x1 - rtp_spine_x0, rtp_spine_t,
                      rtp_spine_z1 - rtp_spine_z0]);
            // top plate (ties cheek to spine)
            translate([rtp_spine_x0, -rtp_roll_cheek_y, rtp_top_z0])
                cube([rtp_spine_x1 - rtp_spine_x0,
                      rtp_spine_y0 + rtp_spine_t + rtp_roll_cheek_y,
                      rtp_top_z1 - rtp_top_z0]);
            // pitch-horn dowel pins (protrude inboard from the spine)
            for (p = [[rtp_pitch_x + rtp_pin_pcd_r, 0],
                      [rtp_pitch_x - rtp_pin_pcd_r, 0],
                      [rtp_pitch_x, rtp_pin_pcd_r],
                      [rtp_pitch_x, -rtp_pin_pcd_r]])
                translate([p[0], rtp_spine_y0, p[1]]) rotate([90,0,0])
                    cylinder(d=rtp_pin_d, h=rtp_pin_len, $fn=16);
        }
        // roll stub hole (6 mm, through the cheek, along X)
        translate([rtp_roll_cheek_x0 - 0.5, 0, 0]) rotate([0,90,0])
            cylinder(d=shaft_hole_d, h=rtp_roll_cheek_t + 1, $fn=24);
        // roll-horn pilots: 4x blind 2.8, 2.5 deep from the outer face
        for (p = [[rtp_pin_pcd_r, 0], [-rtp_pin_pcd_r, 0],
                  [0, rtp_pin_pcd_r], [0, -rtp_pin_pcd_r]])
            translate([rtp_roll_cheek_x0 + rtp_roll_cheek_t - 2.5, p[0], p[1]])
                rotate([0,90,0])
                cylinder(d=horn_pilot_d, h=3.0, $fn=12);
        // boss clearance (redesign 2026-12-05): the roll servo's far
        // end points DOWN (-Z), shaft at Z 0. Mesa window (through)
        // + two strip pockets (1.6 deep from the inner face X 0.05).
        // Both are clipped by the cheek's Z -12 bottom; the window's
        // shaft-side edge is 9.07 from the axis, 0.67 clear of the
        // (0,-7) pilot edge (8.4). The strip pockets leave the low
        // centre -- and the pilots -- at full thickness.
        translate([rtp_roll_cheek_x0-0.5, -boss_window_w/2,
                   -(boss_window_zc + boss_window_l/2)])
            cube([rtp_roll_cheek_t+1, boss_window_w, boss_window_l]);
        for (sx = [-1, 1])
            translate([rtp_roll_cheek_x0-0.5,
                       sx*boss_strip_pocket_xc - boss_strip_pocket_w/2,
                       -(boss_strip_pocket_zc + boss_strip_pocket_l/2)])
                cube([boss_pocket_depth+0.5, boss_strip_pocket_w,
                      boss_strip_pocket_l]);
        // pitch centre-screw clearance (3.4, through the spine, along Y)
        translate([rtp_pitch_x, rtp_spine_y0 + rtp_spine_t + 0.5, 0])
            rotate([90,0,0])
            cylinder(d=m3_clear, h=rtp_spine_t + 1, $fn=16);
        // pitch-horn screw-head counterbore: the horn's centre screw
        // head (D5.5 x 1.8) stands proud of the boss face and would
        // otherwise hit the spine's inner face (0.5 gap). 6 mm dia,
        // 1.5 deep from the inner face, leaving a 1.5 mm web.
        translate([rtp_pitch_x, rtp_spine_y0 - 0.5, 0]) rotate([-90,0,0])
            cylinder(d=6, h=2.0, $fn=24);
    }
}

// s=0: left leg (outboard +Y, as drawn). s=1: right leg (mirrored).
module roll_to_pitch(s=0) {
    if (s == 0) roll_to_pitch_l();
    else mirror([0,1,0]) roll_to_pitch_l();
}

// ---- placement in the robot frame (verification / assembly) -----------
// Left leg: local frame axes already match the robot frame, so this is a
// plain translate to the roll axis. Right leg: mirror in Y as well.
module roll_to_pitch_placed(s=0) {
    ysgn = s == 0 ? 1 : -1;
    translate([hip_roll_x, ysgn*hip_yaw_y, hip_roll_z])
        roll_to_pitch(s);
}

// ---- printable parts (rendered one at a time via -D part=...) -------
part = "thigh_plate"; // thigh_plate (outboard, pocketed) | thigh_plate_in
                     // (inboard, plain) | shin_plate_out | shin_plate_in |
                     // cross_spacer (shin 8 mm) | cross_spacer_thigh (6 mm) |
                     // thigh_link | shin_link | leg_assembly | roll_to_pitch |
                     // roll_to_pitch_r (mirrored, right leg)
if (part == "thigh_plate") thigh_plate(outboard=true);
else if (part == "thigh_plate_in") thigh_plate(outboard=false);
else if (part == "shin_plate_out") shin_plate(outboard=true);
else if (part == "shin_plate_in") shin_plate(outboard=false);
else if (part == "cross_spacer") cross_spacer(d=shin_spacer_d);
else if (part == "cross_spacer_thigh") cross_spacer(d=thigh_spacer_d);
else if (part == "thigh_link") thigh_link();
else if (part == "shin_link") shin_link();
else if (part == "leg_assembly") leg_assembly();
else if (part == "roll_to_pitch") roll_to_pitch(0);
else if (part == "roll_to_pitch_r") roll_to_pitch(1);
