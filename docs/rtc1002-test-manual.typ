// Build from the repo root: typst compile docs/rtc1002-test-manual.typ
// Figure data: docs/rtc1002-test-manual-figures/generate.cpp
#let gold = rgb("#a87900")
#let ink = rgb("#1d1d1b")
#let ch1 = rgb("#c98a00")
#let ch2 = rgb("#1f7a4d")
#let gnd = rgb("#555555")
#let pale = rgb("#f6f1e4")

#set document(title: "ÜBERSAW: testing with the R&S RTC1002", author: "Butter Anvil")
#set page(
  paper: "a4",
  margin: (x: 17mm, top: 16mm, bottom: 16mm),
  footer: context [
    #set text(7.5pt, fill: gnd)
    ÜBERSAW test manual · R&S RTC1002 · patch.Init() #h(1fr) #counter(page).display("1 / 1", both: true)
  ],
)
#set text(font: ("Helvetica Neue", "Arial"), size: 9.3pt, fill: ink, lang: "en")
#set par(leading: 0.58em, spacing: 0.85em)
#set enum(spacing: 0.62em, indent: 0pt)
#set list(spacing: 0.55em)
#show heading.where(level: 1): it => block(above: 1.3em, below: 0.7em)[
  #text(13pt, weight: "bold", fill: gold, it.body)
  #v(-0.6em) #line(length: 100%, stroke: 0.5pt + gold)
]
#show heading.where(level: 2): it => block(above: 1.1em, below: 0.55em, text(10.3pt, weight: "bold", it.body))
#show link: set text(fill: rgb("#1a5fa0"))
#set table(stroke: 0.4pt + rgb("#bdb6a4"), inset: (x: 5pt, y: 4pt), fill: (_, y) => if y == 0 { pale })
#show table.cell.where(y: 0): strong

#let key(k) = box(fill: rgb("#ececec"), stroke: 0.4pt + rgb("#999"), radius: 1.5pt, inset: (x: 2.5pt), outset: (y: 2pt), text(0.86em, weight: "medium", k))
#let note(title, body) = block(width: 100%, fill: pale, stroke: (left: 2pt + gold), inset: 7pt, breakable: false)[*#title* #body]
#let expect(body) = block(above: 0.7em, below: 0.9em, breakable: false)[#text(fill: ch2, weight: "bold")[Expect:] #body]

// Plot of a CSV with two columns, drawn as a scope screen.
#let screen(file, x: (0, 12), y: (-1, 1), xdiv: 12, ydiv: 8, w: 82mm, h: 38mm, color: ch1, xlab: none, labels: ()) = {
  let rows = csv(file).map(r => (float(r.at(0)), float(r.at(1))))
  let px(v) = (v - x.at(0)) / (x.at(1) - x.at(0)) * w
  let py(v) = h - (v - y.at(0)) / (y.at(1) - y.at(0)) * h
  let pts = rows.filter(r => r.at(0) >= x.at(0) and r.at(0) <= x.at(1)).map(r => (px(r.at(0)), py(r.at(1))))
  block(breakable: false)[
    #box(width: w, height: h, fill: rgb("#14181a"), clip: true)[
      #for i in range(1, xdiv) { place(line(start: (i / xdiv * w, 0mm), end: (i / xdiv * w, h), stroke: 0.25pt + rgb("#47504f"))) }
      #for i in range(1, ydiv) { place(line(start: (0mm, i / ydiv * h), end: (w, i / ydiv * h), stroke: 0.25pt + rgb("#47504f"))) }
      #place(curve(stroke: (paint: color.lighten(35%), thickness: 0.9pt, join: "round"), curve.move(pts.first()), ..pts.slice(1).map(p => curve.line(p))))
      #for l in labels { place(dx: px(l.at(0)) - 8mm, dy: 1mm + l.at(2) * 1mm, box(width: 16mm, align(center, text(6.5pt, fill: white, l.at(1))))) }
    ]
    #if xlab != none { v(-0.5em); text(7.5pt, fill: gnd, xlab) }
  ]
}

