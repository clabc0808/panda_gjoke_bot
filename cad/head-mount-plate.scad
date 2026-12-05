// head-mount-plate.scad -- internal mounting plate for the head.
// Phase A/B. Carries the 01Studio CanMV K230 board (seated forward,
// 10 cm eye cables) and the two MG90S ear servos. The plate bolts to
// internal ribs in the head shell (Phase B) with 4x M3 screws; every
// board is screwed to standoffs and removable.
//
// Frame: plate local -- X lateral (0..140), Y vertical (0..108),
// Z out of the plate (toward the face). The plate is vertical.
// Plate X is the head's LATERAL direction (code-frame Y); plate Y
// is vertical (code-frame Z). See panda-dimensions.scad: the head
// shell is 150 LATERAL x 120 fore-aft x 115 tall (code head_y=150,
// head_x=120) -- do not swap these back.
//   K230: 88 (X) x 55 (Y) x 15, holes 78x49 rect + D3.0 VERIFIED
//     2026-12-05 on the physical board (outline measured 88x55, not
//     the drawing's 85x56; spacing 78x49 confirmed matching the CAD)
//     (checklist §A7); standoff holes D2.8 -- an M2.5 screw passes
//     either way, acceptable. CSI connectors face the eyes (+Y, top);
//     the arrow mark above the board's top edge marks the eye side
//     (the 78x49 pattern is symmetric, so nothing else enforces it).
//   MG90S: body VERIFIED (22.8x12.2x28.5); tab span 32.1 VERIFIED
//     (TowerPro E); hole spacing 27.5 PROVISIONAL -- measure the
//     physical servo before printing (clones vary); hole dia 2.2
//     GUESS; tab-hole height centred in the 12.2 thickness ASSUMED.
//   MAX98357A amp: REMOVED (fix C1, D6 / checklist §C2.8, §D6).
//     The amp lives in the TRUNK mezzanine (short I2S); the head
//     plate's amp standoffs + capture lip are deleted. The lip was
//     non-functional as drawn anyway (1 mm short in Z, §C2.8).
//
// LAYOUT NOTE (found while placing the ears): the K230 is 88 wide and
// the plate was 95, leaving 5 mm margins -- the ear servos cannot fit
// beside it. The plate is widened to 140 and the ears sit in the side
// margins. The head shell is 150 LATERAL (code Y) x 120 fore-aft
// (code X); inner lateral width ~144 (150 - 2x3 wall), so the 140
// plate fits with 2 mm clearance each side. (The old note said the
// shell "is 150 wide" without saying which axis -- it is the lateral
// one; the 140 plate fits ONLY in the corrected 144 lateral inner
// width, not in the 114 fore-aft inner width.) Plate height is 108
// (shell inner height ~109). If the shell's inner width comes out
// under 144 in Phase B, the plate must shrink and the ears move to
// shell-side brackets instead.
// The K230 sits LOW (y0=14, top at 69) so its top corners clear the
// ear pockets (pocket bottom 75): with the pockets widened to 30.5
// in X, the servo bodies reach X 31.5 / 108.5 and would clash with
// the K230's top corners (3 mm, §C2.3) at the old y0=38. Separating
// them in Y (K230 top 69, pocket bottom 75) resolves it.
include <panda-dimensions.scad>

plate_t = 3;
standoff_h = 6;      // standoff height above the plate (board clearance)
standoff_d = 6;      // standoff boss diameter
plate_w = 140;  // X (widened from 95 -- see layout note above)
plate_h = 108;  // Y
// K230 board lower-left corner on the plate:
k230_x0 = (plate_w - k230_x)/2;   // 26, centred laterally (88 wide)
k230_y0 = 14;                     // board bottom 14 above the plate
// bottom; top at 69, 6 mm clear of the ear-pocket bottom walls (75).
// (Was 38: the widened ear pockets clashed with the K230 top corners.)
// MG90S ear servos: pockets on the plate's top corners, beside the
// K230. The servo lies on its side in the pocket: shaft axis along X
// (shaft pointing outward, out through the side panel, so the ear
// flaps forward/backward); its footprint on the plate is 28.5 (X,
// the shaft-axis height, TowerPro C) x 22.8 (Y, the tab-axis length)
// x 12.2 (Z, thickness). Pocket X was 23 -- 5.5 short (9.5 if the
// A=32.5 shaft boss must clear); the body overhung into the K230
// zone (§C2.3). The mounting tabs are at the servo's BASE (inboard
// end, opposite the shaft/horn), NOT at the shaft edge; tab holes
// run parallel to the shaft (X), so the lugs are HORIZONTAL along X.
// Tab span 32.1 VERIFIED (TowerPro E); hole spacing 27.5 apart
// along Y is PROVISIONAL (measure the physical servo before
// printing -- clones vary by a few tenths). Tab-hole height is
// ASSUMED centred in the 12.2 thickness (plate_t + 6.1); confirm
// on the physical servo with the spacing. DO NOT PRINT the lugs
// until the servo is measured (checklist §G.10).
mg90_pocket_w = 30.5; // X: 28.5 body + 2 clearance
mg90_pocket_h = 27;   // Y: 22.8 body + 2x1.5 walls + 2x0.6 clearance
mg90_pocket_y0 = plate_h - mg90_pocket_h - 6; // 75 -- pocket top 102,
// 6 below the plate edge; the top lugs (cy+13.75) stay on the plate.
mg90_lug_len = 6;     // lug length along X, inboard of the tab face
mg90_lug_h = 8.6;     // lug height above the plate face: hole centre
// 6.1 (tab hole, centred in the 12.2 thickness) + 2.5 lug radius.
mg90_tab_hole_z = 6.1; // [ASSUMED -- see above]

