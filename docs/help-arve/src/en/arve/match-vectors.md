# Match Vectors

Match Vectors scales, rotates and moves objects so that one line (the **source
vector**) lies exactly on another (the **target vector**). Use it to fit a
drawing or a find onto a measured line of the plan, or to align an imported
plate to a baseline.

A **vector** here is a curve with exactly two nodes: a straight line from a
start node to an end node. Its length and direction are what count.

Press <kbd>Ctrl+M</kbd> to open the window and <kbd>Ctrl+M</kbd> again to
close it. It needs an open
drawing: without one it says it will not run. The
length fields are in millimetres, and the unit is shown next to each field.
Angles are in degrees, counted counterclockwise from the direction of the
x axis.

## The window {#window}

From top to bottom, the window has these parts:

1. **Store/Recall Selection**
2. **Source Vector**
3. **Target Vector(s)**
4. **Quick Vectors**
5. three tabs: **Vector Tuner**, **VT Relative** and **Randomizer**
6. **Move/Rotate/Scale Selection**, with the **Match Vectors** and **Close**
   buttons

## Basic use {#basic}

1. Draw a line of two nodes where the object should end up (the target) and
   another on the object (the source).
2. Select the source line and press **Tag Selection** under Source Vector.
   Select the target line and press **Tag Selection** under Target Vector(s).
3. Select the objects to be matched (not the two vectors) and press **Match
   Vectors**.

The objects are scaled by the ratio of the lengths, rotated by the angle
between the two vectors, and moved so that the start of the source lands on the
start of the target. The whole operation is one undo step. **Match Vectors** is
available once both a source and a target are tagged, and it never matches the
vectors themselves. If nothing but the vectors is selected, it asks you to
select the objects to match.

## Store/Recall Selection {#store}

Keeps a selection so you can come back to it.

- **Store** keeps the current selection.
- **Add to Stored** adds the current selection to the stored one.
- **Recall** selects the stored objects again; it is available once something
  is stored.

A match also stores the selection it used.

## Source Vector and Target Vector(s) {#tagging}

Each group has **Tag Selection**, a box that counts the vectors tagged, **Find**
and **Find Old**.

- **Tag Selection** tags the first selected vector (only curves of two nodes
  count). A new source replaces the old one.
- The count shows how many vectors carry the tag, and **Find** selects them; it
  is available when the count is not zero.
- **Find Old** selects the vector that was the source (or target) before it
  was replaced.
- Under Target Vector(s), tick **Allow Tagging of Multiple Target Vectors** to
  make Tag Selection tag every selected vector instead of replacing the old
  target. With **Duplicate Selection** ticked, a match then makes one copy of
  the selection for each target; without it, the first target is used.

The tags are kept in the shape names: `MV Source Vector` and `MV Target
Vector`. A vector that is replaced by a new tag is renamed `MV Old Source
Vector` or `MV Old Target Vector`, which is what Find Old selects.

## Quick Vectors {#quick}

Three buttons tag the selected vector as the source and make its own target in
one step, a copy that is selected afterwards:

- **Horizontal**: the copy turned to angle 0.
- **Vertical**: the copy turned to angle 90.
- **Duplicate**: a plain copy of the same line.

Use them to straighten a plate: draw a line along something that should be
horizontal, press **Horizontal**, select the plate and press **Match Vectors**.

## Vector Tuner {#tuner}

Edits the selected vectors by numbers.

- **Length** and **Angle** are the two fields. They fill in by themselves when
  you select a line, so there is no Read button. **Apply** sets the length, the
  angle or both; a blank field keeps that value.
- **CCW** and **CW** turn the vector to the next multiple of 15 degrees
  counterclockwise or clockwise.
- **REV** reverses the direction of the line (its start and end nodes swap).
- **MSVL** gives the selected vectors the length of the source vector. It is
  available once a source is tagged.

## VT Relative {#relative}

Changes the selected vectors by a proportion. **Length %** scales the length
(100 leaves it as it is), and **Angle +** adds an angle to the current one.
Each has its own **Apply** button.

## Randomizer {#randomizer}

Gives each selected vector a random length, a random angle or both, between the
minimum and maximum you type: the **Length** and **Angle** buttons set one, and
**Both** sets both.

- With the **%** box ticked, the length is a percentage of the current length;
  with **rel.** ticked, the angle is added to the current angle. Unticked, the
  values are absolute.
- The maximum must be at least the minimum; otherwise a message says so and
  nothing changes.

## Move/Rotate/Scale Selection {#options}

The four boxes set what **Match Vectors** does:

- **Delete Source Vector** and **Delete Target Vector** remove the vector after
  the match. Both are ticked when the window opens; untick them to keep the
  vectors. A vector on a locked object or a locked layer is not deleted.
- **Rotation Only** turns the objects by the angle between the vectors, but
  does not scale them or move the source vector's start onto the target's. The
  turn is about the start of the source vector, so the objects stay where the
  source vector is.
- **Duplicate Selection** leaves the originals and matches copies instead, one
  copy per target.

**Close** closes the window.

Match Vectors refuses to run, with a message, when there is no source or target
vector or nothing is selected to match.
