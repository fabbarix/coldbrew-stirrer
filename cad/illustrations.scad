// Pictures for docs/BUILDING.md. Rendered by cad/render_docs.sh.
// Each step shows what is already built in grey and the new parts in colour,
// lifted clear of where they go.

module ill(c = "Gainsboro") { color(c) render(convexity = 10) children(); }
module lift(d) { translate([0, 0, d]) children(); }

module ill_bearing(d_o, d_i, h) {
    color("SteelBlue") difference() {
        cylinder(d = d_o, h = h);
        translate([0, 0, -1]) cylinder(d = d_i, h = h + 2);
    }
}
module ill_pin(len = dowel_len) { color("DimGray") cylinder(d = dowel_d, h = len); }
module ill_motor() {
    color("DimGray") at_motor() {
        translate([-n20_t / 2, -n20_w / 2, z_motor0 + 6]) cube([n20_t, n20_w, n20_len - 6]);
        translate([0, 0, z_face]) cylinder(d = n20_shaft_d, h = n20_shaft_len);
    }
    color("SeaGreen") at_motor() {
        translate([-n20_t / 2, -n20_w / 2, z_motor0 + 4.5]) cube([n20_t + enc_overhang, n20_w, 1.6]);
        translate([n20_t / 2 + enc_overhang - 5, -5, z_motor0]) cube([4.5, 10, 4.5]);
    }
}
module ill_board() {
    color("SeaGreen") translate([elec_x1 - board_size[0], -board_size[1] / 2, board_z]) cube(board_size);
    color("Crimson") translate([elec_x0 + 9, -8, zF + 2]) cube([15, 16, 1.6]);   // DRV8833
}

// what exists after each step (grey)
module built(n) {
    if (n >= 1) ill() deck();
    if (n >= 3) {
        for (z = [z_brg_lo0, z_brg_hi0]) at_spindle(z) ill_bearing(b6803_od, b6803_id, b6803_h);
    }
    if (n >= 4) {
        ill() at_spindle() spindle();
        ill() at_spindle(z_gear1) rotate([180, 0, 0]) spindle_gear();
        ill() at_spindle() drip_skirt();
    }
    if (n >= 5) {
        ill_motor();
        ill() motor_clamp();
        ill() at_motor(z_gear0) rotate(180 + 180 / pinion_teeth) pinion();
        ill() motor_cup();
    }
    if (n >= 6) ill() gear_cover();
    if (n >= 7) { ill() electronics_cover(); }
    if (n >= 8) {
        ill() rim_ring();
        color("DimGray") translate([-(ring_or + thumb_boss_t) - 14, 0, thumb_z]) rotate([0, 90, 0]) screw_knob();
    }
    if (n >= 9) {
        ill() at_spindle(z_head1 - collet_seat_depth) collet();
        ill() at_spindle(z_head1 - nut_thread_h + 1) collet_nut();
        ghost_whisk();
    }
}

