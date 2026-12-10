# What ARchVEctor adds

ARchVEctor (ARVE) is a vector editor for archaeological plates: plans,
profiles, finds and scales. It is built on the TraceDraw editor, so every
tool, panel and dialog box of the rest of this Help works in ARVE as
described. This section covers what ARVE adds on top.

![The ARchVEctor window with the ArVE panel open](../../img/arve-main-window.jpg)

## What is new in ARVE {#overview}

- The [ArVE panel](arve-docker.md): eight ready-made resources for plates (First
  page, Legend, North arrow, Ground scales, Object scale and Axis points).
- The [Archaeology plates palette](plates-palette.md): 38 named CMYK colours
  in a bar at the bottom of the window.
- [Macros](macros.md): built-in macro projects with keys for a proportionate
  north arrow, circles at the ends of a bezier and auto crop.
- [Match Vectors](match-vectors.md) (<kbd>Ctrl+M</kbd>): scales, rotates and
  moves objects so that one line lies on another.
- [Selecting through stacked objects](selecting-through-stacks.md): Ctrl+click
  and Alt+click dig through crowded plates, and locked objects tell you
  where they are.
- [Export as PDF](export-as-pdf.md), on the Standard toolbar and in the
  File menu.
- [Keyboard shortcuts added by ARVE](shortcuts.md).

## Files {#files}

- ARVE saves `.arve` files. An `.arve` file is the same format as TraceDraw's
  `.tdraw`, under another name; ARVE opens both, and a drawing saved to a
  `.tdraw` name is saved as `.arve`.
- `.cdr` files are read and written independently, from public format notes
  and files the contributors own. The reader is alpha: what it cannot map yet
  is counted and reported, not silently dropped, and some effects and fills
  come out close rather than identical. Check an imported plate against the
  original and keep an `.arve` copy. See
  [Supported file formats](../file-formats/supported-formats.md).
- ARVE keeps unsaved work as `AutoBackup_of_<name>.arve` and offers it after
  a crash. See [Opening and saving drawings](../get-started/open-and-save.md).

## A plate from start to finish {#workflow}

1. Create a drawing with [[menu.file > menu.file.new]] (<kbd>Ctrl+N</kbd>), or
   open the First page resource of the ArVE panel as a new drawing.
2. Draw or import the plan or profile. Use
   [Match Vectors](match-vectors.md) to fit a drawing onto a measured line.
3. Fill the areas from the [Archaeology plates palette](plates-palette.md).
4. Add the legend, the north arrow and the scales from the
   [ArVE panel](arve-docker.md).
5. Save as `.arve`, and export a bitmap or a
   [PDF](export-as-pdf.md) for the report.
