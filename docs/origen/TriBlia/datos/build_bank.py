import re, sys, json, csv

XML = sys.argv[1]
OUT = sys.argv[2]

raw = open(XML, encoding="utf-8-sig").read()

# Parse verses: track book, chapter, verse
verses = {}
book = None; chap = None; cur = None; buf = []
token_re = re.compile(r'<book id="([^"]+)"|<c id="(\d+)"\s*/>|<v id="(\d+)"\s*/>|<ve\s*/>')
pos = 0
def flush():
    txt = "".join(buf)
    txt = txt.split('</book>')[0]
    if cur[0] == "PSA" and cur[2] == 1 and '</p>' in txt:
        txt = txt.split('</p>', 1)[1]  # drop psalm superscription (title)
    txt = re.sub(r'<f\b.*?</f>', '', txt, flags=re.S)
    txt = re.sub(r'<x\b.*?</x>', '', txt, flags=re.S)
    txt = re.sub(r'<[^>]+>', '', txt)
    txt = re.sub(r'\s+', ' ', txt).strip()
    # chapter openings are printed with the first word in capitals (e.g. "JEHOVÁ es")
    m0 = re.match(r'^([^\s,;:.]+)(.*)$', txt)
    if m0 and len(m0.group(1)) > 1 and m0.group(1).isupper():
        txt = m0.group(1).capitalize() + m0.group(2)
    verses[cur] = txt
for m in token_re.finditer(raw):
    if cur is not None:
        buf.append(raw[pos:m.start()])
        flush()
        cur = None
    pos = m.end()
    if m.group(1):
        book = m.group(1); chap = None
    elif m.group(2):
        chap = int(m.group(2))
    elif m.group(3):
        cur = (book, chap, int(m.group(3))); buf = []

NAMES = {"GEN":"Génesis","EXO":"Éxodo","NUM":"Números","DEU":"Deuteronomio","JOS":"Josué","2CH":"2 Crónicas",
"PSA":"Salmos","PRO":"Proverbios","ECC":"Eclesiastés","ISA":"Isaías","JER":"Jeremías","LAM":"Lamentaciones",
"MIC":"Miqueas","NAM":"Nahúm","ZEP":"Sofonías","LEV":"Levítico","MAT":"Mateo","MRK":"Marcos","LUK":"Lucas","JHN":"Juan",
"ACT":"Hechos","ROM":"Romanos","1CO":"1 Corintios","2CO":"2 Corintios","GAL":"Gálatas","EPH":"Efesios",
"PHP":"Filipenses","COL":"Colosenses","1TH":"1 Tesalonicenses","2TI":"2 Timoteo","TIT":"Tito","HEB":"Hebreos",
"JAS":"Santiago","1PE":"1 Pedro","1JN":"1 Juan","REV":"Apocalipsis"}

T = "TMS Navegantes"
B = "TMS Navegantes (Comenzando con Cristo)"
C = "Clásico (por validar)"

