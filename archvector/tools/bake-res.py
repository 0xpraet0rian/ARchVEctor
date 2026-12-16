"""Bake the resources (.cdr and .svg) in archvector/_res into archvector/res/*.arve.

Each .cdr is converted with tracedraw-cli, then cleaned: the carried fonts and the
CMYK profile (blobs) are dropped (they are system fonts and a profile we must not
redistribute; the font names stay in the text), and the author name is cleared.
Usage: python archvector/tools/bake-res.py [baked-name ...]   (needs target/fast/tracedraw-cli.exe;
names limit the run to those resources)
"""
import gzip, json, os, subprocess, sys, tempfile

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
CLI = os.path.join(ROOT, "target", "fast", "tracedraw-cli.exe")
SRC = os.path.join(ROOT, "archvector", "_res")
OUT = os.path.join(ROOT, "archvector", "res")
NAMES = {  # source file -> baked name
    "legendă.cdr": "legenda",
    "New/north_arrow.svg": "nord",
    "New/scale_5cm.svg": "scara-5cm",
    "New/scale_10cm.svg": "scara-10cm",
    "New/scale_0.5m.svg": "scara-50cm",
    "New/scale_1m.svg": "scara-1m",
    "New/scale_2m.svg": "scara-2m",
    "New/scale_3m.svg": "scara-3m",
    "New/scale_6m.svg": "scara-6m",
    "Prima pagină ilustrație.cdr": "prima-pagina",
    "puncte ax.cdr": "puncte-ax",
    "a4_landscape.cdr": "a4-landscape",
    "a4_portrait.cdr": "a4-portrait",
}
os.makedirs(OUT, exist_ok=True)
for src, name in NAMES.items():
    if sys.argv[1:] and name not in sys.argv[1:]:
        continue
    tmp = os.path.join(tempfile.mkdtemp(), name + ".tdraw")
    subprocess.run([CLI, "convert", os.path.join(SRC, src), tmp], check=True, capture_output=True)
    doc = json.loads(gzip.decompress(open(tmp, "rb").read()))
    doc["blobs"] = []
    doc["fonts"] = []
    doc.pop("cmyk_profile", None)
    doc["metadata"]["author"] = ""
    data = gzip.compress(json.dumps(doc, ensure_ascii=False, separators=(",", ":")).encode("utf-8"), 9, mtime=0)
    open(os.path.join(OUT, name + ".arve"), "wb").write(data)
    print(name, len(data))
