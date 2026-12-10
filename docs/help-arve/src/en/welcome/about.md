# About ARchVEctor

ARchVEctor (ARVE) is a free, open-source vector editor for archaeological
plates. It is a fork of the TraceDraw editor with defaults, ready-made
resources, shortcuts and macros added for archaeological drawing. Inside the
program the TraceDraw name remains in places, and `.arve` files are the
`.tdraw` format under another name. The project is dual-licensed under MIT or
Apache-2.0.

## The About box {#about}

Choose [[menu.help > menu.help.about]] to see the version you are running,
the license, a link to the source code and what the program is built with.
Press [[dialog.close]], <kbd>Enter</kbd> or <kbd>Esc</kbd> to close it.

## The Welcome Screen {#welcome-screen}

The Welcome Screen is the first tab when ARchVEctor starts. From it you can
create a drawing, open one of the drawings you used last (each shown with a
thumbnail; [[menu.file.clear_recent]] forgets them), start from a template and
find learning material. Choose [[menu.help > menu.help.welcome_screen]] to
bring it back.

## Support {#support}

- Bugs and questions go to the project's issue tracker on GitHub:
  <https://github.com/0xpraet0rian/ARchVEctor/issues>.
- Downloads are on the project's release page:
  <https://github.com/0xpraet0rian/ARchVEctor/releases/latest>. The downloads
  are not code-signed yet: if Windows SmartScreen warns, choose More info, then
  Run anyway.
- The project's website is <https://arve.afrapp.uk>.
- ARchVEctor is alpha software: keep backups of your work.

## When ARchVEctor closes with an error {#problem-reports}

When ARchVEctor closes because of an error, it writes a report of what
happened: the version, the system and where the error was. The report never
holds the drawing's name or its contents.

1. At its next start, a message says that ARchVEctor closed with an error.
2. Click **[[report.show]]** to read the report first.
3. Click **[[report.send]]**: a new issue opens on GitHub with a summary
   filled in, and the folder that holds the report opens beside it.
4. Drag the report from the folder into the issue, add what you were doing,
   and send it. Nothing is sent until you do.

Click **[[report.not_now]]** to close the message. Each report is offered
once.

If the window does not come up, or comes up black, start the program with
`tracedraw --renderer=gl` and send the `tracedraw.log` in the settings folder
with a bug report.

## Attribution {#attribution}

ARchVEctor is based on TraceDraw, and this Help is adapted from TraceDraw's
Help, under the terms of the licenses of both projects (MIT or Apache-2.0).
