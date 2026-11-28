## 5. Notas del proyecto (00 a 05)

### 00 — Visión inicial (26 nov 2026)

Nombre de trabajo: **TriBlia** (decidido por Jack el 27 nov 2026, "por ahora"). Lecturas: Trivia + Biblia; Tri = tres (versiones RVR/NTV/NVI, pasos escuchar–decir–escribir); Tribu + Biblia. Pendiente verificar App Store, Google Play, dominios y marcas.

**Origen.** Idea de Jack mientras oraba: a los 15 años memorizó muchos versículos con su cita y hoy son los que recuerda; en esta etapa le cuesta retener nuevos. Disparador: una amiga que, al no recordar una cita, dijo "eso está entre Génesis y Apocalipsis".

**Qué es.** App para memorizar versículos bíblicos (texto + cita) con la mecánica de Duolingo: simple, minimalista, adictiva, rachas, niveles, animaciones atractivas. Producto de aprendizaje divertido; lo espiritual va de fondo.

**Decisiones dichas por Jack**
- Stack: monorepo, backend en Go, Tailwind en web; iOS nativo primero (SwiftUI, efectos Liquid Glass); Android después en Kotlin.
- Reverse engineering de Duolingo: algoritmo de aprendizaje + adquisición + retención.
- Ejercicios: autocompletar, escuchar, hablar, escribir.
- 3 versiones a elegir: Reina-Valera 1960, Nueva Traducción Viviente, Nueva Versión Internacional (requieren licencias). MVP con RV1909 (dominio público).
- Fase 1: versículos cortos y famosos → más largos y completos.
- Interdenominacional; multi-idioma a futuro; retos con amigos.
- Modelo: gratuita al inicio; luego planes avanzados de pago (freemium tipo Duolingo).
- Plan pedagógico basado en estudios / evidencia.
- Ramas futuras: términos, lugares, geografía bíblica.

**Pendiente por decidir (al cierre de la nota)**
- Mascota → resuelto después: Leo, el león.
- Aprobación final del banco de versículos (159, todos en "Por revisar").
- Estrategia de licencias (RVR1960 → Sociedades Bíblicas Unidas; NTV → Tyndale; NVI → Biblica).

### 01 — Competencia y recursos externos (26 nov 2026)

**Decisiones nuevas de Jack**
- Interdenominacional.
- Multi-idioma / multi-país a futuro (diseñar i18n desde el día 1).
- Retos con amigos / social para motivación; muy adictiva.
- Contenido: versículos principales de toda la Biblia según estudios bíblicos/teológicos y educación cristiana básica, de menos a más; promesas, etc.; subir de nivel y categoría.
- Ramas futuras: términos, lugares, geografía bíblica.
- Aprovechar recursos existentes (p. ej. BibleProject) para enriquecer.

**Apps existentes (verificado por búsqueda web)**
- Ascend – Bible Lessons: "Duolingo for the Bible", XP, rachas, mascota fénix, +100k usuarios; enfoque estudio/lecciones por libro. (No verificado si tiene español.)
- Manna, Bible Way, Shepherd, VineKin, Daily Bible: gamificación de estudio/lectura.
- The Bible Memory App: memorización con repetición espaciada, voz, freemium; importa RVR1960.
- Remember Me: gratis, open source, en español, repetición espaciada, puzzles, huecos.
- Verses – Bible Memory: memorización con juegos, suscripción baja.
- NavsTMSesp: Topical Memory System en español (NBLA/RVR60), pago.

**Hueco de mercado (hipótesis).** Memorización (no estudio general) + experiencia visual/adictiva nivel Duolingo + español primero + social/ligas + la cita como objeto de aprendizaje.

**BibleProject — reglas para apps**
- Se permite usar sus recursos en apps propias.
- No editar; embeber/enlazar desde su web o YouTube (no subir ni almacenar).
- No ponerlos tras paywall ni lucrarse directamente.
- Dar crédito: "BibleProject is the author and owner of this content…"
- Uso posible: video de introducción a cada libro, siempre gratis.

### 02 — Propuesta estratégica de Claude (26 nov 2026) — RECHAZADA

Jack descartó los 5 diferenciadores propuestos (métrica "versículos en tu corazón", versículo para el momento/widgets, iglesias/pastores como canal, modo familia, motor de contenido). Motivo: no le parecen geniales y lo de iglesias/pastores "es lo que hace todo el mundo".

