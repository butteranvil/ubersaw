// Shared look of the two test manuals, prototype.typ and module.typ.
// Figure data: figures/generate.cpp
#let gold = rgb("#a87900")
#let ink = rgb("#1d1d1b")
#let ch1 = rgb("#c98a00")
#let ch2 = rgb("#1f7a4d")
#let gnd = rgb("#555555")
#let pale = rgb("#f6f1e4")

#let manual(title: "", footer: "", body) = {
  set document(title: title, author: "Butter Anvil")
  set page(
    paper: "a4",
    margin: (x: 17mm, top: 16mm, bottom: 16mm),
    footer: context [
      #set text(7.5pt, fill: gnd)
      #footer #h(1fr) #counter(page).display("1 / 1", both: true)
    ],
  )
  set text(font: ("Helvetica Neue", "Arial"), size: 9.3pt, fill: ink, lang: "en")
  set par(leading: 0.58em, spacing: 0.85em)
  set enum(spacing: 0.62em, indent: 0pt)
  set list(spacing: 0.55em)
  show heading.where(level: 1): it => block(above: 1.3em, below: 0.7em)[
    #text(13pt, weight: "bold", fill: gold, it.body)
    #v(-0.6em) #line(length: 100%, stroke: 0.5pt + gold)
  ]
  show heading.where(level: 2): it => block(above: 1.1em, below: 0.55em, text(10.3pt, weight: "bold", it.body))
  show link: set text(fill: rgb("#1a5fa0"))
  set table(stroke: 0.4pt + rgb("#bdb6a4"), inset: (x: 5pt, y: 4pt), fill: (_, y) => if y == 0 { pale })
  show table.cell.where(y: 0): strong
  body
}

#let key(k) = box(fill: rgb("#ececec"), stroke: 0.4pt + rgb("#999"), radius: 1.5pt, inset: (x: 2.5pt), outset: (y: 2pt), text(0.86em, weight: "medium", k))
#let note(title, body) = block(width: 100%, fill: pale, stroke: (left: 2pt + gold), inset: 7pt, breakable: false)[*#title* #body]
#let expect(body) = block(above: 0.7em, below: 0.9em, breakable: false)[#text(fill: ch2, weight: "bold")[Expect:] #body]

// Option for both manuals: a patch cable straight into the scope.
#let wiretap(out1, out2) = note[No probes needed with jack to BNC adapters][(such as the
#link("https://www.threetom.com/product/wiretap-v002-eurorack-to-test-equipment-adapter/")[WireTap]). Put one on each BNC
input and patch #out1 to CH1 and #out2 to CH2. Set PROBE to *x1* instead of x10, and skip the probe switch, PROBE ADJUST and ground clips.
Check each adapter once with a multimeter: tip to BNC center and sleeve to BNC ring, both close to 0 Ω. A second jack on the
adapter can feed your mixer, so you can listen too. Never plug a second output into it.]

// Plot of a CSV with time and signal, drawn as a scope screen. `more` adds traces: (column, color, shift).
#let screen(file, x: (0, 12), y: (-1, 1), xdiv: 12, ydiv: 8, w: 82mm, h: 38mm, color: ch1, xlab: none, labels: (), more: ()) = {
  let rows = csv(file).map(r => r.map(float))
  let px(v) = (v - x.at(0)) / (x.at(1) - x.at(0)) * w
  let py(v) = h - (v - y.at(0)) / (y.at(1) - y.at(0)) * h
  let seen = rows.filter(r => r.at(0) >= x.at(0) and r.at(0) <= x.at(1))
  block(breakable: false)[
    #box(width: w, height: h, fill: rgb("#14181a"), clip: true)[
      #for i in range(1, xdiv) { place(line(start: (i / xdiv * w, 0mm), end: (i / xdiv * w, h), stroke: 0.25pt + rgb("#47504f"))) }
      #for i in range(1, ydiv) { place(line(start: (0mm, i / ydiv * h), end: (w, i / ydiv * h), stroke: 0.25pt + rgb("#47504f"))) }
      #for (column, paint, shift) in ((1, color, 0),) + more {
        let pts = seen.map(r => (px(r.at(0)), py(r.at(column) + shift)))
        place(curve(stroke: (paint: paint.lighten(35%), thickness: 0.9pt, join: "round"), curve.move(pts.first()), ..pts.slice(1).map(p => curve.line(p))))
      }
      #for l in labels { place(dx: px(l.at(0)) - 8mm, dy: 1mm + l.at(2) * 1mm, box(width: 16mm, align(center, text(6.5pt, fill: white, l.at(1))))) }
    ]
    #if xlab != none { v(-0.5em); text(7.5pt, fill: gnd, xlab) }
  ]
}
