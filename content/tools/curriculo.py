"""Currículo de la v2: 12 categorías, cada una ordenada por fama (el primero
es el más conocido), y los versículos cortos de bonus con su categoría.

El nivel no se escribe a mano: build_bank.py lo calcula con el conteo de
palabras de cada versión (sección 3 de docs/propuesta-v2.md). NIVEL_FIJO
sirve para los pocos casos en que la fama pesa más que el largo.
"""

CATEGORIAS = [
    ("animo", "Ánimo y valentía", "Josué 1:9 · Isaías 41:10 · Deuteronomio 31:6 · Salmos 27:1 · Salmos 27:14 · Isaías 43:2 · 2 Timoteo 1:7 · Juan 16:33"),
    ("fortaleza", "Fortaleza", "Isaías 40:31 · Isaías 40:29 · Salmos 46:1 · Salmos 73:26 · Habacuc 3:19 · 2 Corintios 12:9 · Efesios 6:10"),
    ("paz", "Paz y ansiedad", "Filipenses 4:6-7 · Isaías 26:3 · Mateo 11:28-30 · Juan 14:27 · 1 Pedro 5:7 · Mateo 6:34 · Salmos 4:8 · Salmos 55:22"),
    ("refugio", "Refugio y protección", "Salmos 23:1-6 · Salmos 91:1-2 · Salmos 46:10 · Proverbios 18:10 · Salmos 121:1-8 · Nahúm 1:7 · Salmos 34:18 · Salmos 91:11"),
    ("confianza", "Confianza y dirección", "Jeremías 29:11 · Proverbios 3:5-6 · Romanos 8:28 · Mateo 6:33 · Salmos 37:5 · Isaías 55:8-9 · Proverbios 16:9 · Salmos 32:8"),
    ("evangelio", "El evangelio", "Juan 3:16 · Juan 14:6 · Romanos 6:23 · Romanos 3:23 · Efesios 2:8-9 · Romanos 5:8 · Isaías 53:5 · Isaías 53:6 · Romanos 10:9-10 · Isaías 53:4-6"),
    ("amor", "Amor y fidelidad de Dios", "Lamentaciones 3:22-23 · Romanos 8:38-39 · Sofonías 3:17 · Jeremías 31:3 · 1 Juan 4:9-10 · Números 23:19 · Isaías 54:10 · Salmos 103:8"),
    ("creador", "Creador e identidad", "Génesis 1:27 · Salmos 139:13-14 · Efesios 2:10 · Salmos 19:1 · Isaías 43:1 · Salmos 8:3-4 · 1 Pedro 2:9"),
    ("vivir", "Cómo vivir", "Mateo 22:37-39 · Mateo 5:3-10 · Miqueas 6:8 · Juan 13:34-35 · Gálatas 5:22-23 · Romanos 12:2 · Proverbios 4:23 · Salmos 51:10 · Deuteronomio 6:4-5 · 1 Corintios 13:4-7"),
    ("palabra", "La Palabra y la oración", "Salmos 119:105 · Mateo 6:9-13 · 2 Timoteo 3:16-17 · Salmos 119:11 · Josué 1:8 · Isaías 40:8 · Jeremías 33:3 · Hebreos 4:12 · 2 Crónicas 7:14 · Salmos 1:1-3"),
    ("alabanza", "Alabanza y gratitud", "Salmos 118:24 · Salmos 100:1-5 · Salmos 103:1-2 · 1 Tesalonicenses 5:16-18 · Salmos 34:8 · Isaías 6:3 · Salmos 136:1 · Apocalipsis 4:11"),
    ("esperanza", "Esperanza y vida eterna", "Isaías 9:6 · Juan 11:25-26 · Apocalipsis 21:4 · Juan 14:1-3 · Romanos 15:13 · Isaías 43:19 · Job 19:25 · Salmos 16:11"),
]

# Cortos: se juegan como bonus al final de una unidad de su categoría.
# Filipenses 4:13 y Génesis 1:1 son famosísimos pero quedan con menos de
# 12 palabras en RV1909, así que entran aquí, primeros en su categoría.
BONUS = [
    ("fortaleza", "Filipenses 4:13"),
    ("creador", "Génesis 1:1"),
    ("amor", "Juan 11:35"),
    ("palabra", "1 Tesalonicenses 5:17"),
    ("vivir", "1 Tesalonicenses 5:19"),
    ("vivir", "Lucas 17:32"),
    ("vivir", "Éxodo 20:3"),
    ("vivir", "Éxodo 20:13"),
    ("vivir", "Éxodo 20:14"),
    ("vivir", "Éxodo 20:15"),
    ("creador", "Génesis 1:3"),
    ("fortaleza", "Lucas 1:37"),
    ("refugio", "Éxodo 14:14"),
    ("animo", "Salmos 56:3"),
    ("alabanza", "Salmos 150:6"),
    ("evangelio", "Juan 10:30"),
    ("vivir", "Juan 3:30"),
    ("palabra", "Juan 8:32"),
    ("amor", "1 Juan 4:19"),
    ("alabanza", "Filipenses 4:4"),
    ("confianza", "Proverbios 16:3"),
    ("vivir", "1 Corintios 16:14"),
    ("esperanza", "Hebreos 13:8"),
    ("paz", "Mateo 5:5"),
    ("vivir", "Mateo 5:8"),
    ("paz", "Mateo 5:9"),
]

# Versículos que abren nivel por ser los más conocidos aunque su largo los
# mandaría al siguiente.
NIVEL_FIJO = {
    "Juan 3:16": "semilla",
    "Josué 1:9": "semilla",
    "Jeremías 29:11": "semilla",
    "Proverbios 3:5-6": "semilla",
    "Salmos 23:1-6": "fruto",
}

# La prueba de ubicación: dos de Semilla, dos de Raíz, uno de Tronco y
# uno de Fruto, de más fácil a más difícil. build_bank.py comprueba que
# cada uno esté en el nivel que dice.
UBICACION = [
    ("Juan 3:16", "semilla"),
    ("Jeremías 29:11", "semilla"),
    ("Isaías 41:10", "raiz"),
    ("Romanos 8:28", "raiz"),
    ("Filipenses 4:6-7", "tronco"),
    ("Salmos 23:1-6", "fruto"),
]
