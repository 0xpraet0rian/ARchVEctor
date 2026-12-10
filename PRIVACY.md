# Privacy policy

ARchVEctor (ARVE) is a vector editor that runs on your own computer. This
policy covers the Windows program (the installer and the portable zip).
ARVE is a fork of TraceDraw; the program file is still called
`tracedraw.exe` and the preferences folder is still named `TraceDraw`.

## What ARchVEctor collects

Nothing. ARchVEctor has no accounts, no telemetry, no analytics, no crash
reporting and no advertising. It does not send your drawings, your files
or anything about you or your computer anywhere, except what you ask the
AI features to send to the AI service you set up yourself, and drawings
you save to your own GitHub repository (see below).

## What stays on your computer

- Your drawings, where you save them.
- Preferences, the Shelf and thumbnails of recent drawings, in
  the preferences folder (`%APPDATA%\TraceDraw`). Deleting that folder removes them; Options >
  Global > Reset all settings puts the preferences back as they came.
- Automatic backups of open drawings, in the folder set in Options > Save
  (by default a `TraceDraw` folder in your system's temporary folder).
- AI Drawing's settings (service, address, model) with the preferences;
  your API key only if you tick "Remember the key on this computer", and
  then in plain text in the preferences file. Otherwise the key is forgotten when ARchVEctor
  closes.
- The same goes for File > GitHub's token: kept in the preferences file
  only if you tick the box to remember it.
- Logs: `tracedraw.log` (written afresh at each start) and, after a
  crash, `crash.log`, both in the preferences folder. They hold
  technical messages about the run, are never sent anywhere and are
  only shared if you attach them to a bug report yourself.

## When ARchVEctor uses the network

Only when you ask it to, plus one update check a day that you choose
at first start and can turn off at any time:

- Update check (desktop): the first time ARchVEctor starts, it asks
  whether to check for updates (Always check / Never check) and makes
  no connection on its own before you answer. With Always check, once
  a day at start, and whenever you choose
  Help > Updates, ARchVEctor asks GitHub's public API
  (`api.github.com`) for the latest release of ARchVEctor. The request
  carries only ARchVEctor's version in its User-Agent header; no
  identifier, drawing or system detail. Turn it off in Options >
  Global > General > "Check for updates at start". Nothing is
  downloaded or installed unless you press Download (or, for the Linux
  AppImage, Install), and downloads come from the project's GitHub
  releases. GitHub sees these requests under its own privacy policy.

- Help (F1) and the project's pages open the help on
  <https://arve.afrapp.uk/help/> in your web browser, which then follows
  its own privacy policy. The site is a set of static pages, hosted on
  Cloudflare, which may log visits as its privacy policy describes.
- Send To > Mail hands a file to your mail program; you choose whether to
  send it.
- `tracedraw --mcp` talks over standard input and output with the
  program that started it, on your computer; it opens no network port.
- Options > Global > General > "Let AI agents on this computer edit the
  open drawing" (off unless you turn it on) opens a port on your
  computer only (`127.0.0.1`), guarded by a key kept in the preferences
  folder, for `tracedraw --mcp-window`; nothing outside your computer can
  connect.
- AI Drawing (Tools > AI Drawing), only when you press Draw: it sends
  your request, the earlier requests of the same conversation and a
  description of the active page (its size, layers and objects: types,
  positions, colours and text; no file names or pictures) to the AI
  service whose address you entered, with your API key. That service
  handles them under its own terms and privacy policy. ARchVEctor has no
  AI service of its own and sends nothing to its authors.
- AI images (making, remixing or cutting out pictures with the same
  service), only when you ask: it sends your request and, for a remix or
  cut-out, the picture you chose, to that service the same way.
- Trace Bitmap's AI model, only when you press Download AI model: the
  enlarging model is downloaded once from its project's GitHub release
  page and kept in ARchVEctor's own folder. The enlargement runs on your
  computer; the picture is not sent anywhere.
- File > GitHub, only when you use it: opening, saving and listing the
  history of a drawing in a GitHub repository you name goes to GitHub's
  API with the access token you provide (none for public repositories).
  What you save there is governed by your GitHub account and GitHub's
  privacy policy.

## Independence and trademarks

ARchVEctor is an independent open-source project, not affiliated with,
endorsed by or sponsored by Corel Corporation, Alludo or any other
software vendor. CorelDRAW is a registered trademark of Corel Corporation.
`.cdr` support is implemented independently, for interoperability. Other
trademarks and product names belong to their owners.

## Contact

Questions about this policy: open an issue at
<https://github.com/0xpraet0rian/ARchVEctor/issues>.

Last updated: 2026-12-11.
