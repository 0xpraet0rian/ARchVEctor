<h1 align="center">ARchVEctor (ARVE)</h1>

<p align="center">
  <b>A free vector editor for archaeological plates.</b><br>
  Draw, trace and lay out the plates of a site report: plans, profiles, finds and their scales,<br>
  in one light native program for Windows, macOS and Linux.
</p>

<p align="center">
  <a href="https://github.com/0xpraet0rian/ARchVEctor/releases/latest"><b>Download</b></a> &middot;
  <a href="https://arve.afrapp.uk">Website</a> &middot;
  <a href="docs/HELP.md">User help</a> &middot;
  <a href="CONTRIBUTING.md">Contribute</a>
</p>

<p align="center">
  <sub>Alpha software: expect bugs and keep backups of work that matters.</sub>
</p>

<!-- screenshot: the main window with a finished plate, the ArVE docker open on the right and the Archaeology plates palette at the bottom -->

## Contents

- [What ARVE is](#what-arve-is)
- [Who it is for](#who-it-is-for)
- [Key features](#key-features)
- [Download](#download)
- [Quick start](#quick-start)
- [Build from source](#build-from-source)
- [File formats](#file-formats)
- [Keyboard shortcuts](#keyboard-shortcuts)
- [Macros](#macros)
- [License](#license)
- [Credits and attribution](#credits-and-attribution)
- [Clean-room statement](#clean-room-statement)

## What ARVE is

ARchVEctor, ARVE for short, is a vector illustration and page layout
editor written in Rust, with an interface made for archaeologists who
prepare plates for publication. It is a fork of
[TraceDraw](https://github.com/tracedraw/tracedraw), an open-source vector
editor, with defaults, ready-made resources, shortcuts and macros added for
archaeological drawing work.

Inside the program and the source code the TraceDraw name stays: the
crates, the binary and the `.tdraw` format are still called `tracedraw`.
That is deliberate, so that work can keep flowing between the two projects.

## Who it is for

People who make the drawings of an excavation report: site plans, pit and
profile sections, find drawings, object plates and their frames, legends,
north arrows and graphic scales. You do not need to know TraceDraw first;
the [user help](docs/HELP.md) starts from zero.

## Key features

What ARVE adds on top of the TraceDraw editor:

- **ArVE docker:** six ready-made resources for plates, placed with one
  click: a first page for the report, a soil legend, a north arrow, ground
  scales, an object scale and axis points.
- **Archaeology plates palette**, in a bar at the bottom of the window on
  a new install, next to the default CMYK palette on the right.
- **Selection that reaches everything on a crowded plate:** Ctrl+click
  digs through stacked objects, and a locked object that you click is shown
  in the Objects docker.
- **Owner's shortcuts** for the tools used most on plates (Bezier, Crop,
  parallel dimension, Center to Page, Close) and for four macros.
- **Built-in macros:** a Match Vectors window that scales, rotates and moves
  objects so that one line lies on another, and a set of drawing and image
  tools (`Corel_Tools`).
- **Native `.arve` drawings**, which TraceDraw can read as `.tdraw`.

What comes from TraceDraw (see its documentation for the details of each):

- Pages and layers, Bezier, pen and freehand curves, node editing, shaping
  tools (weld, trim, intersect, Shape Builder, Knife, Crop), text, fills and
  outlines in RGB and CMYK, live effects, symbols, rulers, guides and
  snapping, dimension tools.
- Bitmap placement and Trace Bitmap, which turns a scanned field drawing into
  editable curves.
- Export to SVG, PDF (including PDF/X), EPS, AI, DXF and bitmaps; PDF
  printing; a scripting panel; a command-line tool.
- A CPU renderer, so what is on screen is what is exported. No Electron and no
  web view.

## Download

Get the installer or the portable package for your system from the latest
release:

**https://github.com/0xpraet0rian/ARchVEctor/releases/latest**

Website: **https://arve.afrapp.uk**

The Windows downloads are not code-signed yet. If SmartScreen warns you,
choose More info, then Run anyway. Which files each release carries is
listed on its release page.

## Quick start

1. Install and start ARVE. A splash screen shows, then the main window opens.
2. Create a drawing: **File > New** (`Ctrl+N`), or open the **First page**
   resource in the ArVE docker, which opens as a new drawing.
3. Open the **ArVE** docker (the **Window > Panels** menu lists the panels) and
   click a resource: **Legend**, **North arrow**, **Ground scales**,
   **Object scale** or **Axis points** appear in the middle of the view.
4. Colour objects from the palettes: left click on a swatch fills the
   selection, right click colours the outline.
5. Save with `Ctrl+S`. The first save asks for a name; new drawings are saved
   as `.arve`.
6. Export with **File > Export** (`Ctrl+E`) or **File > Export > Export as
   PDF**.

The full walk-through is in [docs/HELP.md](docs/HELP.md).

## Build from source

You need a recent stable Rust toolchain (the project builds with 1.97.0 in
CI; 1.89 or newer is the stated minimum). On Linux you also need X11 or
Wayland, libxkbcommon and Mesa.

```sh
git clone https://github.com/0xpraet0rian/ARchVEctor
cd ARchVEctor
cargo build --release -p tracedraw      # the editor: target/release/tracedraw
cargo run --release -p tracedraw        # build and start it
cargo run --release -p tracedraw -- drawing.arve   # open a file
cargo test --workspace                  # the test suite
```

The command-line tool is the `tracedraw-cli` package
(`cargo build --release -p tracedraw-cli`).

Contributors and AI agents: read [`AGENTS.md`](AGENTS.md) first, then
[`CONTRIBUTING.md`](CONTRIBUTING.md). The ARVE-specific material (brand
assets, baked-in resources, notes) is in [`archvector/`](archvector/).

## File formats

| Format | Open | Save | Notes |
|---|---|---|---|
| `.arve` | yes | yes | The native ARVE drawing. It is the `.tdraw` format under another name, so TraceDraw reads it and ARVE reads both. Pages, layers, objects, styles and effects are kept. |
| `.tdraw` | yes | opens, and is offered in the dialogs | TraceDraw's native format. A drawing saved to a `.tdraw` name is saved as `.arve`. |
| `.cdr` | yes | yes | Read independently of any other implementation. See the limits below. |
| SVG, PDF, AI, EPS, DXF, bitmaps and others | yes | most of them are export targets | See **File > Export** and **File > Import**. |

Limits, stated plainly:

- `.cdr` reading and writing are alpha quality. TraceDraw's documentation
  gives reading as format versions 1 to 27 and writing as versions 7 to 27, but
  what a file holds that the reader cannot map yet is counted and reported,
  not drawn. Always check an imported plate against the original.
  [`docs/cdr-format.md`](docs/cdr-format.md) lists what is confirmed and what is
  still assumed, and [`docs/features.md`](docs/features.md) the status of each
  feature.
- A `.cdr` file written by ARVE is not guaranteed to look identical in other
  programs; effects and some fills are close rather than identical.
- A file saved by a newer TraceDraw may not open in an older one.
- Keep a native `.arve` copy of every plate you are working on.

## Keyboard shortcuts

These are the ARVE defaults added on a new install. All other TraceDraw
shortcuts stay as they are, and every shortcut can be changed in
**Tools > Options > Customization**.

| Keys | Action |
|---|---|
| `B` | Bezier tool |
| `C` | Crop tool |
| `D` | Parallel dimension tool |
| `Ctrl+W` | Close the drawing |
| `Ctrl+Shift+C` | Center to Page |
| `Ctrl+M` | Open or close the Match Vectors window |
| `Ctrl+Shift+N` | Draw a proportionate north arrow (macro) |
| `Ctrl+Shift+O` | Draw circles at the ends of the selected bezier (macro) |
| `Alt+Shift+C` | Auto crop multiple (macro) |
| `Ctrl+click` | Select inside a group; click again to dig to the objects beneath |
| `Alt+click` | Select the object beneath the selected one |

On macOS the macro keys are not bound, because `Alt+Shift+C` is already
Convert to Curves there. The shortcuts that are added are skipped if you
already use the same keys for something else. A fuller list with notes is in
the [user help](docs/HELP.md#keyboard-shortcuts).

## Macros

ARVE runs VBA-style macro projects inside the editor: open the **Macro
Manager** (**Tools > Macros > Macro Manager**), load a `.gms` project (or `.bas`, `.cls` and `.frm`
modules), and run, step or edit it. Two projects are built in and appear
without any set-up:

- **Match_Vectors**, with its window (`Ctrl+M`).
- **Corel_Tools**, the drawing and image tools bound to `Ctrl+Shift+N`,
  `Ctrl+Shift+O` and `Alt+Shift+C`.

Macros run on the desktop builds, not in the browser. See [`docs/behavior/vba.md`](docs/behavior/vba.md)
for what the macro language covers, and the
[user help](docs/HELP.md#macros) for Match Vectors.

## License

ARVE is dual-licensed under [MIT](LICENSE-MIT) or
[Apache-2.0](LICENSE-APACHE), at your option, the same as TraceDraw.

## Credits and attribution

ARVE is built on **[TraceDraw](https://github.com/tracedraw/tracedraw)**,
copyright TraceDraw members and contributors, MIT OR Apache-2.0. The
editor, the file format code and most of this repository are their work; ARVE
adds the layer described under [Key features](#key-features) and keeps the
TraceDraw licence files. TraceDraw was written by its maintainers with Claude
Code, Anthropic's AI coding assistant, as co-author; the ARVE layer too.

The people who contributed to TraceDraw are listed in
[CONTRIBUTORS.md](CONTRIBUTORS.md). Bundled fonts, icons and other assets keep
their own open licences; each is listed with its author, source and licence in
[ATTRIBUTION.md](ATTRIBUTION.md).

## Clean-room statement

The `.cdr` support in this program was written from public format notes and
from files that its contributors own. No program was decompiled or
disassembled, no decompiled code or dumps were used, and no code was ported
from libcdr or any other implementation of the format.
[`CLEANROOM.md`](CLEANROOM.md) records where each piece of format knowledge
came from, and [`docs/cdr-format.md`](docs/cdr-format.md) what is confirmed
and what is assumed.

<sub>ARchVEctor is an independent open-source project, not affiliated
with, endorsed by or sponsored by Corel Corporation, Alludo or any other
software vendor. CorelDRAW is a registered trademark of Corel Corporation.
<code>.cdr</code> support is implemented independently, from public format
notes and files the contributors own, for interoperability; no code,
documentation or content of any other product is used. Other trademarks and
product names belong to their owners; file format names such as
<code>.cdr</code>, <code>.ai</code>, <code>.psd</code> and <code>.pdf</code>
are used only to describe the files ARchVEctor reads and writes. The
software is provided "as is", without warranty of any kind, as the
licenses state.</sub>
