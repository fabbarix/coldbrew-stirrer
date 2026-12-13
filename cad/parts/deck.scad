// Mechanism deck: flat floor that screws onto the rim ring and carries the
// bearing tower, motor mount, gear compartment and electronics bay.

cover_dowel_pos = [for (s = [-1, 1]) [motor_pos[0], s * (gearbox_motor_r - 1)]];
cover_screw_r = gear_or + gearbox_clear + wall + 1.5;
cover_screw_pos = [for (s = [-1, 1])
    [spindle_pos[0] + cover_screw_r * cos(115), s * cover_screw_r * sin(115)]];
elec_post_pos = [
    [elec_x0 + 3.5, elec_w / 2 - 3.5],
    [elec_x1 - 3.5, -(elec_w / 2 - 3.5)],
];

// motor block extents (X)
mb_x0 = motor_pos[0] - n20_t / 2 - motor_block_back;
mb_x1 = motor_pos[0] + n20_t / 2 + motor_wire_gap;
mb_hw = n20_w / 2 + motor_block_side;
// motor cavity extents
mc_x0 = motor_pos[0] - n20_t / 2 - 0.15;
mc_hw = n20_w / 2 + 0.15;

module gearbox_outline() {
    hull() {
        translate(spindle_pos) circle(r = gear_or + gearbox_clear);
        translate(motor_pos) circle(r = gearbox_motor_r);
    }
}

module elec_outline() {
    translate([elec_x0, -elec_w / 2]) square([elec_x1 - elec_x0, elec_w]);
}

module deck() {
    difference() {
        union() {
            // floor
            translate([0, 0, ring_plate]) cylinder(r = ring_or, h = deck_floor);
            // bearing tower
            translate([spindle_pos[0], spindle_pos[1], zF]) cylinder(d = tower_od, h = z_brg_hi1 - zF);
            // gear compartment wall
            translate([0, 0, zF]) linear_extrude(z_gearwall1 - zF) difference() {
                offset(r = wall) gearbox_outline();
                gearbox_outline();
            }
            // posts for the gear cover: two dowels by the pinion, two screws by the gear
            for (p = cover_dowel_pos) translate([p[0], p[1], zF]) cylinder(d = 8, h = z_gearwall1 - zF);
            for (p = cover_screw_pos) translate([p[0], p[1], zF]) cylinder(d = 8, h = z_gearwall1 - zF);
            // motor block
            translate([mb_x0, -mb_hw, zF]) cube([mb_x1 - mb_x0, 2 * mb_hw, motor_block_top - zF]);
            // electronics bay
            translate([0, 0, zF]) linear_extrude(elec_h) difference() {
                offset(delta = wall) elec_outline();
                elec_outline();
            }
            for (p = elec_post_pos) translate([p[0], p[1], zF]) cylinder(d = 7, h = elec_h);
            // board cradle: two rails and an end stop
            for (s = [-1, 1])
                translate([elec_x1 - board_size[0], s * (board_size[1] / 2 - 2) - 1, zF])
                    cube([board_size[0], 2, board_z - zF]);
            translate([elec_x1 - board_size[0] - 2.4, -board_size[1] / 2, zF])
                cube([2, board_size[1], board_z - zF + 2.5]);
        }
        // screws into the rim ring, countersunk for a pan head
        for (a = deck_screw_angles) rotate(a) translate([deck_screw_r, 0, ring_plate - eps]) {
            cylinder(d = m3_clear_d, h = deck_floor + 1);
            translate([0, 0, deck_floor - 1.2]) cylinder(d = m3_head_d, h = 2);
        }
        // spindle: bearing bore and floor hole
        translate([spindle_pos[0], spindle_pos[1], 0]) {
            translate([0, 0, zF]) cylinder(d = b6803_od + bearing_clear, h = z_brg_hi1 - zF + 1);
            translate([0, 0, ring_plate - 1]) cylinder(d = b6803_od - 4.5, h = deck_floor + 2);
        }
        // motor cavity, open toward +X and through the floor into the motor cup.
        // The motor goes in from below and stops against the lip over its gearbox face.
        translate([mc_x0, -mc_hw, zF - eps])
            cube([mb_x1 - mc_x0 + 1, 2 * mc_hw, z_face - zF + eps]);
        translate([motor_pos[0], motor_pos[1], z_face - 1]) cylinder(d = n20_boss_d, h = motor_stop_t + 2);
        translate([mc_x0, -mc_hw, ring_plate - 1])
            cube([mb_x1 - mc_x0, 2 * mc_hw, deck_floor + 2]);
        // clamp inserts in the block's front face
        for (s = [-1, 1], z = clamp_screw_z)
            translate([mb_x1 - insert_len - 0.5, s * clamp_screw_y, z]) rotate([0, 90, 0])
                cylinder(d = insert_d, h = insert_len + 1);
        // motor cup inserts from underneath, in the base of the dowel posts
        for (p = cover_dowel_pos) translate([p[0], p[1], ring_plate - eps])
            cylinder(d = insert_d, h = deck_floor + insert_len + 0.5);
        // gear cover dowels and inserts
        for (p = cover_dowel_pos) translate([p[0], p[1], z_gearwall1 - dowel_len + 2.5])
            cylinder(d = dowel_d - 0.05, h = dowel_len);
        for (p = cover_screw_pos) translate([p[0], p[1], z_gearwall1 - insert_len - 0.5])
            cylinder(d = insert_d, h = insert_len + 1);
        // electronics cover inserts
        for (p = elec_post_pos) translate([p[0], p[1], zF + elec_h - insert_len - 0.5])
            cylinder(d = insert_d, h = insert_len + 1);
        // wire pass between the two compartments (takes a TPU grommet)
        translate([motor_pos[0] + gearbox_motor_r - 3, -4, zF + 9])
            cube([elec_x0 - motor_pos[0] - gearbox_motor_r + 3 + eps, 8, elec_h - 9 + eps]);
        // USB-C opening above the pot handle
        translate([elec_x1 - eps, -usb_c_slot[0] / 2, board_z + board_size[2] - 0.4])
            cube([wall + 1, usb_c_slot[0], usb_c_slot[1]]);
    }
}
