// Fixed design values, derived dimensions and sanity checks.
// Included by coldbrew_stirrer.scad; not meant to be edited per pot.

// ---- Purchased parts ----
b6803_od = 26;  b6803_id = 17;  b6803_h = 5;      // spindle bearings
mr63_od = 6;    mr63_id = 3;    mr63_h = 2.5;     // pinion outboard bearing
dowel_d = 3;
dowel_len = 8;
m3_clear_d = 3.4;
m3_head_d = 6;
insert_d = 4.0;      // hole for an M3 heat-set insert
insert_len = 5.5;

// N20 gear motor with encoder
n20_w = 12;          // across the flats' long side (Y)
n20_t = 10;          // across the flats (X)
n20_len = 30.5;      // gearbox face to the end of the encoder connector
n20_shaft_d = 3;
n20_shaft_flat = 2.5;
n20_shaft_len = 10;
n20_boss_d = 5.5;    // clearance hole for the output bushing
// Encoder board on the back of the motor. It is wider than the motor and
// overhangs toward +X (the electronics side), where the cable also leaves.
enc_overhang = 8.5;  // board beyond the motor body
enc_plug_clear = 6;  // room under the connector for the plug and cable bend
enc_side_clear = 7;  // extra cup width each side of the motor (Y)

// Controller board (ESP32-C6 mini) and driver
board_size = [23.5, 18, 1.6];
usb_c_slot = [10, 4];

// ---- Gears ----
gear_mod = 1.0;
pinion_teeth = 16;
gear_teeth = 48;
gear_helical = 20;
gear_thick = 6;
gear_backlash = 0.1;
gear_centres = gear_dist(mod=gear_mod, teeth1=pinion_teeth, teeth2=gear_teeth, helical=gear_helical);
gear_or = outer_radius(mod=gear_mod, teeth=gear_teeth, helical=gear_helical);
pinion_or = outer_radius(mod=gear_mod, teeth=pinion_teeth, helical=gear_helical);

// ---- Pot geometry ----
pot_r = pot_rim_od / 2;
pot_ri = pot_r - pot_wall;
pot_taper = atan((pot_rim_od - pot_od_at_depth) / 2 / pot_depth_ref);  // degrees per side
function pot_ri_at(depth) = pot_ri - depth * tan(pot_taper);

// ---- Rim ring ----
ring_plate = 7;          // thickness above the rim; holds the deck inserts
ring_lip_depth = 14;     // how far both lips reach down the wall
ring_outer_lip = 3;
ring_inner_lip = 2.5;
ring_or = pot_r + rim_clear + ring_outer_lip;
ring_ir = pot_ri - rim_clear - ring_inner_lip;
deck_screw_r = pot_r - pot_wall / 2;
deck_screw_angles = [45, 135, 225, 315];

// ---- Deck levels ----
deck_floor = 3;
zF = ring_plate + deck_floor;            // top of the deck floor

// ---- Whisk placement ----
whisk_head_r = whisk_head_d / 2;
whisk_tip_z = -(pot_depth - whisk_tip_gap);
whisk_top_z = whisk_tip_z + whisk_len;
wall_margin = 10;
spindle_offset_raw = spindle_offset_override > 0 ? spindle_offset_override
    : min(pot_ri_at(-whisk_tip_z) - whisk_head_r - wall_margin, ring_ir - gear_or - 6);
// The orbital gears need a whole number of millimetres between centres.
spindle_offset = variant == "orbital" ? round(spindle_offset_raw) : spindle_offset_raw;
spindle_pos = [-spindle_offset, 0];
motor_pos = [-spindle_offset + gear_centres, 0];

// ---- Spindle ----
spindle_d = b6803_id;
spindle_bore = whisk_loop_d + 2;
head_d = 28;
head_len = 10;
head_pitch = 2;
flange_d = 32;
flange_h = 5;
key_r = 13;                               // dowel pins keying gear to flange
skirt_thread_pitch = 1.5;
skirt_thread_len = 12;
collet_seat_depth = 8;
collet_top_d = 18;

