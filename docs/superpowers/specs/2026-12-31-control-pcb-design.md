# ÜBERSAW control PCB

One board that holds the controls and jacks on the front and the Daisy Patch SM on the back. The
faceplate is a later project: it takes its hole positions from this board.

## Decisions

- Width 12 HP, uneven layout with finger room. Board 59.6 x 109 mm, all parts through-hole for hand
  soldering. The 10 HP version is in git at `6107e62`.
- Controls stay at 6 knobs and 7 jacks: use what the engine does well, without clutter.
- No button: it would only restart the phases, which the GATE jack already does.
- Pots: RV9312NO-KQ15A6.0-B10K-060, 10K linear, knurled shaft (stock). TONE and WIDTH: Alpha tall
  trimmer RV09AF-40-25K-B10K (Thonk). Jacks: PJ398SM (stock).
- The board replaces the patch.Init() front. The patch.Init() firmware keeps working as it is.

## Controls and wiring

Pin names are those of the Patch SM datasheet v1.0.5.

| Control | Pin | Notes |
|---|---|---|
| PITCH knob | A2, ADC_9 | 10K pot across 3V3 and GND |
| DETUNE knob | A3, ADC_10 | same |
| MIX knob | D9, ADC_11 | same |
| TONE knob | D8, ADC_12 | same |
| FINE knob | C6, CV_5 | 10K pot across 5V and GND |
| WIDTH knob | C7, CV_6 | same; stereo spread |
| V/OCT jack | C5, CV_1 | -5 V to +5 V |
| DETUNE jack | C4, CV_2 | same |
| MIX jack | C3, CV_3 | same |
| TONE jack | C2, CV_4 | same |
| GATE jack | B10, GATE_IN_1 | rising edge restarts the phases |
| OUT L, OUT R jacks | B2, B1 | direct, 100 ohm on the Patch SM |
| Toggle | B8 | to GND, internal pull-up; 2M series SPDT on-on, straight PCB pins |
| LED, 3 mm | C1, CV_OUT_2 | direct, 100 ohm on the Patch SM; soft glow = running, full = gate |
| Pot housings | GND | static from fingers must not reach the processor pins |
| C1 to C4 | A2, A3, D9, D8 to GND | 100 nF, against noise on the four direct knobs |

There are no test pads. Unused pins (C8, C9, C10, B5, B6, B7, B9) can be reached at the Patch SM
sockets: B5 copies the gate, B7 to GND restarts the phases.

The switch contact of every input jack goes to GND, so an unpatched input reads 0 V.

