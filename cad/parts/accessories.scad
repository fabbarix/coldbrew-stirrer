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
    translate([36, 26, 0]) difference() {
        union() {
            cylinder(d = shaft_d + 6, h = 2);
            cylinder(d = shaft_d, h = 2 + b6803_h + 2);
        }
        translate([0, 0, -1]) cylinder(d = spindle_bore, h = 20);
    }
}

// Thread test: short copies of the two spindle threads on a base plate.
// Print it with the real collet_nut and drip_skirt and adjust thread_slop
// until both spin on by hand without wobble.
module coupon_threads() {
    cube([62, 34, 1.6]);
    translate([18, 17, 1.6 - eps]) difference() {
        threaded_rod(d = head_d, l = head_len, pitch = head_pitch, anchor = BOTTOM);
        translate([0, 0, -1]) cylinder(d = spindle_bore, h = head_len + 2);
        translate([0, 0, head_len - collet_seat_depth])
            cylinder(d1 = spindle_bore, d2 = seat_top_d, h = collet_seat_depth + eps);
    }
    translate([46, 17, 1.6 - eps]) difference() {
        threaded_rod(d = shaft_d, l = skirt_thread_len, pitch = skirt_thread_pitch, anchor = BOTTOM);
        translate([0, 0, -1]) cylinder(d = spindle_bore, h = skirt_thread_len + 2);
    }
}

// Rim test: the slice of the rim ring around the pot handle. Check that the
// groove slides onto the pot wall and the notch clears the handle before
// printing the whole ring. Adjust the Pot parameters and rim_clear.
coupon_rim_angle = 50;
module coupon_rim() {
    r = ring_or + thumb_boss_t + 5;
    translate([-(pot_ri - 12), 0, ring_plate]) rotate([180, 0, 0]) intersection() {
        rim_ring();
        translate([0, 0, -ring_lip_depth - 1]) linear_extrude(ring_lip_depth + ring_plate + 2)
            polygon([[0, 0], [r, -r * tan(coupon_rim_angle / 2)], [r, r * tan(coupon_rim_angle / 2)]]);
    }
}
