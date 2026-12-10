# Export as PDF (plates)

[[menu.file > menu.file.export_group > menu.file.publish_to_pdf]] (also a button on the Standard toolbar)
writes the drawing as a PDF file with full control of what goes in. It opens
the PDF Settings dialog box, described in [Export as PDF](../file-formats/publish-pdf.md):
which pages, which PDF standard, how pictures are compressed, document
information, bookmarks, printers' marks and passwords.

This is not the same as choosing PDF in [[menu.file > menu.file.export_group > menu.file.export]] (<kbd>Ctrl+E</kbd>),
which is the general Export dialog box with its format list; see
[Exporting](../file-formats/export.md).

## For a report {#report}

- For print, set the **PDF preset** and the **Compatibility** your publisher
  asks for (PDF 1.4, PDF/X-1a:2003, PDF/X-3:2003 or PDF/X-4). PDF/X files are
  made for print shops.
- The **Export range** can be the current document (every page), every open
  document, the current page, a list of pages such as `1-3, 5`, or the
  selection.
- Every page gets a bookmark at first, so a long report can be navigated in
  the viewer.
- For a single plate as a picture instead, export a bitmap at the resolution
  your publisher asks for (300 or 600 dpi are common) with
  [Exporting](../file-formats/export.md).

Keep the `.arve` file as the working copy: the PDF is for reading and print.
