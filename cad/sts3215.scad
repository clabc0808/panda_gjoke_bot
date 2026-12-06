// sts3215.scad -- Feetech STS3215-C001 servo model.
// Dimensions VERIFIED 2026-11-30 against Feetech's own spec
// (Core Electronics translated PDF / PartsPlan) and cross-checked
// against ProtoJoint's model built from Feetech's outline + horn
// drawings. See panda-dimensions.scad for the numbers.
//
// LOCAL FRAME: origin = output-shaft axis, on the plane of the TOP
// face (the face the horn sits on).
//   X = along the case length (45.23), +X toward the far end
//       (output end at X = -10.11, far end at X = +35.12).
//   Y = across the case width (24.73), centred on the axis.
//   Z = along the output-shaft axis, +Z out of the top face.
// The case is 32 deep (Z -32..0). The top face is NOT flat:
//   * main face (spline area, D25.6 circle) at Z = 0 (reference),
//   * two side strips at Z 0..+1.50 (Y +/-6.96..+/-11.38),
//   * a central label MESA at Z 0..+2.60 (X +9.57..+33.67, Y +/-6.72).
//   [VERIFIED 2026-12-05 against Feetech's own vendor STEP
//   (ST3215-20200328-to-customer.stp): top-case Y levels 4.90 (main),
//   6.40 (strips, +1.50), 7.50 (mesa, +2.60). The Feetech drawing's
//   1.5 matches the side strips ONLY; the drawing's 35 total depth is
//   0.70 short of the STEP's 35.70. Corrected 2026-12-05 (redesign):
//   the mesa is modelled at +2.60, the strips at +1.50, and the
//   bracket plates are pocketed/windowed for them (leg-brackets.scad)
//   instead of sitting on the Z = 0 plane and fouling. The mesa is
//   NOT over the shaft (its near edge is 9.57 from the axis), so boss
//   clearance and the horn/spline interface are separate regions.
// The boss underneath stands 1.10 proud (Z -33.10..-32), so the
// modelled body is 35.70 deep overall (32 + 2.60 + 1.10) -- the
// drawing's 35 = 32 + 1.5 + 1.5 is wrong on both faces. The bottom
// boss is modelled as a full-length cube (a simplification: the real
// STEP bottom has a large face at -30.50 and only a small 2.84 x 5.5
// protrusion reaching -33.10); the full cube is conservative for
// clearance -- the inboard bracket plate at -35 clears it by 1.90.
// At the output end (X -10.11..0) the case is only 29 deep -- the step
// is modelled on the BOTTOM face here (Z -29..0); the drawing gives the
// 29 mm total but not which face carries the step, so VERIFY on the
// physical unit / STEP model before using the step for bracket clearance.
// The horn sits at Z 0..4.5; the back-shaft horn at Z -34.10..-37.20.
include <panda-dimensions.scad>

