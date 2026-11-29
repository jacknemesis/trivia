"""Arma el banco v2 (content/verses/banco.json) a partir del currículo
(curriculo.py) y del texto RV1909.

El texto sale, en este orden, de:
1. El banco de la fase 1 (content/fuentes/rv1909_fase1.json), que ya estaba limpio.
2. content/fuentes/rv1909_biblegateway.json, bajado con fetch_rva.py
   (Reina-Valera Antigua de BibleGateway, que es la RV1909, dominio público).
   Aquí se limpia: títulos de los salmos, versalitas y mayúsculas de verso.
3. CORRECCIONES, para lo que la fuente trae mal.

Uso:  python3 -I content/tools/build_bank.py
"""
import json
import pathlib
import re
import sys
import unicodedata

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import curriculo  # noqa: E402

ROOT = HERE.parents[1]
OLD = ROOT / "content/fuentes/rv1909_fase1.json"
SRC = ROOT / "content/fuentes/rv1909_biblegateway.json"
DST = ROOT / "content/verses/banco.json"

VERSIONS = [
    {"id": "RV1909", "name": "Reina-Valera 1909", "short": "RV1909", "license": "Dominio público", "available": True},
    {"id": "RVR1960", "name": "Reina-Valera 1960", "short": "RVR1960", "license": "Licencia en trámite", "available": False},
    {"id": "NTV", "name": "Nueva Traducción Viviente", "short": "NTV", "license": "Licencia en trámite", "available": False},
    {"id": "NVI", "name": "Nueva Versión Internacional", "short": "NVI", "license": "Licencia en trámite", "available": False},
]

LEVELS = [
    {"id": "semilla", "title": "Semilla", "blurb": "Los más conocidos, una sola idea"},
    {"id": "raiz", "title": "Raíz", "blurb": "Conocidos, con dos partes"},
    {"id": "tronco", "title": "Tronco", "blurb": "Promesas con condición, de 2 a 3 versículos"},
    {"id": "fruto", "title": "Fruto", "blurb": "Pasajes completos"},
]
DIFFICULTY = {"semilla": "easy", "raiz": "medium", "tronco": "hard", "fruto": "passage"}

# Menos de BONUS_WORDS palabras: bonus. Más de PASSAGE_WORDS: Fruto.
# El resto de cada categoría se reparte en tercios por largo entre Semilla,
# Raíz y Tronco, para que cada categoría tenga unidad en cada nivel.
# Ver el orden en la sección «Tercios por categoría» de main().
BONUS_WORDS = 12
PASSAGE_WORDS = 50
MAX_BONUS_PER_UNIT = 2

CORRECCIONES = {
    # La fuente repite media frase y mete basura ("fakporque").
    "Isaías 43:1": "Y ahora, así dice Jehová Criador tuyo, oh Jacob, y Formador tuyo, oh Israel: No temas, porque yo te redimí; te puse nombre, mío eres tú.",
}

POETIC = {"Salmos", "Proverbios", "Job", "Habacuc", "Lamentaciones", "Isaías", "Jeremías", "Sofonías", "Nahúm", "Miqueas"}
PROPER = {"jehová", "jehova", "dios", "israel", "jacob", "señor", "jesús", "cristo", "jesucristo", "espíritu",
          "padre", "hijo", "altísimo", "omnipotente", "redentor", "sion", "lot", "santo"}


def slug(ref):
    s = unicodedata.normalize("NFKD", ref).encode("ascii", "ignore").decode()
    return re.sub(r"[^a-zA-Z0-9]+", "-", s).strip("-").lower()


def split_ref(ref):
    m = re.match(r"^(.*\D)\s+(\d+:\d+(?:-\d+)?)$", ref.strip())
    if not m:
        raise ValueError(f"cita no reconocida: {ref!r}")
    return m.group(1).strip(), m.group(2)