#block[
  #text(21pt, weight: "bold")[ÜBERSAW] #h(4pt) #text(14pt, fill: gold)[Testing with the R&S RTC1002]


  Check pitch, waveform, tuning, gates and CPU load of the ÜBERSAW firmware on a patch.Init(). Work from
  top to bottom and stop at the first test that fails. Allow about 45 minutes. Write results on the last page.
]

= 1. Before you start

#grid(columns: (1fr, 1fr), gutter: 9mm,
  [
    *You need*
    - patch.Init() in a powered case, and a USB data cable
    - RTC1002 with two passive probes
    - Three patch cables and small clip leads
    - A steady voltage source for 0 to 4 V (keyboard, sequencer or precision adder), and an LFO
    - Both firmware files, from the repo folder:
    ```
    mise run build        → build/uebersaw.bin
    mise run build-scope  → build-scope/uebersaw.bin
    ```
  ],
  [
    *Safety*
    - Turn your speakers or headphones right down.
    - Connect ground clips *only to a jack's sleeve*. The scope's two grounds are joined and go to mains
      earth: on any other point they make a short circuit.
    - Never let a probe tip touch the power header or the back of the board.
    - Switch the case off before moving the module.
  ],
)

== Set up the probes (once)
+ Switch both probes to *10:1*. The scope does not detect this, so set it by hand: press #key[CH1],
  then #key[MENU] in the Vertical section, and set PROBE to *x10*. Repeat for #key[CH2].
+ In the same menu, set COUPLING to *DC*.
+ Press #key[SETUP], then PROBE ADJUST, and follow the wizard. Turn the probe's trimmer until the
  square wave has flat tops.

== Flash the normal firmware
+ Connect USB. Hold BOOT, press and release RESET, then release BOOT.
+ Open #link("https://flash.daisy.audio")[flash.daisy.audio] in Chrome, connect, choose
  `build/uebersaw.bin` as a local file, and program it. Press RESET.

= 2. Hook it up

