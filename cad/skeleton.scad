// skeleton.scad -- panda robot dimensioned skeleton + servo anchoring.
// Phase A. Zero pose (legs straight) is the reference for the brackets;
// home pose (Duck home keyframe) is the standing check.
// Robot frame: origin at floor centre, X forward, Y left, Z up.
//
// Servo orientations (local frame: shaft = local Z, body long = local X):
//   hip yaw    shaft -Z (horn down),  body +X
//   hip roll   shaft +X,              body -Z (hangs down)
//   hip pitch  shaft +/-Y (outboard), body -Z (hangs down the thigh)
//   knee       shaft +/-Y,            body +Z (body in the thigh, above knee)
//   ankle      shaft +/-Y,            body +Z (body in the shin, above ankle)
//   neck pitch shaft +Y,              body -Z
//   head pitch shaft +Y,              body +Z
//   head yaw   shaft +Z,              body +X
//   head roll  shaft +X,              body -Z
include <panda-dimensions.scad>
include <sts3215.scad>

// pose: 0 = zero (legs straight, trunk origin 196.12 above floor),
//       1 = home (Duck home keyframe, trunk origin 165 above floor)
pose = 1;
// show the floor plane (reference only -- keep OFF for STL export:
// the plane's overlap with the foot sole confuses the CGAL union)
show_floor = false;
// show ghosted shell volumes for scale (trunk, head, feet)
show_shells = true;
// show the C1 lidar in its crown pocket
show_lidar = true;

// orient local axes: local X -> bx, local Y -> by, local Z -> bz.
module orient(bx, by, bz) {
    multmatrix([[bx[0],by[0],bz[0],0],
                [bx[1],by[1],bz[1],0],
                [bx[2],by[2],bz[2],0],
                [0,0,0,1]]) children();
}

// trunk origin height above the floor for the chosen pose
// (renamed trunk_origin_z: the name trunk_z already means the trunk
// HEIGHT (95) in panda-dimensions.scad -- the collision made the
// ternary silently take the wrong branch)
trunk_origin_z = pose == 1 ? home_trunk_z : -sole_z_rel; // 163.62 or 196.12
// Home-pose leg angles (deg, about the Y/pitch axis), from the Duck home
// keyframe (left leg; right differs by <0.5 deg). Both legs use the same
// PHYSICAL angles -- the MJCF's left/right signs differ only because
// its two leg frames are mirrored. Thigh -36.09 (knees forward),
// knee +78.39, ankle -44.92. FK check (planar): at trunk 150
// the ankle lands at ~28.2 mm, so with ankle_to_sole 38.82 the sole
// bottom sat ~15.1 mm below the floor -- hence home_trunk_z is 163.35,
// not the Duck keyframe 150 (see below for the derivation).
// The keyframe angle sum is -2.62 deg, so the home foot tilted -2.62 deg
// (heel corners ~1.8 mm below the flat-sole plane, lowest sole point
// ~0.16 mm below the floor at trunk 165). FIXED here: the placeholder
// foot is counter-rotated +2.62 deg about the ankle axis at home pose
// (leg(), below), so it sits flat. The joint angles are the MJCF
// keyframe values and are UNTOUCHED -- only the placeholder foot is
// levelled. home_trunk_z re-derived for the flat foot: 163.62
// (skeleton's own FK, verified by export: home Z min 0.00; the
// checklist's 164.38 flat-foot reading is the full-3D print-foot value
// -- the ~0.8 mm difference is the placeholder foot's centred blocks
// vs the print foot's real ankle offset, and this skeleton's home pose
// carries no hip-roll rotation).
pitch_deg = -36.09;
knee_deg  =  78.39;
ankle_deg = -44.92;

// ---- one leg, side s = 0 (left, +Y) or 1 (right, -Y) ---------------
module leg(s) {
    ysgn = s == 0 ? 1 : -1;
    // hip yaw servo 10/20
    translate([hip_yaw_x, ysgn*hip_yaw_y, hip_yaw_z])
        orient([1,0,0],[0,-1,0],[0,0,-1]) sts3215();
    // hip roll servo 11/21
    translate([hip_roll_x, ysgn*hip_yaw_y, hip_roll_z])
        orient([0,0,-1],[0,1,0],[1,0,0]) sts3215();
    // hip pitch + thigh + knee + shin + ankle + foot, as a nested chain
    // (pitch rotations are about the Y axis through each joint)
    translate([hip_pitch_x, ysgn*hip_pitch_y, hip_pitch_z])
    rotate([0, pose==1 ? pitch_deg : 0, 0]) {
        // hip pitch servo 12/22 (body hangs down the thigh)
        orient([0,0,-1], ysgn>0 ? [-1,0,0] : [1,0,0], [0,ysgn,0]) sts3215();
        // thigh: pitch axis -> knee axis (78.65 down at zero pose)
        translate([0,0,-link_thigh])
        rotate([0, pose==1 ? knee_deg : 0, 0]) {
            // knee servo 13/23 (body in the thigh, above the knee)
            orient([0,0,1],[ysgn,0,0],[0,ysgn,0]) sts3215();
            // shin: knee axis -> ankle axis
            translate([0,0,-link_shin])
            rotate([0, pose==1 ? ankle_deg : 0, 0]) {
                // ankle servo 14/24 (body in the shin, above the ankle)
                orient([0,0,1],[ysgn,0,0],[0,ysgn,0]) sts3215();
                // foot: sole bottom 38.82 below the ankle axis.
                // Counter-rotated +2.62 deg about the ankle axis at home
                // pose so the placeholder foot sits flat (keyframe angle
                // sum -2.62 deg); the ankle servo stays at the keyframe
                // angle. The real Phase D foot follows the servo.
                rotate([0, pose==1 ? 2.62 : 0, 0])
                    translate([0,0,-ankle_to_sole]) foot();
            }
        }
    }
}

