// trunk-mount-plate.scad -- internal mounting shelves for the trunk.
// Phase A/B. Three shelf levels inside the 110 (X, fore-aft) x 120 (Y,
// lateral) x 95 (Z) trunk (code frame X forward, Y lateral -- see
// panda-dimensions.scad; the old 120 (X) x 110 (Y) header was the
// pre-swap axes and is corrected here). Each shelf is a 100 x 110 x 3
// plate on 4x M3 corner screws into ribs in the trunk shell (Phase C).
// Shelf 100 (X) x 110 (Y) fits the 104 x 114 interior with 2 mm/side.
// Every board is screwed to standoffs and removable. A 15 mm cable
// channel runs along the front (+X) edge of every shelf for the
// neck-channel wires + Flex FPC; it is cut in SEGMENTS (see
// shelf_plate()) so plate material remains under any standoff that
// would otherwise sit over the slot (Pi front standoffs on the mid
// shelf, BNO055 front standoffs on the upper shelf).
//
// Levels (Z rel trunk origin; trunk floor -74, top +21):
//   lower  Z=-70 : 2x 18650 holders in printed cradles (pocket
//                  79.9 x 42.11, +1 mm/side) + HW-391 BMS + IP2326
//                  charger on the trunk REAR WALL (Phase C, NOT on
//                  this shelf; IP2326 VERIFIED 2026-12-05:
//                  31.2x18.1x1, holes 15x28.5 D1.0, USB-C overhang
//                  to 32 -- see panda-dimensions.scad)
//   mid    Z=-38 : Pi 5 ROTATED 90 deg to the fit-study lock (85
//                  lateral x 56 fore-aft, front of shelf) + Waveshare
//                  Bus Servo Adapter + MAX98357A amp + CR3520 buck
//                  #2 (VERIFIED 2026-12-05: 42x24, holes 18x38
//                  D1.0 -- bosses DRAWN, see mid_shelf())
//                  (Pi 5 / Waveshare / amp hole patterns VERIFIED
//                  2026-11-30)
//   upper  Z=-3  : ReSpeaker Flex core + BNO055 (moved here from the
//                  mid shelf, rotated, front strip) + INA226
//                  (VERIFIED 2026-12-05: 21.5x25, holes 18.5 apart
//                  D2.0 -- see upper_shelf()) + CR3520 buck #1
//                  (VERIFIED 2026-12-05, bosses DRAWN).
//                  Shelf spacing is 35 mm (mid -38, upper -3), giving
//                  a 10.3 mm plenum above the Pi cooler (top -13.3).
// The trunk shell must SPLIT (front panel / midline) so the shelves
// are reachable without disassembling the legs -- see README.
//
// Frame: shelf local -- X = robot fore-aft (-50..+50), Y = robot
// lateral (-55..+55). Board hole lists are [x,y] from each board's
// own lower-left corner (see panda-dimensions.scad). A board rotated
// 90 deg uses board_standoffs_rot90(): its local long edge runs
// along shelf Y, its local short edge along shelf X.
include <panda-dimensions.scad>

shelf_t = 3;
shelf_x = 100;   // fore-aft (2 mm/side clear in the 104 interior)
shelf_y = 110;   // lateral (2 mm/side clear in the 114 interior)
standoff_h = 6;
standoff_d = 6;

// ---- generic 4-hole standoff group ------------------------------------
// holes: list of [x,y] from the board's lower-left corner.
// bx,by: the board's lower-left corner on the shelf. d: hole dia.
module board_standoffs(holes, bx, by, d) {
    for (p=holes)
        difference() {
            translate([bx+p[0], by+p[1], shelf_t])
                cylinder(d=standoff_d, h=standoff_h, $fn=20);
            translate([bx+p[0], by+p[1], shelf_t-0.5])
                cylinder(d=d, h=standoff_h+1, $fn=12);
        }
}

// ---- generic 4-hole standoff group, board rotated 90 deg ---------
// Same as board_standoffs, but the board's local long edge (its hole
// list's x axis) runs along shelf Y and its local short edge along
// shelf X. bx,by is still the board's lower-left corner on the shelf
// (bx = shelf X of the board's short-edge side, by = shelf Y of the
// board's long-edge start). The hole pattern is symmetric, so the
// 180 deg flip ambiguity does not change the printed geometry; the
// board's port/GPIO edge direction is fixed by the caller's comment.
module board_standoffs_rot90(holes, bx, by, d) {
    for (p=holes)
        difference() {
            translate([bx+p[1], by+p[0], shelf_t])
                cylinder(d=standoff_d, h=standoff_h, $fn=20);
            translate([bx+p[1], by+p[0], shelf_t-0.5])
                cylinder(d=d, h=standoff_h+1, $fn=12);
        }
}

