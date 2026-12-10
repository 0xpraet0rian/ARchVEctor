# ARchVEctor (ARVE) user help

ARchVEctor is a vector editor for archaeological plates, built on the
TraceDraw editor. This page covers what you need to make a plate, and what
ARVE adds. For the TraceDraw tools that ARVE keeps unchanged (curves, nodes,
text, fills, effects, printing) the longer guides in
[`docs/guide/`](guide/README.md) apply as they are written, with the program
named ARVE.

## Contents

1. [Getting started](#getting-started)
2. [The interface](#the-interface)
3. [The ArVE docker](#the-arve-docker)
4. [Palettes](#palettes)
5. [Selecting objects](#selecting-objects)
6. [Keyboard shortcuts](#keyboard-shortcuts)
7. [Macros](#macros)
8. [Match Vectors](#match-vectors)
9. [Saving, opening and CDR files](#saving-opening-and-cdr-files)
10. [Exporting](#exporting)
11. [Troubleshooting](#troubleshooting)

## Getting started

**Install.** Download the file for your system from the
[latest release](https://github.com/0xpraet0rian/ARchVEctor/releases/latest)
and install or unpack it. The downloads are not code-signed yet: on Windows,
if SmartScreen warns, choose More info, then Run anyway; on macOS,
right-click the app and choose Open the first time.

**Start.** A splash screen shows while the program loads, then the main
window opens. The first tab is the Welcome Screen, from which you can create a
new document or open a recent drawing.

**Create a drawing.** Choose **File > New** (`Ctrl+N`). In the dialog set the
name, preset, number of pages, colour mode (CMYK for print, RGB for screens),
page size and orientation and resolution, then press OK. A drawing opens in a
tab of its own, and `*` after its name marks unsaved changes.

An alternative start for a report is the **First page** resource of the
[ArVE docker](#the-arve-docker), which opens as a new drawing.

<!-- screenshot: the Create a New Document dialog -->

**Save.** `Ctrl+S` saves; the first time it asks for a folder and a file name.
ARVE drawings are saved as `.arve` files. See
[Saving, opening and CDR files](#saving-opening-and-cdr-files).

**Move around the page.**

- Turn the mouse wheel to zoom about the pointer.
- `F4` zooms to fit all objects, `Shift+F4` to the page, `Shift+F2` to the
  selection.
- Hold the middle mouse button and drag to pan with any tool, or use the Pan
  tool (`H`).
- `PgUp` and `PgDn` go to the previous and next page.

## The interface

From top to bottom and left to right:

- **Menu bar:** every command, with its shortcut beside it.
- **Standard toolbar:** New, Open, Save, Print, Cut, Copy, Paste, Undo and
  Redo, Import, Export, Export as PDF, the zoom box, and the buttons for
  rulers, grid, guidelines and snapping.
- **Property bar:** the settings of what you are doing now. With nothing
  selected it shows the page; with a selection it shows position, size,
  scale and rotation, and then the settings for that kind of object. Number
  fields accept sums such as `10+5`.
- **Toolbox**, on the left: one button per group of tools. A small arrow on a
  button means it holds a flyout of related tools; click the arrow, right-click
  or press and hold to open it.
- **Rulers** along the top and left; drag from a ruler to create a guideline.
- **Drawing window:** the page on the desktop, the page navigator and one tab per
  page at the bottom.
- **Panels** (dockers), on the right, as tabs. Open others from the **Window >
  Panels** menu. The ArVE docker is one of them.
- **Palettes:** the default CMYK palette at the right and the Archaeology
  plates palette at the bottom (see [Palettes](#palettes)).
- **Status bar**, at the very bottom: a hint for the active tool, what is
  selected, and the fill and outline of the selection.

Bars can be dragged by their dotted grip to another edge. Right-click a grip
for Lock Toolbars and Reset Bar Positions.

<!-- screenshot: the main window with the parts labelled -->

The interface language and size are set under **Tools > Options**; the
interface size is under Customization > Appearance.

## The ArVE docker

The **ArVE** panel holds six ready-made resources for archaeological plates.
Open it from the **Window > Panels** menu. Each resource is a tile with a
thumbnail.

| Resource | What a click does |
|---|---|
| **First page** | Opens as a new drawing (the first page of a report). |
| **A4 portrait** | Opens as a new drawing: an A4 page, upright. |
| **A4 landscape** | Opens as a new drawing: an A4 page, on its side. |
| **Legend** | Places a legend in the middle of the view. |
| **North arrow** | Places a north arrow in the middle of the view. |
| **Ground scales** | Places ground scales in the middle of the view. |
| **Object scale** | Places an object scale in the middle of the view. |
| **Axis points** | Places axis points in the middle of the view. |

The other five need an open drawing with an active layer: with no drawing open
(or only the Welcome Screen showing) the status bar tells you so. After a
placement the new objects are selected, so you can move, scale or recolour them
at once. A placement is one undo step. The tiles wrap to the width of the
docker.

The resources are ordinary drawings stored inside the program, and what is
placed is ordinary objects: edit and recolour them as you like.

<!-- screenshot: the ArVE docker with its six tiles -->

## Palettes

A new install shows two palettes:

- the **default CMYK palette**, in a bar on the right;
- the **Archaeology plates** palette, in a bar at the bottom.

Click a swatch to fill the selected objects; right-click a swatch to colour
their outline. The **document palette** collects the colours your drawing uses.

If a palette is missing or you want others, open **Window > Color Palettes**
(the palette manager). Settings that were already saved before ARVE was
installed keep their own bars; the Archaeology plates bar is added only on a
fresh install, so on an older settings folder add the palette from the
palette manager.

<!-- screenshot: the two palettes -->

## Selecting objects

Plates are crowded, with objects lying on top of each other. ARVE gives you
several ways to reach each one.

- **Click** selects the topmost object under the pointer.
- **Ctrl+click** selects an object inside a group, one level further in at each
  click. In ARVE, when the innermost object is already selected, a further
  Ctrl+click at the same spot goes on to the objects beneath it, and round to
  the top again, so you can dig through a stack. `Ctrl+Shift+click` adds one
  more object.
- **Alt+click** selects the object beneath the selected one under the pointer
  (with nothing selected there, the object beneath the topmost one), and round to
  the top again after the bottom one. `Ctrl+Alt+click` digs through the
  objects inside groups as well.
- **Locked objects** can be clicked on the canvas. The click does not select
  them, but the status bar says "Locked object: shown in the Objects docker
  (unlock it to select it)" and the object is highlighted in the **Objects**
  docker, where you can unlock it.
- **Marquee:** drag on empty space; objects wholly inside are selected.
  Hold `Alt` when the drag ends to take every object the frame touches.
- `Shift` adds to or removes from the selection.

<!-- screenshot: Ctrl+click digging through stacked objects, with the Objects docker highlighting a locked object -->

## Keyboard shortcuts

These are added by ARVE on a new install. A shortcut is not added if you
already use the same keys or the same command for something else; every
shortcut can be changed in **Tools > Options > Customization > Commands**.

| Keys | Action |
|---|---|
| `B` | Bezier tool |
| `C` | Crop tool |
| `D` | Parallel dimension tool |
| `Ctrl+W` | Close the drawing (File > Close) |
| `Ctrl+Shift+C` | Center to Page |
| `Ctrl+M` | Match Vectors window: open or close |
| `Ctrl+Shift+N` | Draw a proportionate north arrow (macro, Corel_Tools) |
| `Ctrl+Shift+O` | Draw circles at the ends of the bezier (macro, Corel_Tools) |
| `Alt+Shift+C` | Auto crop multiple (macro, Corel_Tools) |

The four macro keys are built into the program. On
macOS they are not active, since `Alt+Shift+C` is Convert to Curves there.
The browser version of the program does not run macros, and `Ctrl+W` stays
with the browser there.

A few TraceDraw shortcuts used in this page: `Ctrl+N` new, `Ctrl+S` save,
`Ctrl+Shift+S` save as, `Ctrl+E` export, `Ctrl+D` duplicate, `F4` zoom to fit
all, `Shift+F4` zoom to the page, `Alt+Shift+F8` run macro, `Alt+F11` macro
editor.

## Macros

ARVE runs VBA-style macro projects inside the editor, on the desktop builds
(not in the browser).

- **Tools > Macros > Macro Manager** opens the panel listing the loaded
  projects and their macros.
- **Tools > Macros > Load Macro Project...** loads your own: a `.gms`
  project, or `.bas`, `.cls` and `.frm` module files (a form with its
  `.frx`). A copy is kept in the settings folder's `macros` folder.
- **Tools > Macros > Run Macro...** (`Alt+Shift+F8`), **Macro Editor...**
  (`Alt+F11`) and **Stop Macro** do what they say.
- Every loaded macro is also listed by project in the Macros menu, so each can
  be given a shortcut under **Tools > Options > Customization > Commands**.

Two projects are **built in** and appear without setting anything up:

| Project | What it holds |
|---|---|
| `Corel_Tools` | Drawing and image tools. Three are bound to keys: proportionate north arrow (`Ctrl+Shift+N`), circles at bezier ends (`Ctrl+Shift+O`) and auto crop multiple (`Alt+Shift+C`). |
| `Match_Vectors` | The Match Vectors window (`Ctrl+M`), described next. |

If you press a macro key while drawing a curve, the curve is finished first,
and then the macro runs. For what the macro language supports, see
[`behavior/vba.md`](behavior/vba.md).

## Match Vectors

Match Vectors scales, rotates and moves objects so that one line (the
**source vector**) lies exactly on another (the **target vector**). Use it to
fit a drawing or a find onto a measured line of the plan, or to align an
imported plate to a baseline.

A **vector** here is a curve with exactly two nodes, a straight line from a
start node to an end node. Its length and direction are what count. Press
`Ctrl+M` to open the window and `Ctrl+M` again to close it. Numbers are in the
units of the drawing, which the window shows next to each field; angles are in
degrees, counted counterclockwise from the direction of the x axis.

<!-- screenshot: the Match Vectors window -->

The buttons are named below by their function; the labels in the window may be worded slightly differently.

### Basic use

1. Draw a line of two nodes where the object should end up (the target) and
   another one on the object (the source).
2. Select the source line and press **Tag Source**. Select the target line and
   press **Tag Target**.
3. Select the objects to be matched (not the two vectors) and press **Match**.

The objects are scaled by the ratio of the lengths, rotated by the angle
between the two vectors, and moved so that the start of the source lands on the
start of the target. The window keeps counts of how many source and target
vectors are tagged. The whole operation is one undo step.

The tag is kept in the shape's name: `MV Source Vector` and `MV Target Vector`.
A vector that is replaced by a new tag is renamed `MV Old Source Vector` or
`MV Old Target Vector`, which is what the **Find Old** buttons select.

### Tagging and finding

- **Tag Source / Tag Target:** tag the first selected vector (only curves of
  two nodes count). A new source replaces the old one.
- With the **multiple targets** option ticked, Tag Target tags every selected
  vector instead of replacing the old target; Match then makes one copy of the
  selection for each target.
- **Find Source / Find Target / Find Old Source / Find Old Target:** select
  the tagged vectors.
- **Clear Source / Clear Target:** remove the tag.
- **Store, Add to stored and Recall:** keep a selection (or add the current
  selection to it) and bring it back later. A Match also stores the selection it
  used.

### Quick vectors

Three buttons turn the selected vector into a source and make its own target
in one step: a **horizontal** copy (angle 0), a **vertical** copy (angle 90),
or a plain **duplicate** (the same line). Use them to straighten a plate: draw
a line along something that should be horizontal, press Quick horizontal and
Match.

### The tuner

Edit the selected vector by numbers:

- **Load** reads its length and angle into the two fields.
- **Apply** sets the length, the angle or both (leave one empty to keep it).
- **Rotate counterclockwise / clockwise** turns the vector to the next multiple
  of the step angle (15 degrees unless you type another step).
- **Reverse** swaps the start and end nodes.
- **Match source length** sets the selected vector's length to that of the
  source vector.

### Relative

Change the selected vectors by a proportion: a length in percent (100 leaves it
alone) and an angle added to the current one.

### Randomizer

Gives each selected vector a random length, a random angle or both, between
the minimum and maximum you type. With the **relative** boxes ticked, the
length is a percentage of the current one and the angle is added to the current
one; otherwise the values are absolute. The maximum must be at least the
minimum.

### Match options

- **Rotate only:** turn the objects by the angle between the vectors, but do not
  scale or move them.
- **Duplicate:** leave the originals and match copies instead (one copy per
  target).
- **Delete source** / **Delete target:** remove the vector after the match. A
  vector on a locked object or a locked layer is not deleted.

Match refuses to run, with a message, when there is no source or target vector
or nothing is selected to match. The vectors themselves are never matched.

## Saving, opening and CDR files

- **File > Save** (`Ctrl+S`) and **File > Save As** (`Ctrl+Shift+S`) write
  `.arve` files, which are ARVE's own drawings. An `.arve` file is the same
  format as TraceDraw's `.tdraw`, under another name; ARVE opens both, and a
  drawing saved to a `.tdraw` name is saved as `.arve`.
- **File > Open** (`Ctrl+O`) opens `.arve`, `.tdraw`, `.cdr` and the other
  formats listed in the dialog. Drag a file onto the window to open it.
- **Auto-backup:** ARVE keeps unsaved work as `AutoBackup_of_<name>.arve` and
  offers it after a crash.
- **.cdr files** are read and written independently, from public format notes
  and files the contributors own. A drawing opened from a `.cdr` is saved in its
  own version, and Save As lets you choose the version. TraceDraw's
  documentation gives reading as versions 1 to 27 and writing as versions 7 to
  27. The reader is alpha: what it cannot map yet is counted and reported, not
  silently dropped, and some effects and fills come out close rather than
  identical. Check an imported plate against the original, and keep an `.arve`
  copy. Newer files may need a newer ARVE.
- If a `.cdr` file does not open right and you may share it, report it as an
  issue: sample files are what improves the reader.

<!-- screenshot: the Save Drawing dialog with the ARchVEctor (*.arve) type -->

## Exporting

**File > Export** (`Ctrl+E`) writes the drawing in another format. The dialog
shows a preview on the left and, on the right:

1. the **format:** SVG, PDF, EPS, AI, DXF, HTML, EMF, WMF, PLT, PostScript, PSD or
   a bitmap (PNG, JPEG, WebP, GIF, BMP, TIFF);
2. the format's settings: for bitmaps the resolution in dpi (and a transparent
   background for PNG, WebP and GIF, a quality for JPEG and WebP); for PDF the
   standard (PDF 1.4, PDF/X-1a, PDF/X-3, PDF/X-4) and bleed;
3. **Selected only** and **All pages**;
4. the size in pixels and an estimated file size.

Press OK and choose where to save.

**File > Export > Export as PDF** (also a button on the standard toolbar) opens
the Export dialog with PDF already chosen.

For plates, export a bitmap at the resolution your publisher asks for (300 or
600 dpi are common) or a PDF for print, and keep the `.arve` as the working
file.

<!-- screenshot: the Export dialog set to PDF -->

## Troubleshooting

- **A resource does not appear when I click it in the ArVE docker.** It needs an
  open drawing with an active layer; the status bar says what is missing. The
  First page tile opens a new drawing instead of placing objects.
- **I cannot select an object.** It may be on a locked layer or locked itself;
  click it and look in the Objects docker, where it is highlighted, and unlock
  it. Objects hidden behind others can be reached with Ctrl+click and
  Alt+click.
- **`Ctrl+W` or `Ctrl+M` does nothing.** In the browser version `Ctrl+W` belongs
  to the browser, and macros do not run in the browser. Your own shortcuts may
  also have taken the keys; check Tools > Options > Customization > Commands.
- **`Alt+Shift+C` does nothing on macOS.** There it is Convert to Curves.
- **Match Vectors says it needs a source and a target.** Tag both first; they
  must be curves of exactly two nodes.
- **A macro seems slow or stuck.** Use Tools > Macros > Stop Macro.
- **A `.cdr` file looks wrong.** Compare with the original, and report it with
  the file if you may share it. Save your work as `.arve` first.
- **The window does not come up, or comes up black.** Start the program with
  `tracedraw --renderer=gl` and send the `tracedraw.log` in the settings folder
  with a bug report.
- **My settings are in a muddle.** Press `F8` while the splash screen shows; once
  the editor is up it asks whether to reset every preference. Your drawings
  are never touched.

Bugs and questions: the project's issue tracker on
[GitHub](https://github.com/0xpraet0rian/ARchVEctor/issues). Website:
<https://arve.afrapp.uk>.
