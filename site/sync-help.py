"""Copy the built help (docs/help-arve/en) into the site at site/public/help.
Run after `python docs/help-arve/build.py`, before publishing the site."""
import shutil, pathlib
root = pathlib.Path(__file__).resolve().parent.parent
src, dst = root / "docs/help-arve/en", root / "site/public/help"
if dst.exists():
    shutil.rmtree(dst)
shutil.copytree(src, dst)
print("copied", sum(1 for _ in dst.rglob("*") if _.is_file()), "files to", dst)