// --- envelope ---------------------------------------------------------
module sts3215_body() {
    difference() {
        union() {
            // main case: 32 deep, far end (X 0..35.12).
            // (The 35.70 mm figure is over the bosses: the top mesa
            // +2.60 and strips +1.50, the bottom boss +1.10 -- see
            // the frame note above.)
            color([0.15,0.15,0.18])
            translate([0, -sts_wid/2, -sts_dep_body])
                cube([sts_len-sts_axis_from_output_end, sts_wid, sts_dep_body]);
            // output end (X -10.11..0): case only 29 deep (sts_dep_shaft).
            // Step on the bottom face -- see the frame note above.
            color([0.15,0.15,0.18])
            translate([-sts_axis_from_output_end, -sts_wid/2, -sts_dep_shaft])
                cube([sts_axis_from_output_end, sts_wid, sts_dep_shaft]);
            // label MESA on the top face -- stands 2.60 PROUD
            // (X +9.57..+33.67, Y +/-6.72, Z 0..+2.60), CORRECTED
            // 2026-12-05 (redesign; was a single 1.5 cube). The
            // D25.6 clearance around the shaft is cut below, so the
            // mesa never meets the horn (D19.95) or the spline. The
            // bracket plates are pocketed/windowed for this mesa --
            // see leg-brackets.scad.
            color([0.2,0.2,0.22])
            translate([sts_boss_mesa_near, -sts_boss_mesa_w/2, 0])
                cube([sts_boss_mesa_far-sts_boss_mesa_near,
                      sts_boss_mesa_w, 2.60]);
            // side strips on the top face -- stand 1.50 PROUD
            // (X +6.23..+34.16, Y +/-6.96..+/-11.38, Z 0..+1.50).
            color([0.2,0.2,0.22])
            translate([sts_boss_strip_near, sts_boss_strip_y0, 0])
                cube([sts_boss_strip_far-sts_boss_strip_near,
                      sts_boss_strip_y1-sts_boss_strip_y0, 1.50]);
            color([0.2,0.2,0.22])
            translate([sts_boss_strip_near, -sts_boss_strip_y1, 0])
                cube([sts_boss_strip_far-sts_boss_strip_near,
                      sts_boss_strip_y1-sts_boss_strip_y0, 1.50]);
            // boss underneath (bottom face) -- stands 1.10 proud
            // (Z -33.10..-32), CORRECTED 2026-12-05 (redesign; was
            // 1.50, Z -33.5..-32). Total body depth now 35.70.
            color([0.2,0.2,0.22])
            translate([-sts_axis_from_output_end+4, -sts_wid/2+3, -sts_dep_body-1.10])
                cube([sts_len-8, sts_wid-6, 1.10]);
            // output shaft spline stub (25T, OD 5.9), 3.4 above the top face
            color([0.5,0.5,0.55])
            cylinder(d=5.9, h=3.4, $fn=24);
            // back shaft (25T, OD 5.9), 4.1 out of the bottom boss face.
            // Datum: measured from the boss bottom (Z=-33.10), so
            // the shaft ends at -37.20 and the back horn sits 1.0 clear of
            // the boss -- VERIFY on the physical unit (see fix-notes-a.md).
            color([0.5,0.5,0.55])
            translate([0,0,-sts_dep_body-1.10-4.1])
                cylinder(d=5.9, h=4.1, $fn=24);
        }
        // label-boss clearance: the circular spline area (D25.6,
        // vendor STEP r=12.80) sits LOW at body level -- cut it out
        // of the proud label boss so the boss is the flat plateau
        // OUTSIDE the circle only. The cut is a RING (outer D25.6,
        // inner D6.0) so the spline stub (D5.9, Z 0..3.4) is NOT cut
        // -- the inner D6.0 leaves a 0.05 radial clearance around
        // the spline, the same 0.05 the leg plates use (shaft_hole_d
        // 6 vs spline 5.9). It spans Z -0.1..+2.7 (the 0..+2.60 mesa
        // height with 0.1 margin each way; the 0.1 overcut into the
        // body top is a negligible recess in the spline area, which
        // is clearance, not a bearing face). A solid D25.6 cylinder
        // would WRONGLY cut the spline stub's lower 2 mm -- do not
        // use one. The ring clips a sliver of the mesa where the two
        // overlap (mesa near edge +9.57 vs circle r 12.80) -- harmless;
        // the bracket window is sized for the full mesa + clearance.
        difference() {
            translate([0, 0, -0.1]) cylinder(d=25.6, h=2.8, $fn=48);
            translate([0, 0, -0.2]) cylinder(d=6.0, h=3.0, $fn=24);
        }
        // mounting-hole pilots (M2 self-tap, D1.6 -- VERIFIED
        // 2026-12-05 against the vendor STEP: the mounting holes ARE
        // the D1.6 pilots; the D2.0 holes at the case ends are the
        // case-screw clearances, NOT mounting holes -- see
        // panda-dimensions.scad). Top pilots from the top face down
        // 5 and up through the side strips (+2.0, clearing the +1.50
        // strips by 0.50); they sit at Y +/-10.25, under the strips
        // only, OUTSIDE the mesa footprint (Y +/-6.72), so the mesa's
        // +2.60 height does not touch them. Bottom pilots from each
        // hole's own local face (the near-axis pair sits on the
        // stepped -29 face, the far pair on -32).
        for (p = sts_top_holes())
            translate([p[0], p[1], -5]) cylinder(d=1.6, h=7, $fn=12);
        for (p = sts_bot_holes())
            let (fz = p[0] < 0 ? -sts_dep_shaft : -sts_dep_body)
            translate([p[0], p[1], fz-5]) cylinder(d=1.6, h=5.5, $fn=12);
    }
}

// --- horn -------------------------------------------------------------
// Disc horn, 19.95 across: 2.5 disc + D9 boss = 4.5 total (NOT a uniform
// 4.5 disc). 4x M3 holes on a 14 mm PCD. Centre: D3.2 through-bore for
// the M3 horn screw, with a D5.9 spline recess in the underside of the
// disc for the 25T spline. (The old D6.0 through-hole was wrong: it is
// bigger than the model's own D5.5 screw head, so the screw could not
// seat -- the stepped bore is the drawing's form.)
module sts3215_horn() {
    difference() {
        union() {
            color([0.85,0.85,0.88])
            cylinder(d=sts_horn_d, h=2.5, $fn=48);
            color([0.85,0.85,0.88])
            translate([0,0,2.5]) cylinder(d=9, h=2.0, $fn=32);
        }
        for (a=[0:90:270])
            rotate([0,0,a])
                translate([sts_horn_holes_pcd/2, 0, -0.5])
                    cylinder(d=sts_horn_holes_d, h=3.5, $fn=16);
        // D3.2 through-bore (screw shank), full horn thickness
        translate([0,0,-0.5]) cylinder(d=3.2, h=5.5, $fn=24);
        // D5.9 spline recess, underside of the disc only
        translate([0,0,-0.5]) cylinder(d=5.9, h=2.5, $fn=24);
    }
    // horn screw M3x6, head stands 1.8 above the horn face
    // (user estimate 2026-12-05: ~2 mm -- within eyeball error of
    // 1.8; 1.8 kept, it is the drawing value and the difference is
    // 0.2 mm on the envelope).
    color([0.6,0.6,0.65])
    translate([0,0,sts_horn_t]) cylinder(d=5.5, h=1.8, $fn=24);
}

