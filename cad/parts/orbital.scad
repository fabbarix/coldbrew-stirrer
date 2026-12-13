// Orbital variant: the whisk spindle rides on a turntable that circles the
// pot. A planet gear on the spindle rolls inside a fixed ring gear, so the
// whisk spins as it orbits. The motor turns the turntable by its toothed edge.
//
// Turntable parts are modelled in the spindle's own frame (floor underside at
// z = ring_plate, as in the fixed variant) and sit orb_dz higher when installed.

o_mod = 1;
o_planet_teeth = 24;
o_pinion_teeth = 24;
o_orbit = spindle_offset;                           // whole millimetres
o_ring_teeth = o_planet_teeth + round(2 * o_orbit / o_mod);
o_tt_teeth = 2 * (o_orbit + 20);                    // turntable edge
o_tt_pr = o_tt_teeth * o_mod / 2;
o_tt_or = o_tt_pr + o_mod;
o_drive_t = 6;                                      // turntable disc and edge teeth
o_pinion_or = o_pinion_teeth * o_mod / 2 + o_mod;
o_motor_r = o_tt_pr + o_pinion_teeth * o_mod / 2;
o_motor_ang = 90;
o_backlash = 0.15;

// The turntable rides on MR63ZZ rollers: each bearing turns on a dowel pin
// lying radially in the deck floor and runs in a groove under the turntable.
// A printed lip only keeps the turntable centred.
o_slide_gap = orb_dz - deck_floor;                  // turntable underside above the deck floor
o_rollers = 6;
o_roller_angles = [for (i = [0 : o_rollers - 1]) i * 360 / o_rollers];   // keep clear of the motor at 90
o_roller_r = o_tt_pr - 3.55;                        // centre of the bearing
o_pin_r0 = o_roller_r - mr63_h / 2 - 1.2;           // pin runs from here outward
o_pin_z = zF + o_slide_gap - 0.2 - dowel_d / 2;     // pin axis: pin top just under the turntable
o_roller_top = o_pin_z + mr63_od / 2;
o_lip_r0 = o_pin_r0 - 1.4;
o_lip_r1 = o_lip_r0 + 1.2;
o_lip_h = o_slide_gap + 1.2;
o_pad_h = o_slide_gap - 0.3;                        // cheeks that keep the pins in their grooves

// housing
o_wall_t = 2;
o_z_tt1 = zF + o_slide_gap + o_drive_t;             // top of the turntable disc
o_z_plate0 = z_gear0 + orb_dz;                      // ring gear plate
o_z_plate1 = z_gear1 + orb_dz - 0.6;                 // stays clear of the spindle flange
o_pillar_r = ring_or - 7;
o_pillar_angles = [22, 158, 202, 270, 338];
o_rib_r0 = o_tt_pr - 3.4;                           // hold-down rib over the turntable
o_rib_r1 = o_tt_pr - 1.8;

// motor: shaft down, body standing on a shelf above the pinion
o_bump_r = o_pinion_or + 1.5;                       // inside radius of the motor bump
o_shelf_t = 1.5;
o_z_mface = o_z_tt1 + 0.7 + o_shelf_t;              // gearbox face, resting on the shelf
o_z_mtop = o_z_mface + n20_len;
o_pinion_t = o_drive_t - 0.4;

// electronics bay over the pot handle: board flat, USB-C pointing outward
o_bay_x0 = o_tt_or + 4;
o_bay_x1 = o_bay_x0 + board_size[0] + 0.5;
o_bay_hw = board_size[1] / 2 + 1.5;

assert(variant != "orbital" || o_orbit + whisk_head_r + 5 <= pot_ri_at(-whisk_tip_z),
    "Orbital: the whisk head would run within 5 mm of the pot wall. Reduce the spindle offset.");
assert(variant != "orbital" || o_motor_r - n20_w / 2 - 2 >= o_orbit + nut_od / 2 + 2,
    "Orbital: the collet nut would hit the motor. Reduce the spindle offset.");
