#!/usr/bin/env python3
"""Build the ARchVEctor Help (docs/help-arve/src) into docs/help-arve/en,
a self-contained static site: open docs/help-arve/en/index.html in a browser.

    python docs/help-arve/build.py

The pages are Markdown (docs/help-arve/src/en/<page>.md), ordered by
docs/help-arve/src/contents.txt, adapted from TraceDraw's Help (docs/help/en,
MIT OR Apache-2.0). The Markdown reader, the `[[menu.key]]` labels read from
apps/tracedraw/lang/en.toml and the page layout come from web/help_site.py;
this script only builds English, keeps everything under en/ (style, script,
search index and pictures included, no server needed) and ends every page
with the attribution to TraceDraw.

Standard library only; no network. Fails (exit 1) on a broken link, an
unknown label key or a missing picture.
"""

import html
import importlib.util
import json
import os
import re
import shutil
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))

spec = importlib.util.spec_from_file_location("help_site", os.path.join(ROOT, "web", "help_site.py"))
hs = importlib.util.module_from_spec(spec)
spec.loader.exec_module(hs)

SRC = os.path.join(HERE, "src")
OUT = os.path.join(HERE, "en")
LANG_DIR = os.path.join(ROOT, "apps", "tracedraw", "lang")
ICON = os.path.join(ROOT, "archvector", "branding", "icon", "archvector-256.png")
THEME_KEY = "arve-help-theme"

CSS = hs.CSS.strip() + """
article figure.shot img{border:1px solid var(--line);border-radius:4px}
.attribution{border-top:1px solid var(--line);padding-top:12px}
"""

JS = r"""
(function(){
var root=document.documentElement;
try{var t=localStorage.getItem("%(theme)s");if(t)root.setAttribute("data-theme",t);}catch(e){}
document.getElementById("theme").addEventListener("click",function(){
 var dark=root.getAttribute("data-theme")==="dark"||(!root.getAttribute("data-theme")&&matchMedia("(prefers-color-scheme: dark)").matches);
 var n=dark?"light":"dark";root.setAttribute("data-theme",n);try{localStorage.setItem("%(theme)s",n);}catch(e){}
});
document.getElementById("menu-toggle").addEventListener("click",function(){document.body.classList.toggle("menu-open");});
var tabs=document.querySelectorAll(".tabs button"),toc=document.getElementById("toc"),panel=document.getElementById("search-panel"),q=document.getElementById("q"),res=document.getElementById("results");
function show(which){
 tabs.forEach(function(b){b.setAttribute("aria-selected",String(b.dataset.tab===which));});
 toc.hidden=which!=="contents";panel.hidden=which!=="search";
 if(which==="search"){q.focus();load();}
 try{sessionStorage.setItem("arve-help-tab",which);}catch(e){}
}
tabs.forEach(function(b){b.addEventListener("click",function(){show(b.dataset.tab);});});
var index=null,loading=false;
function load(){
 if(index||loading)return;loading=true;
 var s=document.createElement("script");s.src=HELP.up+"search-index.js";
 s.onload=function(){index=window.HELP_INDEX;run();};
 s.onerror=function(){loading=false;};
 document.head.appendChild(s);
}
function norm(s){return s.toLowerCase().normalize("NFKD").replace(/[̀-ͯ]/g,"");}
function run(){
 if(!index)return;
 var terms=norm(q.value).split(/\s+/).filter(Boolean);
 res.innerHTML="";
 if(!terms.length)return;
 var hits=[];
 index.forEach(function(p){
  var t=norm(p.t),h=norm(p.h),x=norm(p.x),score=0;
  for(var i=0;i<terms.length;i++){
   var w=terms[i],s=0;
   if(t.indexOf(w)>=0)s+=20;if(h.indexOf(w)>=0)s+=6;
   var k=0,pos=x.indexOf(w);while(pos>=0&&k<20){k++;pos=x.indexOf(w,pos+w.length);}s+=k;
   if(!s)return;score+=s;
  }
  hits.push([score,p]);
 });
 hits.sort(function(a,b){return b[0]-a[0];});
 if(!hits.length){var li=document.createElement("li");li.textContent=HELP.none;res.appendChild(li);return;}
 hits.slice(0,40).forEach(function(e){
  var p=e[1],li=document.createElement("li"),a=document.createElement("a");
  a.href=HELP.up+p.p+".html";a.textContent=p.t;li.appendChild(a);
  var s=document.createElement("small");s.textContent=p.s;li.appendChild(s);res.appendChild(li);
 });
}
q.addEventListener("input",run);
try{if(sessionStorage.getItem("arve-help-tab")==="search"){show("search");}}catch(e){}
var cur=document.querySelector("nav.toc a.current");if(cur&&cur.scrollIntoView)cur.scrollIntoView({block:"center"});
})();
""" % {"theme": THEME_KEY}