// --- back-shaft (idler) horn ------------------------------------------
// Same D19.95 / D14 PCD / 4x M3, but 2.1 disc + boss = 3.1 total and a
// D6.05 centre bore (drawing p.7). Boss faces AWAY from the case.
// Sits on the back shaft with its outer face flush with the shaft end
// (Z -37.20), 1.0 clear of the bottom boss (-33.10) -- see the body note.
module sts3215_back_horn() {
    difference() {
        union() {
            color([0.85,0.85,0.88])
            translate([0,0,-37.20+1.0]) cylinder(d=sts_horn_d, h=2.1, $fn=48);
            color([0.85,0.85,0.88])
            translate([0,0,-37.20]) cylinder(d=9, h=1.0, $fn=32);
        }
        for (a=[0:90:270])
            rotate([0,0,a])
                translate([sts_horn_holes_pcd/2, 0, -37.20-0.5])
                    cylinder(d=sts_horn_holes_d, h=4.1, $fn=16);
        // D6.05 centre bore, through (idler horn: clearance over the back
        // shaft, bearing-supported -- no spline recess unlike the drive horn)
        translate([0,0,-37.20-0.5]) cylinder(d=6.05, h=4.1, $fn=24);
    }
}

// --- mounting-hole positions (bracket API) ---------------------------
// Returns the 4 top-face hole centres as [x,y] pairs (Z = 0 plane).
// VERIFIED 2026-12-05 against the vendor STEP -- see
// panda-dimensions.scad. These functions are used by sts3215_body()
// (pilot cuts) and are the bracket builders' source for hole centres;
// do not re-derive the rects elsewhere. The D2.0 case-screw holes at
// the case ends are NOT in this API and must never be used as
// bracket holes.
// CORRECTED 2026-12-06 (thigh-inboard fix): the near pair is
// +near_axis toward the FAR end, NOT -near_axis toward the output
// end. The 2026-12-05 check got the rect SIZE (20.70 / 24.45) and
// the 8.3 distance right but the DIRECTION wrong. Re-verified
// against the vendor STEP CIRCLE edges (reliable centres): bottom
// pilots at servo x +8.3 / +32.75, top at +8.3 / +29.0 -- both
// rects' near pair 8.3 toward the far end, far pair near the far
// end (the user's back-face photo confirms: near pair just below
// the back-shaft boss, far pair near the far-end edge, sockets
// between them). The old -8.3 / +16.15 put the holes 16.6 mm off
// and missed the case pilots entirely.
function sts_top_holes() =
    let (x1 = sts_top_holes_near_axis,
         x2 = sts_top_holes_near_axis + sts_top_holes_l)
    [[x1,-sts_top_holes_w/2],[x1,sts_top_holes_w/2],
     [x2,-sts_top_holes_w/2],[x2,sts_top_holes_w/2]];
// 4 bottom-face hole centres (bottom face; local Z -29 stepped end /
// -32 far end -- see sts3215_body() for the pilot cuts). Both pairs
// sit on the -32 face (near pair +8.3 is past the stepped output end
// at X -10.11..0), so the fz conditional below takes -32 for both.
function sts_bot_holes() =
    let (x1 = sts_bot_holes_near_axis,
         x2 = sts_bot_holes_near_axis + sts_bot_holes_l)
    [[x1,-sts_bot_holes_w/2],[x1,sts_bot_holes_w/2],
     [x2,-sts_bot_holes_w/2],[x2,sts_bot_holes_w/2]];

// --- full servo (body + both horns), horns at zero --------------------
module sts3215() {
    sts3215_body();
    sts3215_horn();
    sts3215_back_horn();
}

// --- servo as a collision envelope ------------------------------------
// Bounding box of the full assembly (body + both horns + horn screw
// head): X -10.11..35.12, Y +/-12.365, Z -37.20..6.3. Use this, not the
// bare body, for collision checks -- the back horn reaches 2.20 below
// the old -35 envelope. NOTE: the envelope is a box, so it overstates
// the horn sweep (horns are D19.95 discs); a reported hit at a horn
// corner needs a check against the real horn geometry.
module sts3215_envelope() {
    color([0.15,0.15,0.18,0.6])
    translate([-sts_axis_from_output_end, -sts_wid/2, -37.20])
        cube([sts_len, sts_wid, 43.5]);
}
