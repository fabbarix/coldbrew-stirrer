// Rotating parts: hollow spindle, keyed gear, pinion, bearing spacer,
// drip skirt, collet and collet nut. Each is modelled at its assembled height
// with the spindle axis on Z; *_print modules give the print orientation.

z_sp0 = zF - skirt_thread_len;            // bottom end of the spindle
flange_straight = 3;
key_hole_depth = 3;
shaft_d = spindle_d - 0.1;
inner_race_d = 19.5;                      // rides on the 6803 inner race only
flat_w = spindle_d - 2;                   // across the flats of the orbital gear seat

// Shaft between the lower bearing and the flange. In the orbital variant the
// part above the upper bearing carries two flats that drive the planet gear.
module shaft_section() {
    h = z_gear1 - zF + 2 * eps;
    if (variant == "orbital") intersection() {
        cylinder(d = shaft_d, h = h);
        union() {
            cylinder(d = shaft_d + 1, h = z_brg_hi1 - zF);
            translate([-shaft_d, -flat_w / 2, 0]) cube([2 * shaft_d, flat_w, h]);
        }
    } else cylinder(d = shaft_d, h = h);
}

module spindle() {
    difference() {
        union() {
            translate([0, 0, z_sp0])
                threaded_rod(d = shaft_d, l = skirt_thread_len, pitch = skirt_thread_pitch, anchor = BOTTOM);
            translate([0, 0, zF - eps]) shaft_section();
            translate([0, 0, z_gear1]) cylinder(d = flange_d, h = flange_straight);
            translate([0, 0, z_gear1 + flange_straight - eps])
                cylinder(d1 = flange_d, d2 = head_d, h = flange_h - flange_straight + eps);
            translate([0, 0, z_flange1 - eps])
                threaded_rod(d = head_d, l = head_len + eps, pitch = head_pitch, anchor = BOTTOM);
        }
        // bore for the whisk handle and its loop
        translate([0, 0, z_sp0 - 1]) cylinder(d = spindle_bore, h = z_head1 - z_sp0 + 2);
        // conical collet seat
        translate([0, 0, z_head1 - collet_seat_depth])
            cylinder(d1 = spindle_bore, d2 = collet_top_d + 0.4, h = collet_seat_depth + eps);
        // fixed: dowel pins keying the gear
        if (variant == "fixed") for (s = [-1, 1]) translate([s * key_r, 0, z_gear1 - eps])
            cylinder(d = dowel_d - 0.05, h = key_hole_depth);
    }
}

// Printed head-down: the cone seat opens onto the bed, the flange grows at 45 degrees.
module spindle_print() {
    translate([0, 0, z_head1]) rotate([180, 0, 0]) spindle();
}

// Modelled hub-up (print orientation); it is installed hub-down, which is why
// its helix sign matches the pinion's.
module spindle_gear() {
    difference() {
        union() {
            spur_gear(mod = gear_mod, teeth = gear_teeth, thickness = gear_thick,
                      helical = -gear_helical, herringbone = true, backlash = gear_backlash,
                      shaft_diam = spindle_d + shaft_clear, anchor = BOTTOM);
            // shoulder that rests on the upper bearing's inner race (printed facing up)
            translate([0, 0, gear_thick - eps]) cylinder(d = inner_race_d, h = gear_hub_h + eps);
        }
        translate([0, 0, -1]) cylinder(d = spindle_d + shaft_clear, h = gear_thick + gear_hub_h + 2);
        for (s = [-1, 1]) translate([s * key_r, 0, -1])
            cylinder(d = dowel_d + 0.05, h = gear_thick + 2);
    }
}

module pinion() {
    c = 0.1;
    difference() {
        spur_gear(mod = gear_mod, teeth = pinion_teeth, thickness = gear_thick,
                  helical = -gear_helical, herringbone = true, backlash = gear_backlash,
                  shaft_diam = 0, anchor = BOTTOM);
        // D-bore for the N20 shaft
        translate([0, 0, -1]) intersection() {
            cylinder(d = n20_shaft_d + 2 * c, h = gear_thick + 2);
            translate([-n20_shaft_d, -n20_shaft_d, 0])
                cube([n20_shaft_d + n20_shaft_flat - n20_shaft_d / 2 + c, 2 * n20_shaft_d, gear_thick + 2]);
        }
    }
}

