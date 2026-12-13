# Fixes given back to TraceDraw

ARVE takes code from TraceDraw (MIT OR Apache-2.0). Fixes to the readers and
the renderer, which are not ARVE's own look or decisions, go back upstream as
pull requests. This file lists them; the format knowledge behind each is in
`CLEANROOM.md`.

## Pull request: `.cdr` reading and guides layers (December 2026)

Pull request https://github.com/tracedraw/tracedraw/pull/6312 (fork 0xpraet0rian/tracedraw, branch `cdr-render-fixes`), made from a fresh `upstream/main`, with the code of
the five ARVE commits from `df84dc90b` to `e82f85c0f` (rebranding and ARVE
only files left out).

- Master page objects are placed by the pages' size (a first page of the
  document's size turned the other way), not the document's.
- A picture's transparency in a vector pattern drawing: the `mask` chunk after
  a `data` chunk.
- A bitmap's crop outline is compared with its rectangle by a tolerance that
  follows the rectangle's size, so scaled photographs are cropped.
- An empty pattern transparency hides a group only from version 27 on.
- A vector pattern follows the fill transform of its object (`ftil`): tile size
  and turning over, so a hatch kept as a pattern does not draw a second, thick
  stripe.
- Guides layers: a layer can be a guides layer (`Layer.guides`), its objects are
  drawn in the layer's colour, the document's guide colour when it has none.
  Layer Properties has "Guides layer" and the colour picker, command
  `SetLayerGuides`. The `.cdr` reader marks the guides layers of the master page
  and of every page.

Known limits: only the outline's colour is changed (fills stay); the colour is
written onto the objects, so a saved file keeps it; the fill transform's turn,
slant and start point are not read yet.
