# Selecting through stacked objects

Plates are crowded, with objects lying on top of each other and inside groups.
ARchVEctor gives you several ways to reach each one. The general selection
tools are described in [Selecting objects](../objects/selecting.md); this page
covers what ARVE adds.

## Ctrl+click: dig through {#ctrl-click}

- **Ctrl+click** selects an object inside a group, one level further in at
  each click.
- When the innermost object is already selected, a further Ctrl+click at the
  same spot goes on to the objects beneath it, and round to the top again, so
  you can dig through a whole stack with the same click.
- <kbd>Ctrl+Shift</kbd>+click adds an object to the selection in the same way
  without replacing it.

## Alt+click: the object beneath {#alt-click}

**Alt+click** selects the object beneath the selected one under the pointer
(with nothing selected there, the object beneath the topmost one), and round
to the top again after the bottom one. **Ctrl+Alt+click** digs through the
objects inside groups as well.

## Locked objects {#locked}

A click on a locked object does not select it and does not move it. Instead the
status bar says "Locked object: shown in the Objects docker (unlock it to
select it)", the **Objects** panel opens, and the object is highlighted there,
where you can unlock it.

## Selecting with a frame {#marquee}

Drag on empty space to draw a frame: objects wholly inside it are selected.
Hold <kbd>Alt</kbd> when the drag ends to take every object the frame touches.
<kbd>Shift</kbd> adds to or removes from the selection.

> **Tip:** When an object seems impossible to select, it may be locked, on a
> locked layer or behind others. Click it and look in the Objects panel, or
> Ctrl+click again where you clicked.