module illustration(step) {
    if (step == 0) exploded();
    if (step == 1) {                       // heat-set inserts
        ill("WhiteSmoke") deck();
        lift(-30) ill("Gainsboro") rim_ring();
        color("Gold") {
            for (a = deck_screw_angles) rotate(a) translate([deck_screw_r, 0, -30 + ring_plate + 6]) cylinder(d = 4.6, h = 5);
            translate([-(ring_or + thumb_boss_t) - 12, 0, -30 + thumb_z]) rotate([0, 90, 0]) cylinder(d = 4.6, h = 5);
            for (p = cover_screw_pos) translate([p[0], p[1], z_gearwall1 + 6]) cylinder(d = 4.6, h = 5);
            for (p = elec_post_pos) translate([p[0], p[1], zF + elec_h + 6]) cylinder(d = 4.6, h = 5);
            for (s = [-1, 1], z = clamp_screw_z) translate([mb_x1 + 6, s * clamp_screw_y, z]) rotate([0, 90, 0]) cylinder(d = 4.6, h = 5);
        }
    }
    if (step == 2) {                       // dowel pins
        built(1);
        for (p = cover_dowel_pos) translate([p[0], p[1], z_gearwall1 + 8]) color("Red") cylinder(d = dowel_d, h = dowel_len);
        translate([40, -60, 0]) {
            ill("Khaki") spindle_print();
            for (s = [-1, 1]) translate([s * key_r, 0, head_len + flange_h + 6]) color("Red") cylinder(d = dowel_d, h = dowel_len);
        }
    }
    if (step == 3) {                       // bearings and spacer
        built(1);
        at_spindle(z_brg_hi1 + 8) ill_bearing(b6803_od, b6803_id, b6803_h);
        at_spindle(z_brg_hi1 + 20) ill("LightGreen") bearing_spacer();
        at_spindle(z_brg_hi1 + 38) ill_bearing(b6803_od, b6803_id, b6803_h);
    }
    if (step == 4) {                       // gear, spindle, skirt
        built(3);
        at_spindle(z_gear1 + 22) rotate([180, 0, 0]) ill("Tomato") spindle_gear();
        lift(45) at_spindle() ill("Khaki") spindle();
        lift(-28) at_spindle() ill("Orange") drip_skirt();
    }
    if (step == 5) {                       // motor, clamp, pinion, cup
        built(4);
        lift(-34) ill_motor();
        translate([22, 0, 0]) ill("Tan") motor_clamp();
        at_motor(z_gear0 + 22) rotate(180 + 180 / pinion_teeth) ill("Tomato") pinion();
        lift(-62) ill("Tan") motor_cup();
    }
    if (step == 6) {                       // gear cover
        built(5);
        lift(26) ill("Orange") gear_cover();
        at_motor(z_gearwall1 + 12) ill_bearing(mr63_od, mr63_id, mr63_h);
    }
    if (step == 7) {                       // electronics
        built(6);
        ill_board();
        lift(22) ill("Orange") electronics_cover();
        translate([board_xy(board_button_pos)[0], board_xy(board_button_pos)[1], zF + elec_h + 34]) ill("Tomato") button_plunger();
    }
    if (step == 8) {                       // rim ring and thumbscrew
        built(7);
        ill_board();
        lift(-30) ill("Khaki") rim_ring();
        translate([-(ring_or + thumb_boss_t) - 34, 0, -30 + thumb_z]) rotate([0, 90, 0]) ill("Tomato") screw_knob();
    }
    if (step == 9) {                       // whisk, collet, nut
        built(8);
        lift(-45) ghost_whisk();
        for (s = [-1, 1]) at_spindle(z_head1 + 20) translate([0, s * 9, 0]) ill("Gold") intersection() {
            collet();
            translate([-50, s > 0 ? 0 : -100, -5]) cube([100, 100, 50]);
        }
        at_spindle(z_head1 + 44) ill("Peru") collet_nut();
    }
    if (step == 10) {                      // on the pot
        built(9);
        ghost_pot();
    }
}

module exploded() {
    lift(-70) ill("Gainsboro") rim_ring();
    lift(-45) ill("Tan") motor_cup();
    lift(-30) at_spindle() ill("Orange") drip_skirt();
    lift(-18) ill_motor();
    ill("WhiteSmoke") deck();
    ill_board();
    translate([16, 0, 0]) ill("Tan") motor_clamp();
    at_spindle(z_brg_hi1 + 6) ill_bearing(b6803_od, b6803_id, b6803_h);
    at_spindle(z_brg_hi1 + 16) ill("LightGreen") bearing_spacer();
    at_spindle(z_brg_hi1 + 30) ill_bearing(b6803_od, b6803_id, b6803_h);
    at_spindle(z_gear1 + 40) rotate([180, 0, 0]) ill("Tomato") spindle_gear();
    at_motor(z_gear0 + 20) ill("Tomato") pinion();
    lift(42) ill("Orange") gear_cover();
    lift(26) ill("Orange") electronics_cover();
    lift(62) at_spindle() ill("Khaki") spindle();
    for (s = [-1, 1]) at_spindle(z_head1 + 76) translate([0, s * 7, 0]) ill("Gold") intersection() {
        collet();
        translate([-50, s > 0 ? 0 : -100, -5]) cube([100, 100, 50]);
    }
    at_spindle(z_head1 + 96) ill("Peru") collet_nut();
    translate([-(ring_or + thumb_boss_t) - 30, 0, -70 + thumb_z]) rotate([0, 90, 0]) ill("DimGray") screw_knob();
}