// ---- Motor and gear levels ----
// Fixed variant: set by the motor length. Orbital: two bearings, a 5 mm spacer and the gear hub.
gear_plane_h = variant == "orbital" ? 2 * b6803_h + 5 + 0.8 : 20.5;
z_gear0 = zF + gear_plane_h;
z_face = z_gear0 - 1.5;                   // motor gearbox face
z_motor0 = z_face - n20_len;              // lowest point of the motor (encoder connector)
z_gear1 = z_gear0 + gear_thick;
gear_hub_h = 0.8;
z_brg_hi1 = z_gear0 - gear_hub_h;         // top of upper bearing
z_brg_hi0 = z_brg_hi1 - b6803_h;
z_brg_lo0 = zF;
z_brg_lo1 = zF + b6803_h;
tower_od = b6803_od + 6;
z_flange1 = z_gear1 + flange_h;
z_head1 = z_flange1 + head_len;
z_shaft_tip = z_motor0 + n20_len + n20_shaft_len;

// ---- Housings ----
wall = 2;
gearbox_clear = 2;
z_gearwall1 = z_gear1 + 0.5;              // top of gear compartment wall
gear_cover_t = 3.2;
motor_block_side = 6.5;                   // side walls take the clamp inserts
motor_block_back = 2.4;
motor_wire_gap = 3;
motor_stop_t = 1.2;                       // lip over the gearbox face; sets motor height
motor_block_top = z_face + motor_stop_t;
clamp_t = 3;
clamp_screw_y = n20_w / 2 + motor_block_side / 2;
clamp_screw_z = [zF + 6, zF + 13];

gearbox_motor_r = 18;                     // gear compartment radius around the motor
elec_x0 = motor_pos[0] + gearbox_motor_r + 2 * wall;
elec_x1 = ring_ir - 2;
elec_w = 32;                              // inside width (Y)
elec_h = 16;                              // inside height
elec_cover_t = 2.4;
board_z = zF + 4;                         // underside of the board
// LED and BOOT button on the board: [distance from the USB end, offset from the centre line].
// Measure your board; these are placeholders for a C6 mini.
board_led_pos = [14, 5];
board_button_pos = [17, -6];
board_button_h = 1.8;                     // button top above the board surface

// ---- Checks ----
assert(pot_taper >= 0 && pot_taper < 20, "Pot taper looks wrong: check the two pot diameters and the depth they were measured at.");
assert(spindle_offset + whisk_head_r + 5 <= pot_ri_at(-whisk_tip_z),
    str("Whisk head would run within 5 mm of the pot wall at depth. Reduce the spindle offset below ",
        pot_ri_at(-whisk_tip_z) - whisk_head_r - 5, " mm."));
assert(variant != "fixed" || spindle_offset + gear_or + gearbox_clear + wall <= ring_ir,
    "Spindle gear housing does not fit inside the rim. Reduce the spindle offset.");
assert(whisk_handle_d + 2 <= spindle_bore && spindle_bore + 3 <= spindle_d - 2 * 0.8,
    "Whisk loop is too large to pass through the spindle bore.");
// The orbital turntable rides this far above the fixed variant's floor level.
orb_dz = variant == "orbital" ? deck_floor + 1.3 : 0;
assert(z_head1 + 3.5 + orb_dz <= whisk_top_z - whisk_loop_d + 0.01,
    str("Collet sits above the gripable part of the whisk handle (collet top z=", z_head1 + 3.5 + orb_dz,
        ", handle top z=", whisk_top_z, "). Reduce whisk_tip_gap or use a longer whisk."));
assert(whisk_top_z - whisk_handle_len < -4 + orb_dz,
    "Whisk head would touch the drip skirt. Increase whisk_tip_gap.");
assert(whisk_handle_d < collet_top_d - 6, "Whisk handle is too thick for this collet.");
assert(variant != "fixed" || elec_x1 - elec_x0 >= board_size[0] + 18, "No room for the electronics bay next to the motor.");

echo(str("Pot taper: ", pot_taper, " deg per side"));
echo(str("Spindle offset: ", spindle_offset, " mm, gear centres: ", gear_centres, " mm"));
echo(str("Whisk tip z: ", whisk_tip_z, ", handle top z: ", whisk_top_z, ", collet top z: ", z_head1));
echo(str("Wall clearance of whisk head at depth: ", pot_ri_at(-whisk_tip_z) - spindle_offset - whisk_head_r, " mm"));