assert(variant != "orbital" || o_tt_or + 1 < ring_or - o_wall_t,
    "Orbital: the turntable does not fit inside the housing wall. Reduce the spindle offset.");

module at_o_motor(z = 0) { rotate(o_motor_ang) translate([o_motor_r, 0, z]) children(); }
function o_board_xy(p) = [o_bay_x1 - p[0], p[1]];

// Plan outline shared by the deck and the ring gear plate.
module o_outline(inset = 0) {
    offset(delta = -inset) union() {
        circle(r = ring_or, $fn = 180);
        at_o_motor() circle(r = o_bump_r + o_wall_t);
        translate([o_bay_x0 - o_wall_t, -o_bay_hw - o_wall_t])
            square([o_bay_x1 - o_bay_x0 + 2 * o_wall_t, 2 * (o_bay_hw + o_wall_t)]);
    }
}

module orbital_deck() {
    wall_h = o_z_plate0 - zF;
    difference() {
        union() {
            translate([0, 0, ring_plate]) linear_extrude(deck_floor, convexity = 6) o_outline();
            // outer wall
            translate([0, 0, zF]) linear_extrude(wall_h, convexity = 6) difference() {
                o_outline();
                o_outline(o_wall_t);
            }
            // centring lip for the turntable
            translate([0, 0, zF]) linear_extrude(o_lip_h) difference() { circle(r = o_lip_r1); circle(r = o_lip_r0); }
            // cheeks either side of each roller that hold its pin
            for (a = o_roller_angles) rotate(a) translate([o_pin_r0 - 0.2, -3.5, zF]) cube([dowel_len + 1.2, 7, o_pad_h]);
            // raised seat for the motor shaft bearing
            at_o_motor(zF) cylinder(d = 9, h = o_slide_gap - 0.1);
            // pillars for the ring gear plate
            for (a = o_pillar_angles) rotate(a) translate([o_pillar_r, 0, zF]) cylinder(d = 9, h = wall_h);
            // motor: side walls, shelf and pocket
            at_o_motor() {
                translate([0, 0, zF]) linear_extrude(wall_h, convexity = 6) intersection() {
                    difference() { circle(r = o_bump_r + o_wall_t); circle(r = o_bump_r); }
                    translate([-(o_motor_r - o_tt_or - 1.5), -50]) square([100, 100]);
                }
                translate([0, 0, o_z_mface - o_shelf_t]) linear_extrude(o_shelf_t) intersection() {
                    circle(r = o_bump_r + 1);
                    translate([-(o_motor_r - o_tt_or - 1.5), -50]) square([100, 100]);
                }
                translate([-(n20_w / 2 + 2.2), -(n20_t / 2 + 2.2), o_z_mface - eps])
                    cube([n20_w + 4.4, n20_t + 4.4, o_z_plate0 - o_z_mface - 0.3]);
            }
            // board cradle
            for (s = [-1, 1]) translate([o_bay_x1 - board_size[0], s * (board_size[1] / 2 - 2) - 1, zF])
                cube([board_size[0], 2, board_z - zF]);
            translate([o_bay_x1 - board_size[0] - 2.4, -board_size[1] / 2, zF])
                cube([2, board_size[1], board_z - zF + 2.5]);
        }
        // opening under the turntable
        translate([0, 0, ring_plate - 1]) cylinder(r = o_lip_r0, h = deck_floor + 2);
        // screws into the rim ring
        for (a = deck_screw_angles) rotate(a) translate([deck_screw_r, 0, ring_plate - eps]) {
            cylinder(d = m3_clear_d, h = deck_floor + 1);
            translate([0, 0, deck_floor - 1.2]) cylinder(d = m3_head_d, h = 2);
        }
        for (a = o_pillar_angles) rotate(a) translate([o_pillar_r, 0, o_z_plate0 - insert_len - 0.5])
            cylinder(d = insert_d, h = insert_len + 1);
        at_o_motor() {
            // motor pocket, shaft bushing hole, and the bearing for the shaft tip
            translate([-(n20_w / 2 + 0.15), -(n20_t / 2 + 0.15), o_z_mface])
                cube([n20_w + 0.3, n20_t + 0.3, o_z_plate0 - o_z_mface + 1]);
            translate([0, 0, o_z_mface - o_shelf_t - 1]) cylinder(d = n20_boss_d, h = o_shelf_t + 2);
            translate([0, 0, zF + o_slide_gap - 0.1 - mr63_h]) cylinder(d = mr63_od + bearing_clear, h = mr63_h + eps);
        }
        // rollers: a slot through the floor for the bearing, a groove for its pin
        for (a = o_roller_angles) rotate(a) {
            translate([o_roller_r - mr63_h / 2 - 0.25, -(mr63_od + 1) / 2, ring_plate - 1])
                cube([mr63_h + 0.5, mr63_od + 1, deck_floor + o_pad_h + 2]);
            hull() for (z = [o_pin_z, zF + o_pad_h + 1]) translate([o_pin_r0, 0, z]) rotate([0, 90, 0])
                cylinder(d = dowel_d - 0.05, h = dowel_len + 0.4, $fn = 24);
        }
        // USB-C opening above the pot handle
        translate([o_bay_x1 - eps, -usb_c_slot[0] / 2, board_z + board_size[2] - 0.4])
            cube([o_wall_t + 1, usb_c_slot[0], usb_c_slot[1]]);
    }
}

