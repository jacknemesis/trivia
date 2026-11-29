"""Convierte el banco de la fase 1 (docs/origen/TriBlia/datos/bank.json) al
formato canónico que leen el backend y las apps: content/fuentes/rv1909_fase1.json.

Uso:  python3 -I content/tools/normalize.py
"""
import json
import pathlib
import re
import unicodedata

ROOT = pathlib.Path(__file__).resolve().parents[2]
SRC = ROOT / "docs/origen/TriBlia/datos/bank.json"
DST = ROOT / "content/fuentes/rv1909_fase1.json"

DIFFICULTY = {"Fácil": "easy", "Media": "medium", "Difícil": "hard", "Pasaje": "passage"}


def slug(ref: str) -> str:
    s = unicodedata.normalize("NFKD", ref).encode("ascii", "ignore").decode()
    s = re.sub(r"[^a-zA-Z0-9]+", "-", s).strip("-").lower()
    return s


def split_ref(ref: str):
    """'1 Tesalonicenses 5:17' -> ('1 Tesalonicenses', '5:17')"""
    m = re.match(r"^(.*\D)\s+(\d+:\d+(?:-\d+)?)$", ref.strip())
    if not m:
        raise ValueError(f"cita no reconocida: {ref!r}")
    return m.group(1).strip(), m.group(2)


def main():
    rows = json.loads(SRC.read_text())["rows"]
    sections: dict[int, dict] = {}
    verses = []
    seen = set()
    for r in sorted(rows, key=lambda x: x["orden"]):
        num, title = r["seccion"].split(". ", 1)
        num = int(num)
        sec = sections.setdefault(num, {"id": num, "title": title, "units": []})
        if r["unidad"] not in sec["units"]:
            sec["units"].append(r["unidad"])
        vid = slug(r["cita"])
        if vid in seen:
            raise ValueError(f"id duplicado: {vid}")
        seen.add(vid)
        book, loc = split_ref(r["cita"])
        verses.append({
            "id": vid,
            "ref": r["cita"],
            "book": book,
            "location": loc,
            "section": num,
            "unit": r["unidad"],
            "order": r["orden"],
            "theme": r["tema"],
            "text": r["texto"].strip(),
            "words": r["palabras"],
            "difficulty": DIFFICULTY[r["dificultad"]],
            "source": r["fuente"],
            "status": "review",  # todo el banco está "Por revisar"
        })
    out = {
        "translation": {"id": "RV1909", "name": "Reina-Valera 1909", "license": "Dominio público"},
        "sections": [sections[k] for k in sorted(sections)],
        "verses": verses,
    }
    DST.write_text(json.dumps(out, ensure_ascii=False, indent=1) + "\n")
    print(f"{len(verses)} versículos, {len(sections)} secciones -> {DST.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