def decap(word):
    """JEHOVA -> Jehová, LOS -> Los (versalitas de la primera palabra)."""
    core = re.sub(r"\W", "", word)
    if len(core) < 2 or not core.isupper():
        return word
    if core == "JEHOVA":
        return word.replace("JEHOVA", "Jehová")
    return word[0] + word[1:].lower()


def lower_if_common(word):
    core = re.sub(r"\W", "", word).lower()
    if not core or core in PROPER or not word[0].isupper():
        return word
    return word[0].lower() + word[1:]


def clean(ref, verses):
    book, loc = split_ref(ref)
    first = verses[0]
    # El inicio real del versículo está en versalitas (JEHOVA, LOS, EN...):
    # lo que va antes es el título del salmo.
    words = first.split()
    for i, w in enumerate(words):
        core = re.sub(r"\W", "", w)
        if len(core) >= 2 and core.isupper():
            words = words[i:]
            words[0] = decap(words[0])
            # "Y AHORA" -> la segunda también puede venir en versalitas.
            if len(words) > 1:
                words[1] = decap(words[1]).lower() if re.sub(r"\W", "", words[1]).isupper() else words[1]
            break
    verses = [" ".join(words)] + verses[1:]
    out = []
    for i, v in enumerate(verses):
        ws = v.split()
        if i > 0 and out and re.search(r"[,;:]$", out[-1]):
            ws[0] = lower_if_common(ws[0])
        if book in POETIC:
            # Mayúscula de verso tras coma o punto y coma: es formato de línea.
            for j in range(1, len(ws)):
                if re.search(r"[,;]$", ws[j - 1]):
                    ws[j] = lower_if_common(ws[j])
        out.append(" ".join(ws))
    text = " ".join(out).strip()
    text = re.sub(r"[,;:]$", ".", text)
    if not re.search(r"[.?!]$", text):
        text += "."
    return text


def words(text):
    return len(text.split())


