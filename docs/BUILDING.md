# Building the stirrer

This guide covers what each part does, how the stirrer goes together, and how it is wired. It follows the fixed variant; the [orbital variant](#orbital-variant) has its own section at the end and shares the wiring. The design has not been printed and test-fitted yet, so treat fits and sequences as the intended ones and expect small corrections.

![Exploded view](img/step-00.png)

## Parts and what they do

### Printed parts

| Part | Function |
| --- | --- |
| `rim_ring` | Straddles the pot rim with an inner and outer lip. A notch in the outer lip sits over the pot handle and stops the lid turning; a thumbscrew opposite holds it down. This is the only pot-specific part. |
| `deck` | The floor of the lid. Carries the bearing tower for the spindle, the motor block, the gear compartment and the electronics bay. Screws onto the rim ring. |
| `spindle` | Hollow shaft the whisk handle passes through. Threaded at the bottom for the drip skirt and at the top for the collet nut, with a flange that drives it through two dowel pins. |
| `gear` | 48-tooth herringbone gear. Sits on the spindle under the flange and is keyed to it by the two pins. Its hub rests on the upper bearing. |
| `pinion` | 16-tooth herringbone gear pressed onto the motor's D-shaft. |
| `bearing_spacer` | Sleeve between the outer races of the two spindle bearings, holding them about 10 mm apart so the whisk runs true. |
| `drip_skirt` | Threads onto the bottom of the spindle. Holds the spindle in the bearings and sheds drips away from the opening in the deck floor. |
| `collet` (two halves) | Wedges between the whisk handle and the conical seat in the spindle head. |
| `collet_nut` | Pushes the collet into its seat to grip the whisk. |
| `motor_clamp` | Plate that presses the motor into its block. |
| `motor_cup` | Closed cup under the deck that covers the motor's encoder board and plug. |
| `gear_cover` | Lid of the gear compartment. Holds the small bearing that supports the tip of the motor shaft. |
| `electronics_cover` | Lid of the electronics bay, with a thin light window over the LED and a hole for the button plunger. |
| `button_plunger` | Passes a press from outside to the board's BOOT button. |
| `screw_knob`, `screw_pad` | Knob for the M3 thumbscrew and a TPU cap for its tip, so it does not mark the pot. |
| `stand` | Parking stand with drip tray for the lid and whisk when they are off the pot. |
| `coupon`, `coupon_threads`, `coupon_rim` | Test pieces for bearing and pin fits, printed threads, and the rim groove, used to tune the parameters before printing the large parts. |

### Purchased parts

| Part | Qty | Function |
| --- | --- | --- |
| N20 gear motor, 6 V, 298:1 or 380:1, with encoder board and 6-pin lead | 1 | Drive and speed feedback |
| DRV8833 driver module | 1 | Runs the motor in both directions from 5 V |
| ESP32-C6 mini board | 1 | Controller; also the USB-C power input |
| 470 µF electrolytic capacitor, 10 V or more | 1 | Steadies the 5 V rail when the motor starts |
| Stainless 6803-2RS bearing, 17 × 26 × 5 mm | 2 | Spindle bearings |
| MR63ZZ bearing, 3 × 6 × 2.5 mm | 1 | Supports the motor shaft tip |
| Steel dowel pin, 3 × 8 mm | 4 | Two key the gear to the spindle, two locate the gear cover |
| M3 heat-set insert | 15 | Threads in printed parts |
| M3 × 8 screw | 14 | Deck, clamp, cup and covers |
| M3 × 20 socket cap screw | 1 | Thumbscrew |
| Food-grade grease | a little | Gear teeth |

## Before you start

1. Print the three test coupons and tune the parameters before committing to the large parts:
   - `coupon`: press a 6803 and the MR63ZZ into their pockets, try a dowel pin in the tight and loose holes, set an insert, and slide a 6803 over the stub. Adjust `bearing_clear` and `shaft_clear` until the bearings press in by hand and the pin is tight in one hole and slides in the other.
   - `coupon_threads`: print it with the real `collet_nut` and `drip_skirt`. Both should spin on by hand without wobble; adjust `thread_slop` if not.
   - `coupon_rim`: a slice of the rim ring at the handle. It should slide onto the pot wall with the notch over the handle. Adjust the Pot parameters and `rim_clear` if it binds or rattles.

   ![Test coupons](img/coupons.png)

2. Print everything else in PETG (the screw pad in TPU). All parts are oriented for printing without supports. Give the spindle at least four perimeters.
3. Measure where the RGB LED and BOOT button are on your board and set `board_led_pos` and `board_button_pos` in `cad/derived.scad` before printing the electronics cover and plunger.

## Assembly

### 1. Set the heat-set inserts

![Insert positions](img/step-01.png)

There are fifteen:

- Rim ring: four in the top face, one in the thumbscrew boss from outside.
- Deck, from above: two in the gear cover posts beside the large gear, two in the electronics bay posts.
- Deck, front of the motor block: four, facing the electronics bay.
- Deck, from below: two, in the underside of the posts beside the motor (not shown).

### 2. Press in the dowel pins

![Dowel pins](img/step-02.png)

Press two pins into the tall posts beside the motor until about 2.5 mm stands proud. Press the other two into the underside of the spindle flange; about 5 mm should stand proud.

### 3. Fit the spindle bearings

![Bearings and spacer](img/step-03.png)

Drop one 6803 to the bottom of the tower, then the spacer, then the second 6803. The top bearing ends up flush with the top of the tower.

### 4. Fit the gear, spindle and drip skirt

![Spindle stack](img/step-04.png)

1. Slide the large gear onto the spindle from the bottom end, flat face toward the flange, until the two pins engage. The raised hub faces away from the flange.
2. Lower the spindle through both bearings until the gear hub rests on the upper bearing.
3. From below, thread the drip skirt onto the spindle until it touches the lower bearing, then back it off a touch. The spindle should turn freely with no up-and-down play.

### 5. Fit the motor

![Motor, clamp, pinion and cup, seen from below](img/step-05.png)

1. Plug the 6-wire lead into the encoder board.
2. From below, push the motor up through the slot in the deck floor until its gearbox face stops against the lip at the top of the motor block. The encoder board overhangs toward the electronics bay.
3. Bring the lead up through the gap in front of the motor.
4. Screw on the motor clamp with four M3 screws. Its pad presses the motor back; the wires pass either side of the pad.
5. Press the pinion onto the shaft, leaving about 2.5 mm of shaft tip showing for the bearing.
6. Screw the motor cup onto the underside of the deck with two M3 screws.

### 6. Close the gear compartment

![Gear cover](img/step-06.png)

Put a thin film of food-grade grease on the gear teeth. Press the MR63ZZ into the pocket on the underside of the gear cover, lower the cover over the two dowel pins so the bearing slips onto the motor shaft, and fasten it with two M3 screws. Turn the spindle by hand: it should feel even all the way round.

### 7. Wire and close the electronics bay

![Electronics bay](img/step-07.png)

Wire the board, driver and capacitor as shown under Wiring. Lay the board on its rails with the USB-C socket in the opening, pass the motor lead through the notch between the compartments, and fix the modules with a dab of hot glue. Drop the plunger into the cover from the inside, then screw the cover down with two M3 screws.

### 8. Join the deck to the rim ring

![Rim ring and thumbscrew](img/step-08.png)

Fasten the deck to the ring with four M3 screws, with the electronics bay on the same side as the handle notch. Glue the knob onto the head of the M3 × 20 screw, thread it into the boss, and push the TPU pad onto its tip from inside the groove.

### 9. Fit the whisk

![Whisk, collet and nut](img/step-09.png)

1. With the lid off the pot, pass the whisk handle up through the spindle from below.
2. Place the two collet halves around the handle, narrow end down, and let them drop into the seat.
3. Thread on the nut. Before tightening, set the height so the whisk tip will hang about 30 mm above the pot floor, clear of the drain filter. Then tighten by hand.

### 10. Put it on the pot

![On the pot](img/step-10.png)

Lower the lid so the notch drops over the pot handle, then tighten the thumbscrew lightly: the pot wall is flexible. Park the lid on the stand when it is off the pot.

## Wiring

Everything runs from the board's USB-C socket. The motor supply comes from the board's 5 V pin; the encoder is powered from 3.3 V so its outputs are safe for the ESP32.

```mermaid
flowchart LR
    USB[USB-C 5 V] --> C6

    subgraph C6[ESP32-C6 mini]
        direction TB
        P5[5V]
        P3[3V3]
        PG[GND]
        G1[GPIO1]
        G2[GPIO2]
        G6[GPIO6]
        G7[GPIO7]
        G18[GPIO18]
    end

    subgraph DRV[DRV8833]
        direction TB
        VM[VM]
        DG[GND]
        IN1[IN1]
        IN2[IN2]
        SLP[SLP / EEP]
        O1[OUT1]
        O2[OUT2]
    end

    subgraph MOT[N20 motor with encoder]
        direction TB
        M1[M1]
        M2[M2]
        EV[Encoder VCC]
        EG[Encoder GND]
        EA[Encoder A]
        EB[Encoder B]
    end

    CAP[470 µF capacitor]

    P5 --- VM
    PG --- DG
    P5 --- CAP
    CAP --- PG
    G6 --> IN1
    G7 --> IN2
    G18 --> SLP
    O1 --- M1
    O2 --- M2
    P3 --- EV
    PG --- EG
    EA --> G1
    EB --> G2
```

| From | To | Purpose |
| --- | --- | --- |
| Board 5V | DRV8833 VM | Motor supply |
| Board GND | DRV8833 GND, encoder GND | Common ground |
| 470 µF capacitor | Across VM and GND at the driver, stripe to GND | Absorbs start-up current |
| GPIO6 | DRV8833 IN1 | Motor PWM, direction 1 |
| GPIO7 | DRV8833 IN2 | Motor PWM, direction 2 |
| GPIO18 | DRV8833 SLP (EEP on some modules) | Driver enable |
| DRV8833 OUT1, OUT2 | Motor M1, M2 | Motor power |
| Board 3V3 | Encoder VCC | Encoder supply |
| Encoder A | GPIO1 | Speed feedback |
| Encoder B | GPIO2 | Direction feedback |

Notes:

- The order of the six pins on the encoder connector differs between sellers. Go by the labels printed on the encoder board, not by wire colour.
- The RGB LED and BOOT button are on the board itself. On C6 mini boards they are usually GPIO8 and GPIO9; confirm on yours.
- Some DRV8833 modules tie SLP high through a solder jumper. If yours does, the GPIO18 wire is optional but harmless.

## Orbital variant

In the orbital variant the whisk circles the pot while it spins. The spindle rides on a turntable; the motor turns the turntable by teeth on its edge, and a planet gear on the spindle rolls inside a fixed ring gear. With a 50 RPM motor that is about 10 orbits per minute and 33 RPM at the whisk.

![Orbital variant with the ring gear plate removed](img/orbital-open.png)

![Section through the orbital variant](img/orbital-section.png)

### Parts that differ

| Part | Function |
| --- | --- |
| `orbital_deck` | Fixed housing. Its floor has six seats for MR63ZZ rollers and a centring lip for the turntable, a shelf and pocket for the motor, and a bay for the board over the pot handle. |
| `turntable` | Disc that carries the bearing tower 40 mm off-centre. One groove underneath runs on the six rollers and another rides over the deck's lip; 120 teeth on the edge take the drive. |
| `ring_plate` | Fixed 104-tooth internal gear. Also the housing lid: a rib underneath holds the turntable down, and it carries the light window, plunger hole and motor cap. |
| `planet` | 24-tooth gear on the spindle, driven by two flats on the shaft. Its hub rests on the upper bearing. |
| `drive_pinion` | 24-tooth pinion. A sliding fit on the motor's D-shaft, trapped between the floor and the motor shelf. |
| `motor_cap` | Covers the motor's upper half and encoder board and holds the motor down. |
| `spindle`, `bearing_spacer`, `button_plunger` | Same job as in the fixed variant but different dimensions: print the orbital files. The spindle has flats in place of dowel-pin holes. |

Not used: `deck`, `motor_cup`, `motor_clamp`, `gear_cover`, `electronics_cover`, `gear`, `pinion`, It takes seven MR63ZZ bearings (six rollers and one for the motor shaft), six 3 × 8 mm dowel pins as roller axles, 12 heat-set inserts and 11 M3 × 8 screws. No grease is needed under the turntable. The roller slots are open to the pot, so stainless bearings are the better long-term choice.

### Assembly

1. **Inserts.** Rim ring: four in the top face and one in the thumbscrew boss. Deck: one in the top of each of the five pillars. Ring gear plate: two in its top face beside the motor opening.
2. **Deck onto rim ring.** Four M3 screws, with the board bay over the handle notch. Do this first: the screws are covered later.
3. **Rollers.** Slide an MR63ZZ onto the middle of each of six dowel pins. Drop each bearing into a slot in the deck floor and press its pin into the groove either side until it seats. Each roller should spin freely and stand the same height.
4. **Motor bearing.** Press the seventh MR63ZZ into the raised seat in the deck floor under the motor shelf.
5. **Pinion and motor.** Hold the pinion under the shelf, then lower the motor into its pocket from above so the shaft passes through the pinion into the bearing. The encoder board overhangs along the wall, away from the turntable.
6. **Turntable.** Fit the two 6803 bearings and the spacer into the tower. Lower the turntable over the centring lip so its track sits on the rollers and its teeth mesh with the pinion.
7. **Spindle.** Slide the planet gear onto the spindle from the bottom end, hub away from the flange, lining up the flats. Lower the spindle through the bearings, then thread the drip skirt on from below.
8. **Electronics.** Wire as in the Wiring section. Lay the board on its rails with the USB-C socket in the opening; route the motor lead along the wall; fix the driver and capacitor with hot glue.
9. **Ring gear plate.** Drop the button plunger into its hole from underneath, lower the plate over the motor and spindle so the planet meshes with the ring teeth, and fasten it to the pillars with five M3 screws.
10. **Motor cap.** Two M3 screws.
11. **Thumbscrew, whisk and pot.** As steps 8 to 10 of the fixed variant.

Turn the turntable by hand before powering it: the whisk should circle freely and the nut must clear the motor cap.

Keep fingers and the USB cable away from the top while it runs. The collet nut and whisk handle travel in a circle above the lid, slowly but with enough force to pinch.
