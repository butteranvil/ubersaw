# ÜBERSAW BOM

For one module, 12 HP. References as in `hardware/ubersaw-control.kicad_sch`.

## Boards

| Count | Part | File | Order |
|---|---|---|---|
| 1 | Control board, 59.6 x 109 mm | `hardware/fab/UBERSAW-control-jlcpcb.zip`, settings in `hardware/fab/order.txt` | [JLCPCB](https://cart.jlcpcb.com/quote) |
| 1 | Bare panel, 60.6 x 128.5 mm | `panel/build-bare/UBERSAW-BARE-jlcpcb.zip`, settings in `panel/build-bare/order.txt` | [JLCPCB](https://cart.jlcpcb.com/quote) |

## Electronics

| Count | Reference | Part | Maker's number | Shop number | Order |
|---|---|---|---|---|---|
| 1 | U1 | Daisy Patch SM | Patch SM | - | [Electrosmith](https://electro-smith.com/products/patch-sm) |
| 4 | U1 | Socket 2x5, 2.54 mm, 8.5 mm high (1) | Sullins PPTC052LFBN-RC | S6105-ND | [DigiKey](https://www.digikey.com/en/products/detail/sullins-connector-solutions/PPTC052LFBN-RC/807243) |
| 4 | RV1, RV2, RV3, RV5 | Pot B10K, 9 mm, T18 shaft | RV9312NO-KQ15A6.0-B10K-060 | A-5622 | [Tayda](https://www.taydaelectronics.com/tayda-10k-ohm-linear-taper-potentiometer-spline-shaft-pcb-mount-9mm.html) |
| 2 | RV4, RV6 | Tall trimmer B10K, no detent | Alpha RV09AF-40-25K-B10K | Group_Alpha_TTP | [Thonk](https://www.thonk.co.uk/shop/alpha-tall-trimmers/) |
| 7 | J1-J7 | Jack 3.5 mm, mono | PJ398SM (WQP518MA) | Group_Thonkiconn | [Thonk](https://www.thonk.co.uk/shop/thonkiconn/) |
| 1 | J8 | Box header 2x5, 2.54 mm | BHD10PHZT | A-2939 | [Tayda](https://www.taydaelectronics.com/10-pin-box-header-connector-2-54mm.html) |
| 1 | SW1 | Toggle SPDT on-on | Dailywell 2MS1T1B1M2QES | A-6087 | [Tayda](https://www.taydaelectronics.com/sub-mini-toggle-switch-2m-series-spdt-on-on-pcb-pins.html) |
| 4 | C1-C4 | Ceramic capacitor 100 nF, 5 mm pin spacing, at most 6 mm wide, 3 mm thick and 8 mm high | any | - | any shop |
| 1 | D1 | LED 3 mm, green | - | A-262 | [Tayda](https://www.taydaelectronics.com/led-3mm-green.html) |

(1) Height not yet checked against a real Patch SM, whose pins are 9.3 mm in its data sheet.

## Knobs

| Count | For | Part | Shop number | Order |
|---|---|---|---|---|
| 1 | DETUNE | Erica style knob, Medium Black, 24 mm | Group_Erica_Knobs | [Thonk](https://www.thonk.co.uk/shop/erica-knobs-6-35mm-shaft/) |
| 2 | PITCH, MIX | Erica style knob, Small Black, 19 mm | Group_Erica_Knobs | [Thonk](https://www.thonk.co.uk/shop/erica-knobs-6-35mm-shaft/) |
| 3 | DETUNE, PITCH, MIX | Brass adapter 6 to 6.35 mm, bag of 20 | Knob_Brass_Adaptors_x20 | [Thonk](https://www.thonk.co.uk/shop/brass-pot-adapters-x20/) |
| 1 | FINE | Davies 1900h clone, T18, Black, 12 mm | Group_Davies_1900h_T18 | [Thonk](https://www.thonk.co.uk/shop/1900h-t18/) |
| 2 | TONE, WIDTH | Tall Trimmer Dotter, Black, 7.9 mm | Group_Tall_Trimmer_Dotter | [Thonk](https://www.thonk.co.uk/shop/tall-trimmer-dotters/) |

## Mounting

| Count | Part | Shop number | Order |
|---|---|---|---|
| 4 | Nut M7 x 0.75 with washer, for PITCH, FINE, DETUNE and MIX | comes with the pot, check | - |
| 2 | Nut 10-48 with lock washer, for the toggle | comes with the toggle, check | - |
| 7 | Nut for the jacks, bag of 50 | Group_Thonkiconn | [Thonk](https://www.thonk.co.uk/shop/thonkiconn/) |
| 4 | Screw M3 x 6 mm, bag of 100 | Group_Case_Screws_x50 | [Thonk](https://www.thonk.co.uk/shop/rack-screws/) |
| 1 | Power cable, 10 to 16 pins | Group_Euro_PowerCable | [Thonk](https://www.thonk.co.uk/shop/eurorack-power-cables/) |

Thonk's `Group_` numbers cover a whole page: choose the version named under Part.