def main():
    old = {v["ref"]: v for v in json.loads(OLD.read_text())["verses"]}
    src = json.loads(SRC.read_text())

    def text_of(ref):
        if ref in CORRECCIONES:
            return CORRECCIONES[ref], "corrección manual"
        if ref in old:
            return old[ref]["text"], old[ref]["source"]
        return clean(ref, src[ref]), "BibleGateway RVA"

    cats = [{"id": cid, "title": title} for cid, title, _ in curriculo.CATEGORIAS]
    cat_title = {c["id"]: c["title"] for c in cats}

    entries = []  # (cat, fame, ref, bonus)
    for cid, _, refs in curriculo.CATEGORIAS:
        for fame, ref in enumerate(r.strip() for r in refs.split("·")):
            entries.append((cid, fame, ref, False))
    bonus_fame = {}
    for cid, ref in curriculo.BONUS:
        bonus_fame[cid] = bonus_fame.get(cid, 0) + 1
        entries.append((cid, bonus_fame[cid], ref, True))

    verses = {}
    for cid, fame, ref, bonus in entries:
        text, source = text_of(ref)
        n = words(text)
        if not bonus and n < BONUS_WORDS and ref not in curriculo.NIVEL_FIJO:
            print(f"aviso: {ref} tiene {n} palabras, pasa a bonus")
            bonus = True
        level = curriculo.NIVEL_FIJO.get(ref) or ("fruto" if n > PASSAGE_WORDS else None)
        book, loc = split_ref(ref)
        vid = slug(ref)
        if vid in verses:
            raise SystemExit(f"repetido: {ref}")
        verses[vid] = {
            "id": vid, "ref": ref, "book": book, "location": loc,
            "category": cid, "theme": cat_title[cid], "level": None if bonus else level,
            "bonus": bonus, "fame": fame, "text": text, "words": n,
            "texts": {"RV1909": text}, "source": source, "status": "review",
        }

    # Tercios por categoría: los fijos cuentan para el cupo de su nivel.
    for c in cats:
        vs = [v for v in verses.values() if v["category"] == c["id"] and not v["bonus"] and v["level"] != "fruto"]
        n = len(vs)
        quota = {"semilla": -(-n // 3)}
        quota["raiz"] = -(-(n - quota["semilla"]) // 2)
        quota["tronco"] = n - quota["semilla"] - quota["raiz"]
        for v in vs:
            if v["level"]:
                quota[v["level"]] -= 1
        # El largo manda, pero la fama adelanta: cada puesto de fama pesa
        # como 2 palabras.
        free = sorted((v for v in vs if not v["level"]), key=lambda v: (v["words"] + 2 * v["fame"], v["fame"]))
        for v in free:
            v["level"] = next(l for l in ("semilla", "raiz", "tronco") if quota[l] > 0)
            quota[v["level"]] -= 1

    # Unidades: por nivel, una por categoría que tenga versículos ahí.
    units = []
    level_idx = {l["id"]: i + 1 for i, l in enumerate(LEVELS)}
    for lv in LEVELS:
        n = 0
        for c in cats:
            vs = [v for v in verses.values() if not v["bonus"] and v["level"] == lv["id"] and v["category"] == c["id"]]
            if not vs:
                continue
            vs.sort(key=lambda v: v["fame"])
            opener, rest = vs[0], sorted(vs[1:], key=lambda v: (v["words"], v["fame"]))
            n += 1
            units.append({"id": f"{level_idx[lv['id']]}.{n}", "level": lv["id"], "category": c["id"],
                          "title": c["title"], "verses": [v["id"] for v in [opener] + rest], "bonus": []})

    # Bonus: al final de las unidades de su categoría, de la primera en adelante.
    for c in cats:
        bs = sorted((v for v in verses.values() if v["bonus"] and v["category"] == c["id"]), key=lambda v: v["fame"])
        us = [u for u in units if u["category"] == c["id"]]
        for i, b in enumerate(bs):
            u = next((u for u in us if len(u["bonus"]) < MAX_BONUS_PER_UNIT and len(u["bonus"]) <= i // len(us)), None) \
                or min(us, key=lambda u: len(u["bonus"]))
            u["bonus"].append(b["id"])

    order = 0
    out_verses = []
    for u in units:
        for vid in u["verses"] + u["bonus"]:
            v = verses[vid]
            order += 1
            v.update(unit=u["id"], order=order, section=level_idx[u["level"]],
                     level=u["level"], difficulty=DIFFICULTY[u["level"]])
            out_verses.append(v)
        u["verses"] = u["verses"] + u.pop("bonus")
    for v in out_verses:
        del v["fame"]

    placement = []
    for ref, lv in curriculo.UBICACION:
        v = verses[slug(ref)]
        if v["level"] != lv or v["bonus"]:
            raise SystemExit(f"ubicación: {ref} está en {v['level']}, no en {lv}")
        placement.append(v["id"])

    sections = [{"id": level_idx[l["id"]], "level": l["id"], "title": l["title"], "blurb": l["blurb"],
                 "units": [u["id"] for u in units if u["level"] == l["id"]]} for l in LEVELS]
    out = {
        "translation": VERSIONS[0] | {},
        "versions": VERSIONS,
        "levels": LEVELS,
        "categories": cats,
        "placement": placement,
        "sections": sections,
        "units": [{k: u[k] for k in ("id", "level", "category", "title")} for u in units],
        "verses": out_verses,
    }
    del out["translation"]["available"], out["translation"]["short"]
    DST.write_text(json.dumps(out, ensure_ascii=False, indent=1) + "\n")
    print(f"{len(out_verses)} versículos ({sum(v['bonus'] for v in out_verses)} bonus), {len(units)} unidades -> {DST.relative_to(ROOT)}")
    for s in sections:
        print(f"\n{s['title']}:")
        for uid in s["units"]:
            u = next(u for u in units if u["id"] == uid)
            print(f"  {uid} {u['title']}: " + " · ".join(
                ("★" if verses[v]["bonus"] else "") + f"{verses[v]['ref']} ({verses[v]['words']})" for v in u["verses"]))


if __name__ == "__main__":
    main()
