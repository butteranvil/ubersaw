// Build with: mise run manuals
#import "common.typ": *
#show: manual.with(
  title: "ÜBERSAW: testing the finished module",
  footer: [ÜBERSAW test manual · finished module, control board rev 0.5 · R&S RTC1002],
)

#block[
  #text(21pt, weight: "bold")[ÜBERSAW] #h(4pt) #text(14pt, fill: gold)[Testing the finished module]


  For the 12 HP module with its own control board and panel. First test the firmware on the patch.Init(), with
  `prototype.pdf`: this manual only checks what is new, which is the soldering, the wiring and the stereo output.
  Work from top to bottom and stop at the first check that fails. Write results on the last page.
]

= 1. Without power

Build the module as the assembly steps in the board's design document say, but leave the *Patch SM unplugged* and the power
cable off. Turn all knobs to the middle. You need a multimeter with thin probe tips.

// Board from the back, in mm. Positions come from hardware/ubersaw-control.kicad_pcb.
#let m = 0.98mm
#let red = rgb("#c0392b")
#let blue = rgb("#1a5fa0")
#let X(x) = (59.7 - x) * m // seen from the back
#let pin(x, y, name, color: none) = {
  place(dx: X(x) - 1.05 * m, dy: (y - 1.05) * m, circle(radius: 1.05 * m, fill: if color == none { rgb("#c9c2ad") } else { color }, stroke: 0.3pt + gnd))
}
#let sock(x, y, w, h) = place(dx: X(x), dy: y * m, rect(width: w * m, height: h * m, fill: rgb("#2b2b2b"), radius: 0.5pt))
#let tag(x, y, body, color: ink) = place(dx: x * m, dy: y * m, text(7pt, fill: color, weight: "bold", body))

#let amber = rgb("#b9770e")
#let hot = (A1: blue, A5: red, A6: amber, A10: amber, A4: black, A7: black,
  A2: ch2, A3: ch2, D9: ch2, D8: ch2, C6: ch2, C7: ch2, C1: rgb("#7d3c98"))

#let board = box(width: 59.7 * m, height: 109.1 * m)[#set align(left)
  #place(rect(width: 59.7 * m, height: 109.1 * m, fill: rgb("#eef0e4"), stroke: 0.7pt + gnd, radius: 1pt))
  #sock(50.5, 1.4, 21.1, 9.2)
  #for (i, x) in (45.03, 42.49, 39.95, 37.41, 34.87).enumerate() {
    let c = if i == 0 { blue } else if i == 4 { red } else { none }
    pin(x, 7.32, "", color: c); pin(x, 4.78, "", color: c)
  }
  #tag(8, 11.3, color: blue)[-12 V, pin 1]
  #tag(23.2, 11.3, color: red)[+12 V]
  #sock(14.5, 29.8, 5.9, 13.7) #sock(42.5, 29.8, 5.9, 13.7)
  #sock(19.35, 88.6, 13.6, 6.1) #sock(45.35, 88.6, 13.6, 6.1)
  #for (i, y) in (31.57, 34.11, 36.65, 39.19, 41.73).enumerate() {
    for (n, x) in (("A" + str(i + 1), 10.28), ("A" + str(10 - i), 12.82), ("D" + str(i + 1), 38.28), ("D" + str(10 - i), 40.82)) {
      pin(x, y, n, color: hot.at(n, default: none))
    }
  }
  #for i in range(5) {
    for (n, x, y) in (("B" + str(i + 1), 7.47 + 2.54 * i, 92.92), ("B" + str(10 - i), 7.47 + 2.54 * i, 90.38),
      ("C" + str(i + 1), 33.47 + 2.54 * i, 92.92), ("C" + str(10 - i), 33.47 + 2.54 * i, 90.38)) {
      pin(x, y, n, color: hot.at(n, default: none))
    }
  }
  #tag(19, 26)[D] #tag(47, 26)[A] #tag(20, 84.6)[C] #tag(46, 84.6)[B]
  #place(dx: 0mm, dy: 60 * m, box(width: 59.7 * m, align(center, text(8pt, fill: gnd)[Back of the board, top up, \ Patch SM unplugged])))
]

