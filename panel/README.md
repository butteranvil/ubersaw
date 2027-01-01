# ÜBERSAW panel

The faceplate, 12 HP, made of circuit board: black with bare gold. Seven saws leave PITCH as one,
are pulled apart round DETUNE and meet again in MIX.

![Design](design.png)

Parts and knobs are in the [BOM](../docs/bom.md).

## Licence, and the plain panel

This drawing and the Butter Anvil name and logo are ours: [all rights reserved](LICENSE). To build
your own module, use the plain panel in [`plain/`](plain). It has the same holes and no drawing, and
it is open hardware ([CERN-OHL-S-2.0](../hardware/LICENSE)). `plain/UBERSAW-PLAIN-jlcpcb.zip` is
ready to order, with the settings in `plain/order.txt`.

If a part moves, change `plain/panel.toml` too. After a new `rackface -C panel/plain export`, take
the text `JLCJLCJLCJLC` off the board as described below, and copy the results from `plain/build/`.

## Making the files

You need `rackface` 0.6.0 or newer, for the artwork on the back, and KiCad 10.
In the root of this repo:

```fish
rackface -C panel build    # board, pictures and a print at real size
rackface -C panel export   # the same, plus the zip and settings for JLCPCB
```

Everything lands in `panel/build/`. `preview.png` and `preview-back.png` show the real board, only
with KiCad's colours. `design.png` shows the real knobs; `rackface` does not make that one.

## Changing it

- **Holes:** `panel.toml`, in mm from the lower left corner, seen from the front. All 15 match
  `hardware/ubersaw-control.kicad_pcb` at commit 8279697.
- **Drawing:** `art/`, drawn by `ubersaw()` in `house-style/kit/free.py` of the `euro-panels` repo,
  together with `design.png`. If a part moves, change it there and copy the result, or the lines no
  longer meet the knobs.

Before ordering, print `build/print.pdf` at 100 % and lay the real parts on it.

**Before uploading:** JLCPCB stopped printing order numbers in May 2026 and asks not to put
`JLCJLCJLCJLC` on the board. `rackface` 0.6.0 still adds that text to the back and to `order.txt`.
Delete it from `build/UBERSAW.kicad_pcb` after every export and make the Gerber files again.
