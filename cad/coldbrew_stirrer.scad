// Cold brew stirrer - parametric lid, drive train and accessories.
// Open in OpenSCAD (2021.01 or newer), pick a part, render (F6), export STL.
// Coordinates: lid centre at the origin, z = 0 at the top of the pot rim,
// pot handle toward +X, whisk spindle toward -X.

include <lib/BOSL2/std.scad>
include <lib/BOSL2/gears.scad>
include <lib/BOSL2/threading.scad>

/* [Part] */
// "fixed": whisk spins in one place. "orbital": whisk circles the pot while spinning.
variant = "fixed"; // [fixed, orbital]
// Which part to show. "assembly" is a preview only, never print it.
part = "assembly"; // [assembly, illustration, rim_ring, deck, motor_cup, motor_clamp, gear_cover, electronics_cover, spindle, gear, pinion, bearing_spacer, drip_skirt, collet, collet_nut, screw_knob, screw_pad, button_plunger, stand, coupon, coupon_threads, coupon_rim, orbital_deck, turntable, ring_plate, planet, drive_pinion, motor_cap]
// Cut the assembly in half to see inside.
section_view = false;
// Show the pot, whisk, motor and bearings in the assembly.
show_ghosts = true;
// Build-guide picture to draw when part = "illustration" (0 = exploded view).
illustration_step = 0;

/* [Pot] */
// Outer diameter of the pot at the rim.
pot_rim_od = 160;
// Wall thickness at the rim.
pot_wall = 4.5;
// Outer diameter measured some way down the pot.
pot_od_at_depth = 140;
// How far below the rim that second diameter was measured.
pot_depth_ref = 100;
// Inner depth of the pot, rim to floor.
pot_depth = 130;
// Width of the pot handle where it meets the wall.
pot_handle_w = 28;
// Distance from the rim down to the top of the handle.
pot_handle_drop = 8;

/* [Whisk] */
// Diameter of the whisk handle where the collet grips.
whisk_handle_d = 7;
// Diameter of the hanging loop at the end of the handle.
whisk_loop_d = 10;
// Widest diameter of the whisk head.
whisk_head_d = 25;
// Length of the handle, including the loop.
whisk_handle_len = 75;
// Overall whisk length.
whisk_len = 165;
// Gap between the whisk tip and the pot floor.
whisk_tip_gap = 30;
// Spindle distance from the lid centre. 0 = automatic.
spindle_offset_override = 40;

/* [Fit] */
// Added to bearing seat diameters.
bearing_clear = 0.15;
// Added to bores that a shaft or pin passes through.
shaft_clear = 0.2;
// Gap between the lid groove and the pot wall, per side.
rim_clear = 0.4;
// Clearance for printed threads.
thread_slop = 0.15;

/* [Hidden] */
$fa = 4;
$fs = 0.4;
eps = 0.01;

include <derived.scad>
include <parts/rim_ring.scad>
include <parts/deck.scad>
include <parts/drivetrain.scad>
include <parts/covers.scad>
include <parts/accessories.scad>
include <parts/orbital.scad>
include <assembly.scad>
include <illustrations.scad>

fixed_only = ["deck", "motor_cup", "motor_clamp", "gear_cover", "electronics_cover", "gear", "pinion", "illustration"];
orbital_only = ["orbital_deck", "turntable", "ring_plate", "planet", "drive_pinion", "motor_cap"];
assert(!(variant == "orbital" && in_list(part, fixed_only)), str("Part '", part, "' belongs to the fixed variant."));
assert(!(variant == "fixed" && in_list(part, orbital_only)), str("Part '", part, "' belongs to the orbital variant."));
assert(variant == "fixed" || variant == "orbital", "variant must be \"fixed\" or \"orbital\"");

if (part == "assembly") { if (variant == "orbital") orbital_assembly(); else assembly(); }
else if (part == "orbital_deck") orbital_deck();
else if (part == "turntable") turntable_print();
else if (part == "ring_plate") ring_plate_print();
else if (part == "planet") planet();
else if (part == "drive_pinion") drive_pinion();
else if (part == "motor_cap") motor_cap_print();
else if (part == "button_plunger" && variant == "orbital") orbital_button_plunger();
else if (part == "illustration") illustration(illustration_step);
else if (part == "rim_ring") rim_ring_print();
else if (part == "deck") deck();
else if (part == "motor_cup") motor_cup_print();
else if (part == "motor_clamp") motor_clamp_print();
else if (part == "gear_cover") gear_cover_print();
else if (part == "electronics_cover") electronics_cover_print();
else if (part == "spindle") spindle_print();
else if (part == "gear") spindle_gear();
else if (part == "pinion") pinion();
else if (part == "bearing_spacer") bearing_spacer();
else if (part == "drip_skirt") drip_skirt_print();
else if (part == "collet") collet_print();
else if (part == "collet_nut") collet_nut_print();
else if (part == "screw_knob") screw_knob();
else if (part == "screw_pad") screw_pad();
else if (part == "button_plunger") button_plunger();
else if (part == "stand") stand();
else if (part == "coupon") coupon();
else if (part == "coupon_threads") coupon_threads();
else if (part == "coupon_rim") coupon_rim();
else assert(false, str("Unknown part: ", part));
