# vise-selfcentering

A configurable, 3D-printable self-centering vise in OpenSCAD. Both jaws move
in or out together on one drive screw, so the work always stays centered.

It is great for holding small circuit boards, microcontrollers and power
connectors while soldering, and being plastic it won't short anything out.

![Assembled vise](images/assembly.png)

## Renders

| | |
|---|---|
| ![Exploded view](images/exploded.png) | ![Print layout](images/print-layout.png) |
| Exploded view (`part = "assembly"`, `explode = 30`) | Print layout (`part = "layout"`) |
| ![Knob on both ends](images/double-knob.png) | ![Knob on both ends, exploded](images/double-knob-exploded.png) |
| Knob on both ends (`doubleKnob = true`) | Knob on both ends, exploded |
| ![Drive screw halves](images/screw.png) | ![Wire jaws](images/wire-jaws.png) |
| Drive screw, printed as two flat halves (`part = "screw"`) | Wire jaw add-ons (`part = "wirejaws"`) |

## Requirements

- [OpenSCAD](https://openscad.org/)
- [BOSL2](https://github.com/BelfrySCAD/BOSL2) (for the acme threads)

## Usage

Open `vise-selfcentering.scad`, set `part`, render and export.

| `part` | Output |
|---|---|
| `"layout"` | All parts laid out for printing (default) |
| `"assembly"` | Preview of the assembled vise (set `explode`, e.g. 30, for an exploded view) |
| `"body"` | Vise body with the dovetail slot |
| `"nut_left"`, `"nut_right"` | The two jaws (left-hand and right-hand thread) |
| `"endcap_knob"` | End cap on the knob side (through hole) |
| `"endcap_back"` | End cap on the far side (blind hole, or through hole with `doubleKnob`) |
| `"screw"` | Both halves of the drive screw |
| `"knob"` | Push-on knob (print two with `doubleKnob`) |
| `"wirejaws"` | Optional add-on jaws for holding wires |

Set `wirejaws = true` to add the wire jaws to the `"layout"` plate.

Set `doubleKnob = true` to put a knob on both ends of the screw. The far end
cap then gets a through hole and the screw a second hex drive.

The main settings are `length` (jaw travel), `width`, the screw `dia`,
`pitch` and `starts`, and the dovetail wedge sizes `wHeight`, `wW1` and `wW2`,
which also set the overall height.

## Design

- **Drive screw:** the overlap of a left-hand and a right-hand acme thread.
  One jaw has a left-hand thread and the other a right-hand thread, so turning
  the screw moves them in opposite directions.
- **Printed flat:** the screw prints in two halves, flat side down, which is
  much stronger than a screw printed vertically. No glue is needed: hold the
  halves together while you thread the jaws on. The end caps and jaws keep it
  together.
- **Dovetail slide:** the jaws ride in a dovetail slot in the body.
- **Assembly:** the end caps fasten to the body with 4 or 6 M3x25 screws. The
  tapered knob pushes onto the hex end of the screw.

## License

GNU GPL v3, see [LICENSE](LICENSE).