#grid(columns: (auto, 1fr), gutter: 7mm,
  board,
  [
    *Ground* is any pin A4 or A7, or the sleeve of a jack.

    #table(columns: (auto, 1.5fr, auto),
      [Measure to ground], [Expect], [OK?],
      [A1, A5, A6, A10], [no short: not near 0 Ω], [],
      [C7, WIDTH in the middle], [a few kΩ. Zero: C7 touches the metal case of a trimmer], [],
      [C1 (LED)], [not zero, in either direction], [],
      [A4 to A7], [0 Ω], [],
    )

    Then turn each knob. At the *left* stop its pin must read almost 0 Ω, at the *right* stop 2 to 5 kΩ. The values in
    between do not rise evenly: that is normal.

    #table(columns: (auto, auto, 1fr, 1fr),
      [Knob], [Pin], [Left], [Right],
      [PITCH], [A2], [], [], [DETUNE], [A3], [], [],
      [MIX], [D9], [], [], [TONE], [D8], [], [],
      [FINE], [C6], [], [], [WIDTH], [C7], [], [],
    )
    The other way round: that knob works backwards. Write it down, it is a small change in the firmware.
  ],
)

#note[Short or wrong value?][Look for solder bridges at the sockets first, mainly near TONE and WIDTH: their metal cases stand
about 0.9 mm from the solder joints.]

// The four sockets enlarged, same view as the board drawing.
#let big(title, rows) = stack(spacing: 2.5mm,
  text(9pt, weight: "bold", title),
  box(fill: rgb("#2b2b2b"), radius: 1.5pt, inset: 1.2mm, grid(columns: rows.at(0).len(), gutter: 1mm,
    ..rows.flatten().map(n => box(width: 6.4mm, height: 6.4mm, fill: hot.at(n, default: rgb("#c9c2ad")), radius: 3.2mm,
      align(center + horizon, text(6.6pt, weight: "bold", fill: if n in hot { white } else { ink }, n)))))))

#block(breakable: false)[
  *The four sockets, enlarged.* Same view: back of the board, top up.
  #v(1mm)
  #grid(columns: (auto, auto, auto, auto, 1fr), column-gutter: 7mm, align: top,
    big("D", (("D6", "D5"), ("D7", "D4"), ("D8", "D3"), ("D9", "D2"), ("D10", "D1")).rev()),
    big("A", (("A10", "A1"), ("A9", "A2"), ("A8", "A3"), ("A7", "A4"), ("A6", "A5"))),
    big("C", (("C6", "C7", "C8", "C9", "C10"), ("C5", "C4", "C3", "C2", "C1"))),
    big("B", (("B6", "B7", "B8", "B9", "B10"), ("B5", "B4", "B3", "B2", "B1"))),
    [],
  )
  #v(1mm)
  #let dot(c) = box(circle(radius: 1.3mm, fill: c), baseline: 15%)
  #text(8.5pt)[#dot(blue) -12 V #h(3mm) #dot(red) +12 V #h(3mm) #dot(black) ground #h(3mm) #dot(amber) 5 V (A6) and 3.3 V (A10), made by the Patch SM #h(3mm)
  #dot(ch2) knobs #h(3mm) #dot(rgb("#7d3c98")) LED]
]

#pagebreak()
= 2. First power, still without the Patch SM

This protects the most expensive part. Use a meter set to DC volts, and touch one pin at a time.