ATTRIBUTION = (
    'ARchVEctor is a fork of <a href="https://github.com/tracedraw/tracedraw" rel="noopener">TraceDraw</a> '
    "(MIT OR Apache-2.0). This Help is adapted from "
    '<a href="https://tracedraw.github.io/tracedraw/help/en/index.html" rel="noopener">TraceDraw\'s Help</a>, '
    "copyright TraceDraw members and contributors, used under the same licenses."
)


def esc(s):
    return html.escape(s, quote=True)


def fix_images(body, up):
    """Pictures live in en/img: point every page at them."""
    return re.sub(r'src="(?:\.\./)*img/', 'src="%simg/' % up, body)


def page_html(ui, tree, pages, order, n, up):
    p = order[n]
    pg = pages[p]
    sec_of = {}
    for sec, kids in tree:
        for k in kids:
            sec_of[k] = sec
    crumbs = ['<a href="%sindex.html">%s</a>' % (up, esc(ui("helpsite.title")))]
    if p in sec_of:
        crumbs.append('<a href="%s%s.html">%s</a>' % (up, sec_of[p], esc(pages[sec_of[p]].title)))
    if p != "index":
        crumbs.append("<span>%s</span>" % esc(pg.title))
    body = fix_images(pg.body, up)
    kids = dict(tree).get(p)
    if kids:
        items = "".join('<li><a href="%s%s.html">%s</a></li>' % (up, k, esc(pages[k].title)) for k in kids)
        body += '\n<ul class="children">%s</ul>' % items
    prev_link = next_link = ""
    if n > 0:
        q = order[n - 1]
        prev_link = '<a class="prev" href="%s%s.html" rel="prev"><small>%s</small>%s</a>' % (
            up, q, esc(ui("helpsite.previous")), esc(pages[q].title))
    if n + 1 < len(order):
        q = order[n + 1]
        next_link = '<a class="next" href="%s%s.html" rel="next"><small>%s</small>%s</a>' % (
            up, q, esc(ui("helpsite.next")), esc(pages[q].title))
    toc = hs.toc_html(tree, pages, p).replace("{up}", up)
    cfg = json.dumps({"page": p, "up": up, "none": ui("helpsite.no_results")}, ensure_ascii=False)
    title = esc(pg.title) if p == "index" else "%s - %s" % (esc(pg.title), esc(ui("helpsite.title")))
    footer = '<footer class="attribution"><p>%s</p></footer>' % ATTRIBUTION
    return f"""<!doctype html>
<html lang="en" dir="ltr">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{title}</title>
<link rel="stylesheet" href="{up}help.css">
<link rel="icon" href="{up}icon.png">
<script>try{{var t=localStorage.getItem("{THEME_KEY}");if(t)document.documentElement.setAttribute("data-theme",t);}}catch(e){{}}</script>
</head>
<body>
<header class="top">
<button id="menu-toggle" type="button" aria-label="{esc(ui("helpsite.show_contents"))}">&#9776;</button>
<a class="brand" href="{up}index.html"><img src="{up}icon.png" alt=""><span>{esc(ui("helpsite.title"))}</span></a>
<span class="spacer"></span>
<button id="theme" type="button" title="{esc(ui("helpsite.theme"))}" aria-label="{esc(ui("helpsite.theme"))}">&#9680;</button>
</header>
<div class="layout">
<aside class="side">
<div class="tabs" role="tablist"><button type="button" role="tab" data-tab="contents" aria-selected="true">{esc(ui("helpsite.contents"))}</button><button type="button" role="tab" data-tab="search" aria-selected="false">{esc(ui("helpsite.search"))}</button></div>
{toc}
<div id="search-panel" hidden><input id="q" type="search" placeholder="{esc(ui("helpsite.search_placeholder"))}" aria-label="{esc(ui("helpsite.search"))}"><ul id="results"></ul></div>
</aside>
<main>
<div class="crumbs">{'<span class="sep">/</span>'.join(crumbs)}</div>
<article lang="en">
{body}
</article>
<nav class="pager">{prev_link}{next_link}</nav>
{footer}
</main>
</div>
<script>var HELP={cfg};</script>
<script src="{up}help.js"></script>
</body>
</html>
"""