#let u = 0.0875mm // one pixel of the databrief picture
#let panel-w = 532 * u
#let panel-h = 1368 * u
#let at(x, y, body) = place(dx: (x - 30) * u, dy: (y - 8) * u, body)
#let jack(x, y, lab, out: false, hot: none) = {
  if out { at(x - 52, y - 52, rect(width: 104 * u, height: 104 * u, fill: white, radius: 1pt)) }
  at(x - 36, y - 36, circle(radius: 36 * u, fill: rgb("#c9c9c9"), stroke: if hot != none { 1.6pt + hot } else { 0.4pt + black }))
  at(x - 17, y - 17, circle(radius: 17 * u, fill: black))
  at(x - 65, y - 75, box(width: 130 * u, align(center, text(5.3pt, fill: white, weight: "medium", lab))))
}
#let knob(x, y, lab, fn) = {
  at(x - 68, y - 68, circle(radius: 68 * u, fill: rgb("#3a3a3a")))
  at(x - 38, y - 38, circle(radius: 38 * u, fill: white))
  at(x, y - 66, line(length: 5mm, angle: 90deg, stroke: 1.2pt + white))
  at(x - 100, y + 76, box(width: 200 * u, align(center, text(5.3pt, fill: white)[#lab #text(fill: rgb("#f3c64b"), weight: "bold", fn)])))
}
#let wire(c, dash: none, ..pts) = place(curve(stroke: (paint: c, thickness: 1.3pt, dash: dash, join: "round"), curve.move(pts.pos().first()), ..pts.pos().slice(1).map(p => curve.line(p))))
#let P(x, y) = ((x - 30) * u, (y - 8) * u)

#align(center, scale(88%, reflow: true, box(width: 176mm, height: panel-h + 1mm)[#set align(left)
  #place(rect(width: panel-w, height: panel-h, fill: black, radius: 1pt))
  #at(30, 30, box(width: panel-w, align(center, text(9pt, fill: white, font: "Menlo")[patch.Init()])))
  #at(270, 190, circle(radius: 25 * u, fill: rgb("#ff5a1f")))
  #at(235, 130, box(width: 120 * u, align(center, text(5.3pt, fill: white)[LED])))
  #knob(143, 248, "CV_1", "PITCH") #knob(455, 248, "CV_2", "DETUNE")
  #knob(143, 455, "CV_3", "MIX") #knob(455, 455, "CV_4", "TONE")
  #at(282, 370, rect(width: 22 * u, height: 130 * u, fill: rgb("#444")))
  #at(88, 618, circle(radius: 25 * u, fill: white))
  #at(63, 688, box(width: 100 * u, align(center, text(5.3pt, fill: white)[B7 #text(fill: rgb("#f3c64b"), weight: "bold")[BUTTON]])))
  #at(275, 650, circle(radius: 18 * u, fill: rgb("#bbb")))
  #at(228, 700, box(width: 130 * u, align(center, text(5.3pt, fill: white)[B8 #text(fill: rgb("#f3c64b"), weight: "bold")[MODE]])))
  #jack(473, 645, "CV_OUT_1", out: true)
  #jack(95, 912, "gate_in_1") #jack(228, 912, "gate_in_2")
  #jack(357, 912, "gate_out_1", out: true, hot: ch2) #jack(485, 912, "gate_out_2", out: true)
  #jack(95, 1060, "CV_5") #jack(228, 1060, "CV_6") #jack(357, 1060, "CV_7") #jack(485, 1060, "CV_8")
  #jack(95, 1208, "IN_L") #jack(228, 1208, "IN_R")
  #jack(357, 1208, "OUT_L", out: true, hot: ch1) #jack(485, 1208, "OUT_R", out: true)

  // scope
  #place(dx: 83mm, dy: 2mm, rect(width: 92mm, height: 47mm, fill: rgb("#e4e6e8"), stroke: 0.7pt + rgb("#777"), radius: 2pt))
  #place(dx: 87mm, dy: 6mm, rect(width: 50mm, height: 31mm, fill: rgb("#14181a")))
  #place(dx: 87mm, dy: 14mm, curve(stroke: 0.9pt + ch1.lighten(35%), ..range(0, 5).map(i => (curve.move((i * 10mm, 8mm)), curve.line(((i + 1) * 10mm, 0mm)), curve.line(((i + 1) * 10mm, 8mm)))).flatten()))
  #place(dx: 87mm, dy: 27mm, curve(stroke: 0.9pt + ch2.lighten(35%), ..range(0, 5).map(i => (curve.move((i * 10mm, 5mm)), curve.line((i * 10mm, 0mm)), curve.line((i * 10mm + 3mm, 0mm)), curve.line((i * 10mm + 3mm, 5mm)), curve.line(((i + 1) * 10mm, 5mm)))).flatten()))
  #place(dx: 141mm, dy: 7mm, box(width: 32mm)[#text(10pt, weight: "bold")[R&S RTC1002] \ #text(7pt, fill: gnd)[LAN socket on the back: optional, for reading the scope from the Mac]])
  #place(dx: 94mm, dy: 39.5mm, circle(radius: 3mm, fill: rgb("#ddd"), stroke: 1.6pt + ch1))
  #place(dx: 101.5mm, dy: 41mm, text(8pt, weight: "bold", fill: ch1)[CH1])
  #place(dx: 122mm, dy: 39.5mm, circle(radius: 3mm, fill: rgb("#ddd"), stroke: 1.6pt + ch2))
  #place(dx: 129.5mm, dy: 41mm, text(8pt, weight: "bold", fill: ch2)[CH2])

  // signal wires run in the gaps between the jack rows
  #wire(ch2, P(357, 948), P(357, 978), (58mm, 970 * u - 0mm + 0.8 * 0mm), (58mm, 970 * u))
  #wire(ch2, (58mm, 970 * u), (125mm, 970 * u), (125mm, 45.5mm))
  #wire(ch1, P(357, 1244), P(357, 1285), (97mm, 1277 * u), (97mm, 45.5mm))

  #place(dx: 60mm, dy: 970 * u + 1.5mm, text(7.5pt, fill: ch2, weight: "bold")[gate_out_1 → CH2])
  #place(dx: 60mm, dy: 1277 * u - 4mm, text(7.5pt, fill: ch1, weight: "bold")[OUT_L → CH1])

  // detail: probe to plug
  #place(dx: 103mm, dy: 90mm, rect(width: 72mm, height: 28mm, fill: pale, stroke: 0.4pt + gold))
  #place(dx: 105mm, dy: 91.5mm, text(7.5pt, weight: "bold")[Probe to patch cable (free end)])
  #place(dx: 106mm, dy: 103mm, rect(width: 12mm, height: 6mm, fill: rgb("#333"), radius: 1pt))
  #place(dx: 118mm, dy: 104mm, rect(width: 11mm, height: 4mm, fill: rgb("#cfcfcf"), stroke: 0.4pt + gnd))
  #place(dx: 129mm, dy: 104mm, rect(width: 1mm, height: 4mm, fill: black))
  #place(dx: 130mm, dy: 104.4mm, rect(width: 5mm, height: 3.2mm, fill: rgb("#cfcfcf"), stroke: 0.4pt + gnd, radius: (right: 1.6mm)))
  #wire(ch1, (132.5mm, 104.4mm), (138mm, 99mm), (143mm, 99mm))
  #wire(gnd, (123.5mm, 108mm), (128mm, 113.5mm), (143mm, 113.5mm))
  #place(dx: 144mm, dy: 97.6mm, text(7.5pt, fill: ch1, weight: "bold")[probe hook: tip])
  #place(dx: 144mm, dy: 112.1mm, text(7.5pt, fill: gnd, weight: "bold")[ground clip: sleeve])

  #place(dx: 131mm, dy: 56mm, box(width: 44mm, text(8pt)[Each probe has its own ground clip. Connect *both*, each to the sleeve of its own cable.]))
]))