+ Case off. Plug in the power cable: the red stripe (#sym.minus;12 V) goes to *pin 1*, the side marked "-12V" on the board.
+ Lay the module beside the case on something that does not conduct. Switch on.
+ Measure against ground: *A1 = -12 V*, *A5 = +12 V*, both within about 0.5 V. *A6 and A10 = 0 V*: the Patch SM makes those.
+ Switch off. Wait until A5 reads below 0.5 V.

#note[A1 and A5 swapped?][Do not plug in the Patch SM. The cable or the connector is turned around.]

= 3. Fit the Patch SM and flash it

+ Case off. Plug the Patch SM into the four sockets, in the outline that says "INSTALL ON THIS SIDE". All pins must go in straight.
+ Build the firmware for this board: `mise run build-board`. The file is `build-board/uebersaw.bin`.
+ Switch on and connect USB, with the module still out of the case. On the Patch SM: hold BOOT, press and release RESET, release BOOT.
+ Open #link("https://flash.daisy.audio")[flash.daisy.audio] in Chrome, connect, choose the file, and program it. Press RESET.
#expect[the LED gives a *steady, soft glow*: the firmware is running.]
#note[Use the right file.][With the patch.Init() firmware (`build/`) most knobs do nothing here. A Patch SM that comes from the
prototype still has that one, so flash it again.]

= 4. Hook it up

#let s = 0.88mm // one panel millimeter
#let px(x) = x * s
#let py(y) = (128.5 - y) * s
#let hole(x, y, r, body) = place(dx: px(x) - r * s, dy: py(y) - r * s, body)
#let jack(x, y, hot: none) = {
  hole(x, y, 4, circle(radius: 4 * s, fill: rgb("#c9c9c9"), stroke: if hot != none { 1.8pt + hot } else { 0.4pt + black }))
  hole(x, y, 1.8, circle(radius: 1.8 * s, fill: black))
}
#let knob(x, y, r, name) = {
  hole(x, y, r, circle(radius: r * s, fill: rgb("#3a3a3a"), stroke: 0.4pt + rgb("#888")))
  place(dx: px(x) - 0.5pt, dy: py(y + r - 0.5), rect(width: 1pt, height: (r - 1) * s * 0.7, fill: white))
  place(dx: px(x) - 12 * s, dy: py(y) + 0.3mm, box(width: 24 * s, align(center, text(5pt, fill: rgb("#f3c64b"), weight: "bold", name))))
}
#let wire(c, ..pts) = place(curve(stroke: (paint: c, thickness: 1.3pt, join: "round"), curve.move(pts.pos().first()), ..pts.pos().slice(1).map(p => curve.line(p))))
#let lab(y, body, color: ink) = place(dx: 63 * s, dy: py(y) - 1.2mm, text(7.5pt, fill: color, weight: "bold", body))

#grid(columns: (88mm, 1fr), gutter: 5mm,
  box(width: 88mm, height: 128.5 * s)[#set align(left)
    #box(width: 60.6 * s, height: 128.5 * s, clip: true, place(dx: -13.3 * s, dy: -1.2 * s, image("../../panel/build-bare/preview.png", width: 87.1 * s)))
    #place(top + left, box(width: 88mm, height: 128.5 * s)[
      #knob(14, 107, 9.5, "PITCH") #knob(37.2, 97, 6, "FINE") #knob(22.8, 68.7, 12, "DETUNE")
      #knob(13.4, 38.4, 9.5, "MIX") #knob(37.4, 35.6, 4, "TONE") #knob(30.2, 18.3, 4, "WIDTH")
      #hole(12, 16, 2.6, circle(radius: 2.6 * s, fill: rgb("#bbb"))) #place(dx: px(12) - 0.8mm, dy: py(21), rect(width: 1.6mm, height: 4 * s, fill: rgb("#eee"), radius: 0.8mm))
      #hole(53.3, 97, 1.5, circle(radius: 1.5 * s, fill: rgb("#5fd35f")))
      #for y in (110, 84, 70, 56, 42) { jack(53.3, y) }
      #jack(53.3, 28, hot: ch1) #jack(53.3, 15, hot: ch2)
      #lab(110)[V/OCT] #lab(97)[LED] #lab(84)[GATE] #lab(70)[DETUNE] #lab(56)[MIX] #lab(42)[TONE]
      #lab(28, color: ch1)[OUT L → CH1] #lab(15, color: ch2)[OUT R → CH2]
    ])
  ],
  [
    + Set up both probes as in `prototype.pdf`, chapter 1: 10:1 on the probe, x10 in the scope, and DC.
    + Patch cable in *OUT L*: probe 1 on the tip, its ground clip on the sleeve.
    + The same from *OUT R* with probe 2.
    + Leave the other jacks empty. All knobs to noon, WIDTH fully down, toggle up.

    #wiretap([OUT L], [OUT R])

    *Toggle:* up is authentic, down is float.

    *Safety:* turn your speakers down. Ground clips go only on a jack's sleeve: the scope's grounds are joined to mains earth.

    *No button here.* A rising edge on GATE restarts the phases.

    *Good to know:* OUT L and OUT R are separate signals. Do not join them with a passive cable or connect them to another output.
  ],
)

