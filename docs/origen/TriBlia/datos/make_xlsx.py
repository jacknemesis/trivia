import json, sys
from openpyxl import Workbook
from openpyxl.styles import Font, PatternFill, Alignment
d = json.load(open(sys.argv[1], encoding="utf-8"))
wb = Workbook(); ws = wb.active; ws.title = "Banco"
hdr = ["Orden","Cita","Sección","Unidad","Dificultad","Palabras","Estado","Fuente","Tema","Texto RV1909"]
ws.append(hdr)
for r in d["rows"]:
    ws.append([r["orden"], r["cita"], r["seccion"], r["unidad"], r["dificultad"], r["palabras"],
               "Por revisar", r["fuente"], r["tema"], r["texto"]])
fill = PatternFill("solid", fgColor="F3F3F3")
for c in ws[1]: c.fill = fill
widths = {"A":8,"B":20,"C":26,"D":9,"E":11,"F":10,"G":13,"H":30,"I":18,"J":70}
for k,v in widths.items(): ws.column_dimensions[k].width = v
for row in ws.iter_rows(min_row=2, min_col=10, max_col=10):
    for c in row: c.alignment = Alignment(wrap_text=True, vertical="top")
ws.freeze_panes = "C2"
wb.save(sys.argv[2])
print(ws.max_row, ws.max_column)