// Sleeve between the outer races of the two spindle bearings.
module bearing_spacer() {
    h = z_brg_hi0 - z_brg_lo1;
    difference() {
        cylinder(d = b6803_od - 0.3, h = h);
        translate([0, 0, -1]) cylinder(d = b6803_od - 3.5, h = h + 2);
    }
}

// Threads onto the spindle's lower end: retains it against the lower bearing
// and sheds drips away from the floor opening.
skirt_r = variant == "orbital" ? 14 : 18;   // orbital: must clear the deck opening as it circles
module drip_skirt() {
    hub_r = inner_race_d / 2;
    z_cone1 = ring_plate - 1;             // where the hub turns into the cone
    difference() {
        union() {
            translate([0, 0, z_cone1 - eps]) cylinder(r = hub_r, h = zF - z_cone1 + eps);
            translate([0, 0, z_sp0]) cylinder(r1 = skirt_r, r2 = hub_r, h = z_cone1 - z_sp0);
        }
        // hollow underside leaves a thin drip edge
        translate([0, 0, z_sp0 - eps]) cylinder(r1 = skirt_r - 2, r2 = shaft_d / 2, h = 4);
        translate([0, 0, z_sp0 - 1])
            threaded_rod(d = shaft_d, l = zF - z_sp0 + 2, pitch = skirt_thread_pitch,
                         internal = true, $slop = thread_slop, anchor = BOTTOM);
        // finger notches
        for (a = [0:45:359]) rotate(a) translate([skirt_r + 1.2, 0, z_sp0 - 1]) cylinder(d = 5, h = 5);
    }
}

module drip_skirt_print() {
    translate([0, 0, zF]) rotate([180, 0, 0]) drip_skirt();
}

// Two-half collet. Local z = 0 at the bottom of the conical seat. The cone
// matches the seat while the halves grip the handle and carries on above the
// spindle head, so the nut always has something to push on.
collet_proud = 1.5;
collet_cap_h = 2;
seat_top_d = collet_top_d + 0.4;
collet_cone_h = collet_seat_depth + collet_proud;
collet_cap_d = spindle_bore + (seat_top_d - spindle_bore) * collet_cone_h / collet_seat_depth;
collet_kerf = 1.2;
module collet() {
    difference() {
        union() {
            cylinder(d1 = spindle_bore, d2 = collet_cap_d, h = collet_cone_h);
            translate([0, 0, collet_cone_h - eps]) cylinder(d = collet_cap_d, h = collet_cap_h);
        }
        translate([0, 0, -1]) cylinder(d = whisk_handle_d + 0.2, h = collet_cone_h + collet_cap_h + 2);
        translate([-collet_cap_d, -collet_kerf / 2, -1])
            cube([2 * collet_cap_d, collet_kerf, collet_cone_h + collet_cap_h + 2]);
    }
}

// Wide end on the bed, halves pulled apart.
module collet_print() {
    h = collet_cone_h + collet_cap_h;
    for (s = [-1, 1]) translate([0, s * 4, h]) rotate([180, 0, 0])
        intersection() {
            collet();
            translate([-50, s > 0 ? -100 : 0, -5]) cube([100, 100, 50]);
        }
}

// Local z = 0 at the nut's lower face.
nut_od = head_d + 8;
nut_thread_h = 8;
nut_cap_t = 2.5;
nut_pocket_h = collet_proud + collet_cap_h + 0.5;
nut_h = nut_thread_h + nut_pocket_h + nut_cap_t;
module collet_nut() {
    difference() {
        cylinder(d = nut_od, h = nut_h, $fn = 96);
        translate([0, 0, -1])
            threaded_rod(d = head_d, l = nut_thread_h + 1, pitch = head_pitch,
                         internal = true, $slop = thread_slop, anchor = BOTTOM);
        translate([0, 0, nut_thread_h - eps]) cylinder(d = collet_cap_d + 1.2, h = nut_pocket_h + eps);
        translate([0, 0, nut_h - nut_cap_t - 1]) cylinder(d = whisk_loop_d + 1.5, h = nut_cap_t + 2);
        for (a = [0:30:359]) rotate(a) translate([nut_od / 2 + 1, 0, -1]) cylinder(d = 4, h = nut_h + 2);
    }
}

module collet_nut_print() {
    translate([0, 0, nut_h]) rotate([180, 0, 0]) collet_nut();
}