// ---- shelf plate with corner holes + a front cable channel ----------
// The channel is a 15 mm slot along the +X edge (the neck wires and
// the Flex FPC pass through it between levels). `channel` is a list
// of [y0,y1] slot segments (default one full segment, Y -45..45).
// A segment is OMITTED wherever a standoff must stand on solid
// plate: the omitted interval is a bridge of plate material, and the
// wires pass through the remaining segments. The bridge intervals
// are dimensioned in the calling shelf module; do NOT extend a
// segment under a standoff (that was the BNO055 defect, §C2.4).
// `vents` is a list of [x,y] centres for D4 vent holes (upper shelf
// only, above the Pi cooler).
module shelf_plate(channel=[[-45,45]], vents=[]) {
    difference() {
        translate([-shelf_x/2, -shelf_y/2, 0]) cube([shelf_x, shelf_y, shelf_t]);
        for (x=[-shelf_x/2+5, shelf_x/2-5])
            for (y=[-shelf_y/2+5, shelf_y/2-5])
                translate([x, y, -0.5]) cylinder(d=m3_clear, h=shelf_t+1, $fn=12);
        // front cable channel (15 wide, along the +X edge), segmented
        for (seg=channel)
            translate([shelf_x/2-15, seg[0], -0.5]) cube([15, seg[1]-seg[0], shelf_t+1]);
        // vent holes (D4) above the Pi cooler
        for (v=vents)
            translate([v[0], v[1], -0.5]) cylinder(d=4, h=shelf_t+1, $fn=16);
    }
}

// (No placeholder-zone module: boards without a verified pattern get
//  NO bosses and a ghost cube only, with the measurement named in the
//  calling module's comment -- see the CR3520 notes above.)