// ---- foot: 103.93 long (X) x 46.90 wide (Y) x 53.50 tall (Z), sole at
// its base -- PLACEHOLDER, not the Duck foot. Ankle axis sits 38.82 above
// the sole bottom; the foot body is centred under the ankle with a
// forward bias (heel 39.59, toe 64.34 from the axis). The real foot's
// ankle offset is 41.90 inboard / 5.00 outboard (zero pose) -- this
// placeholder centres the blocks on the ankle instead, and its blocks
// only reach 36 above the sole-top plane (real foot top is 14.67 ABOVE
// the ankle, 53.50 total).
// *** DO NOT USE THIS FOOT AS A DESIGN REFERENCE. *** The "ankle horn
// pocket" below is a SOLID cube, not a cut: the ankle servo + horn
// intersect these foot blocks (~8,177 mm^3 overlap as measured with the
// old 28.3 ankle-to-sole; re-measured in fix-notes-a.md). Phase D must
// cut a REAL recess for the ankle servo's lower 10.11 mm + horn sweep
// (horn D19.95, 4.5 thick + 1.8 screw head, sweeping about the ankle
// axis) before any foot is printed.
module foot() {
    color([0.1,0.1,0.12])
    translate([-foot_heel, -foot_w/2, 0]) cube([foot_l, foot_w, 8]);
    color([0.12,0.12,0.14])
    translate([-foot_heel, -foot_w/2, 8]) cube([foot_l, foot_w, 20]);
    // ankle horn pocket (top of the foot, under the ankle servo) --
    // SOLID cube: see the warning above. Phase D replaces this with a cut.
    color([0.2,0.2,0.22])
    translate([-10, -foot_w/2, 28]) cube([20, foot_w, 8]);
    // soft sole sheet (3 mm neoprene, user sources)
    color([0.05,0.05,0.06])
    translate([-foot_heel+5, -foot_sole_w/2, -3]) cube([foot_sole_l, foot_sole_w, 3]);
}

// ---- ghosted trunk volume ------------------------------------------
module trunk_ghost() {
    color([1,1,1,0.10])
    translate([-trunk_x/2, -trunk_y/2, trunk_bot_rel])
        cube([trunk_x, trunk_y, trunk_h]);
    // trunk top (+21) and floor (-74) reference planes
    color([0,0,1,0.25]) translate([-trunk_x/2,-trunk_y/2,trunk_top_rel-0.5]) cube([trunk_x,trunk_y,1]);
    color([0,0,1,0.25]) translate([-trunk_x/2,-trunk_y/2,trunk_bot_rel]) cube([trunk_x,trunk_y,1]);
}

// ---- ghosted head volume -------------------------------------------
// Head centre = head-roll axis. Crown pocket floor at centre +30.
module head_ghost() {
    cx = head_roll_x; cy = head_roll_y; cz = head_roll_z;
    color([1,1,1,0.10])
    translate([cx-head_x/2, cy-head_y/2, cz-head_z/2])
        cube([head_x, head_y, head_z]);
    // eye lenses at +/-35 baseline, on the front face
    for (s=[-1,1])
        color([0,0,0,0.5])
        translate([cx+head_x/2-2, cy+s*eye_baseline/2, cz+5])
            rotate([0,90,0]) cylinder(d=eye_lens_d, h=6, $fn=32);
    // crown pocket floor plane
    color([1,0,0,0.30])
    translate([cx-crown_pocket_d/2, cy-crown_pocket_d/2, cz+crown_pocket_floor_rel])
        cube([crown_pocket_d, crown_pocket_d, 1]);
}

// ---- neck servos 30-33 ----------------------------------------------
module neck() {
    // neck pitch 30: shaft +Y, body -Z (hangs down into the trunk top)
    translate([neck_pitch_x, neck_pitch_y, neck_pitch_z])
        orient([0,0,-1],[-1,0,0],[0,1,0]) sts3215();
    // head pitch 31: shaft +Y, body +Z
    translate([head_pitch_x, head_pitch_y, head_pitch_z])
        orient([0,0,1],[1,0,0],[0,1,0]) sts3215();
    // head yaw 32: shaft +Z, body +X
    translate([head_yaw_x, head_yaw_y, head_yaw_z])
        orient([1,0,0],[0,1,0],[0,0,1]) sts3215();
    // head roll 33: shaft +X, body -Z
    translate([head_roll_x, head_roll_y, head_roll_z])
        orient([0,0,-1],[0,1,0],[1,0,0]) sts3215();
}

// ---- C1 lidar in the crown pocket -----------------------------------
module lidar() {
    cx = head_roll_x; cy = head_roll_y; cz = head_roll_z;
    pf = cz + crown_pocket_floor_rel;
    color([0.1,0.1,0.12])
    translate([cx-c1_w/2, cy-c1_d/2, pf]) cube([c1_w, c1_d, c1_h]);
    // scan plane (29.8 above the C1 base, datasheet Fig 4-1)
    color([1,0,0,0.35])
    translate([cx-40, cy-40, pf+c1_scan_above_base])
        cube([80, 80, 1]);
}

// ---- assembly --------------------------------------------------------
translate([0,0,trunk_origin_z]) {
    leg(0);
    leg(1);
    neck();
    if (show_shells) { trunk_ghost(); head_ghost(); }
    if (show_lidar) lidar();
}
// floor plane (reference only)
if (show_floor)
    color([0.5,0.5,0.5,0.15]) translate([-150,-150,-0.5]) cube([300,300,1]);
