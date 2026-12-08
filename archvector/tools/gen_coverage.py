"""Builds spec/COVERAGE.md: one line per menu entry (spec/ui/menus.md) and per toolbox tool
(spec/ui/toolbox.md) with its status.

done    = the program maps it to a command or tool that works (read from the source, so this cannot drift)
blocked = cannot be done without something this project does not have (reason given)
todo    = not implemented yet

Run from the project folder:  python tools/gen_coverage.py
"""
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MENU_SRC = (ROOT / "src/ui/menu_spec.rs").read_text(encoding="utf-8")
TOOLBOX_SRC = (ROOT / "src/ui/toolbox_spec.rs").read_text(encoding="utf-8")

# Menu paths the program maps to a command ("File>New" style, as in menu_spec::command_for).
done_menu = set(re.findall(r'^\s*"([^"]+)"(?: \| "([^"]+)")* =>', MENU_SRC, re.M))
done_menu = {p for tup in done_menu for p in tup if p}
for line in MENU_SRC.splitlines():
    if "=>" in line and line.strip().startswith('"'):
        done_menu.update(re.findall(r'"([^"]+)"', line.split("=>")[0]))

# Toolbox entries with a command: e("Label", "keys", Some(...
done_tools = set(re.findall(r'e\("([^"]+)",\s*"[^"]*",\s*Some\(', TOOLBOX_SRC))

# Things that need a service or part this project does not have.
BLOCKED = {
    "File>Open from Cloud": "needs a Corel account and the cloud service",
    "File>Save to Cloud": "needs a Corel account and the cloud service",
    "File>Print": "needs a printing pipeline (not started)",
    "File>Print Preview": "needs a printing pipeline (not started)",
    "File>Print Merge": "needs a printing pipeline (not started)",
    "Help>Sign out of Cloud": "needs a Corel account",
    "Help>Account Settings": "needs a Corel account",
    "Help>Refresh your account": "needs a Corel account",
    "Help>Refresh your Account": "needs a Corel account",
    "Help>Restore Purchases": "needs a Corel account",
    "Help>Download Full Trial": "trial-version entry; not applicable",
    "Help>Updates": "needs an update service",
}


def path_clean(label: str) -> str:
    label = label.replace(" %s", "").replace("&", "")
    return label.strip().removesuffix("...").strip()


def parse_list(text: str):
    """Yield (depth, label, keys) for each list entry."""
    for line in text.splitlines():
        stripped = line.lstrip()
        if not stripped.startswith("- "):
            continue
        depth = (len(line) - len(stripped)) // 2
        rest = stripped[2:].strip()
        if rest == "----" or "(unlabelled control)" in rest:
            yield depth, None, ""
            continue
        for marker in ("(check item)", "(radio item)", "(filled in at run time)", "(radio item)"):
            rest = rest.removesuffix(marker).strip()
        keys = ""
        m = re.search(r"\s{2}\[([^\]]*)\]\s*$", rest)
        if m:
            keys = m.group(1)
            rest = rest[: m.start()].strip()
        yield depth, rest, keys


def status_for_menu(path: str):
    if path in done_menu:
        return "done", ""
    for key, why in BLOCKED.items():
        if path == key or path.startswith(key + ">"):
            return "blocked", why
    return "todo", ""


lines = []
counts = {"done": 0, "todo": 0, "blocked": 0}


def emit(status, text, note=""):
    counts[status] += 1
    lines.append(f"- [{status}] {text}" + (f" — {note}" if note else ""))


# ---- menus
menus = (ROOT / "spec/ui/menus.md").read_text(encoding="utf-8")
sections = re.split(r"^## (.+)$", menus, flags=re.M)
menu_lines = []
for i in range(1, len(sections), 2):
    name, body = sections[i].strip(), sections[i + 1]
    menu_lines.append((name, body))

out_menus = []
for name, body in menu_lines:
    lines.clear()
    stack: list[str] = []
    entries = list(parse_list(body))
    for idx, (depth, label, keys) in enumerate(entries):
        if label is None:
            continue
        stack = stack[:depth]
        stack.append(path_clean(label))
        has_children = idx + 1 < len(entries) and entries[idx + 1][0] > depth
        if has_children:
            continue  # a submenu heading: its entries are listed below it
        path = path_clean(name) + ">" + ">".join(stack)
        status, why = status_for_menu(path)
        shown = " > ".join([name] + stack)
        emit(status, shown + (f"  [{keys}]" if keys else ""), why)
    out_menus.append((name, list(lines)))

# ---- toolbox
tb = (ROOT / "spec/ui/toolbox.md").read_text(encoding="utf-8")
lines.clear()
tool_notes = {
    "Pick": "select, move, resize, marquee, Alt+click picks underneath",
    "Shape": "node editing; Shape also edits rectangle corners through Convert to Curves",
    "Zoom": "click, Shift+click, drag box",
    "Pan": "drag",
    "Freehand": "drag to draw; smoothed on release",
    "Rectangle": "drag; Ctrl square, Shift from centre; corner radius on the property bar",
    "Ellipse": "drag; Ctrl circle, Shift from centre",
    "Polygon": "drag; 3 to 500 sides on the property bar",
    "Text": "artistic text only (no paragraph frames)",
    "Color Eyedropper": "click to take a fill, Shift+click an outline",
}
for depth, label, keys in parse_list(tb):
    if label is None or depth > 1:
        continue
    if label.startswith(("Outline Pen", "Text Tools", "Dimension Flyout")):
        continue
    if label in ("Pen Pressure", "Use Pen Tilt", "Use Pen Bearing"):
        continue
    label_clean = label.replace("(radio item)", "").replace("(check item)", "").strip()
    name = re.sub(r"\s{2}\[.*$", "", label_clean)
    status = "done" if name in done_tools else "todo"
    emit(status, "Tool: " + name + (f"  [{keys}]" if keys else ""), tool_notes.get(name, "") if status == "done" else "")
tool_lines = list(lines)

total = sum(counts.values())
head = [
    "# Coverage: what the program does compared with the studied editor",
    "",
    "One line per menu entry (`spec/ui/menus.md`) and per toolbox tool (`spec/ui/toolbox.md`).",
    "`done` = works in this program (read from the source by `tools/gen_coverage.py`, so it cannot drift);",
    "`blocked` = needs something this project does not have (reason given); `todo` = not implemented yet.",
    "Greyed menu items in the program are the `todo` and `blocked` ones.",
    "",
    f"Totals: **{counts['done']} done**, {counts['todo']} todo, {counts['blocked']} blocked, of {total} lines.",
    "",
]
body = []
for name, ls in out_menus:
    body.append(f"## Menu: {name}")
    body.append("")
    body.extend(ls)
    body.append("")
body.append("## Toolbox")
body.append("")
body.extend(tool_lines)
body.append("")
(ROOT / "spec/COVERAGE.md").write_text("\n".join(head + body), encoding="utf-8", newline="\n")
print(f"done {counts['done']}, todo {counts['todo']}, blocked {counts['blocked']}, lines {total}")