# (section, book, chapter, v_start, v_end, tema, fuente)
S1="1. Primeros pasos"; S2="2. El evangelio"; S3="3. Promesas de Dios"; S4="4. Fortaleza y paz"
S5="5. Oración y la Palabra"; S6="6. Vida nueva y discipulado"; S7="7. Amor y carácter"
S8="8. Alabanza"; S9="9. Pasajes completos"
L = [
(S1,"GEN",1,1,1,"Creación",C),(S1,"JHN",11,35,35,"Jesús",C),(S1,"JHN",3,16,16,"Amor de Dios",C),
(S1,"PSA",23,1,1,"Cuidado de Dios",C),(S1,"PHP",4,13,13,"Fortaleza",T),(S1,"1JN",4,8,8,"Amor de Dios",C),
(S1,"JHN",14,6,6,"Jesús",C),(S1,"LUK",1,37,37,"Poder de Dios",C),(S1,"1JN",4,19,19,"Amor de Dios",C),
(S1,"PSA",118,24,24,"Gozo",C),(S1,"PSA",150,6,6,"Alabanza",C),(S1,"MAT",19,26,26,"Poder de Dios",C),
(S1,"JHN",1,1,1,"Jesús",C),(S1,"JHN",8,32,32,"Verdad",C),(S1,"PSA",119,105,105,"La Palabra",C),
(S1,"1TH",5,17,17,"Oración",C),(S1,"PSA",46,1,1,"Refugio",C),(S1,"JHN",10,10,10,"Vida",C),
(S2,"ROM",3,23,23,"Pecado",T),(S2,"ROM",6,23,23,"Salvación",T),(S2,"ROM",5,8,8,"Amor de Dios",T),
(S2,"ISA",53,6,6,"Pecado",T),(S2,"HEB",9,27,27,"Juicio",T),(S2,"1PE",3,18,18,"Salvación",T),
(S2,"EPH",2,8,9,"Gracia",T),(S2,"TIT",3,5,5,"Gracia",T),(S2,"JHN",1,12,12,"Hijos de Dios",T),
(S2,"REV",3,20,20,"Invitación",T),(S2,"1JN",5,13,13,"Seguridad",T),(S2,"JHN",5,24,24,"Vida eterna",T),
(S2,"1JN",5,11,12,"Seguridad",B),(S2,"ROM",10,9,9,"Confesión",C),(S2,"ISA",53,5,5,"Cruz",C),
(S2,"ROM",8,1,1,"Libertad",C),(S2,"2CO",5,21,21,"Cruz",C),(S2,"JHN",3,3,3,"Nuevo nacimiento",C),
(S3,"JER",29,11,11,"Propósito",C),(S3,"ROM",8,28,28,"Propósito",C),(S3,"ISA",41,10,10,"Presencia",T),
(S3,"PHP",4,19,19,"Provisión",T),(S3,"LAM",3,22,23,"Fidelidad",T),(S3,"NUM",23,19,19,"Fidelidad",T),
(S3,"ROM",8,32,32,"Provisión",T),(S3,"HEB",13,5,5,"Presencia",C),(S3,"PHP",1,6,6,"Fidelidad",C),
(S3,"1CO",10,13,13,"Victoria",B),(S3,"1JN",1,9,9,"Perdón",B),(S3,"ISA",40,31,31,"Fuerzas",C),
(S3,"ROM",8,38,39,"Amor de Dios",C),(S3,"ISA",43,2,2,"Presencia",C),(S3,"MAT",28,20,20,"Presencia",C),
(S3,"REV",21,4,4,"Esperanza",C),(S3,"JHN",14,2,3,"Esperanza",C),(S3,"2CO",12,9,9,"Gracia",C),
(S4,"PRO",3,5,6,"Dirección",B),(S4,"ISA",26,3,3,"Paz",T),(S4,"1PE",5,7,7,"Ansiedad",T),
(S4,"PHP",4,6,7,"Ansiedad",T),(S4,"JOS",1,9,9,"Valor",C),(S4,"MAT",11,28,28,"Descanso",C),
(S4,"JHN",14,27,27,"Paz",C),(S4,"JHN",16,33,33,"Victoria",C),(S4,"PSA",46,10,10,"Quietud",C),
(S4,"2TI",1,7,7,"Valor",C),(S4,"DEU",31,6,6,"Valor",C),(S4,"PSA",27,1,1,"Valor",C),
(S4,"MAT",6,34,34,"Ansiedad",C),(S4,"EXO",14,14,14,"Confianza",C),(S4,"NAM",1,7,7,"Refugio",C),
(S4,"PRO",18,10,10,"Refugio",C),(S4,"PSA",121,1,2,"Ayuda",C),(S4,"HEB",2,18,18,"Tentación",T),
(S4,"ROM",15,13,13,"Esperanza",C),(S4,"PSA",91,1,2,"Refugio",C),
(S5,"2TI",3,16,16,"La Palabra",T),(S5,"JOS",1,8,8,"La Palabra",T),(S5,"JHN",15,7,7,"Oración",T),
(S5,"JHN",16,24,24,"Oración",B),(S5,"PSA",119,9,9,"La Palabra",T),(S5,"PSA",119,11,11,"La Palabra",T),
(S5,"HEB",4,12,12,"La Palabra",C),(S5,"MAT",7,7,7,"Oración",C),(S5,"JAS",1,5,5,"Sabiduría",C),
(S5,"ROM",10,17,17,"Fe",C),(S5,"2CH",7,14,14,"Oración",C),(S5,"1TH",5,16,18,"Gratitud",C),
(S5,"MAT",18,20,20,"Comunión",T),(S5,"HEB",10,24,25,"Comunión",T),(S5,"HEB",11,6,6,"Fe",T),
(S5,"HEB",11,1,1,"Fe",C),
(S6,"2CO",5,17,17,"Vida nueva",T),(S6,"GAL",2,20,20,"Vida nueva",T),(S6,"ROM",12,1,1,"Entrega",T),
(S6,"ROM",12,2,2,"Mente renovada",T),(S6,"JHN",14,21,21,"Obediencia",T),(S6,"MAT",4,19,19,"Discipulado",T),
(S6,"ROM",1,16,16,"Testimonio",T),(S6,"MAT",6,33,33,"Prioridades",T),(S6,"LUK",9,23,23,"Discipulado",T),
(S6,"1JN",2,15,16,"Mundo",T),(S6,"1CO",15,58,58,"Perseverancia",T),(S6,"HEB",12,3,3,"Perseverancia",T),
(S6,"MRK",10,45,45,"Servicio",T),(S6,"2CO",4,5,5,"Servicio",T),(S6,"PRO",3,9,10,"Generosidad",T),
(S6,"2CO",9,6,7,"Generosidad",T),(S6,"ACT",1,8,8,"Testimonio",T),(S6,"MAT",28,19,20,"Misión",T),
(S6,"JHN",15,5,5,"Permanecer",C),(S6,"MAT",5,14,14,"Testimonio",C),(S6,"EPH",2,10,10,"Propósito",C),
(S6,"COL",3,23,23,"Trabajo",C),(S6,"JAS",4,7,7,"Victoria",C),(S6,"PHP",1,21,21,"Vida nueva",C),
(S6,"COL",3,2,2,"Mente renovada",C),(S6,"1CO",3,16,16,"Espíritu Santo",T),(S6,"1CO",2,12,12,"Espíritu Santo",T),
(S7,"JHN",13,34,35,"Amor",T),(S7,"1JN",3,18,18,"Amor",T),(S7,"PHP",2,3,4,"Humildad",T),
(S7,"1PE",5,5,6,"Humildad",T),(S7,"EPH",5,3,3,"Pureza",T),(S7,"1PE",2,11,11,"Pureza",T),
(S7,"LEV",19,11,11,"Honestidad",T),(S7,"ACT",24,16,16,"Honestidad",T),(S7,"ROM",4,20,21,"Fe",T),
(S7,"GAL",6,9,10,"Buenas obras",T),(S7,"MAT",5,16,16,"Buenas obras",T),(S7,"GAL",5,22,23,"Fruto del Espíritu",C),
(S7,"EPH",4,32,32,"Perdón",C),(S7,"MIC",6,8,8,"Justicia",C),(S7,"PRO",4,23,23,"Corazón",C),
(S7,"PHP",4,8,8,"Pensamientos",C),(S7,"1CO",13,13,13,"Amor",C),(S7,"JHN",15,13,13,"Amor",C),
(S7,"PSA",51,10,10,"Corazón",C),(S7,"PRO",22,6,6,"Familia",C),
(S8,"PSA",103,1,2,"Alabanza",C),(S8,"PSA",139,14,14,"Identidad",C),(S8,"PSA",34,8,8,"Bondad de Dios",C),
(S8,"PSA",37,4,4,"Deleite",C),(S8,"ZEP",3,17,17,"Amor de Dios",C),(S8,"ISA",9,6,6,"Jesús",C),
(S8,"ISA",55,8,9,"Grandeza de Dios",C),(S8,"EPH",3,20,20,"Poder de Dios",C),(S8,"NUM",6,24,26,"Bendición",C),
(S8,"ECC",3,1,1,"Tiempos",C),(S8,"GEN",1,27,27,"Identidad",C),(S8,"PRO",16,3,3,"Planes",C),
(S8,"HEB",12,1,2,"Perseverancia",C),(S8,"EPH",6,10,11,"Victoria",C),
(S9,"PSA",23,1,6,"Salmo 23",C),(S9,"MAT",6,9,13,"Padre Nuestro",C),(S9,"1CO",13,4,7,"El amor",C),
(S9,"MAT",22,37,39,"Gran mandamiento",C),(S9,"PSA",1,1,3,"Salmo 1",C),(S9,"JHN",14,1,3,"Esperanza",C),
(S9,"MAT",5,3,10,"Bienaventuranzas",C),(S9,"PSA",121,1,8,"Salmo 121",C),
]