def main():
    tree = hs.read_contents(os.path.join(SRC, "contents.txt"))
    order, parent = [], {}
    for sec, kids in tree:
        order.append(sec)
        for k in kids:
            order.append(k)
            parent[k] = sec
    table = hs.read_lang(os.path.join(LANG_DIR, "en.toml"))
    ui = lambda k: table.get(k) or k
    for p in order:
        if not os.path.exists(os.path.join(SRC, "en", p + ".md")):
            hs.err("en/%s.md is listed in contents.txt but missing" % p)
    if hs.ERRORS:
        fail()
    pages = {}
    for p in order:
        md = open(os.path.join(SRC, "en", p + ".md"), encoding="utf-8").read()
        pages[p] = hs.Page(p, "en", md, table, table, False)
    used_images = set()
    for p, pg in pages.items():
        for im in pg.images:
            used_images.add(im)
            if not os.path.exists(os.path.join(SRC, im)):
                hs.err("en/%s: missing image %s" % (p, im))
        for target, anchor in pg.links:
            if target not in pages:
                hs.err("en/%s: link to a missing page %s" % (p, target))
            elif anchor and anchor not in {h[1] for h in pages[target].headings}:
                hs.err("en/%s: link to a missing anchor %s#%s" % (p, target, anchor))
    listed = {os.path.relpath(os.path.join(d, f), os.path.join(SRC, "en")).replace(os.sep, "/")[:-3]
              for d, _, fs in os.walk(os.path.join(SRC, "en")) for f in fs if f.endswith(".md")}
    for p in sorted(listed - set(order)):
        hs.err("en/%s.md is not listed in contents.txt" % p)
    if hs.ERRORS:
        fail()
    if os.path.isdir(OUT):
        shutil.rmtree(OUT)
    os.makedirs(os.path.join(OUT, "img"))
    with open(os.path.join(OUT, "help.css"), "w", encoding="utf-8") as f:
        f.write(CSS)
    with open(os.path.join(OUT, "help.js"), "w", encoding="utf-8") as f:
        f.write(JS.strip() + "\n")
    if os.path.exists(ICON):
        shutil.copy(ICON, os.path.join(OUT, "icon.png"))
    for im in sorted(used_images):
        shutil.copy(os.path.join(SRC, im), os.path.join(OUT, im))
    index = []
    for n, p in enumerate(order):
        pg = pages[p]
        up = "../" * p.count("/")
        index.append({
            "p": p,
            "t": pg.title,
            "s": pages[parent[p]].title if p in parent else ui("helpsite.title"),
            "h": " ".join(h[2] for h in pg.headings),
            "x": " ".join(pg.text)[:6000],
        })
        dest = os.path.join(OUT, p + ".html")
        os.makedirs(os.path.dirname(dest), exist_ok=True)
        with open(dest, "w", encoding="utf-8") as f:
            f.write(page_html(ui, tree, pages, order, n, up))
    with open(os.path.join(OUT, "search-index.js"), "w", encoding="utf-8") as f:
        f.write("window.HELP_INDEX=" + json.dumps(index, ensure_ascii=False, separators=(",", ":")) + ";\n")
    print("ARchVEctor Help: %d pages, %d pictures -> %s" % (len(order), len(used_images), OUT))


def fail():
    for e in hs.ERRORS[:200]:
        print("error:", e, file=sys.stderr)
    print("%d error(s)" % len(hs.ERRORS), file=sys.stderr)
    sys.exit(1)


if __name__ == "__main__":
    main()
