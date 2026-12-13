// Rim ring: the pot-specific part. Straddles the pot rim, keys onto the pot
// handle and carries the deck on four M3 heat-set inserts.

thumb_boss_w = 12;
thumb_boss_t = 6;
thumb_z = -ring_lip_depth / 2;

module rim_ring() {
    L = ring_lip_depth;
    t = tan(pot_taper);
    difference() {
        union() {
            rotate_extrude()
                polygon([
                    [ring_ir, ring_plate],
                    [ring_or, ring_plate],
                    [ring_or, -L],
                    [pot_r + rim_clear, -L],
                    [pot_r + rim_clear, 0],
                    [pot_ri - rim_clear, 0],
                    [pot_ri - rim_clear - L * t, -L],
                    [ring_ir - L * t, -L],
                    [ring_ir, 0],
                ]);
            // thumbscrew boss opposite the handle
            translate([-(ring_or + thumb_boss_t), -thumb_boss_w / 2, -L])
                cube([thumb_boss_t + ring_outer_lip, thumb_boss_w, L + ring_plate]);
        }
        // handle notch through the outer lip
        translate([pot_r - pot_wall / 2, -(pot_handle_w / 2 + 1), -L - 1])
            cube([ring_outer_lip + pot_wall + 20, pot_handle_w + 2, L + 1 - eps]);
        // inserts for the deck screws
        for (a = deck_screw_angles)
            rotate(a) translate([deck_screw_r, 0, ring_plate - insert_len - 0.5])
                cylinder(d = insert_d, h = insert_len + 1);
        // thumbscrew: insert from outside, clearance through to the pot wall
        translate([-(ring_or + thumb_boss_t) - eps, 0, thumb_z]) rotate([0, 90, 0]) {
            cylinder(d = insert_d, h = insert_len + 0.5);
            cylinder(d = m3_clear_d, h = thumb_boss_t + ring_outer_lip + 2);
        }
    }
}

// Printed groove-up so nothing needs support.
module rim_ring_print() {
    translate([0, 0, ring_plate]) rotate([180, 0, 0]) rim_ring();
}