def ref(b,c,s,e):
    return f"{NAMES[b]} {c}:{s}" + (f"-{e}" if e!=s else "")

def diff(n):
    if n<=15: return "Fácil"
    if n<=30: return "Media"
    if n<=50: return "Difícil"
    return "Pasaje"

rows=[]; missing=[]; seen=set()
for (sec,b,c,s,e,tema,fuente) in L:
    key=(b,c,s,e)
    if key in seen: continue
    seen.add(key)
    parts=[]
    for v in range(s,e+1):
        t=verses.get((b,c,v))
        if t is None: missing.append(ref(b,c,v,v))
        else: parts.append(t)
    text=" ".join(parts)
    n=len(re.findall(r"[\wáéíóúñüÁÉÍÓÚÑÜ]+", text))
    rows.append(dict(seccion=sec,cita=ref(b,c,s,e),tema=tema,fuente=fuente,texto=text,palabras=n,dificultad=diff(n)))

# order: by section, then by words; units of 6 within section
rows.sort(key=lambda r:(r["seccion"], r["palabras"]))
out=[]; cnt={}
for r in rows:
    k=r["seccion"]; cnt[k]=cnt.get(k,0)+1
    r["unidad"]=f"{k.split('.')[0]}.{(cnt[k]-1)//6+1}"
for i,r in enumerate(rows,1): r["orden"]=i
json.dump(dict(rows=rows,missing=missing), open(OUT,"w",encoding="utf-8"), ensure_ascii=False, indent=1)
print(len(rows), "rows; missing:", missing)
from collections import Counter
print(Counter(r["dificultad"] for r in rows)); print(Counter(r["fuente"] for r in rows))