// Spindle frame (see header). Flat underside, so it prints as it sits.
module turntable() {
    difference() {
        union() {
            translate([0, 0, ring_plate])
                spur_gear(mod = o_mod, teeth = o_tt_teeth, thickness = o_drive_t, shaft_diam = 0,
                          backlash = o_backlash, anchor = BOTTOM);
            translate([-o_orbit, 0, ring_plate]) cylinder(d = tower_od, h = z_brg_hi1 - ring_plate);
        }
        translate([-o_orbit, 0, zF]) cylinder(d = b6803_od + bearing_clear, h = z_brg_hi1 - zF + 1);
        translate([-o_orbit, 0, ring_plate - 1]) cylinder(d = b6803_od - 4.5, h = deck_floor + 2);
        // groove that rides over the deck's centring lip
        translate([0, 0, ring_plate - eps]) linear_extrude(o_lip_h - o_slide_gap + 0.3) difference() {
            circle(r = o_lip_r1 + 0.25);
            circle(r = o_lip_r0 - 0.25);
        }
        // track that runs on the rollers
        translate([0, 0, ring_plate - eps]) linear_extrude(o_roller_top - (zF + o_slide_gap) + eps) difference() {
            circle(r = o_roller_r + mr63_h / 2 + 0.25);
            circle(r = o_roller_r - mr63_h / 2 - 0.25);
        }
    }
}

module turntable_print() { translate([0, 0, -ring_plate]) turntable(); }