#grid(columns: (1fr, 1fr), gutter: 9mm,
  [
    + Plug a patch cable into *OUT_L*. At its free end, hook probe 1 to the tip and its ground clip to the sleeve.
    + Do the same from *gate_out_1* with probe 2.
    + Leave all other jacks empty. Set all four knobs to noon.
  ],
  [
    *Jacks:* CV_5 is 1V/Oct, CV_6 detune, CV_7 mix, CV_8 tone. \
    *Knobs:* CV_1 to CV_4, as in the picture. \
    *MODE switch:* one position is authentic, the other is float. Test 8 shows which is which.
  ],
)
#text(7.5pt, fill: gnd)[Panel drawn from the Electrosmith patch.Init() databrief (March 2025); jack wiring from its schematic (Rev1).]

#pagebreak()
= 3. Tests with the normal firmware

*Scope basics.* #key[AUTOSET] (short press) finds the signal. If it does not settle: trigger #key[SOURCE] = CH1,
#key[TYPE] = Edge, then turn #key[LEVEL] into the middle of the wave. For readings press #key[AUTO MEASURE], choose a
MEAS. PLACE, and set TYPE and SOURCE. Use *Frequency* and *Peak Peak* on CH1. For one still picture, press #key[SINGLE].

#note[Which way does the saw slope?][Both are fine. An open libDaisy report
(#link("https://github.com/daisyaudio/libDaisy/issues/575")[issue 575]) says the outputs are inverted, with full scale at
about 9 V. The simulated pictures below show the signal *before* that inversion, so yours may be upside down.
Voltages marked "about" follow from that single report: note what you measure.]

== Test 1: First tone
#grid(columns: (1fr, 82mm), gutter: 6mm,
  [
    + All knobs at noon, nothing in the CV jacks.
    + Time base 1 ms/div, 1 V/div. Read Frequency and Peak Peak.
    #expect[close to *262 Hz* (middle C). Knobs are never exactly at noon, so 230 to 300 Hz is fine. The shape
    changes slowly, at about 4 Vpp.]
    *About 185 Hz* means old firmware, with knobs and jacks swapped: rebuild and flash again.
  ],
  screen("rtc1002-test-manual-figures/noon.csv", y: (-0.4444, 0.4444), xlab: [Simulated: all knobs at noon, 1 ms/div, 1 V/div]),
)

