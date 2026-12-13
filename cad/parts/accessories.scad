// Thumbscrew knob and pad, parking stand, tolerance coupon.

// Knob glued onto the head of an M3 socket cap screw.
module screw_knob() {
    difference() {
        cylinder(d = 16, h = 8);
        translate([0, 0, -1]) cylinder(d = m3_clear_d, h = 10);
        translate([0, 0, 4.5]) cylinder(d = 5.9, h = 4);
        for (a = [0:45:359]) rotate(a) translate([9, 0, -1]) cylinder(d = 4, h = 10);
    }
}

// TPU cap for the thumbscrew tip, so it does not mark the pot.
module screw_pad() {
    difference() {
        cylinder(d = 8, h = 4.5);
        translate([0, 0, 1.5]) cylinder(d = 2.8, h = 4);
    }
}

// Parking stand: a copy of the pot rim on a thin shell with a drip tray,
// tall enough for the whisk to hang free.
stand_shell = 1.2;
stand_rim_h = 16;
module stand() {
    H = -whisk_tip_z + 12;
    tray_r = pot_r + 8;
    step = pot_wall - stand_shell;
    // tray
    cylinder(r = tray_r, h = 1.2);
    difference() {
        cylinder(r = tray_r, h = 8);
        translate([0, 0, -1]) cylinder(r = tray_r - 2, h = 10);
    }
    // shell with a full-thickness rim at the top
    rotate_extrude() polygon([
        [pot_r - stand_shell, 0],
        [pot_r, 0],
        [pot_r, H],
        [pot_r - pot_wall, H],
        [pot_r - pot_wall, H - stand_rim_h],
        [pot_r - stand_shell, H - stand_rim_h - step],
    ]);
}

// Small test piece: print it first and adjust the Fit parameters until the
// bearings press in by hand and the pins behave as labelled below.
//   left to right: 6803 seat, MR63ZZ seat, dowel press hole, dowel slip hole,
//   heat-set insert hole; the stub checks the 6803 bore on the spindle.
module coupon() {
    t = 7;
    difference() {
        translate([-18, -17, 0]) cube([70, 34, t]);
        translate([0, 0, t - b6803_h]) cylinder(d = b6803_od + bearing_clear, h = b6803_h + 1);
        translate([0, 0, -1]) cylinder(d = b6803_od - 4.5, h = t + 2);
        translate([22, 0, t - mr63_h]) cylinder(d = mr63_od + bearing_clear, h = mr63_h + 1);
        translate([22, 0, -1]) cylinder(d = mr63_od - 1.5, h = t + 2);
        translate([31, 0, -1]) cylinder(d = dowel_d - 0.05, h = t + 2);
        translate([38, 0, -1]) cylinder(d = dowel_d + shaft_clear, h = t + 2);
        translate([46, 0, -1]) cylinder(d = insert_d, h = t + 2);
    }
    translate([36, 30, 0]) difference() {
        union() {
            cylinder(d = shaft_d + 6, h = 2);
            cylinder(d = shaft_d, h = 2 + b6803_h + 2);
        }
        translate([0, 0, -1]) cylinder(d = spindle_bore, h = 20);
    }
}