#pagebreak()
= 5. Tests

== Test 1: First tone
#grid(columns: (1fr, 82mm), gutter: 6mm,
  [
    + 1 ms/div, 2 V/div on both channels. Read Frequency and Peak Peak on CH1, then on CH2.
    #expect[about *262 Hz* (200 to 300), and the height slowly changes between about 2.7 and 5 Vpp. With WIDTH down,
    *both channels show the same picture*.]
    Only one channel works: check that jack and socket pin B2 (left) or B1 (right).
  ],
  screen("figures/noon.csv", y: (-0.8888, 0.8888), xlab: [Simulated: the sound of OUT L at noon, 1 ms/div, 2 V/div]),
)

== Test 2: PITCH and FINE
+ DETUNE and MIX fully down, FINE in the middle. Turn PITCH from end to end and read Frequency at both ends.
#expect[about *32.7 Hz* and *2093 Hz*, without jumps. Both ends up to 3 semitones lower or higher is normal: the inputs are not calibrated.]
2. Set PITCH to about 262 Hz. Turn FINE fully left, then fully right.
#expect[one semitone down and one up: from 262 Hz to about *247* and *277 Hz*. FINE in the middle gives the pitch of PITCH alone.]

== Test 3: The other knobs and the toggle
+ MIX up, then DETUNE from low to high: slow beating first, then a wide supersaw.
+ TONE from low to high: the bass gets thinner.
+ Flip the toggle: the same pitch and about the same level, a slightly different character. A click while flipping is normal.
#expect[every knob works clockwise, over its whole range, without crackles.]

== Test 4: Stereo
#grid(columns: (1fr, 82mm), gutter: 6mm,
  [
    + DETUNE and MIX at noon. Turn WIDTH fully up.
    #expect[the two channels now *differ*, with the same pitch and about the same level.]
    2. Turn MIX fully down.
    #expect[both channels are the same again: only the middle saw is left.]
    3. Listen on two speakers: WIDTH goes from the middle to wide, and does not get louder.
  ],
  screen("figures/stereo.csv", y: (-0.8888, 0.8888), color: ch1, more: ((2, ch2, -0.42),), xlab: [Simulated: WIDTH fully up. OUT L above, OUT R below]),
)

== Test 5: CV jacks
+ All knobs at noon. Patch a slow LFO (about 1 Hz) into one jack at a time.
#expect[V/OCT moves the pitch, DETUNE the beating, MIX thin to thick, TONE the bass. *Nothing else moves*, and without a cable
nothing wobbles.]

== Test 6: 1V/Oct
+ DETUNE, MIX and TONE fully down. Put *0 V* into V/OCT and set PITCH and FINE to 261.6 Hz. Then leave them alone.
+ Measure your source with a multimeter at each step, and fill in the table on the last page.
#expect[the frequency doubles for each volt. A steady error per volt belongs to this one module: keep the numbers, the firmware needs
them for calibration, which it does not have yet.]

== Test 7: GATE and LED
+ Patch a gate into GATE. The LED goes from soft to bright with each gate, and the shape on the scope jumps at each rising edge.
+ Use the shortest trigger you have. The LED still blinks.
+ Repeat with *0 V from your source in V/OCT* and a single saw (DETUNE and MIX down). Watch Frequency while the gate goes on and off.
#expect[the pitch does *not* move with the LED. The LED track runs near V/OCT on the board, so this is worth a careful look.]