== Test 2: One clean saw
#grid(columns: (1fr, 82mm), gutter: 6mm,
  [
    + Turn DETUNE, MIX and TONE fully down. Leave PITCH.
    + Set 500 mV/div.
    #expect[one steady saw with a smooth, slightly curved ramp and one sharp edge per cycle, about 2.7 Vpp. No steps
    or extra spikes. The curve comes from the high-pass filter.]
    Turn TONE up: the ramp curves more. Turn it down again.
  ],
  screen("rtc1002-test-manual-figures/saw.csv", y: (-0.2222, 0.2222), xlab: [Simulated: single saw, 1 ms/div, 500 mV/div]),
)

== Test 3: Pitch range
+ Stay on the single saw. Turn PITCH fully down and read Frequency. Use 5 ms/div.
+ Turn PITCH fully up and read again. Use 100 µs/div.
#expect[about *32.7 Hz* (C1) at the bottom and *2093 Hz* (C7) at the top, without jumps in between.]

== Test 4: Are the CV jacks what we think?
Do this before tuning. libDaisy's internal order for CV_5 to CV_8 does not match the schematic, so it needs proof.
+ Set all knobs to noon. Patch a slow LFO (about 1 Hz) into *CV_5* only. Watch and listen.
+ Move the LFO to CV_6, CV_7 and CV_8 in turn.

#table(columns: (auto, 1fr, 1fr),
  [LFO into], [Should change], [What changed?],
  [CV_5], [pitch], [], [CV_6], [detune (beating gets faster and slower)], [],
  [CV_7], [mix (thin to thick)], [], [CV_8], [tone (bass comes and goes)], [],
)
If another parameter moves, note it, and use the jack that changes *pitch* for test 5.

== Test 5: 1V/Oct tuning
+ DETUNE, MIX and TONE fully down. Put *0 V* into the pitch jack and turn PITCH until you read 261.6 Hz. Then leave it alone.
+ Measure your source with a multimeter at each step. Its error counts as well.
+ Read Frequency at each voltage and fill in the table on the last page.
#expect[the frequency doubles for each volt. Error in cents = 1200 × $log_2$(measured ÷ expected). A steady stretch, such as
+5 cents per volt, is a scale error that calibration can remove. The firmware has no calibration yet.]

== Test 6: Seven saws in the spectrum
#grid(columns: (1fr, 82mm), gutter: 6mm,
  [
    + Unplug the pitch voltage of test 5. PITCH at noon, TONE at noon, DETUNE and MIX fully up.
    + Start with a time base of 200 ms/div: the lines need a long recording.
    + Press #key[FFT]. Set WINDOWS to *Hanning*, POINTS to the maximum (131072), Y-SCALING to *dBV*.
    + Horizontal #key[Scale] sets the span, #key[Position] the center. Aim for center 262 Hz and span about 50 Hz, or as narrow as the scope allows.
    #expect[seven lines around the pitch. The outer two are about one semitone away. MIX fully down leaves only the center line.]
  ],
  screen("rtc1002-test-manual-figures/spectrum.csv", x: (240, 284), y: (-60, 12), xdiv: 11, ydiv: 6, h: 44mm,
    labels: ((246.1, "246", 1), (252.7, "253", 1), (259.4, "260", 1), (261.6, "262", 4), (263.8, "263", 1), (270.5, "271", 1), (276.9, "277", 1)),
    xlab: [Simulated: 240 to 284 Hz, 12 dB per division, peaks in Hz.]),
)
The middle three lines are only 1.4 Hz apart and may merge into one. All frequencies shift together with PITCH.

== Test 7: Gates
+ Patch a gate or square LFO into *gate_in_1*. Trigger #key[SOURCE] = CH2, #key[TYPE] = Edge, rising #key[SLOPE].
#expect[gate_out_1 copies the gate, between about 0 and 5 V. The panel LED follows it, and the shape on CH1 jumps
at each rising edge, because the phases are reset. The BUTTON does the same to the sound.]

