// Covers and motor mounting parts.

// Closed cup under the deck floor for the motor's encoder end. The cavity is
// wider than the motor so the encoder board, its plug and the cable fit; the
// cable comes up through the gap in front of the motor.
cup_wall = 2;
cup_flange_t = 2;
cup_x0 = mc_x0 - 1;
cup_x1 = motor_pos[0] + n20_t / 2 + enc_overhang + 5;
cup_hw = n20_w / 2 + enc_side_clear + 0.5;
cup_z0 = z_motor0 - enc_plug_clear;
cup_flange_hw = cover_dowel_pos[1][1] + 4.5;
module motor_cup() {
    difference() {
        union() {
            // flange against the underside of the floor
            translate([cup_x0 - cup_wall, -cup_flange_hw, ring_plate - cup_flange_t])
                cube([cup_x1 - cup_x0 + 2 * cup_wall, 2 * cup_flange_hw, cup_flange_t]);
            translate([cup_x0 - cup_wall, -cup_hw - cup_wall, cup_z0 - cup_wall])
                cube([cup_x1 - cup_x0 + 2 * cup_wall, 2 * (cup_hw + cup_wall), ring_plate - cup_z0 + cup_wall - eps]);
        }
        translate([cup_x0, -cup_hw, cup_z0])
            cube([cup_x1 - cup_x0, 2 * cup_hw, ring_plate - cup_z0 + 1]);
        for (p = cover_dowel_pos) translate([p[0], p[1], ring_plate - cup_flange_t - 1])
            cylinder(d = m3_clear_d, h = cup_flange_t + 2);
    }
}

module motor_cup_print() {
    translate([0, 0, ring_plate]) rotate([180, 0, 0]) motor_cup();
}

// Saddle plate that closes the motor block and presses the motor back.
module motor_clamp() {
    z0 = zF + 0.5;
    h = motor_block_top - z0;
    difference() {
        union() {
            translate([mb_x1, -mb_hw, z0]) cube([clamp_t, 2 * mb_hw, h]);
            // pad that reaches through the wire gap to the motor; wires pass either side
            translate([mb_x1 - motor_wire_gap + 0.3, -3, z0 + 3]) cube([motor_wire_gap, 6, z_face - 0.3 - z0 - 3]);
        }
        for (s = [-1, 1], z = clamp_screw_z)
            translate([mb_x1 - 1, s * clamp_screw_y, z]) rotate([0, 90, 0])
                cylinder(d = m3_clear_d, h = clamp_t + 2);
    }
}

module motor_clamp_print() {
    translate([0, 0, mb_x1 + clamp_t]) rotate([0, 90, 0]) translate([0, 0, -zF]) motor_clamp();
}

// Lid of the gear compartment. Located by two dowel pins so the pinion's
// outboard MR63ZZ lines up with the motor shaft.
module gear_cover() {
    difference() {
        translate([0, 0, z_gearwall1]) linear_extrude(gear_cover_t) offset(r = wall) gearbox_outline();
        // spindle flange passes through
        translate([spindle_pos[0], spindle_pos[1], z_gearwall1 - 1]) cylinder(d = flange_d + 1, h = gear_cover_t + 2);
        // bearing pocket for the motor shaft tip, open downward
        translate([motor_pos[0], motor_pos[1], z_gearwall1 - eps]) {
            cylinder(d = mr63_od + bearing_clear, h = mr63_h);
            cylinder(d = mr63_od - 1.5, h = z_shaft_tip - z_gearwall1 + 0.4);
        }
        for (p = cover_dowel_pos) translate([p[0], p[1], z_gearwall1 - 1])
            cylinder(d = dowel_d + shaft_clear, h = gear_cover_t + 2);
        for (p = cover_screw_pos) translate([p[0], p[1], z_gearwall1 - 1])
            cylinder(d = m3_clear_d, h = gear_cover_t + 2);
    }
}

module gear_cover_print() {
    translate([0, 0, z_gearwall1 + gear_cover_t]) rotate([180, 0, 0]) gear_cover();
}

// Lid of the electronics bay with a thin light window over the RGB LED and a
// hole for the BOOT button plunger.
function board_xy(p) = [elec_x1 - p[0], p[1]];
plunger_d = 3.6;
module electronics_cover() {
    z0 = zF + elec_h;
    led = board_xy(board_led_pos);
    btn = board_xy(board_button_pos);
    difference() {
        translate([0, 0, z0]) linear_extrude(elec_cover_t) offset(delta = wall) elec_outline();
        for (p = elec_post_pos) translate([p[0], p[1], z0 - 1]) {
            cylinder(d = m3_clear_d, h = elec_cover_t + 2);
            translate([0, 0, elec_cover_t - 0.2]) cylinder(d = m3_head_d, h = 2);
        }
        // light window: 0.4 mm skin left on the outside
        translate([led[0], led[1], z0 - eps]) cylinder(d = 5, h = elec_cover_t - 0.4);
        translate([btn[0], btn[1], z0 - 1]) cylinder(d = plunger_d + 0.5, h = elec_cover_t + 2);
    }
}

module electronics_cover_print() {
    translate([0, 0, zF + elec_h + elec_cover_t]) rotate([180, 0, 0]) electronics_cover();
}

// Drops through the cover onto the BOOT button; the collar keeps it captive.
module button_plunger() {
    travel_gap = 0.4;
    z_btn = board_z + board_size[2] + board_button_h;
    z_under = zF + elec_h;
    cylinder(d = plunger_d + 2.4, h = 1);
    cylinder(d = plunger_d, h = z_under - z_btn - travel_gap + elec_cover_t + 1.2);
}