#pagebreak()
== Test 8: In the case
+ Case off. Mount the module, with USB disconnected, and close the case. Switch on.
+ Single saw near 262 Hz. Watch Frequency for one minute: note the lowest and highest value, and compare with test 10 of the prototype.
+ Let it play for 30 minutes, with your other modules running. Read Frequency again and listen for hum or whine.
+ Switch off and on five times.
#expect[as steady as the prototype or better, no hum, and it starts by itself every time.]

#note[CPU load:][There is no test for it here, because this board has no gate output. Test 13 on the prototype already measured the same code.]

= 6. If something is wrong

#table(columns: (1fr, 1.7fr),
  [You see], [Try],
  [LED stays dark], [Press RESET and flash again. Then check the direction of the LED and socket pin C1.],
  [LED glows, no sound], [Check the cable, the jack and socket pins B1 and B2.],
  [Most knobs do nothing], [Wrong firmware: flash `build-board/uebersaw.bin`.],
  [One knob does nothing or jumps], [Solder joints of that pot, and its socket pin in chapter 1.],
  [One knob works backwards], [Note which one. It is a small change in the firmware.],
  [One CV jack does nothing], [Solder joints of that jack, and its pin: V/OCT C5, DETUNE C4, MIX C3, TONE C2, GATE B10.],
  [Toggle does nothing], [Its solder joints and socket pin B8.],
  [Pitch moves when you touch a pot], [The pot's housing is not grounded: solder both side lugs.],
)

#pagebreak()
= 7. Results sheet

#grid(columns: (1fr, 1fr, 1fr), gutter: 6mm,
  [Date: #box(width: 1fr, repeat[.])], [Firmware commit: #box(width: 1fr, repeat[.])], [Module no.: #box(width: 1fr, repeat[.])])
#v(2mm)
#set table(inset: (x: 5pt, y: 4.4pt))

#table(columns: (auto, 1.5fr, 1.1fr, 1fr, auto),
  [Test], [Reading], [Expected], [Measured], [OK?],
  [Power], [A1 / A5 without Patch SM], [-12 V / +12 V], [], [],
  [Flash], [LED after RESET], [steady soft glow], [], [],
  [1 First tone], [Frequency, knobs at noon], [262 Hz (200 to 300)], [], [],
  [], [OUT L and OUT R, WIDTH down], [the same], [], [],
  [2 Pitch], [PITCH fully down / up], [32.7 / 2093 Hz, ±3 semitones], [], [],
  [], [FINE left / right, from 262 Hz], [247 / 277 Hz], [], [],
  [3 Knobs], [DETUNE, MIX, TONE, toggle], [all work, clockwise], [], [],
  [4 Stereo], [WIDTH up: channels], [different, same level], [], [],
  [5 CV jacks], [V/OCT, DETUNE, MIX, TONE], [each moves only its own], [], [],
  [7 Gate], [LED and phase restart], [both on each gate], [], [],
  [], [Pitch change with the LED], [none], [], [],
  [8 In the case], [Lowest / highest in one minute], [as the prototype or better], [], [],
  [], [Frequency after 30 minutes], [as at the start], [], [],
  [], [Starts by itself], [5 of 5], [], [],
)

== Test 6: 1V/Oct (tuned to 261.6 Hz at 0 V)
#table(columns: (auto, 1fr, 1fr, 1fr, 1fr),
  [Input], [Source measured (V)], [Expected (Hz)], [Measured (Hz)], [Error (cents)],
  [-1 V], [], [130.81], [], [], [0 V], [], [261.63], [], [], [1 V], [], [523.25], [], [],
  [2 V], [], [1046.50], [], [], [3 V], [], [2093.00], [], [], [4 V], [], [4186.01], [], [],
)
Error in cents = 1200 × $log_2$(measured ÷ expected)

#v(1mm)
Notes: #box(width: 1fr, repeat[.]) \
#v(1mm) #box(width: 1fr, repeat[.])

#v(1fr)
#text(7.5pt, fill: gnd)[Sources: `hardware/ubersaw-control.kicad_pcb` (pin positions and wiring), the control board design document, and the firmware in `src/`.
Simulated signals come from the ÜBERSAW engine itself. Voltages marked "about" follow from libDaisy issue 575.]