= 4. Test 8: CPU load

The test firmware holds *gate_out_1 high while the audio code runs*. Every 41.67 µs a new block of 4 samples must be ready
(96 000 ÷ 4 = 24 000 times per second). The wider the pulse, the busier the processor.

#align(center, box(width: 150mm, height: 34mm)[
  #let hi = 9mm
  #let lo = 22mm
  #place(curve(stroke: 1.4pt + ch2, curve.move((0mm, lo)), curve.line((10mm, lo)), curve.line((10mm, hi)), curve.line((30mm, hi)), curve.line((30mm, lo)), curve.line((90mm, lo)), curve.line((90mm, hi)), curve.line((110mm, hi)), curve.line((110mm, lo)), curve.line((150mm, lo))))
  #place(dx: 10mm, dy: 6mm, line(length: 20mm, stroke: (paint: gold, thickness: 0.8pt)))
  #place(dx: 2mm, dy: 1.5mm, box(width: 36mm, align(center, text(8pt, fill: gold, weight: "bold")[pulse width])))
  #place(dx: 10mm, dy: 26mm, line(length: 80mm, stroke: 0.8pt + gnd))
  #place(dx: 10mm, dy: 24.7mm, line(length: 2.6mm, angle: 90deg, stroke: 0.8pt + gnd))
  #place(dx: 90mm, dy: 24.7mm, line(length: 2.6mm, angle: 90deg, stroke: 0.8pt + gnd))
  #place(dx: 10mm, dy: 28mm, box(width: 80mm, align(center, text(8pt)[period 41.67 µs])))
  #place(dx: 33mm, dy: 13mm, text(8pt, fill: gnd)[audio code running])
  #place(dx: 113mm, dy: 11mm, text(8pt, fill: gnd)[drawing, not a measurement])
])

#align(center, block(fill: pale, inset: 8pt, radius: 2pt)[*CPU load (%) = pulse width (µs) ÷ 41.67 × 100* #h(8mm) Example: 10 µs gives 24 %])

+ Flash `build-scope/uebersaw.bin`, in the same way as before. Remove the cable from gate_in_1.
+ Trigger #key[SOURCE] = CH2, #key[TYPE] = Edge, rising #key[SLOPE]. Set 10 µs/div and 1 V/div.
+ #key[AUTO MEASURE]: place 1 = *Period*, place 2 = *Pulse Width +*, both with SOURCE CH2.
+ Check that Period reads about 41.7 µs. If not, stop: the audio is not running as intended.
+ To catch the worst case, press #key[INTENS/PERSIST] twice, choose PERSISTENCE > MANUAL and set it to infinite. Sweep all knobs and read the *widest* pulse.
+ Fill in the table on the last page. Press the BUTTON to go to the next signal, and test both MODE positions each time.

#table(columns: (auto, auto, 1fr),
  [Signal], [LED], [What you hear],
  [0 (after reset)], [off], [normal ÜBERSAW with knobs and CV: *the real-world load*],
  [1], [on], [one saw at 440 Hz],
  [2], [slow blink], [one saw at the PITCH knob],
  [3], [fast blink], [full supersaw at 440 Hz],
)

*Which MODE is float?* The position with the clearly wider pulse. It calculates a power function for each oscillator on every sample.

#table(columns: (auto, 1fr),
  [Widest pulse], [Meaning (rule of thumb)],
  [under 29 µs (70 %)], [Good. Room for extra features.],
  [29 to 37 µs (70 to 90 %)], [Works. Be careful with adding features.],
  [over 37 µs (90 %)], [Risk of crackles. The code needs optimizing first.],
)

The pulse leaves out some system work around the audio code, so the true load is a little higher.

#note[Afterwards][Flash the normal `build/uebersaw.bin` again. In the test firmware, gate_out_1 does not copy your gate.]

#pagebreak()
= 5. If something is wrong

