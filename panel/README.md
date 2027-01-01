# ÜBERSAW panel

A bare faceplate for the control board, 12 HP, made of circuit board: all the holes, no drawing and
no text. It is open hardware ([CERN-OHL-S-2.0](../hardware/LICENSE)), so add your own design to it.

![Bare panel](build-bare/preview.png)

`build-bare/UBERSAW-BARE-jlcpcb.zip` is ready to order, with the settings in `build-bare/order.txt`.
Before ordering, print `build-bare/print.pdf` at 100 % and lay the real parts on it. Parts and knobs
are in the [BOM](../docs/bom.md).

## Changing it

You need `rackface` 0.7.1 or newer and KiCad 10. In the root of this repo:

```fish
rackface -C panel export --bare
```

This writes everything to `panel/build-bare/`. The holes are in `panel.toml`. All 15 match
`hardware/ubersaw-control.kicad_pcb`, rev 0.5: move a part only together with the board.

Without `rackface`, open `build-bare/UBERSAW-BARE.kicad_pcb` in KiCad.