// ---- mid shelf (Z=-38): Pi 5 ROTATED 90 deg + Waveshare + amp + ---
// ---- buck #2 placeholder. D8 fix (checklist §D, §G.8): the Pi is
// rotated to the fit-study lock orientation -- 85 lateral (Y) x 56
// fore-aft (X), at the FRONT of the shelf (X -6..+50, Y -42.5..+42.5)
// -- which restores the 44-deep rear strip (X -50..-6) as the power
// mezzanine: Waveshare + MAX98357A amp + CR3520 buck #2. The BNO055
// loses its mid-plate corner and moves to the upper shelf (see below).
// Pi orientation: GPIO edge toward the FRONT (+X, toward the cable
// channel the neck wires rise through); USB-C / USB-A / Ethernet
// edge toward the REAR (-X, toward the mezzanine -- short runs to the
// Waveshare and to the buck). The port edge overhangs the Pi outline
// by up to 3.9 mm, i.e. to X -9.9: the Waveshare (front edge -16)
// clears it by 6.1 mm and the buck placeholder (front edge -25) by
// 15.1 mm. Ports must NOT face front: the front edge is the shelf
// edge (+50) and the trunk interior ends at +52, so a front-facing
// port overhang (+53.9) would hit the front wall.
// Cable channel: the Pi's front standoffs sit at X 46.5, over the
// channel slot (X 35..50) -- so the channel is BRIDGED under them
// (plate kept at Y -43..-35 and Y 15..23, covering the D6 standoff
// discs Y -42..-36 and 16..22 with 1 mm). Remaining slot segments
// Y -35..15 (50 mm) and Y 23..45 (22 mm) still pass the lower-to-mid
// wires; the 14 mm neck bundle itself rises from the Pi (above this
// shelf) through the UPPER shelf's channel, not this one. NOTE for
// Phase C: the Pi board roofs the channel segments below it (only a
// 6 mm gap under the board), so wires crossing this shelf must run
// flat under the Pi or around its sides -- route and check in Phase C.
// Cooler: Pi stack is plate 3 + standoff 6 + board 2 + cooler 13.7,
// so the cooler top is at Z -38+24.7 = -13.3 (NOT -23 as the old D8
// note claimed); with the upper shelf at -3 the plenum is 10.3 mm.
module mid_shelf() {
    // channel segments: bridges Y -43..-35 and 15..23 under the Pi
    // front standoffs (see above)
    shelf_plate(channel=[[-35,15],[23,45]]);
    // Pi 5: 85 x 56 rotated, lower-left (-6,-42.5). Holes 58x49
    // (rotated: 49 fore-aft x 58 lateral), D2.7. Cooler faces UP.
    board_standoffs_rot90(pi5_hole_xy, -6, -42.5, pi5_hole_d);
    // Waveshare Bus Servo Adapter (A): 42 x 33 rotated (42 lateral x
    // 33 fore-aft), lower-left (-49,-47), board X -49..-16, Y -47..-5.
    // Holes 37x28 (reseller-confirmed, §A7), D2.5. Standoffs at
    // (-46.5,-44.5), (-46.5,-7.5), (-18.5,-44.5), (-18.5,-7.5):
    // nearest shelf corner hole (-45,-50) is 5.70 mm from (-46.5,-44.5),
    // i.e. 1.0 mm between the D6 standoff disc and the D3.4 hole.
    board_standoffs_rot90(waveshare_hole_xy, -49, -47, waveshare_hole_d);
    // MAX98357A amp: 17.78 x 19.05, lower-left (-49,-8), board
    // X -49..-31.22, Y -8..11.05. Only TWO holes, on one edge
    // (12.70 apart, D2.5, VERIFIED) at shelf (-46.46,8.51) and
    // (-33.76,8.51); the free end (Y -8 side) needs a printed clip
    // or header/terminal-block capture (Phase C) -- do NOT assume
    // 4 corner holes exist on this board.
    board_standoffs(max98357_hole_xy, -49, -8, max98357_hole_d);
    // CR3520 buck #2 -- VERIFIED 2026-12-05 (42x24, holes 18x38
    // D1.0, measured unit). Rotated 90 deg: 24 fore-aft, 42
    // lateral. Lower-left (-43,12); D6 bosses (D1.0 holes -- at the
    // FDM print limit, drill/ream after printing if the printer
    // cannot hold 1.0 mm). The placeholder position (-49,13) was
    // 3.16 mm from the rear-left corner hole (-45,50) -- too close
    // for D6+D3.4 (needs 4.7 mm) -- so the buck moved 6 mm right
    // (to -43), giving 5.39 mm. Clearance to the Pi's far-right
    // port edge (X=-9.9) is 9.1 mm (was 15.1 at the placeholder);
    // the (-40,14) standoff disc edge just touches the amp board's
    // top edge (Y=11.05) at Z=9 by 0.05 -- face-to-face, within
    // print tolerance, not an overlap; check it on the print.
    board_standoffs_rot90(cr3520_hole_xy, -43, 12, cr3520_hole_d);
    // ghosts for the fit check render
    %translate([-6, -42.5, shelf_t+standoff_h]) cube([56, pi5_x, 2]);
    // cooler ghost, centred on the Pi: X 0.75..43.25, Y -31.75..31.75
    %translate([0.75, -31.75, shelf_t+standoff_h+2]) cube([pi5_cooler_y, pi5_cooler_x, pi5_cooler_h]);
    %translate([-49, -47, shelf_t+standoff_h]) cube([waveshare_y, waveshare_x, 2]);
    %translate([-49, -8, shelf_t+standoff_h]) cube([max98357_x, max98357_y, 3]);
    %translate([-43, 12, shelf_t+standoff_h]) cube([cr3520_y, cr3520_x, 10]);
}