// Fixed internal gear the planet rolls in. It also closes the housing, holds
// the turntable down with a rib, and carries the motor cap.
o_mhole = [n20_w + 1.4, n20_t + enc_overhang + 3.5];   // radial x tangential
o_mhole_y0 = -(n20_t / 2 + 0.7);
o_cap_ear_y = [o_mhole_y0 - 5.5, o_mhole_y0 + o_mhole[1] + 5.5];
module ring_plate() {
    t = o_z_plate1 - o_z_plate0;
    led = o_board_xy(board_led_pos);
    btn = o_board_xy(board_button_pos);
    difference() {
        union() {
            translate([0, 0, o_z_plate0]) linear_extrude(t, convexity = 6) difference() {
                o_outline();
                circle(r = o_ring_teeth * o_mod / 2 + 3);
            }
            translate([0, 0, o_z_plate0])
                ring_gear(mod = o_mod, teeth = o_ring_teeth, thickness = t, backing = 4,
                          backlash = o_backlash, anchor = BOTTOM);
            // hold-down rib
            translate([0, 0, o_z_tt1 + 0.4]) linear_extrude(o_z_plate0 - o_z_tt1 - 0.4 + eps) difference() {
                circle(r = o_rib_r1);
                circle(r = o_rib_r0);
            }
        }
        for (a = o_pillar_angles) rotate(a) translate([o_pillar_r, 0, o_z_plate0 - 1]) {
            cylinder(d = m3_clear_d, h = t + 2);
            translate([0, 0, t - 0.2]) cylinder(d = m3_head_d, h = 2);
        }
        at_o_motor() {
            translate([-o_mhole[0] / 2, o_mhole_y0, o_z_plate0 - 1]) cube([o_mhole[0], o_mhole[1], t + 2]);
            for (y = o_cap_ear_y) translate([0, y, o_z_plate1 - insert_len - 0.3]) cylinder(d = insert_d, h = insert_len + 1);
        }
        // light pipe with a 0.4 mm window, and the button plunger hole
        translate([led[0], led[1], o_z_plate0 - eps]) cylinder(d = 5, h = t - 0.4);
        translate([btn[0], btn[1], o_z_plate0 - 1]) cylinder(d = plunger_d + 0.5, h = t + 2);
    }
}

module ring_plate_print() { translate([0, 0, o_z_plate1]) rotate([180, 0, 0]) ring_plate(); }

// Planet gear on the spindle. Printed hub-up, installed hub-down on the upper bearing.
module planet() {
    difference() {
        union() {
            spur_gear(mod = o_mod, teeth = o_planet_teeth, thickness = gear_thick, shaft_diam = 0,
                      backlash = o_backlash, anchor = BOTTOM);
            translate([0, 0, gear_thick - eps]) cylinder(d = inner_race_d, h = gear_hub_h + eps);
        }
        translate([0, 0, -1]) intersection() {
            cylinder(d = spindle_d + shaft_clear, h = gear_thick + gear_hub_h + 2);
            translate([-spindle_d, -(flat_w + shaft_clear) / 2, 0])
                cube([2 * spindle_d, flat_w + shaft_clear, gear_thick + gear_hub_h + 2]);
        }
    }
}

// Pinion that turns the turntable. The D-bore is a sliding fit: the pinion is
// trapped between the deck floor and the motor shelf.
module drive_pinion() {
    c = shaft_clear / 2;
    difference() {
        spur_gear(mod = o_mod, teeth = o_pinion_teeth, thickness = o_pinion_t, shaft_diam = 0,
                  backlash = o_backlash, anchor = BOTTOM);
        translate([0, 0, -1]) intersection() {
            cylinder(d = n20_shaft_d + 2 * c, h = o_pinion_t + 2);
            translate([-n20_shaft_d, -n20_shaft_d, 0])
                cube([n20_shaft_d + n20_shaft_flat - n20_shaft_d / 2 + c, 2 * n20_shaft_d, o_pinion_t + 2]);
        }
    }
}

// Cover over the motor's upper half and encoder board; holds the motor down.
o_cap_wall = 1.6;
o_cap_h = o_z_mtop + 1.2 - o_z_plate1;
module motor_cap_local() {
    difference() {
        union() {
            translate([-o_mhole[0] / 2 - o_cap_wall, o_mhole_y0 - o_cap_wall, 0])
                cube([o_mhole[0] + 2 * o_cap_wall, o_mhole[1] + 2 * o_cap_wall, o_cap_h + o_cap_wall]);
            hull() for (y = o_cap_ear_y) translate([0, y, 0]) cylinder(d = 9, h = 2.4);
        }
        translate([-o_mhole[0] / 2, o_mhole_y0, -eps]) cube([o_mhole[0], o_mhole[1], o_cap_h]);
        for (y = o_cap_ear_y) translate([0, y, -1]) cylinder(d = m3_clear_d, h = 5);
    }
}