// ---- standoff boss with an M2.5 clearance hole -----------------------
module standoff(x, y, h, d) {
    difference() {
        translate([x, y, plate_t]) cylinder(d=d, h=h, $fn=20);
        translate([x, y, plate_t-0.5]) cylinder(d=m25_clear, h=h+1, $fn=12);
    }
}

// ---- ear servo mounting lug (M2 hole, HORIZONTAL along X) -------------
// The tab hole axis is parallel to the shaft (X), so the lug is a
// block standing on the plate face with its hole bored along X.
// xf = the tab-face X (servo base end); the lug extends mg90_lug_len
// inboard from it (dir=+1: +X, left ear; dir=-1: -X, right ear).
// The lug top (plate_t+8.6) sits 2.5 above the hole centre, and the
// hole centre (plate_t+6.1) is the tab hole, centred in the servo's
// 12.2 thickness [ASSUMED -- confirm on the physical servo].
module ear_lug(xf, y, dir) {
    difference() {
        translate([dir>0 ? xf : xf-mg90_lug_len, y-2.5, plate_t-0.5])
            cube([mg90_lug_len, 5, mg90_lug_h+0.5]);
        translate([dir>0 ? xf-0.5 : xf-mg90_lug_len-0.5, y, plate_t+mg90_tab_hole_z])
            rotate([0,90,0]) cylinder(d=mg90_hole_d, h=mg90_lug_len+1, $fn=12);
    }
}

// ---- the plate ---------------------------------------------------------
module head_mount_plate() {
    difference() {
        union() {
            // main plate
            cube([plate_w, plate_h, plate_t]);
            // 4x K230 standoffs (78x49 rect, from the board's lower-left)
            for (p=k230_hole_xy)
                standoff(k230_x0 + p[0], k230_y0 + p[1], standoff_h, standoff_d);
            // (No amp here -- MAX98357A moved to the trunk mezzanine, D6.)
            // ear servo pockets: side walls + 2 horizontal lugs each.
            // Left ear (shaft points -X): tabs/lugs at the inboard (+X)
            // end. Right ear (shaft points +X): tabs/lugs at the
            // inboard (-X) end. Lugs sit clear of the plate corner M3
            // holes (old vertical bosses were 1.06 mm away and merged
            // with them, §C2.3/L-N1). Walls are 3 tall so the M2
            // screws (centre plate_t+6.1, bottom plate_t+5.0) pass
            // 2 mm above them; walls stop 1 mm short of the tab band
            // (X 29.5..31.5 / 108.5..110.5) so they never touch the
            // tab flange. Top walls are shortened at the outer end to
            // clear the corner M3 holes (1.3 mm).
            for (s=[0,1]) {
                px = s==0 ? 2 : plate_w - 2 - mg90_pocket_w;
                py = mg90_pocket_y0;
                // servo body placement: 1 mm X clearance, centred in Y
                bx0 = s==0 ? px+1 : px+mg90_pocket_w-1-mg90_dep;
                by0 = py + (mg90_pocket_h-mg90_len)/2;
                cy = by0 + mg90_len/2;
                // side walls (along the pocket's Y edges, 3 tall)
                wlo = s==0 ? px : px+4;             // clear of tab band
                whi = s==0 ? px+26.5 : px+mg90_pocket_w;
                translate([wlo, py, plate_t-0.5])
                    cube([whi-wlo, 1.5, 3.5]);
                tlo = s==0 ? px+6 : wlo;            // clear of corner hole
                thi = s==0 ? whi : px+24.5;         // clear of corner hole
                translate([tlo, py+mg90_pocket_h-1.5, plate_t-0.5])
                    cube([thi-tlo, 1.5, 3.5]);
                // 2 horizontal lugs at the BASE (inboard) end, 27.5
                // apart along Y (PROVISIONAL spacing -- measure servo).
                txf = s==0 ? bx0+mg90_dep : bx0;   // tab-face X
                tdir = s==0 ? 1 : -1;              // lug extends inboard
                ear_lug(txf, cy-mg90_hole_spacing/2, tdir);
                ear_lug(txf, cy+mg90_hole_spacing/2, tdir);
            }
        }
        // 4x M3 corner holes (plate -> head shell ribs)
        for (x=[5, plate_w-5])
            for (y=[5, plate_h-5])
                translate([x, y, -0.5]) cylinder(d=m3_clear, h=plate_t+1, $fn=12);
        // cable slot: the K230 UART + power wires pass behind the plate
        translate([plate_w/2-8, k230_y0-4, -0.5]) cube([16, 4, plate_t+1]);
    }
    // K230 orientation mark: raised arrow above the board's top edge,
    // pointing +Y (toward the eyes). Mount the K230 with its CSI
    // connectors on the arrow side -- the 78x49 hole pattern is
    // symmetric, so this mark is the only orientation cue.
    translate([0, 0, plate_t-0.5]) linear_extrude(height=1.5)
        polygon([[66,70.5],[74,70.5],[70,74.5]]);
    // ghost: K230 board envelope (for the fit check render)
    %translate([k230_x0, k230_y0, plate_t+standoff_h])
        cube([k230_x, k230_y, k230_h]);
    // ghost: ear servo bodies (on their sides, shaft outward, base inboard)
    %translate([3, mg90_pocket_y0+2.1, plate_t])
        cube([mg90_dep, mg90_len, mg90_wid]);
    %translate([plate_w-3-mg90_dep, mg90_pocket_y0+2.1, plate_t])
        cube([mg90_dep, mg90_len, mg90_wid]);
}

// ---- printable part ----------------------------------------------------
head_mount_plate();