// ---- lower shelf: 2x 18650 holders in printed cradles --------------
// Holders are 77.9 x 40.11 x 21.41 (VERIFIED) with NO mounting holes,
// so each sits in a cradle: side walls + end stops, 10 tall, with a
// POCKET of 79.9 x 42.11 -- the holder +1 mm clearance PER SIDE.
// (The old cradle had ZERO clearance: inner gaps exactly 77.9 x
// 40.11, so the holder could not drop in. The README's "1 mm
// clearance" was false -- 1.5 mm is the wall THICKNESS, not clearance.)
// The holder drops in from above and is retained by the walls; a strap
// (not modelled) can go over the top.
// NOTE: cells are swapped by removing this shelf (4 corner screws) --
// there is only ~7 mm between the holder tops and the mid shelf, not
// enough to lift a cell out in place. The HW-391 BMS (48x20x3,
// no holes -- clip/tape mount) and IP2326 charger (VERIFIED
// 2026-12-05: 31.2x18.1x1, holes 15x28.5 D1.0, USB-C overhang to 32)
// mount on the trunk's rear wall above the holders (Phase C). No
// bosses for either are drawn anywhere here.
module lower_shelf() {
    shelf_plate();
    for (y0=[-52, 11.89]) {
        // pocket: holder +1 mm/side. Holder at X -47..30.9,
        // Y y0..y0+40.11; pocket X -48..31.9, Y y0-1..y0+41.11.
        // Walls are 1.5 thick, 10 tall, around the pocket.
        // cradle side walls (along the holder's long edges)
        translate([-48, y0-2.5, shelf_t]) cube([79.9, 1.5, 10]);
        translate([-48, y0+41.11, shelf_t]) cube([79.9, 1.5, 10]);
        // cradle end stops
        translate([-49.5, y0-2.5, shelf_t]) cube([1.5, 45.11, 10]);
        translate([31.9, y0-2.5, shelf_t]) cube([1.5, 45.11, 10]);
        // ghost: the holder itself
        %translate([-47, y0, shelf_t]) cube([holder_x, holder_y, holder_h]);
    }
}

