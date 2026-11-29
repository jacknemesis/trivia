"""Baja de BibleGateway el texto Reina-Valera Antigua (RV1909, dominio público)
de una lista de citas y lo guarda por versículo.

Uso: python3 -I content/tools/fetch_rva.py refs.txt content/fuentes/rv1909_biblegateway.json cache_dir

Solo baja las citas que todavía no estén en el archivo de salida. La caché
de páginas (cache_dir) va fuera del repo.
"""
import html.parser
import json
import pathlib
import re
import subprocess
import sys
import time
import urllib.parse


class Passage(html.parser.HTMLParser):
    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.passages = []  # list of list[(key, text)]
        self.depth_pt = 0  # nesting inside passage-text div
        self.div_depth = 0
        self.key_stack = []
        self.skip = 0
        self.heading = 0

    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        cls = a.get("class") or ""
        if tag == "div":
            if self.depth_pt:
                self.div_depth += 1
            elif "passage-text" in cls.split():
                self.depth_pt = 1
                self.div_depth = 1
                self.passages.append([])
            return
        if not self.depth_pt:
            return
        if tag in ("h3", "h4", "h2"):
            self.heading += 1
        if tag == "sup" or (tag == "span" and "chapternum" in cls) or (tag == "div" and "footnotes" in cls):
            self.skip += 1
            self._skiptag = tag
            self.key_stack.append(("skip", tag))
            return
        if tag == "span":
            m = re.match(r"text ([A-Za-z0-9]+-\d+-\d+)", cls)
            self.key_stack.append(("key", m.group(1)) if m else ("span", None))

    def handle_endtag(self, tag):
        if not self.depth_pt:
            return
        if tag == "div":
            self.div_depth -= 1
            if self.div_depth == 0:
                self.depth_pt = 0
            return
        if tag in ("h3", "h4", "h2"):
            self.heading -= 1
        if tag in ("span", "sup") and self.key_stack:
            kind, _ = self.key_stack.pop()
            if kind == "skip":
                self.skip -= 1

    def handle_data(self, data):
        if not self.depth_pt or self.skip or self.heading:
            return
        key = next((k for kind, k in reversed(self.key_stack) if kind == "key"), None)
        if key:
            self.passages[-1].append((key, data))


def fetch(refs, cache):
    q = "; ".join(refs)
    name = re.sub(r"[^a-z0-9]+", "_", q.lower())[:120] + ".html"
    f = cache / name
    if not f.exists():
        url = "https://www.biblegateway.com/passage/?" + urllib.parse.urlencode({"search": q, "version": "RVA"})
        subprocess.run(["curl", "-sL", "--compressed", "-A", "Mozilla/5.0", url, "-o", str(f)], check=True)
        time.sleep(1.5)
    p = Passage()
    p.feed(f.read_text())
    return p.passages


def main():
    refs = [l.strip() for l in pathlib.Path(sys.argv[1]).read_text().splitlines() if l.strip()]
    out = pathlib.Path(sys.argv[2])
    cache = pathlib.Path(sys.argv[3])
    cache.mkdir(exist_ok=True)
    result = json.loads(out.read_text()) if out.exists() else {}
    refs = [r for r in refs if r not in result]
    for i in range(0, len(refs), 10):
        batch = refs[i:i + 10]
        passages = fetch(batch, cache)
        if len(passages) != len(batch):
            print("descuadre", batch, len(passages), file=sys.stderr)
            continue
        for ref, parts in zip(batch, passages):
            verses = {}
            for key, text in parts:
                verses[key] = verses.get(key, "") + text
            result[ref] = [re.sub(r"\s+", " ", v).strip() for v in verses.values()]
    out.write_text(json.dumps(result, ensure_ascii=False, indent=1))
    print(len(result), "citas")


main()