**Dirección que sí sostiene Jack.** El éxito está en cómo funciona Duolingo. La apuesta es replicar a fondo su mecánica y su ejecución, adaptada a memorizar Biblia.

### 03 — Documentos base (26 nov 2026)

**Posicionamiento (Jack).** No es otra app cristiana/devocional centrada en lo espiritual. Es un producto de aprendizaje didáctico, entretenido y ADICTIVO, como Duolingo hizo con los idiomas; lo espiritual va de fondo. Objetivo base: memorizar.

- Reverse engineering de Duolingo: 11 fichas + qué no copiar (sección 6).
- Fundamentos científicos: Dunlosky 2013, Roediger & Karpicke 2006, Cepeda 2006/2009, pistas que se desvanecen, Sailer & Homner 2020, modelo Hook; 10 reglas de diseño (sección 7).
- Banco de versículos — Fase 1 (RV1909): 159 versículos/pasajes, 9 secciones, unidades de 6. 66 del Topical Memory System de los Navegantes; 93 "clásicos por validar" (selección de Claude, falta cruzar con listas de más leídos). Columna Estado para aprobar/descartar (sección 8).

### 04 — Marca y diseño (27 nov 2026)

- Nombre de trabajo: **TriBlia**.
- Mascota: **Leo**, inspirado en "el León de la tribu de Judá" (Ap 5:5). No debe parecerse a Aslan (Narnia) ni al Rey León.
- Duolingo es la matriz (retención, navegabilidad, personajes y sus versiones), pero NO copia ni plagio. Referencias: Duolingo, Clash Royale, Candy Crush, Dribbble. Minimalista, sin saturar. Público adulto. Tiene que parecer un juego.
- **Leo final será 3D con muchas emociones**: Jack lo creará/exportará por otro lado y lo conecta después. NO usar Higgsfield por ahora. Claude trabaja con un Leo provisional intercambiable.

**Referencias que mandó Jack**
- Video (@paulo_kombucha, "A mascot that catches fire at five in a row", hecho con Masko): UI blanca y limpia, mascota 3D grande arriba que reacciona a cada respuesta, pregunta + cuadrícula 2×2 de opciones, hoja inferior verde "Correct!"/roja "Not quite", contador "4 in a row" que a los 5 se pone naranja "en llamas".
- Capturas Dribbble: personajes 3D que se salen de las tarjetas, mapa 3D con camino numerado, islas isométricas 3D, hoja de emociones de un león caricatura, logo de león geométrico. El mapa es inspiración, no para copiar.

**Propuestas en el lienzo**
- P1 índigo + vidrio: básica.
- P2 caricatura saturada: infantil.
- P3 oscura serif + dorado: RECHAZADA ("lo que siempre hace Claude", no parece juego).
- **P4 (Leo reacciona)** — dirección actual: lección jugable interactiva (7 preguntas reales RV1909, completar versículo y "¿dónde está?"), UI blanca minimalista, Leo provisional grande que cambia de emoción (sorprendido, feliz, pensando, orgulloso, triste, en llamas, dormido), racha de aciertos que a los 5 pone todo en naranja con XP doble. Hoja de emociones de Leo como especificación para el 3D.

### 05 — Elenco (27 nov 2026)

Decisión de Jack: personajes humanos como en Duolingo (rechazó animales bíblicos). Leo sigue como mascota. Pidió agregar a Abraham. Todos provisionales; Jack hará las versiones 3D con emociones por otro lado.

| Personaje | Personalidad | Papel en la app |
| --- | --- | --- |
| Leo (león) | Mascota, reacciona a todo | Racha de aciertos, se enciende a los 5 |
| Tomás, 31 | Escéptico y curioso: «¿y dónde dice eso?» | Ejercicios de «¿dónde está este versículo?» |
| Sara, 45 | Se ríe de todo (Gn 18:12) | Aciertos y celebraciones |
| Elías, 22 | Intenso y competitivo | Ligas, torneos, modo llamas |
| Rut, 27 | Leal y constante | Racha y metas diarias |
| Daniel, 38 | Disciplinado, ora 3 veces al día (Dn 6:10) | Recordatorios y notificaciones |
| Don Noé, 68 | Se sabe la Biblia de memoria | Repaso de versículos olvidados |
| Ana, 34 | Tranquila, voz serena | Lee versículos en voz alta |
| Abraham, 52 | Sale a la aventura sin saber a dónde (Gn 12:1) | Mundos y rutas nuevas |

Diversidad de orígenes (latinos, afro, asiáticos, europeos) para la expansión mundial.