The Patch SM crosses CV_5 to CV_8 internally, and libDaisy undoes that, so channel `CV_5` is pin C6
and so on. Source: sheet 4 of the
[Patch SM schematic](https://daisy.nyc3.cdn.digitaloceanspaces.com/products/patch-sm/ES_Daisy_Patch_SM_Schematic.pdf).

### Why the knobs are split

Six knobs and four CV jacks need ten inputs, and there are eight CV pins. So four knobs use the
plain analog pins ADC_9 to ADC_12, which take 0 to 3.3 V.

The pots are 10K, as the datasheet shows. The 100K input of a CV pin shifts the middle of a 10K pot
by about 1 % of full travel. A B100K pot would be off by 10 % and need a correction in firmware.

## Power

Keyed 2x5 Eurorack box header, +12 V to A5, -12 V to A1, GND to A4 and A7. The Patch SM has reverse
polarity protection and makes 5 V (A6) and 3V3 (A10). Mark -12 V clearly on the board.

## Mechanics

- The Patch SM hangs on four 2x5 headers behind the board, as on the patch.Init().
- Its header pins come through to the front. Keep at least 1.3 mm between them and any part body.
- Pot shoulder at 10 mm (maker's drawing), jack shoulder at 9 mm.
- Toggle: Tayda A-6087 (Dailywell 2MS1T1B1M2QES, long lever, as on the patch.Init()) or A-5751
  (2MS1T2B1M2QES, short lever): same pins. The body is 8.6 mm high, so it sits
  about 1 mm behind the faceplate; the 5.6 mm bushing still leaves room for the nut.
- Keep copper away under the jack barrels, or drill 3 mm, as the jack drawing advises.
- The USB socket of the Patch SM faces right, seen from the front, 14 mm in from the board edge:
  reachable from the side with the module out of the case.

MIX, TONE and FINE are turned 180 degrees, which keeps their pins away from the Patch SM headers.
Their knobs go on at any angle or in steps that allow it.

Centres in mm from the lower left corner of the 60.6 x 128.5 mm panel, y up, seen from the front.
Agreed with the faceplate drawing: move a part only together with the panel.

| Part | x, y | Part | x, y |
|---|---|---|---|
| PITCH | 14, 107 | V/OCT jack | 53.3, 110 |
| FINE | 37.2, 97 | GATE jack | 53.3, 84 |
| DETUNE | 22.8, 68.7 | DETUNE jack | 53.3, 70 |
| MIX | 13.4, 38.4 | MIX jack | 53.3, 56 |
| TONE | 37.4, 35.6 | TONE jack | 53.3, 42 |
| WIDTH | 30.2, 18.3 | OUT L jack | 53.3, 28 |
| Toggle, up = authentic | 12, 16 | OUT R jack | 53.3, 15 |
| LED | 53.3, 97 | | |

The ground pins of the Patch SM have their own 0.8 mm track to the power connector. Keep it when
rerouting: the poured copper alone can leave them cut off by other tracks.

## Firmware

A second build for this board: `mise run build-board` writes `build-board/uebersaw.bin`. It differs
in pin mapping, the FINE and WIDTH knobs, and stereo output. FINE moves the pitch by up to 1
semitone each way. The mapping is a pure function with desktop tests.

## Assembly

The pots are 10 mm high, the jacks 9 mm, the toggle 8.6 mm. The panel is 2 mm thick.

1. Capacitors C1 to C4, on the front.
2. The four sockets and the power header, on the back. Their joints are on the front, where the
   panel covers them later. Plug the sockets on the Patch SM to line them up, then take it off again.
3. Screw the second nut onto the thread of the toggle. It goes behind the panel and cannot be added
   later.
4. Put the pots, jacks, toggle and LED loosely in the board and mount the panel. Tighten the nuts of
   the pots and jacks by hand. The jacks then stand 1 mm off the board.
5. Hold the toggle flat on the board, turn the nut behind the panel until it just touches the panel,
   then tighten the front nut.
6. Hold TONE and WIDTH flat and straight: they have no nut.
7. Solder everything from the back. Plug in the Patch SM last.

Soldering the jacks flat first would bend the board when their nuts are tightened. The jack pins
come about 0.9 mm through the board. With all tolerances against you they end flush with it: then
fill the holes with solder. Try a jack, a pot and the panel
together before ordering boards.

The metal cases of TONE and WIDTH stand about 0.9 mm from solder joints of the Patch SM sockets. In
step 2, keep the joints of the socket nearest to them low and cut the pins short. A strip of Kapton
tape on the case is a cheap extra.

The [test manual](../../test-manuals/module.pdf) has the full test with pictures and a results sheet.

Check before the first power-up, with the Patch SM unplugged, WIDTH in the middle and a multimeter:

- Socket pin C7 to GND: a few kilohm. Zero means C7 touches the case of a trimmer.
- Socket pin C1 to GND: not zero.
- +12 V, -12 V, 5 V (A6) and 3V3 (A10) to GND: no short.
- PITCH (A2), DETUNE (A3), MIX (D9) and FINE (C6): turned fully left, the socket pin to GND reads
  almost zero; turned fully right, it reads 2 to 5 kilohm. The other way round means the knob works
  backwards, which is a small firmware change. Use only the end stops: the pots share their supply,
  so the readings in between do not rise evenly.

## Firmware for this board

Flash `build-board/uebersaw.bin`, made with `mise run build-board`. The file in `build/` is for the
patch.Init(): on this board most knobs would do nothing with it.

## Known limits

- The CV jacks follow up to about 150 Hz. They are not meant for audio-rate modulation.
- A gate restarts the phases at once, as on the JP-8000. Without a VCA that can click.
- Flipping the toggle while playing can click: the two modes do not run in step.
- Protection against wrong voltages is that of the Patch SM, as on the patch.Init(). Do not patch
  -12 V into GATE, and do not connect two outputs to each other.

## Calibration

V/OCT has no calibration yet: 1 % gain error is 12 cents per octave. Measure 0 to 4 V on the finished
module and add a correction in the firmware if needed.

## Checks before ordering boards

1. Measure one real pot and jack against the drawings: body, legs, pins, shoulder height.
2. Paper print: pot pins and side lugs match the holes, which follow the
   [maker's drawing](https://www.taydaelectronics.com/datasheets/files/A-5622.pdf).
3. `mise run check-hardware` without errors. It uses the limits of JLCPCB from
   `hardware/ubersaw-control.kicad_dru`.
4. Solder pins of the front parts against the power connector and headers on the back.
5. Print the board 1:1 on paper and place real parts on it, with the Patch SM behind it.

## Not in this version

Faceplate and artwork, sub-oscillator, drive, FM input, second gate, SD card, MIDI.