module motor_cap() { at_o_motor(o_z_plate1) motor_cap_local(); }

module motor_cap_print() { translate([0, 0, o_cap_h + o_cap_wall]) rotate([180, 0, 0]) motor_cap_local(); }

module orbital_button_plunger() {
    travel_gap = 0.4;
    z_btn = board_z + board_size[2] + board_button_h;
    cylinder(d = plunger_d + 2.4, h = 1);
    cylinder(d = plunger_d, h = o_z_plate0 - z_btn - travel_gap + (o_z_plate1 - o_z_plate0) + 1.2);
}

// ---- assembly preview ----
o_show_plate = true;   // set false (-D o_show_plate=false) to see under the ring gear plate
module o_spindle_group() {
    color("Khaki") spindle();
    color("Tomato") translate([0, 0, z_gear1]) rotate([180, 0, 0]) planet();
    color("Khaki") drip_skirt();
    color("Gold") translate([0, 0, z_head1 - collet_seat_depth]) collet();
    color("Peru") translate([0, 0, z_head1 - nut_thread_h + 1]) collet_nut();
}

module o_rollers_ghost() {
    for (a = o_roller_angles) rotate(a) {
        translate([o_roller_r - mr63_h / 2, 0, o_pin_z]) rotate([0, 90, 0]) difference() {
            cylinder(d = mr63_od, h = mr63_h);
            translate([0, 0, -1]) cylinder(d = mr63_id, h = mr63_h + 2);
        }
        translate([o_pin_r0 + 0.2, 0, o_pin_z]) rotate([0, 90, 0]) cylinder(d = dowel_d, h = dowel_len);
    }
}

module o_ghosts() {
    color("SteelBlue") translate([-o_orbit, 0, orb_dz]) for (z = [z_brg_lo0, z_brg_hi0]) translate([0, 0, z]) difference() {
        cylinder(d = b6803_od, h = b6803_h);
        translate([0, 0, -1]) cylinder(d = b6803_id, h = b6803_h + 2);
    }
    color("SteelBlue") o_rollers_ghost();
    color("DimGray") at_o_motor() {
        translate([-n20_w / 2, -n20_t / 2, o_z_mface]) cube([n20_w, n20_t, n20_len - 6]);
        translate([0, 0, o_z_mface - n20_shaft_len]) cylinder(d = n20_shaft_d, h = n20_shaft_len);
        translate([-n20_w / 2, -n20_t / 2, o_z_mtop - 6]) cube([n20_w, n20_t + enc_overhang, 1.6]);
    }
    color("SeaGreen") translate([o_bay_x1 - board_size[0], -board_size[1] / 2, board_z]) cube(board_size);
    translate([0, 0, orb_dz]) ghost_whisk();
}

module orbital_parts() {
    color("Gainsboro") rim_ring();
    color("WhiteSmoke") orbital_deck();
    translate([0, 0, orb_dz]) {
        color("MediumAquamarine") turntable();
        translate([-o_orbit, 0, 0]) o_spindle_group();
        color("LightGreen") translate([-o_orbit, 0, z_brg_lo1]) bearing_spacer();
    }
    if (o_show_plate) {
        color("MediumPurple") ring_plate();
        color("Tan") motor_cap();
    }
    color("Tomato") at_o_motor(zF + o_slide_gap + 0.1) drive_pinion();
    color("Black") translate([-(ring_or + thumb_boss_t) - 14, 0, thumb_z]) rotate([0, 90, 0]) screw_knob();
    if (show_ghosts) o_ghosts();
}

module orbital_assembly() {
    if (section_view) difference() {
        orbital_parts();
        translate([-200, -400, -200]) cube([400, 400, 400]);
    } else orbital_parts();
    if (show_ghosts) ghost_pot();
}
