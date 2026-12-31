# ÜBERSAW control PCB

One board that holds the controls and jacks on the front and the Daisy Patch SM on the back. The
faceplate is a later project: it takes its hole positions from this board.

## Decisions

- Width 10 HP. Board about 50 x 108 mm, all parts through-hole for hand soldering.
- Controls stay at 6 knobs and 7 jacks: use what the engine does well, without clutter.
- No button: it would only restart the phases, which the GATE jack already does.
- Pots: RV9312NO-KQ15A6.0-B10K-060, 10K linear, knurled shaft (stock). Jacks: PJ398SM (stock).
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
| Test pads | C8, C9, C10, B5, B6, B7, B9 | unused CV, gate, CV out and GPIO pins |

The switch contact of every input jack goes to GND, so an unpatched input reads 0 V.

The CV jacks use CV_1 to CV_4 on purpose. libDaisy's internal order for CV_5 to CV_8 does not match
the published pinout. Only FINE and WIDTH are on those channels, and a mix-up there is a firmware
change, not a new board.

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
- Minimum distances between centres: knobs 19 mm, jacks 12 mm, knob to jack 15 mm.
- The USB socket of the Patch SM must stay reachable from the side.

A layout search with these rules found clean layouts at 10 HP, none at 8 HP.

## Firmware

A second build for this board: `mise run build-board` writes `build-board/uebersaw.bin`. It differs
in pin mapping, the FINE and WIDTH knobs, and stereo output. FINE moves the pitch by up to 1
semitone each way. The mapping is a pure function with desktop tests.

## Checks before ordering boards

1. Measure one real pot and jack against the drawings: body, legs, pins, shoulder height.
2. Paper print: pot pins and side lugs match the holes, which follow the
   [maker's drawing](https://www.taydaelectronics.com/datasheets/files/A-5622.pdf).
3. KiCad ERC and DRC without errors.
4. Solder pins of the front parts against the power connector and headers on the back.
5. Print the board 1:1 on paper and place real parts on it, with the Patch SM behind it.

## Not in this version

Faceplate and artwork, sub-oscillator, drive, FM input, second gate, SD card, MIDI.
