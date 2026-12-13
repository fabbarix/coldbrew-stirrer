// Assembly preview: every printed part in place, with ghosts of the pot,
// whisk, motor and bearings. For checking fit only.

module at_spindle(z = 0) { translate([spindle_pos[0], spindle_pos[1], z]) children(); }
module at_motor(z = 0) { translate([motor_pos[0], motor_pos[1], z]) children(); }

module ghost_pot() {
    t = tan(pot_taper);
    rb = pot_r - pot_depth * t;
    color("LightBlue", 0.25) rotate_extrude() polygon([
        [pot_r, 0], [pot_ri, 0], [pot_ri_at(pot_depth), -pot_depth],
        [0, -pot_depth], [0, -pot_depth - 3], [rb, -pot_depth - 3],
    ]);
    // handle stub
    color("LightBlue", 0.25) translate([pot_r - 2, -pot_handle_w / 2, -pot_handle_drop - 30])
        cube([25, pot_handle_w, 30]);
}

module ghost_whisk() {
    head_len = whisk_len - whisk_handle_len;
    color("Silver") at_spindle() {
        translate([0, 0, whisk_tip_z + head_len]) cylinder(d = whisk_handle_d, h = whisk_handle_len - whisk_loop_d);
        translate([0, 0, whisk_top_z - whisk_loop_d / 2]) rotate([90, 0, 0])
            rotate_extrude() translate([whisk_loop_d / 2 - 1, 0]) circle(d = 2);
        translate([0, 0, whisk_tip_z]) scale([1, 1, head_len / whisk_head_d])
            translate([0, 0, whisk_head_d / 2]) sphere(d = whisk_head_d, $fn = 24);
    }
}

module ghost_hardware() {
    color("DimGray") at_motor() {
        translate([-n20_t / 2, -n20_w / 2, z_motor0 + 6]) cube([n20_t, n20_w, n20_len - 6]);
        // encoder board and connector
        translate([-n20_t / 2, -n20_w / 2, z_motor0 + 4.5]) cube([n20_t + enc_overhang, n20_w, 1.6]);
        translate([n20_t / 2 + enc_overhang - 5, -5, z_motor0]) cube([4.5, 10, 4.5]);
        translate([0, 0, z_motor0 + n20_len]) cylinder(d = n20_shaft_d, h = n20_shaft_len);
    }
    color("SteelBlue") {
        for (z = [z_brg_lo0, z_brg_hi0]) at_spindle(z) difference() {
            cylinder(d = b6803_od, h = b6803_h);
            translate([0, 0, -1]) cylinder(d = b6803_id, h = b6803_h + 2);
        }
        at_motor(z_shaft_tip - mr63_h - 0.5) difference() {
            cylinder(d = mr63_od, h = mr63_h);
            translate([0, 0, -1]) cylinder(d = mr63_id, h = mr63_h + 2);
        }
    }
    color("Green") translate([elec_x1 - board_size[0], -board_size[1] / 2, board_z]) cube(board_size);
}

module assembly_parts() {
    color("Gainsboro") rim_ring();
    color("WhiteSmoke") deck();
    color("Tan") motor_cup();
    color("Tan") motor_clamp();
    color("Orange") gear_cover();
    color("Orange") electronics_cover();
    color("Khaki") at_spindle() spindle();
    color("Tomato") at_spindle(z_gear1) rotate([180, 0, 0]) spindle_gear();
    color("Tomato") at_motor(z_gear0) rotate(180 + 180 / pinion_teeth) pinion();
    color("LightGreen") at_spindle(z_brg_lo1) bearing_spacer();
    color("Khaki") at_spindle() drip_skirt();
    color("Gold") at_spindle(z_head1 - collet_seat_depth) collet();
    color("Peru") at_spindle(z_head1 - nut_thread_h + 1) collet_nut();
    color("Black") translate([-(ring_or + thumb_boss_t) - 14, 0, thumb_z]) rotate([0, 90, 0]) screw_knob();
    if (show_ghosts) {
        ghost_hardware();
        ghost_whisk();
    }
}

module assembly() {
    if (section_view) {
        difference() {
            assembly_parts();
            translate([-200, -400, -200]) cube([400, 400, 400]);
        }
    } else {
        assembly_parts();
    }
    if (show_ghosts) ghost_pot();
}
