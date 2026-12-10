# Macros

ARchVEctor runs VBA-style macro projects inside the editor. Macros run on a thread of their own, so the window stays usable while
one works. Two projects are built in and appear with no set-up; you can load
your own as well.

## The Macros menu {#menu}

All of these are in [[menu.tools > menu.tools.macros]]:

- [[menu.tools.macro_manager]] opens the panel that lists the loaded projects and their
  macros.
- [[menu.tools.macros_load]] loads your own: a `.gms` project, or `.bas`,
  `.cls` and `.frm` module files (a form with its `.frx`). A copy is kept in
  the `macros` folder of the settings folder, and the project loads at every
  start.
- [[menu.tools.macros_run]] (<kbd>Alt+Shift+F8</kbd>) runs a macro chosen from a list.
- [[menu.tools.macro_editor]] (<kbd>Alt+F11</kbd>) shows and edits the code.
- [[menu.tools.macros_stop]] stops a running macro. <kbd>Esc</kbd> does the same.

Every loaded macro is also listed by project in the Macros menu, so each can be
given a shortcut under [[menu.tools > menu.tools.options]], Customization, Commands.

## The Macro Manager {#manager}

![The Macro Manager listing the built-in Corel_Tools project](../../img/arve-macro-manager.png)

The panel shows each project as a tree: the project, its modules, forms and
classes, and under them the macros. Its buttons are **Load...**, **Run**,
**Edit**, **Rename**, **Unload**, **Delete** and **Export...**; double-click a
macro to run it. Under the buttons is the option **Keep going past what
ARchVEctor can't do**: when a macro uses something ARchVEctor does not have, it
skips that step and goes on, and lists the skipped steps when it ends. With the
option off, the macro stops with an error at that step.

A project that uses things that may not work in ARchVEctor (Windows functions,
objects of other programs, `Shell`, a password-protected project) is flagged
with a warning that lists them.

## The built-in projects {#built-in}

| Project | What it holds |
|---|---|
| `Corel_Tools` | Drawing and image tools: `DrawProportionateArrow`, `CirclesAtBezierEnds` and `CenterObjectsOnPage` in the module `DrawingTools`, `AutoCropMultiple` in `ImageTools`, and `ConfigureNorthArrow` and `ConfigureTwoCircles` in `ToolSettings`. |
| `Match_Vectors` | The Match Vectors window, opened and closed by `Toggle_Match_Vectors` (<kbd>Ctrl+M</kbd>); see [Match Vectors](match-vectors.md). |

## Keys for the built-in macros {#keys}

| Keys | Macro |
|---|---|
| <kbd>Ctrl+Shift+N</kbd> | **Draw a proportionate north arrow** (`DrawProportionateArrow`) |
| <kbd>Ctrl+Shift+O</kbd> | **Draw circles at the ends of the bezier** (`CirclesAtBezierEnds`) |
| <kbd>Alt+Shift+C</kbd> | **Auto crop multiple** (`AutoCropMultiple`) |
| <kbd>Ctrl+M</kbd> | **Match Vectors** window: open or close |

These four keys are built into the program and work without a settings
folder. <kbd>Ctrl+Shift+C</kbd> is not a macro key: it is the program's own
**Center to Page** command ([[menu.object > menu.object.align_distribute > menu.object.center_to_page]]).

If you press a macro key while you are drawing a curve, the curve is finished
first (it becomes the selection), and then the macro runs. Only one macro runs
at a time; starting another meanwhile says "A macro is already running". An open
Match Vectors window may count as a running macro; if a macro key gives that
message while the window is open, close the window first.

`ConfigureNorthArrow` and `ConfigureTwoCircles` are the configuration macros
that sit beside the north arrow and circles macros in the project; run them
from the Macro Manager or Run Macro.

## When a macro runs {#running}

- The status bar shows "Running macro ...", then "Macro ... finished". When
  steps were skipped (see the option above), a window lists them; click one to
  see it in the Macro Editor.
- Everything one run changes is one undo step, so <kbd>Ctrl+Z</kbd> takes a
  whole macro back.
- A macro's forms, message boxes and input boxes appear on screen. If the
  macro fails, a message gives the module, the procedure and the line.
- Use **Stop Macro** if a macro seems stuck.

For the scripting that is not VBA (JavaScript in the Scripts panel, plugins
and AI assistants), see [Scripts and automation](../customize/scripts.md).