// ---- upper shelf (Z=-3): Flex core + BNO055 + INA226 + buck #1 --
// Flex VERIFIED (official DXF): 70.5x52.2, 4x D3.3, rect 62.5x44.2.
// INA226 VERIFIED 2026-12-05: 21.5x25, 2x D2.0, 18.5 apart -- see
// below (the 2 LARGE gold holes are LIVE terminals, not screws).
// CR3520 buck #1 VERIFIED 2026-12-05: 42x24, holes 18x38 D1.0 --
// bosses DRAWN, see below.
// BNO055 refuge (D8 consequence): the rotated Pi takes the mid-plate
// corner the BNO055 used to occupy, so it moves here, to the upper
// shelf FRONT STRIP, ROTATED 90 deg: 20.32 deep (X) x 25.4 wide (Y),
// lower-left (27,-12.7), board X 27..47.32, Y -12.7..12.7, in the
// X 25.5..50 x Y -26..26 free zone beside the Flex (Flex ends X 25.5;
// 1.5 mm gap). Holes 20.32x15.24, D2.5, VERIFIED. Board front-right
// per the fit-study lock.
// Cable channel: the BNO055's front standoffs sit at X 44.78, over
// the channel slot (X 35..50) -- so the channel is BRIDGED under
// them (plate kept at Y -15..15, covering the D6 standoff discs
// Y -13.16..-7.16 and 7.16..13.16 with 1.8 mm). Remaining slot
// segments Y -45..-15 and 15..45 (30 mm each) still pass the 14 mm
// neck bundle + Flex FPC rising from the Pi below.
// Cooler venting: the upper shelf is a solid plate directly above the
// Pi cooler, so it is perforated with 10x D4 vent holes over the
// cooler footprint (cooler X 0.75..43.25, Y -31.75..31.75 rel the
// shelf) -- at (5,+-29), (13,+-29), (21,+-29), (29.5,+-17),
// (29.5,+-25). Every vent clears the Flex standoffs (nearest 6.8 mm
// centre-to-centre vs D6+D4 = 5 mm needed + 1 mm margin), the BNO055
// standoffs (nearest 6.84 mm), the BNO055/Flex board footprints and
// the cable channel (nearest vent edge 31.5 vs channel edge 35).
// Plenum (see header): upper shelf at -3, cooler top -13.3, 10.3 mm.
module upper_shelf() {
    shelf_plate(channel=[[-45,-15],[15,45]],
        vents=[[5,29],[5,-29],[13,29],[13,-29],[21,29],[21,-29],
               [29.5,17],[29.5,-17],[29.5,25],[29.5,-25]]);
    // ReSpeaker Flex XVF3800 core: 70.5 x 52.2, lower-left (-45,-26).
    board_standoffs(flex_hole_xy, -45, -26, flex_hole_d);
    // BNO055: 25.4 x 20.32 ROTATED (20.32 deep x 25.4 wide),
    // lower-left (27,-12.7). Holes 20.32x15.24, D2.5, VERIFIED.
    // Standoffs at (29.54,+-10.16) and (44.78,+-10.16); the X 44.78
    // pair stands on the channel bridge (see above), NOT over the void.
    board_standoffs_rot90(bno055_hole_xy, 27, -12.7, bno055_hole_d);
    // INA226: 21.5 x 25, lower-left (-45, 27) -- VERIFIED 2026-12-05
    // on the physical unit: this is the 21.5x25 variant (NEITHER
    // the 20x27 NOR the blue 21.2x19.08 / D3.25 variant). Mounting
    // holes are the 2 SMALL corner holes: 2x D2.0, 18.5 apart, on
    // the long centreline, 3.25 from each short end -- standoffs at
    // (-34.25,30.25) and (-34.25,48.75). WARNING: the 2 LARGE gold
    // holes beside V+ and V- are the CURRENT TERMINALS -- live, part
    // of the shunt path. NEVER put a metal screw through them; only
    // the 2 small corner holes take screws. (The old +/-1 mm slot
    // idea is moot now the positions are measured.)
    board_standoffs(ina226_hole_xy, -45, 27, ina226_hole_d);
    // CR3520 buck #1 -- VERIFIED 2026-12-05 (42x24, holes 18x38
    // D1.0, measured unit). Unrotated: 42 lateral, 24 fore-aft.
    // Lower-left (-42,-52); D6 bosses (D1.0 holes -- at the FDM
    // print limit, drill/ream after printing if the printer cannot
    // hold 1.0 mm). The placeholder position (-45,-52) put a
    // standoff at (-43,-49), 2.24 mm from the corner hole (-45,-50)
    // -- too close for D6+D3.4 (needs 4.7 mm) -- so the buck moved
    // 3 mm right (to -42), giving 5.10 mm. Clearance to the Flex
    // standoff at (-41,-22) is 9.06 mm; 2 mm gap to the Flex board
    // edge (Y=-26 vs the buck top Y=-28).
    board_standoffs(cr3520_hole_xy, -42, -52, cr3520_hole_d);
    // ghosts for the fit check render
    %translate([-45, -26, shelf_t+standoff_h]) cube([flex_x, flex_y, 10]);
    %translate([27, -12.7, shelf_t+standoff_h]) cube([bno055_y, bno055_x, 3]);
    %translate([-45, 27, shelf_t+standoff_h]) cube([ina226_x, ina226_y, 5]);
    %translate([-42, -52, shelf_t+standoff_h]) cube([cr3520_x, cr3520_y, 10]);
}
// NOTE -- D8 RESOLVED in this pass (checklist §D, §G.8): the Pi is
// rotated 90 deg to the fit-study lock orientation (85 lateral x 56
// fore-aft, front of the mid shelf), which restores the rear-strip
// power mezzanine (X -50..-6, 44 deep) for the Waveshare adapter,
// MAX98357A amp and CR3520 buck #2 -- see mid_shelf(). The INA226
// stays on the upper shelf (the mezzanine row 42+25+18 = 85 lateral
// fits without it), and the BNO055 moves to the upper shelf front
// strip, rotated (see upper_shelf()).
// CORRECTION to the old option-(a) note that used to stand here: the
// Pi cooler top is at Z -13.3 (mid shelf -38 + plate 3 + standoff 6
// + board 2 + cooler 13.7), NOT -23. A 4th half-shelf at Z=-23 would
// INTERSECT the cooler, and a shelf AT the cooler top would have
// 0 mm clearance, not 7 mm -- option (a) is dead as stated. The
// side-wall Waveshare mount is likewise NOT viable (a 33 mm-tall
// vertical board fits in none of the 29/27/23 mm inter-shelf heights
// and overlaps the hip-roll servos) -- do not revive it. The
// rear-strip mezzanine above is the fix; no Waveshare bosses are
// placed anywhere except the mid-shelf mezzanine.
// Wago 221 junctions have NO home anywhere in this CAD (no shelf,
// wall or bracket holds them) -- Phase C item, not invented here.

// ---- printable part (one shelf at a time via -D level=...) -----------
level = "mid"; // mid | lower | upper
if (level == "mid") mid_shelf();
else if (level == "lower") lower_shelf();
else if (level == "upper") upper_shelf();