#table(columns: (1fr, 1.7fr),
  [You see], [Try],
  [No signal at all], [Press RESET. Check the case power, the cable in OUT_L and the ground clip. Flash again.],
  [Voltages 10 times too high or low], [Probe switch and the PROBE setting differ. Set both to 10:1 and x10.],
  [Pitch about 185 Hz at noon], [Old firmware with swapped knobs and jacks.],
  [The picture runs or jumps], [Set the trigger level in the middle. With detuned saws, use #key[SINGLE].],
  [Hum or a thick, fuzzy line], [Check both ground clips. Unplug USB while measuring audio.],
  [Harsh or folded saw with MIX up], [Save a screenshot: it may be a mixer fault in the firmware.],
  [Browser finds no Daisy], [Repeat BOOT + RESET. Use a USB cable that carries data.],
)

*Save a screenshot:* insert a USB stick, press #key[RUN/STOP], then #key[SAVE/RECALL] > SCREENSHOTS > SAVE.

= 6. Results sheet

#grid(columns: (1fr, 1fr, 1fr), gutter: 6mm,
  [Date: #box(width: 1fr, repeat[.])], [Firmware commit: #box(width: 1fr, repeat[.])], [Module: #box(width: 1fr, repeat[.])])
#v(2mm)
#set table(inset: (x: 5pt, y: 4.4pt))

#table(columns: (auto, 1.5fr, 1fr, 1fr, auto),
  [Test], [Reading], [Expected], [Measured], [OK?],
  [1 First tone], [Frequency, knobs at noon], [262 Hz (230 to 300)], [], [],
  [], [Peak to peak], [about 4 V], [], [],
  [2 Clean saw], [Peak to peak], [about 2.7 V], [], [],
  [], [Slope: rising or falling], [either], [], [],
  [3 Range], [PITCH fully down], [32.7 Hz], [], [],
  [], [PITCH fully up], [2093 Hz], [], [],
  [4 CV jacks], [CV_5 / CV_6 / CV_7 / CV_8 change], [pitch / detune / mix / tone], [], [],
  [6 Spectrum], [Outer lines at noon pitch], [246 and 277 Hz], [], [],
  [], [Number of lines, MIX up / down], [7 (5 if merged) / 1], [], [],
  [7 Gates], [gate_out_1 low / high], [about 0 / 5 V], [], [],
)

== Test 5: 1V/Oct (PITCH tuned to 261.6 Hz at 0 V)
#table(columns: (auto, 1fr, 1fr, 1fr, 1fr),
  [Input], [Source measured (V)], [Expected (Hz)], [Measured (Hz)], [Error (cents)],
  [0 V], [], [261.63], [], [], [1 V], [], [523.25], [], [], [2 V], [], [1046.50], [], [],
  [3 V], [], [2093.00], [], [], [4 V], [], [4186.01], [], [],
)

== Test 8: CPU load (widest pulse on gate_out_1)
#table(columns: (1.4fr, 1fr, 1fr, 1fr, 1fr),
  [Signal], [MODE up (µs)], [MODE up (%)], [MODE down (µs)], [MODE down (%)],
  [0 Normal, knobs swept], [], [], [], [], [1 One saw, 440 Hz], [], [], [], [],
  [2 One saw, PITCH knob], [], [], [], [], [3 Supersaw, 440 Hz], [], [], [], [],
)
Period measured: #box(width: 28mm, repeat[.]) µs (expected 41.67) #h(6mm) Float is MODE: up / down

#v(1mm)
Notes: #box(width: 1fr, repeat[.]) \
#v(1mm) #box(width: 1fr, repeat[.]) \
#v(1mm) #box(width: 1fr, repeat[.])

#v(1fr)
#text(7.5pt, fill: gnd)[Sources: R&S RTC1000 User Manual v08 (scope keys and menus); Electrosmith patch.Init() databrief and schematic
(panel, wiring); Patch SM datasheet v1.0.5 (gate levels); libDaisy issue 575 (output inversion and level). Simulated signals come from
the ÜBERSAW engine itself.]
