# coldbrew-stirrer

A 3D-printed motorised lid that stirs cold brew in short bursts. A metal whisk hangs through a hollow, geared spindle driven by an N20 gear motor; an ESP32-C6 runs the schedule. The model is parametric: pot and whisk dimensions are the inputs.

There are two models, sharing the rim ring, spindle, bearings, collet and electronics:

| Variant | Motion | Speed with a 50 RPM motor |
| --- | --- | --- |
| `fixed` | The whisk spins in one place, 40 mm off-centre | about 17 RPM |
| `orbital` | The whisk circles the pot on a turntable and spins as it goes | 10 orbits per minute, whisk about 33 RPM |

![Section through the lid](docs/section.png)

Status: first CAD versions, not yet printed. Firmware not started. Ready-made STL and 3MF files are attached to the [releases](https://github.com/fabbarix/coldbrew-stirrer/releases).

**[Build guide](docs/BUILDING.md)**: what each part does, step-by-step assembly with pictures, and the wiring diagram.

## Layout

| Path | Contents |
| --- | --- |
| `cad/coldbrew_stirrer.scad` | Main file: parameters, part selector, assembly preview |
| `cad/derived.scad` | Fixed design values, derived dimensions, sanity checks |
| `cad/parts/` | One file per part group |
| `cad/lib/BOSL2` | BOSL2 library (git submodule) |
| `cad/build.sh` | Exports every part to `cad/build/` as STL and 3MF |
| `cad/render_docs.sh` | Regenerates the build-guide pictures in `docs/img/` |
| `docs/BUILDING.md` | Build guide |
| `firmware/` | ESP-IDF firmware (placeholder) |

## Building the models

```sh
git clone --recurse-submodules https://github.com/fabbarix/coldbrew-stirrer
cd coldbrew-stirrer
cad/build.sh                          # both variants, default (OXO-style pot) parameters
VARIANTS=orbital cad/build.sh         # one variant
cad/build.sh -D pot_rim_od=150        # override any parameter
```

Needs OpenSCAD 2021.01 or newer. Files land in `cad/build/fixed/` and `cad/build/orbital/`. To explore, open `cad/coldbrew_stirrer.scad`, set `variant` and `part` in the Customizer, and turn on `section_view` for a cutaway. The build fails with a message if the whisk would hit the pot wall, the gear would not fit inside the rim, or the collet would miss the whisk handle.

## Parts

Print in PETG unless noted. All parts are oriented for printing without supports.

### Fixed variant

| Part | Qty | Notes |
| --- | --- | --- |
| `coupon` | 1 | Print first; tune the Fit parameters until bearings and pins fit |
| `coupon_threads` | 1 | Thread test for the collet nut and drip skirt; tunes `thread_slop` |
| `coupon_rim` | 1 | Slice of the rim ring at the handle; checks the groove and notch on your pot |
| `rim_ring` | 1 | Pot-specific; straddles the rim, notch keys onto the pot handle |
| `deck` | 1 | Bearing tower, motor block, gear and electronics compartments |
| `motor_cup` | 1 | Closed cup under the deck for the motor's encoder board and plug |
| `motor_clamp` | 1 | Holds the motor in its block |
| `spindle` | 1 | Hollow; threaded both ends; print 4+ perimeters |
| `gear`, `pinion` | 1 each | Herringbone, module 1, 48 and 16 teeth |
| `bearing_spacer` | 1 | Between the two spindle bearings |
| `drip_skirt` | 1 | Threads onto the spindle under the deck |
| `collet`, `collet_nut` | 1 each | Collet prints as two halves |
| `gear_cover`, `electronics_cover` | 1 each | |
| `button_plunger` | 1 | Check `board_led_pos` / `board_button_pos` against your board first |
| `screw_knob` | 1 | For the M3 thumbscrew |
| `screw_pad` | 1 | TPU |
| `stand` | 1 | Parking stand with drip tray |

### Orbital variant

Shared with the fixed variant: `coupon`, `coupon_threads`, `coupon_rim`, `rim_ring`, `spindle`, `bearing_spacer`, `drip_skirt`, `collet`, `collet_nut`, `button_plunger`, `screw_knob`, `screw_pad`, `stand`. The spindle, spacer and plunger differ in shape, so print them from the orbital files.

| Part | Qty | Notes |
| --- | --- | --- |
| `orbital_deck` | 1 | Fixed housing: floor with six roller seats, wall, motor shelf and pocket, board bay |
| `turntable` | 1 | Carries the spindle bearings; runs on the rollers; 120 teeth on its edge |
| `ring_plate` | 1 | Fixed 104-tooth internal gear; closes the housing and holds the turntable down |
| `planet` | 1 | 24-tooth gear on the spindle, driven by two flats |
| `drive_pinion` | 1 | 24-tooth pinion on the motor shaft |
| `motor_cap` | 1 | Covers the top of the motor and its encoder board |

## Hardware

- N20 gear motor, 6 V, 298:1 or 380:1, with encoder board and 6-pin lead (30.5 mm from gearbox face to connector)
- DRV8833 driver module, ESP32-C6 mini board, 470 µF capacitor
- 2 × stainless 6803-2RS bearings (17 × 26 × 5 mm)
- MR63ZZ bearings (3 × 6 × 2.5 mm): 1 for the fixed variant, 7 for the orbital (six carry the turntable)
- Steel dowel pins 3 × 8 mm: 4 for the fixed variant, 6 for the orbital (roller axles)
- M3 heat-set inserts (15 fixed, 12 orbital) and M3 screws; one M3 × 20 socket cap screw for the thumbscrew

## Releasing

Push a commit to `main` whose subject line has this form and the Release workflow tags it and publishes the built files:

```
[RELEASE] [CAD] 0.1.0 - First CAD release
[RELEASE] [FW] 0.1.0 - First firmware release
[RELEASE] [BOTH] 0.2.0 - Matching hardware and firmware
```

`CAD` creates the tag `cad-v<version>` with four zip bundles attached (STL and 3MF for each variant); `FW` creates `fw-v<version>`; `BOTH` creates both. The version must be `x.y.z`. An empty commit works: `git commit --allow-empty -m "[RELEASE] [CAD] 0.1.0 - ..."`. Firmware releases will fail until there is firmware to build.

## Licence

MIT
