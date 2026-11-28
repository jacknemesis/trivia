# TriBlia — Primeras conversaciones acerca del proyecto

Proyecto de Claude: **Duolingo Biblia** · Conversación del 26 y 27 de noviembre de 2026 · Jack Ramírez

---

## Índice

1. Resumen de la conversación
2. Decisiones tomadas
3. Pendientes
4. Archivos y enlaces
5. Notas del proyecto (00 a 05)
6. Documento: Reverse engineering de Duolingo
7. Documento: Fundamentos científicos
8. Banco de versículos — Fase 1 (RV1909)
9. Archivos del lienzo de diseño

---

## 1. Resumen de la conversación

**Origen de la idea.** Jack, orando, recordó a una amiga que no supo citar un versículo y dijo "eso está entre Génesis y Apocalipsis". A los 15 años memorizó muchos versículos con su cita y son los que aún recuerda; hoy le cuesta retener nuevos. De ahí nace la idea: una app tipo Duolingo para memorizar versículos bíblicos.

**Cronología.**

1. **Idea inicial.** Ejercicios de completar, escuchar, hablar y escribir; rachas; niveles; tres versiones (RVR1960, NTV, NVI); empezar por versículos cortos y famosos. Claude advirtió que las tres versiones tienen derechos (Sociedades Bíblicas Unidas, Tyndale, Biblica) y propuso arrancar con la Reina-Valera 1909, de dominio público.
2. **Modelo.** Gratis al inicio y luego planes de pago, como Duolingo. Base pedagógica con estudios.
3. **Alcance.** Interdenominacional, multi-idioma a futuro, retos con amigos, ramas futuras (términos, lugares, geografía). Usar recursos existentes como BibleProject (se permite en apps, embebido, sin cobrar por ellos).
4. **Competencia.** Ya existen apps parecidas (Ascend, Bible Memory App, Remember Me, NavsTMSesp…), pero ninguna une memorización + experiencia nivel Duolingo + español + social.
5. **Estrategia.** Claude propuso 5 diferenciadores (iglesias como canal, versículo para el momento, etc.). **Jack los rechazó**: el éxito está en ejecutar la mecánica de Duolingo, no en una idea rara.
6. **Posicionamiento.** No es otra app cristiana devocional: es un producto de aprendizaje didáctico, entretenido y **adictivo**, con lo espiritual de fondo. Objetivo base: memorizar.
7. **Documentos de investigación.** Reverse engineering de Duolingo (11 fichas) y Fundamentos científicos (memorización, aprendizaje lúdico, mecánicas de redes sociales).
8. **Banco de versículos.** 159 versículos y pasajes en RV1909, en una hoja con columna de estado para revisar.
9. **Nombre.** Jack eligió **TriBlia** (Trivia + Biblia; Tri = tres versiones o tres pasos; Tribu + Biblia) como nombre de trabajo.
10. **Mascota.** Tras explorar lámpara, oveja, paloma y reloj, Jack propuso un **león** (Narnia, León de Judá). Nombre: **Leo**.
11. **Diseño — 4 rondas.**
    - Propuesta 1 (índigo + vidrio líquido): básica.
    - Propuesta 2 (juego caricaturesco): infantil y saturada.
    - Propuesta 3 (oscura, serif y dorado): rechazada, "lo que siempre hace Claude", no parece juego.
    - Jack envió referencias (capturas de Dribbble y un video de una mascota que "se enciende" a los 5 aciertos).
    - **Propuesta 4 (Leo reacciona):** UI blanca y minimalista, Leo grande que reacciona a cada respuesta, racha de aciertos que a los 5 pone todo "en llamas". Lección jugable, camino de inicio, hoja de emociones.
12. **Leo 3D.** Jack hará el Leo 3D con sus emociones por otro lado y lo conectará; no usar Higgsfield por ahora. Claude trabaja con un Leo provisional intercambiable.
13. **Elenco.** Jack rechazó un elenco de animales bíblicos y pidió **personajes humanos como en Duolingo**: Tomás, Sara, Elías, Rut, Daniel, Don Noé, Ana y **Abraham** (agregado por Jack).

---

## 2. Decisiones tomadas

| Tema | Decisión |
| --- | --- |
| Producto | App tipo Duolingo para memorizar versículos (texto + cita) |
| Posicionamiento | Aprendizaje divertido y adictivo; lo espiritual de fondo |
| Matriz | Duolingo (retención, navegabilidad, personajes), sin copiar ni plagiar |
| Público | Adultos; interdenominacional |
| Modelo | Gratis al inicio, luego freemium |
| Stack | Monorepo, backend Go, web con Tailwind, iOS nativo primero (Liquid Glass), Android en Kotlin después |
| Fase 1 | Versículos cortos y famosos → largos y completos |
| Versión del MVP | Reina-Valera 1909 (dominio público) mientras se gestionan licencias |
| Nombre | TriBlia (de trabajo) |
| Mascota | Leo, león original (León de Judá); 3D con muchas emociones, hecho por Jack |
| Elenco | Personajes humanos con nombres bíblicos, incluido Abraham |
| Dirección visual | Propuesta 4: blanca, minimalista, que parezca juego, personaje protagonista que reacciona |
| Rechazado | Iglesias/pastores como canal; animales bíblicos; estética oscura serif + dorado; estilo infantil |

---

## 3. Pendientes

- Aprobar o ajustar los 159 versículos del banco (todos siguen en "Por revisar").
- Verificar disponibilidad de "TriBlia" en App Store, Google Play, dominios y marcas.
- Leo 3D y sus emociones (Jack). Versiones 3D del elenco.
- Meter a los personajes dentro de las lecciones y diseñar la pantalla de ligas.
- Estrategia de licencias de RVR1960, NTV y NVI.
- Modernizar la ortografía de la RV1909 ("á", "crió", "fué") o pasar a una versión licenciada.
- Abrir las fuentes originales de Miller (1956) y MacLeod (2010), citadas de memoria.

---

## 4. Archivos y enlaces

| Archivo | Tipo | Enlace |
| --- | --- | --- |
| Reverse engineering de Duolingo — aplicado a memorizar versículos | Documento | https://claude.ai/artifact/39P9CR5mGgtH93Bz8bNPUc |
| Fundamentos científicos — memorización, aprendizaje lúdico y hábito | Documento | https://claude.ai/artifact/XpKkwF14Ly7DpDo8qjw1S3 |
| Banco de versículos — Fase 1 (RV1909) | Hoja de cálculo | https://claude.ai/artifact/TkNMF4tENRrStjpDxfRbYn |
| TriBlia — Leo y primeras pantallas | Lienzo de diseño (4 páginas) | https://claude.ai/artifact/Q1yhiTy729RPx3mbydwT63 |
| claude/00-vision-inicial.md … claude/05-elenco.md | Notas del proyecto | Proyecto "Duolingo Biblia" |

Texto bíblico: Reina-Valera 1909, dominio público, tomado de github.com/seven1m/open-bibles (archivo spa-rv1909.usfx.xml).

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


---

## 6. Documento: Reverse engineering de Duolingo — aplicado a memorizar versículos

Nov 26, 2026 · @Jack Ramirez · https://claude.ai/artifact/39P9CR5mGgtH93Bz8bNPUc

### Cómo leer este documento

La app es un producto de aprendizaje divertido y adictivo; lo espiritual va de fondo, no al frente. Duolingo convirtió algo que da pereza (estudiar un idioma) en un hábito diario de millones; queremos lo mismo con memorizar versículos.

Cada ficha tiene siempre los mismos cuatro bloques, en este orden:

1. **Cómo lo hace Duolingo**: la mecánica tal como funciona.
2. **Evidencia**: el dato o la fuente que muestra que sirve.
3. **Por qué funciona**: el principio detrás.
4. **En nuestra app**: cómo la traducimos a versículos.

### Por qué estudiar a Duolingo

Duolingo tiene 64,9 millones de usuarios activos diarios y 13,1 millones de suscriptores pagos a Q3 2026 ([carta a accionistas Q3 2026](https://www.sec.gov/Archives/edgar/data/0001562088/000162828026069474/q3fy26duolingo9-30x26share.htm)). Su meta declarada es 100 millones de usuarios diarios en 2028.

Su métrica de cabecera no son las descargas sino la retención: el 84% de sus usuarios actuales vuelve al día siguiente ([carta Q2 2026](https://duolingo.gcs-web.com/static-files/3c8277ee-bc94-4f5d-9b77-0db3e46f88b8)). Pequeñas mejoras en ese número se multiplican en millones de usuarios.

La lección de su historia: entre 2018 y 2021 crecieron 4,5 veces en usuarios diarios no por una idea nueva, sino por ejecutar mejor tres palancas — ligas, notificaciones y racha ([Jorge Mazal, ex-CPO](https://www.lennysnewsletter.com/p/how-duolingo-reignited-user-growth)).

### Ficha 1 — El loop de la lección

**Cómo lo hace Duolingo.** Una lección dura 2–3 minutos y encadena ejercicios cortos de tipos distintos. Cada acierto tiene sonido, color y vibración; al final hay una pantalla de celebración con XP, precisión y tiempo.

**Evidencia.** El orden de dificultad está diseñado: los ejercicios arrancan fáciles, suben y cierran con algunos más difíciles y retadores ([VentureBeat, Burr Settles](https://venturebeat.com/ai/edtech-language-platform-duolingo-ups-the-ai-ante)).

**Por qué funciona.** Sesiones tan cortas que "no hay excusa", con recompensa inmediata en cada paso. La curva fácil–difícil–reto da sensación de logro sin frustrar.

**En nuestra app.** Una lección = 1 versículo nuevo + repasos, unos 10–12 ejercicios que van retirando pistas:

1. Escuchar y leer el versículo completo.
2. Ordenar los fragmentos.
3. Elegir la palabra que falta (opción múltiple).
4. Escribir las palabras que faltan.
5. Primeras letras: "P d a D a m…" y escribirlo.
6. Decirlo en voz alta (reconocimiento de voz).
7. Cita: ¿dónde está? libro, capítulo y versículo.
8. Cierre reto: escribirlo de memoria sin ayudas.

### Ficha 2 — El camino

**Cómo lo hace Duolingo.** La pantalla de inicio es un camino lineal de nodos: lecciones, cofres, repasos y un "jefe" al final de cada unidad. Siempre hay un único botón brillante: el siguiente paso.

**Evidencia.** Su ex-CPO lo señala como probablemente la mecánica más exitosa de toda la app: la pantalla de inicio con el camino que muestra cómo avanzas por el currículo ([Reach Capital, Jorge Mazal](https://www.reachcapital.com/?p=5907)).

**Por qué funciona.** Elimina la decisión de "¿qué hago hoy?" y hace visible el progreso. Ver lo recorrido y lo que falta genera ganas de completar.

**En nuestra app.** Secciones → unidades → nodos. Cada unidad agrupa 5–8 versículos de un tema o libro, con un nodo jefe que mezcla todos. Los versículos dominados quedan como "gemas" en el camino para repasar.

### Ficha 3 — Motor de memoria

**Cómo lo hace Duolingo.** Dos modelos trabajan juntos. La half-life regression (HLR) estima cuánto tiempo dura cada palabra en tu memoria y decide cuándo repasarla. Birdbrain predice la probabilidad de que aciertes cada ejercicio y ajusta la dificultad de la lección.

La probabilidad de recordar es:

```latex
p = 2^{-\Delta / h}
```

Donde Δ son los días desde la última práctica y h es la vida media estimada para ese usuario y esa palabra. Cuando p baja de cierto umbral, la palabra vuelve a aparecer.

**Evidencia.** HLR redujo más de 45% el error al predecir qué recuerda el estudiante y subió 12% la actividad diaria en un experimento real ([Settles & Meeder, ACL 2016](https://preview.aclanthology.org/naacl24-info/P16-1174)). El código y 13 millones de registros son públicos ([Duolingo Research](https://research.duolingo.com/)). Birdbrain estima a la vez la dificultad del ejercicio y el nivel del usuario, y se actualiza con cada respuesta ([IEEE Spectrum](https://spectrum.ieee.org/duolingo)).

**Por qué funciona.** Repasar justo antes de olvidar es lo que más fija. Y un ejercicio ni muy fácil ni muy difícil mantiene el interés.

**En nuestra app.** La unidad de memoria es el versículo, con dos sub-elementos: el texto y la cita. Arrancamos con una regla simple (la vida media se duplica al acertar y se reduce a la mitad al fallar, como hizo Duolingo en 2012) y pasamos a HLR cuando tengamos datos propios. La dificultad de cada versículo parte de su longitud y vocabulario.

### Ficha 4 — La racha

**Cómo lo hace Duolingo.** Cuenta los días seguidos con al menos una lección, con un fuego siempre visible. Se complementa con el protector de racha (congelar un día), recordatorios personalizados, animaciones en los hitos y la opción de reparar una racha perdida.

**Evidencia.**

- Quien llega a 7 días de racha tiene 2,4 veces más probabilidad de volver al día siguiente ([blog Duolingo](https://blog.duolingo.com/improving-the-streak)).
- La animación de hitos subió 1,7% la retención de nuevos usuarios a 7 días; permitir 2 protectores a la vez subió el uso diario en vez de bajarlo ([blog Duolingo](https://blog.duolingo.com/duolingo-streak-research/)).
- Bajar la exigencia de la meta diaria aumentó las rachas: una meta alta era una barrera para formar el hábito ([blog Duolingo](https://blog.duolingo.com/improving-the-streak)).
- La retención es más frágil en los primeros 7 días, y un cambio de texto de "continuar" a "comprometerme con mi meta" subió la retención de forma notable ([Lenny's, Jackson Shuttleworth](https://www.lennysnewsletter.com/p/duolingo-streaks)).

**Por qué funciona.** Convierte el hábito en un número que da pena perder. Mientras más larga la racha, más ganas de cuidarla.

**En nuestra app.** Racha desde el primer día, con la meta mínima posible (1 lección o 1 repaso). Protector de racha incluido gratis al inicio. Obsesión con la primera semana: hitos en los días 3 y 7, y celebración grande al primer versículo dominado.

### Ficha 5 — Ligas

**Cómo lo hace Duolingo.** Cada semana te agrupa con unos 30 desconocidos de nivel parecido y compiten por XP. Los primeros suben de liga y los últimos bajan; hoy hay 10 ligas, de Bronce a Diamante, y torneos arriba ([blog Duolingo](https://blog.duolingo.com/duolingo-leagues-leaderboards/)).

**Evidencia.** Según Luis von Ahn, las ligas por sí solas subieron 20% el tiempo que la gente pasa en la app; a la mitad de los usuarios les gusta competir ([TechCrunch](https://techcrunch.com/?p=2145036)). Empezaron con 5 ligas y pasar a 10 hizo más valioso llegar arriba. La idea vino de las ligas de FarmVille 2.

**Por qué funciona.** Una competencia que se siente ganable, que se reinicia cada semana y que sube en apuestas con los meses. El cierre del domingo crea urgencia.

**En nuestra app.** Ligas semanales con desconocidos desde el MVP, con nombres propios del mundo bíblico (por definir). Los amigos y los retos uno a uno van encima, como capa social.

### Ficha 6 — Notificaciones

**Cómo lo hace Duolingo.** Un recordatorio diario escogido entre cientos de plantillas escritas a mano, muchas con la voz de Duo. Un algoritmo de tipo "bandido" elige cada día cuál mandarle a cada persona, y deja descansar las plantillas que ya se repitieron para que no pierdan efecto.

**Evidencia.** El algoritmo está publicado (Recovering Difference Softmax) y se usa en millones de recordatorios diarios ([Yancey & Settles, KDD 2020](https://research.Duolingo.com/papers/yancey.kdd20.pdf)). Si no vuelves tras una semana de recordatorios, dejan de mandártelos ([Reach Capital](https://www.reachcapital.com/?p=5907)). Aumentar la cantidad de notificaciones requiere justificación fuerte y aprobación del CEO.

**Por qué funciona.** El mensaje correcto a la hora correcta trae de vuelta; la variedad evita que el usuario se acostumbre. El tono con humor y culpa amable se volvió un meme que hace marketing gratis.

**En nuestra app.** Desde el día 1: un recordatorio a la hora en que el usuario suele practicar, con 30–50 plantillas propias y personaje. El bandido llega después; al inicio basta con rotar plantillas y medir cuál trae más lecciones en las 2 horas siguientes.

### Ficha 7 — Onboarding

**Cómo lo hace Duolingo.** Pocas preguntas cortas (idioma, motivo, nivel, meta diaria) y directo a una lección real, sin crear cuenta. El registro llega después, como "guarda tu progreso": primero con avisos suaves que se pueden saltar y, tras varias lecciones, uno obligatorio.

**Evidencia.** Mover la pantalla de registro unos pasos más atrás dio cerca de 20% más usuarios diarios. Los avisos suaves previos hacen que el obligatorio funcione mucho mejor ([First Round Review, Gina Gotthilf](https://review.firstround.com/the-tenets-of-a-b-testing-from-duolingos-master-growth-hacker.md)).

**Por qué funciona.** El usuario siente "ya empecé y puedo hacerlo" antes de dar nada. Registrarse se vuelve proteger algo que ya tiene.

**En nuestra app.** Primera pantalla: elegir versión de la Biblia y meta diaria. En menos de 30 segundos el usuario está aprendiendo su primer versículo (corto y conocido, p. ej. Juan 3:16). Al terminarlo: celebración, racha de 1 día y "crea tu cuenta para no perderlo". Permiso de notificaciones justo después de la primera victoria.

### Ficha 8 — Economía: XP, gemas y vidas

**Cómo lo hace Duolingo.** Tres monedas. XP mide el esfuerzo y alimenta las ligas. Las gemas se ganan jugando y se gastan en protectores de racha y recargas. Las vidas limitan a los usuarios gratuitos: primero 5 corazones que se perdían con cada error; desde julio de 2025, una barra de energía que se gasta con cada ejercicio.

**Evidencia.** Duolingo dice que con energía la gente practica más que con corazones ([AOL/Duolingo](https://www.aol.com/news/duolingo-bringing-energy-language-learning-120004759.html)). Pero el cambio generó rechazo fuerte: peticiones públicas y usuarios de rachas largas que abandonaron, porque frena incluso a quien acierta ([Android Authority](https://www.androidauthority.com/quitting-duolingo-energy-system-3599842/)).

**Por qué funciona.** El límite crea valor para la suscripción (vidas ilimitadas). El riesgo es que se sienta como castigo o como cobro disfrazado.

**En nuestra app.** MVP con XP y gemas, sin límite de vidas: en esta etapa importa más formar el hábito que cobrar. Las vidas entran después como experimento de monetización, en versión corazones (castigan el error, no el acierto), que es lo que la comunidad defiende.

### Ficha 9 — Mascota y personalidad

**Cómo lo hace Duolingo.** Duo, el búho verde, aparece en lecciones, celebraciones y notificaciones. Hay un elenco de personajes con personalidad propia dentro de los ejercicios. El tono es cálido, con humor y una culpa juguetona cuando no practicas.

**Evidencia.** El equipo tomó de los videojuegos la idea de los personajes, y la presencia de Duo en los recordatorios es parte de lo que hace volver al usuario ([TechCrunch](https://techcrunch.com/?p=2145036)). Sus notificaciones pasivo-agresivas se volvieron un meme de la industria ([Vicki Boykis](https://vicki.substack.com/p/duo-the-push-and-the-bandits)).

**Por qué funciona.** Un personaje convierte a la app en "alguien" con quien tienes un compromiso. Y se comparte en redes sin pagar publicidad.

**En nuestra app.** Un personaje original, con humor pero sin burlarse de la fe. Ideas para explorar: una lámpara de aceite ("lámpara es a mis pies tu palabra", Salmo 119:105), una ovejita o una paloma. Dos o tres personajes secundarios dentro de los ejercicios para darle vida a las escenas. *(Decisión posterior: mascota Leo, el león, y elenco humano; ver sección 5.)*

### Ficha 10 — Monetización

**Cómo lo hace Duolingo.** Todo el curso es gratis, con anuncios. La suscripción (Super, y Max con IA) quita anuncios y da vidas ilimitadas, práctica personalizada y funciones extra. El muro de pago cambia su primer beneficio según desde dónde llegaste ([AI First Designer](https://adplist.substack.com/p/how-duolingo-pushes-users-from-freemium?open=false)).

**Evidencia.** En Q1 2026 los ingresos por suscripción fueron 251 millones de dólares, 31% más que el año anterior. Aun así decidieron liberar funciones antes pagas, apostando a que un usuario con hábito vale más a largo plazo ([The Next Web](https://thenextweb.com/news/duolingo-engagement-over-monetization-ai-language)).

**Por qué funciona.** Primero el hábito, después el cobro. Quien ya practica a diario paga por quitar fricción, no por acceder al contenido.

**En nuestra app.** Todo el camino de versículos gratis, siempre. Plan pago a futuro con: sin anuncios, protectores de racha ilimitados, repaso personalizado de tus versículos débiles, más versiones de la Biblia y modo audio. Muro de pago contextual.

### Ficha 11 — Cultura de experimentos

**Cómo lo hace Duolingo.** "Probar todo" es un principio de la empresa. Cada cambio sale primero a un grupo pequeño y se compara contra el grupo que no lo tiene.

**Evidencia.** Usan pruebas A/B para casi todo: gamificación, contenido, la página de compra de Super y las notificaciones ([Luis von Ahn, vía deceptive.design](https://www.deceptive.design/brands/duolingo)). Solo la racha lleva más de 600 experimentos ([Lenny's](https://www.lennysnewsletter.com/p/behind-the-product-duolingo-streaks)). Su ex-CPO resume: cuando encuentras una palanca de crecimiento, quédate con ella y exprime todo su jugo iterando ([Amplitude AMA](https://amplitude.com/community/events/ama-jorge-mazal-duolingo.md)).

**Por qué funciona.** Las opiniones se reemplazan por datos. Mil mejoras pequeñas acumuladas son lo que nadie puede copiar rápido.

**En nuestra app.** Desde el MVP: analítica de eventos, banderas para activar funciones por grupos y una métrica norte (usuarios que vuelven al día siguiente). Ningún cambio grande sin experimento.

### Lo que NO copiamos

- **Castigar al que acierta.** La energía de Duolingo frena incluso las lecciones perfectas y fue su cambio más odiado.
- **XP fácil que no enseña.** Hay usuarios que acumulan puntos con práctica sencilla sin aprender de verdad ([PCWorld](https://www.pcworld.com/article/2924235/duolingo-got-easier-when-i-paid-for-it-that-was-the-problem.html)). En nuestra app, el XP grande se gana recitando de memoria, no tocando opciones.
- **Pagar para reparar la racha** desde el inicio: se percibe como trampa. Primero protectores gratis.
- **Culpa excesiva.** Humor sí; manipulación que haga sentir mal a alguien por su fe, no.

### Siguientes pasos (al momento del documento)

- [ ] Documento de fundamentos científicos: memorización, aprendizaje lúdico y mecánicas de redes sociales aplicadas.
- [ ] Banco de versículos de la Fase 1 (unos 150) con tema, longitud y dificultad.
- [ ] Definir personaje y nombre de la app.
- [ ] Diseño de las pantallas clave: camino, lección, celebración, racha y liga.

### Fuentes

- [Duolingo — carta a accionistas Q3 2026 (SEC)](https://www.sec.gov/Archives/edgar/data/0001562088/000162828026069474/q3fy26duolingo9-30x26share.htm)
- [Duolingo — carta a accionistas Q2 2026](https://duolingo.gcs-web.com/static-files/3c8277ee-bc94-4f5d-9b77-0db3e46f88b8)
- [Settles & Meeder — A Trainable Spaced Repetition Model (ACL 2016)](https://preview.aclanthology.org/naacl24-info/P16-1174)
- [Yancey & Settles — Bandit para notificaciones (KDD 2020)](https://research.Duolingo.com/papers/yancey.kdd20.pdf)
- [Duolingo Research](https://research.duolingo.com/)
- [IEEE Spectrum — Birdbrain](https://spectrum.ieee.org/duolingo)
- [Blog Duolingo — Improving the streak](https://blog.duolingo.com/improving-the-streak)
- [Blog Duolingo — Streak research](https://blog.duolingo.com/duolingo-streak-research/)
- [Blog Duolingo — Leagues](https://blog.duolingo.com/duolingo-leagues-leaderboards/)
- [Lenny's Newsletter — How Duolingo reignited user growth](https://www.lennysnewsletter.com/p/how-duolingo-reignited-user-growth)
- [Lenny's Newsletter — Duolingo streaks](https://www.lennysnewsletter.com/p/duolingo-streaks)
- [First Round Review — A/B testing en Duolingo](https://review.firstround.com/the-tenets-of-a-b-testing-from-duolingos-master-growth-hacker.md)
- [Reach Capital — Jorge Mazal](https://www.reachcapital.com/?p=5907)
- [TechCrunch — Duolingo y la gamificación](https://techcrunch.com/?p=2145036)
- [The Next Web — hábito sobre monetización](https://thenextweb.com/news/duolingo-engagement-over-monetization-ai-language)
- [Android Authority — sistema de energía](https://www.androidauthority.com/quitting-duolingo-energy-system-3599842/)

---

## 7. Documento: Fundamentos científicos — memorización, aprendizaje lúdico y hábito

Nov 26, 2026 · @Jack Ramirez · https://claude.ai/artifact/XpKkwF14Ly7DpDo8qjw1S3

### Resumen

Más de un siglo de investigación coincide en dos técnicas como las que más fijan la memoria: obligarse a recordar (práctica de recuperación) y repasar espaciado en el tiempo. Releer y subrayar, que es lo que hace casi todo el mundo, funcionan poco.

La regla que manda en la app: **el objetivo es memorizar; el juego y el hábito son el vehículo.** Cada mecánica adictiva tiene que empujar a la persona a recordar un versículo, no solo a tocar la pantalla.

### Qué técnicas de estudio funcionan

La revisión más citada evaluó 10 técnicas comunes y solo dos sacaron utilidad alta: autoevaluarse y repartir la práctica en el tiempo ([Dunlosky et al., 2013](https://www.psychologicalscience.org/journals/pspi/1529100612453266/); [resumen Duke](https://scholars.duke.edu/publication/954654)).

| Técnica | Utilidad | Uso en la app |
| --- | --- | --- |
| Práctica de recuperación (autoevaluarse) | Alta | Núcleo de cada lección |
| Práctica distribuida (espaciada) | Alta | Motor de repaso |
| Interrogación elaborativa (¿por qué dice esto?) | Moderada | Pregunta corta de contexto |
| Autoexplicación | Moderada | Opcional, en versículos largos |
| Práctica intercalada (mezclar temas) | Moderada | Repasos que mezclan unidades |
| Resumir | Baja | No |
| Subrayar | Baja | No |
| Palabra clave mnemotécnica | Baja | Solo para citas difíciles |
| Imágenes para textos | Baja | Ilustración de apoyo, no ejercicio |
| Releer | Baja | Solo la primera exposición |

### Las dos técnicas reina

**Práctica de recuperación.** En el experimento clásico, quien leyó un texto una vez y luego intentó recordarlo tres veces recordaba 61% una semana después; quien solo lo releyó recordaba 40% ([Roediger & Karpicke, 2006](https://source.wustl.edu/2006/03/repeated-testtaking-better-for-retention-than-repeated-studying-research-shows/)). A los 5 minutos ganaba releer: por eso releer se siente mejor, pero se olvida antes ([PubMed](https://pubmed.ncbi.nlm.nih.gov/16507066/)).

**Repetición espaciada.** El efecto viene desde Ebbinghaus (1885). Un metaanálisis reunió 839 mediciones en 317 experimentos ([Cepeda et al., 2006](https://escholarship.org/content/qt3rr6q10c/qt3rr6q10c.pdf?t=lnr1h0)), y con el intervalo óptimo el recuerdo final mejoró hasta 150% ([Cepeda et al., 2009](https://digitalcommons.usf.edu/psy_facpub/1764)). El intervalo ideal crece con el tiempo que quieres recordar: si es para siempre, los repasos se van alargando.

**Qué implica.** Cada lección es sobre todo recordar, no leer. Y el versículo vuelve en días crecientes: por ejemplo 1, 3, 7, 16, 35 días, ajustados a cómo le va a cada persona.

### Técnicas para memorizar textos literales

Un versículo se memoriza palabra por palabra, no solo su idea. Estas son las técnicas que mejor encajan, de más a menos evidencia:

| Técnica | Qué es | Evidencia | Ejercicio en la app |
| --- | --- | --- | --- |
| Pistas que se desvanecen | Se quitan letras o palabras poco a poco hasta recordar sin ayuda | Fuerte: recordar con pistas pobres fija más que con pistas completas ([Psychonomic Bulletin, 2017](https://link.springer.com/10.3758/s13423-017-1366-9)); el "método de pistas que se desvanecen" funcionó incluso en pacientes con daño de memoria ([Glisky et al., 1986](https://pubmed.ncbi.nlm.nih.gov/3755140/)) | Huecos → primeras letras → nada |
| Fragmentación (chunking) | Partir el texto en frases cortas y unirlas | Principio clásico de memoria de trabajo (Miller, 1956) | Ordenar fragmentos; aprender por partes los versículos largos |
| Decirlo en voz alta | Producir el texto con la voz | Efecto de producción: lo dicho en voz alta se recuerda mejor que lo leído en silencio (MacLeod y colegas, 2010) | Recitar con reconocimiento de voz |
| Método de primeras letras | Recordar el texto viendo solo la inicial de cada palabra | Muy usado para memorizar textos; poca evidencia formal propia, pero es un caso de pistas que se desvanecen | Ejercicio "P d a D a m…" |
| Palacio de la memoria | Ubicar ideas en lugares imaginados | Bueno para listas; poco útil para texto literal | Solo para orden de libros o citas |

### Aprendizaje lúdico

La gamificación sí mejora el aprendizaje, con efecto pequeño a moderado. El metaanálisis de referencia encontró efectos en lo que se aprende (g = 0,49), en la motivación (g = 0,36) y en el comportamiento ([Sailer & Homner, 2020](https://opus.bibliothek.uni-augsburg.de/opus4/frontdoor/index/index/docId/109056)).

Dos hallazgos de ese estudio que guían el diseño:

- **Una historia o mundo de ficción** alrededor del juego aumenta el efecto ([Springer](https://link.springer.com/article/10.1007/S10648-019-09498-W)).
- **Competir y colaborar a la vez** funciona mejor que solo competir.

La teoría detrás es la de autodeterminación (Ryan y Deci): la motivación dura cuando la persona siente que elige, que es capaz y que pertenece a un grupo. Los efectos de la gamificación sobre la motivación interna son inconsistentes ([Springer, 2023](https://link.springer.com/article/10.1007/s11423-023-10337-7)); por eso el juego debe reforzar el gusto de saberse el versículo, no reemplazarlo.

**Qué implica.** Un mundo propio con personajes. Ligas para competir y retos en equipo con amigos para colaborar. Elección de versión y de ruta para dar sensación de control.

### Mecánicas de redes sociales, trasladadas a memorizar

Las redes enganchan con un ciclo de cuatro pasos: disparador, acción, recompensa variable e inversión (modelo Hook de Nir Eyal). En Instagram: llega un aviso, publicas, recibes likes que varían cada vez y luego inviertes en tu perfil y tus seguidores ([Fortune](https://fortune.com/2017/01/11/nir-eyal-hook-model/)). La recompensa impredecible viene de los programas de refuerzo de Skinner, los mismos de las máquinas tragamonedas ([Medium](https://medium.com/@omforux25/the-hook-model-explained-how-to-build-habit-forming-products-f261abb3fb03)). El propio Eyal señala que el propósito y el sentido son de las recompensas variables más poderosas, y que las religiones las usan hace milenios.

La clave: cada mecánica la trasladamos de modo que **la acción que repite el usuario sea recordar**.

| Mecánica | Cómo la usan las redes | Cómo la usamos para memorizar |
| --- | --- | --- |
| Feed infinito de formato corto | Deslizar a otro video sin decidir | Feed de repaso: cada tarjeta es un versículo con huecos que completas antes de deslizar |
| Recompensa variable | Likes y comentarios que varían | Cofres sorpresa al terminar, XP doble aleatorio, versículo "raro" desbloqueado |
| Racha compartida | Rachas de Snapchat entre dos amigos | Racha con un amigo: los dos deben repasar cada día |
| Historias que expiran | Contenido que desaparece en 24 horas | Reto del día: un versículo que solo vale hasta medianoche |
| Validación social | Likes y seguidores | Reacciones de amigos cuando dominas un versículo |
| Inversión | Perfil, fotos y seguidores que no quieres perder | Tu colección de versículos dominados, visible y creciente |
| Compartir | Publicar para que otros vean | Tarjeta bonita "me sé Salmo 23" para compartir en historias |
| Disparador interno | Abrir la app por aburrimiento | Asociar la app a momentos fijos: despertar, fila, antes de dormir |

### Límites éticos

Queremos que la app sea adictiva por el hábito, no por la compulsión. Cuatro límites:

- **Sesiones con final.** El feed de repaso termina cuando acabas tus repasos del día; nada de scroll sin fin.
- **Sin apuestas.** Las recompensas variables se ganan practicando, nunca se compran ni se apuesta dinero.
- **Sin culpa espiritual.** Los recordatorios usan humor, nunca "Dios está decepcionado".
- **Menores de edad.** Si hay modo para niños, sin ligas con desconocidos ni chat abierto.

### Reglas de diseño para la app

1. **Recordar vale más que reconocer.** El XP grande se gana escribiendo o recitando de memoria; tocar opciones da poco.
2. **Toda lección retira pistas.** Texto completo → huecos → primeras letras → nada.
3. **Todo versículo vuelve.** El motor de repaso lo trae en intervalos crecientes hasta dominarlo, y de vez en cuando después.
4. **La cita se memoriza igual que el texto.**
5. **Voz en cada lección.** Al menos un ejercicio de decirlo en voz alta.
6. **Mezclar al repasar.** Los repasos combinan versículos de distintas unidades.
7. **Un mundo con personajes.** La ficción aumenta el efecto del juego.
8. **Competir y colaborar.** Ligas más rachas y retos con amigos.
9. **Cada mecánica de enganche termina en un acto de recordar.**
10. **Medir lo que importa.** Además de usuarios que vuelven, medir versículos recordados a 30 días.

### Fuentes

- [Dunlosky et al. (2013) — Psychological Science in the Public Interest](https://www.psychologicalscience.org/journals/pspi/1529100612453266/)
- [Dunlosky et al. — resumen Duke Scholars](https://scholars.duke.edu/publication/954654)
- [Roediger & Karpicke (2006) — Washington University](https://source.wustl.edu/2006/03/repeated-testtaking-better-for-retention-than-repeated-studying-research-shows/)
- [Roediger & Karpicke (2006) — PubMed](https://pubmed.ncbi.nlm.nih.gov/16507066/)
- [Cepeda et al. (2006) — metaanálisis de práctica distribuida](https://escholarship.org/content/qt3rr6q10c/qt3rr6q10c.pdf?t=lnr1h0)
- [Cepeda et al. (2009) — Optimizing distributed practice](https://digitalcommons.usf.edu/psy_facpub/1764)
- [Diminishing-cues retrieval practice (2017)](https://link.springer.com/10.3758/s13423-017-1366-9)
- [Glisky et al. (1986) — método de pistas que se desvanecen](https://pubmed.ncbi.nlm.nih.gov/3755140/)
- [Sailer & Homner (2020) — metaanálisis de gamificación](https://opus.bibliothek.uni-augsburg.de/opus4/frontdoor/index/index/docId/109056)
- [Gamificación y motivación intrínseca (2023)](https://link.springer.com/article/10.1007/s11423-023-10337-7)
- [Fortune — el modelo Hook de Nir Eyal](https://fortune.com/2017/01/11/nir-eyal-hook-model/)
- [Hook Model y refuerzo variable](https://medium.com/@omforux25/the-hook-model-explained-how-to-build-habit-forming-products-f261abb3fb03)

Miller (1956) y MacLeod y colegas (2010) se citan de memoria; falta abrir las fuentes originales.

---

## 8. Banco de versículos — Fase 1 (RV1909)

Hoja: https://claude.ai/artifact/TkNMF4tENRrStjpDxfRbYn · Copia en Excel adjunta: `banco_versiculos_fase1.xlsx`

159 versículos y pasajes, en 9 secciones y unidades de 6, ordenados por número de palabras dentro de cada sección. Dificultad: Fácil ≤15 palabras, Media 16–30, Difícil 31–50, Pasaje >50.

Fuentes: Clásico (por validar): 93; TMS Navegantes: 61; TMS Navegantes (Comenzando con Cristo): 5. Todos en estado «Por revisar».

### 1. Primeros pasos (18)

| # | Cita | Unidad | Dificultad | Pal. | Tema | Texto RV1909 |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Juan 11:35 | 1.1 | Fácil | 3 | Jesús | Y lloró Jesús. |
| 2 | 1 Tesalonicenses 5:17 | 1.1 | Fácil | 3 | Oración | Orad sin cesar. |
| 3 | Salmos 23:1 | 1.1 | Fácil | 7 | Cuidado de Dios | Jehová es mi pastor; nada me faltará. |
| 4 | Lucas 1:37 | 1.1 | Fácil | 7 | Poder de Dios | Porque ninguna cosa es imposible para Dios. |
| 5 | Filipenses 4:13 | 1.1 | Fácil | 8 | Fortaleza | Todo lo puedo en Cristo que me fortalece. |
| 6 | Salmos 150:6 | 1.1 | Fácil | 8 | Alabanza | Todo lo que respira alabe á JAH. Aleluya. |
| 7 | Juan 8:32 | 1.2 | Fácil | 9 | Verdad | Y conoceréis la verdad, y la verdad os libertará. |
| 8 | Génesis 1:1 | 1.2 | Fácil | 10 | Creación | En el principio crió Dios los cielos y la tierra. |
| 9 | 1 Juan 4:19 | 1.2 | Fácil | 10 | Amor de Dios | Nosotros le amamos á él, porque él nos amó primero. |
| 10 | 1 Juan 4:8 | 1.2 | Fácil | 12 | Amor de Dios | El que no ama, no conoce á Dios; porque Dios es amor. |
| 11 | Salmos 46:1 | 1.2 | Fácil | 12 | Refugio | Dios es nuestro amparo y fortaleza, nuestro pronto auxilio en las tribulaciones. |
| 12 | Salmos 118:24 | 1.2 | Fácil | 13 | Gozo | Este es el día que hizo Jehová: nos gozaremos y alegraremos en él. |
| 13 | Salmos 119:105 | 1.3 | Fácil | 12 | La Palabra | Lámpara es á mis pies tu palabra, y lumbrera á mi camino. |
| 14 | Juan 1:1 | 1.3 | Media | 17 | Jesús | En el principio era el Verbo, y el Verbo era con Dios, y el Verbo era Dios. |
| 15 | Mateo 19:26 | 1.3 | Media | 19 | Poder de Dios | Y mirándolos Jesús, les dijo: Para con los hombres imposible es esto; mas para con Dios todo es posible. |
| 16 | Juan 14:6 | 1.3 | Media | 20 | Jesús | Jesús le dice: Yo soy el camino, y la verdad, y la vida: nadie viene al Padre, sino por mí. |
| 17 | Juan 10:10 | 1.3 | Media | 25 | Vida | El ladrón no viene sino para hurtar, y matar, y destruir: yo he venido para que tengan vida, y para que la tengan en abundancia. |
| 18 | Juan 3:16 | 1.3 | Media | 30 | Amor de Dios | Porque de tal manera amó Dios al mundo, que ha dado á su Hijo unigénito, para que todo aquel que en él cree, no se pierda, mas tenga vida eterna. |

### 2. El evangelio (18)

| # | Cita | Unidad | Dificultad | Pal. | Tema | Texto RV1909 |
| --- | --- | --- | --- | --- | --- | --- |
| 19 | Romanos 3:23 | 2.1 | Fácil | 12 | Pecado | Por cuanto todos pecaron, y están destituídos de la gloria de Dios; |
| 20 | Romanos 5:8 | 2.1 | Media | 16 | Amor de Dios | Mas Dios encarece su caridad para con nosotros, porque siendo aún pecadores, Cristo murió por nosotros. |
| 21 | Hebreos 9:27 | 2.1 | Media | 18 | Juicio | Y de la manera que está establecido á los hombres que mueran una vez, y después el juicio; |
| 22 | 2 Corintios 5:21 | 2.1 | Media | 19 | Cruz | Al que no conoció pecado, hizo pecado por nosotros, para que nosotros fuésemos hechos justicia de Dios en él. |
| 23 | Romanos 6:23 | 2.1 | Media | 20 | Salvación | Porque la paga del pecado es muerte: mas la dádiva de Dios es vida eterna en Cristo Jesús Señor nuestro. |
| 24 | Juan 1:12 | 2.1 | Media | 22 | Hijos de Dios | Mas á todos los que le recibieron, dióles potestad de ser hechos hijos de Dios, á los que creen en su nombre: |
| 25 | Isaías 53:6 | 2.2 | Media | 23 | Pecado | Todos nosotros nos descarriamos como ovejas, cada cual se apartó por su camino: mas Jehová cargó en él el pecado de todos nosotros. |
| 26 | Romanos 10:9 | 2.2 | Media | 23 | Confesión | Que si confesares con tu boca al Señor Jesús, y creyeres en tu corazón que Dios le levantó de los muertos, serás salvo. |
| 27 | Romanos 8:1 | 2.2 | Media | 24 | Libertad | Ahora pues, ninguna condenación hay para los que están en Cristo Jesús, los que no andan conforme á la carne, mas conforme al espíritu. |
| 28 | Juan 3:3 | 2.2 | Media | 24 | Nuevo nacimiento | Respondió Jesús, y díjole: De cierto, de cierto te digo, que el que no naciere otra vez, no puede ver el reino de Dios. |
| 29 | Isaías 53:5 | 2.2 | Media | 25 | Cruz | Mas él herido fué por nuestras rebeliones, molido por nuestros pecados: el castigo de nuestra paz sobre él; y por su llaga fuimos nosotros curados. |
| 30 | Efesios 2:8-9 | 2.2 | Media | 26 | Gracia | Porque por gracia sois salvos por la fe; y esto no de vosotros, pues es don de Dios: No por obras, para que nadie se gloríe. |
| 31 | Tito 3:5 | 2.3 | Media | 28 | Gracia | No por obras de justicia que nosotros habíamos hecho, mas por su misericordia nos salvó, por el lavacro de la regeneración, y de la renovación del Espíritu Santo; |
| 32 | Apocalipsis 3:20 | 2.3 | Media | 28 | Invitación | He aquí, yo estoy á la puerta y llamo: si alguno oyere mi voz y abriere la puerta, entraré á él, y cenaré con él, y él conmigo. |
| 33 | 1 Pedro 3:18 | 2.3 | Media | 30 | Salvación | Porque también Cristo padeció una vez por los pecados, el justo por los injustos, para llevarnos á Dios, siendo á la verdad muerto en la carne, pero vivificado en espíritu; |
| 34 | Juan 5:24 | 2.3 | Difícil | 32 | Vida eterna | De cierto, de cierto os digo: El que oye mi palabra, y cree al que me ha enviado, tiene vida eterna; y no vendrá á condenación, mas pasó de muerte á vida. |
| 35 | 1 Juan 5:13 | 2.3 | Difícil | 33 | Seguridad | Estas cosas he escrito á vosotros que creéis en el nombre del Hijo de Dios, para que sepáis que tenéis vida eterna, y para que creáis en el nombre del Hijo de Dios. |
| 36 | 1 Juan 5:11-12 | 2.3 | Difícil | 39 | Seguridad | Y este es el testimonio: Que Dios nos ha dado vida eterna; y esta vida está en su Hijo. El que tiene al Hijo, tiene la vida: el que no tiene al Hijo de Dios, no tiene la vida. |

### 3. Promesas de Dios (18)

| # | Cita | Unidad | Dificultad | Pal. | Tema | Texto RV1909 |
| --- | --- | --- | --- | --- | --- | --- |
| 37 | Filipenses 4:19 | 3.1 | Media | 18 | Provisión | Mi Dios, pues, suplirá todo lo que os falta conforme á sus riquezas en gloria en Cristo Jesús. |
| 38 | Hebreos 13:5 | 3.1 | Media | 19 | Presencia | Sean las costumbres vuestras sin avaricia; contentos de lo presente; porque él dijo: No te desampararé, ni te dejaré. |
| 39 | Filipenses 1:6 | 3.1 | Media | 20 | Fidelidad | Estando confiado de esto, que el que comenzó en vosotros la buena obra, la perfeccionará hasta el día de Jesucristo; |
| 40 | 1 Juan 1:9 | 3.1 | Media | 21 | Perdón | Si confesamos nuestros pecados, él es fiel y justo para que nos perdone nuestros pecados, y nos limpie de toda maldad. |
| 41 | Lamentaciones 3:22-23 | 3.1 | Media | 23 | Fidelidad | Es por la misericordia de Jehová que no somos consumidos, porque nunca decayeron sus misericordias. Nuevas son cada mañana; grande es tu fidelidad. |
| 42 | Isaías 40:31 | 3.1 | Media | 24 | Fuerzas | Mas los que esperan á Jehová tendrán nuevas fuerzas; levantarán las alas como águilas; correrán, y no se cansarán; caminarán, y no se fatigarán. |
| 43 | Jeremías 29:11 | 3.2 | Media | 25 | Propósito | Porque yo sé los pensamientos que tengo acerca de vosotros, dice Jehová, pensamientos de paz, y no de mal, para daros el fin que esperáis. |
| 44 | Números 23:19 | 3.2 | Media | 25 | Fidelidad | Dios no es hombre, para que mienta; ni hijo de hombre para que se arrepienta: el dijo, ¿y no hará?; habló, ¿y no lo ejecutará? |
| 45 | Romanos 8:32 | 3.2 | Media | 25 | Provisión | El que aun á su propio Hijo no perdonó, antes le entregó por todos nosotros, ¿cómo no nos dará también con él todas las cosas? |
| 46 | Mateo 28:20 | 3.2 | Media | 26 | Presencia | Enseñándoles que guarden todas las cosas que os he mandado: y he aquí, yo estoy con vosotros todos los días, hasta el fin del mundo. Amén. |
| 47 | Romanos 8:28 | 3.2 | Media | 27 | Propósito | Y sabemos que á los que á Dios aman, todas las cosas les ayudan á bien, es á saber, á los que conforme al propósito son llamados. |
| 48 | Isaías 41:10 | 3.2 | Media | 28 | Presencia | No temas, que yo soy contigo; no desmayes, que yo soy tu Dios que te esfuerzo: siempre te ayudaré, siempre te sustentaré con la diestra de mi justicia. |
| 49 | Isaías 43:2 | 3.3 | Media | 29 | Presencia | Cuando pasares por las aguas, yo seré contigo; y por los ríos, no te anegarán. Cuando pasares por el fuego, no te quemarás, ni la llama arderá en ti. |
| 50 | Apocalipsis 21:4 | 3.3 | Difícil | 31 | Esperanza | Y limpiará Dios toda lágrima de los ojos de ellos; y la muerte no será más; y no habrá más llanto, ni clamor, ni dolor: porque las primeras cosas son pasadas. |
| 51 | 2 Corintios 12:9 | 3.3 | Difícil | 35 | Gracia | Y me ha dicho: Bástate mi gracia; porque mi potencia en la flaqueza se perfecciona. Por tanto, de buena gana me gloriaré más bien en mis flaquezas, porque habite en mí la potencia de Cristo. |
| 52 | 1 Corintios 10:13 | 3.3 | Difícil | 36 | Victoria | No os ha tomado tentación, sino humana: mas fiel es Dios, que no os dejará ser tentados más de lo que podéis llevar; antes dará también juntamente con la tentación la salida, para que podáis aguantar. |
| 53 | Romanos 8:38-39 | 3.3 | Difícil | 48 | Amor de Dios | Por lo cual estoy cierto que ni la muerte, ni la vida, ni ángeles, ni principados, ni potestades, ni lo presente, ni lo por venir, Ni lo alto, ni lo bajo, ni ninguna criatura nos podrá apartar del amor de Dios, que es en Cristo Jesús Señor nuestro. |
| 54 | Juan 14:2-3 | 3.3 | Difícil | 48 | Esperanza | En la casa de mi Padre muchas moradas hay: de otra manera os lo hubiera dicho: voy, pues, á preparar lugar para vosotros. Y si me fuere, y os aparejare lugar, vendré otra vez, y os tomaré á mí mismo: para que donde yo estoy, vosotros también estéis. |

### 4. Fortaleza y paz (20)

| # | Cita | Unidad | Dificultad | Pal. | Tema | Texto RV1909 |
| --- | --- | --- | --- | --- | --- | --- |
| 55 | Éxodo 14:14 | 4.1 | Fácil | 8 | Confianza | Jehová peleará por vosotros, y vosotros estaréis quedos. |
| 56 | 1 Pedro 5:7 | 4.1 | Fácil | 12 | Ansiedad | Echando toda vuestra solicitud en él, porque él tiene cuidado de vosotros. |
| 57 | Mateo 11:28 | 4.1 | Fácil | 15 | Descanso | Venid á mí todos los que estáis trabajados y cargados, que yo os haré descansar. |
| 58 | Proverbios 18:10 | 4.1 | Fácil | 15 | Refugio | Torre fuerte es el nombre de Jehová: á él correrá el justo, y será levantado. |
| 59 | Isaías 26:3 | 4.1 | Media | 17 | Paz | Tú le guardarás en completa paz, cuyo pensamiento en ti persevera; porque en ti se ha confiado. |
| 60 | Hebreos 2:18 | 4.1 | Media | 17 | Tentación | Porque en cuanto él mismo padeció siendo tentado, es poderoso para socorrer á los que son tentados. |
| 61 | Nahúm 1:7 | 4.2 | Media | 19 | Refugio | Bueno es Jehová para fortaleza en el día de la angustia; y conoce á los que en él confían. |
| 62 | Salmos 46:10 | 4.2 | Media | 20 | Quietud | Estad quietos, y conoced que yo soy Dios: ensalzado he de ser entre las gentes, ensalzado seré en la tierra. |
| 63 | 2 Timoteo 1:7 | 4.2 | Media | 20 | Valor | Porque no nos ha dado Dios el espíritu de temor, sino el de fortaleza, y de amor, y de templanza. |
| 64 | Salmos 27:1 | 4.2 | Media | 22 | Valor | Jehová es mi luz y mi salvación: ¿de quién temeré? Jehová es la fortaleza de mi vida: ¿de quién he de atemorizarme? |
| 65 | Proverbios 3:5-6 | 4.2 | Media | 23 | Dirección | Fíate de Jehová de todo tu corazón, y no estribes en tu prudencia. Reconócelo en todos tus caminos, y él enderezará tus veredas. |
| 66 | Juan 16:33 | 4.2 | Media | 23 | Victoria | Estas cosas os he hablado, para que en mí tengáis paz. En el mundo tendréis aflicción: mas confiad, yo he vencido al mundo. |
| 67 | Mateo 6:34 | 4.3 | Media | 23 | Ansiedad | Así que, no os congojéis por el día de mañana; que el día de mañana traerá su fatiga: basta al día su afán. |
| 68 | Salmos 121:1-2 | 4.3 | Media | 23 | Ayuda | Alzaré mis ojos á los montes, de donde vendrá mi socorro. Mi socorro viene de Jehová, que hizo los cielos y la tierra. |
| 69 | Romanos 15:13 | 4.3 | Media | 24 | Esperanza | Y el Dios de esperanza os llene de todo gozo y paz creyendo, para que abundéis en esperanza por la virtud del Espíritu Santo. |
| 70 | Josué 1:9 | 4.3 | Media | 25 | Valor | Mira que te mando que te esfuerces y seas valiente: no temas ni desmayes, porque Jehová tu Dios será contigo en donde quiera que fueres. |
| 71 | Juan 14:27 | 4.3 | Media | 26 | Paz | La paz os dejo, mi paz os doy: no como el mundo la da, yo os la doy. No se turbe vuestro corazón, ni tenga miedo. |
| 72 | Deuteronomio 31:6 | 4.3 | Media | 26 | Valor | Esforzaos y cobrad ánimo; no temáis, ni tengáis miedo de ellos: que Jehová tu Dios es el que va contigo: no te dejará ni te desamparará. |
| 73 | Salmos 91:1-2 | 4.4 | Media | 27 | Refugio | El que habita al abrigo del Altísimo, morará bajo la sombra del Omnipotente. Diré yo á Jehová: Esperanza mía, y castillo mío; mi Dios, en él confiaré. |
| 74 | Filipenses 4:6-7 | 4.4 | Difícil | 39 | Ansiedad | Por nada estéis afanosos; sino sean notorias vuestras peticiones delante de Dios en toda oración y ruego, con hacimiento de gracias. Y la paz de Dios, que sobrepuja todo entendimiento, guardará vuestros corazones y vuestros entendimientos en Cristo Jesús. |

### 5. Oración y la Palabra (16)

| # | Cita | Unidad | Dificultad | Pal. | Tema | Texto RV1909 |
| --- | --- | --- | --- | --- | --- | --- |
| 75 | Salmos 119:9 | 5.1 | Fácil | 11 | La Palabra | ¿Con qué limpiará el joven su camino? Con guardar tu palabra. |
| 76 | Salmos 119:11 | 5.1 | Fácil | 12 | La Palabra | En mi corazón he guardado tus dichos, para no pecar contra ti. |
| 77 | Mateo 7:7 | 5.1 | Fácil | 13 | Oración | Pedid, y se os dará; buscad, y hallaréis; llamad, y se os abrirá. |
| 78 | Romanos 10:17 | 5.1 | Fácil | 15 | Fe | Luego la fe es por el oir; y el oir por la palabra de Dios. |
| 79 | Mateo 18:20 | 5.1 | Media | 16 | Comunión | Porque donde están dos ó tres congregados en mi nombre, allí estoy en medio de ellos. |
| 80 | 2 Timoteo 3:16 | 5.1 | Media | 17 | La Palabra | Toda Escritura es inspirada divinamente y útil para enseñar, para redargüir, para corregir, para instituir en justicia, |
| 81 | Juan 16:24 | 5.2 | Media | 17 | Oración | Hasta ahora nada habéis pedido en mi nombre: pedid, y recibiréis, para que vuestro gozo sea cumplido. |
| 82 | Juan 15:7 | 5.2 | Media | 19 | Oración | Si estuviereis en mí, y mis palabras estuvieren en vosotros, pedid todo lo que quisiereis, y os será hecho. |
| 83 | Hebreos 11:1 | 5.2 | Media | 21 | Fe | Es pues la fe la sustancia de las cosas que se esperan, la demostración de las cosas que no se ven. |
| 84 | 1 Tesalonicenses 5:16-18 | 5.2 | Media | 23 | Gratitud | Estad siempre gozosos. Orad sin cesar. Dad gracias en todo; porque esta es la voluntad de Dios para con vosotros en Cristo Jesús. |
| 85 | Santiago 1:5 | 5.2 | Media | 25 | Sabiduría | Y si alguno de vosotros tiene falta de sabiduría, demándela á Dios, el cual da á todos abundantemente, y no zahiere; y le será dada. |
| 86 | Hebreos 11:6 | 5.2 | Difícil | 31 | Fe | Empero sin fe es imposible agradar á Dios; porque es menester que el que á Dios se allega, crea que le hay, y que es galardonador de los que le buscan. |
| 87 | Hebreos 10:24-25 | 5.3 | Difícil | 37 | Comunión | Y considerémonos los unos á los otros para provocarnos al amor y á las buenas obras; No dejando nuestra congregación, como algunos tienen por costumbre, mas exhortándonos; y tanto más, cuanto veis que aquel día se acerca. |
| 88 | 2 Crónicas 7:14 | 5.3 | Difícil | 39 | Oración | Si se humillare mi pueblo, sobre los cuales ni nombre es invocado, y oraren, y buscaren mi rostro, y se convirtieren de sus malos caminos; entonces yo oiré desde los cielos, y perdonaré sus pecados, y sanaré su tierra. |
| 89 | Hebreos 4:12 | 5.3 | Difícil | 43 | La Palabra | Porque la palabra de Dios es viva y eficaz, y más penetrante que toda espada de dos filos: y que alcanza hasta partir el alma, y aun el espíritu, y las coyunturas y tuétanos, y discierne los pensamientos y las intenciones del corazón. |
| 90 | Josué 1:8 | 5.3 | Difícil | 45 | La Palabra | El libro de aquesta ley nunca se apartará de tu boca: antes de día y de noche meditarás en él, para que guardes y hagas conforme á todo lo que en él está escrito: porque entonces harás prosperar tu camino, y todo te saldrá bien. |

### 6. Vida nueva y discipulado (27)

| # | Cita | Unidad | Dificultad | Pal. | Tema | Texto RV1909 |
| --- | --- | --- | --- | --- | --- | --- |
| 91 | Santiago 4:7 | 6.1 | Fácil | 11 | Victoria | Someteos pues á Dios; resistid al diablo, y de vosotros huirá. |
| 92 | Filipenses 1:21 | 6.1 | Fácil | 12 | Vida nueva | Porque para mí el vivir es Cristo, y el morir es ganancia. |
| 93 | Mateo 4:19 | 6.1 | Fácil | 13 | Discipulado | Y díceles: Venid en pos de mí, y os haré pescadores de hombres. |
| 94 | Colosenses 3:2 | 6.1 | Fácil | 14 | Mente renovada | Poned la mira en las cosas de arriba, no en las de la tierra. |
| 95 | Mateo 5:14 | 6.1 | Media | 16 | Testimonio | Vosotros sois la luz del mundo: una ciudad asentada sobre un monte no se puede esconder. |
| 96 | Colosenses 3:23 | 6.1 | Media | 16 | Trabajo | Y todo lo que hagáis, hacedlo de ánimo, como al Señor, y no á los hombres; |
| 97 | 1 Corintios 3:16 | 6.2 | Media | 16 | Espíritu Santo | ¿No sabéis que sois templo de Dios, y que el Espíritu de Dios mora en vosotros? |
| 98 | Mateo 6:33 | 6.2 | Media | 17 | Prioridades | Mas buscad primeramente el reino de Dios y su justicia, y todas estas cosas os serán añadidas. |
| 99 | 2 Corintios 4:5 | 6.2 | Media | 18 | Servicio | Porque no nos predicamos á nosotros mismos, sino á Jesucristo, el Señor; y nosotros vuestros siervos por Jesús. |
| 100 | Efesios 2:10 | 6.2 | Media | 20 | Propósito | Porque somos hechura suya, criados en Cristo Jesús para buenas obras, las cuales Dios preparó para que anduviésemos en ellas. |
| 101 | 2 Corintios 5:17 | 6.2 | Media | 21 | Vida nueva | De modo que si alguno está en Cristo, nueva criatura es: las cosas viejas pasaron; he aquí todas son hechas nuevas. |
| 102 | Marcos 10:45 | 6.2 | Media | 21 | Servicio | Porque el Hijo del hombre tampoco vino para ser servido, mas para servir, y dar su vida en rescate por muchos. |
| 103 | Lucas 9:23 | 6.3 | Media | 24 | Discipulado | Y decía á todos: Si alguno quiere venir en pos de mí, niéguese á sí mismo, y tome su cruz cada día, y sígame. |
| 104 | Hebreos 12:3 | 6.3 | Media | 24 | Perseverancia | Reducid pues á vuestro pensamiento á aquel que sufrió tal contradicción de pecadores contra sí mismo, porque no os fatiguéis en vuestros ánimos desmayando. |
| 105 | Romanos 1:16 | 6.3 | Media | 25 | Testimonio | Porque no me avergüenzo del evangelio: porque es potencia de Dios para salud á todo aquel que cree; al Judío primeramente y también al Griego. |
| 106 | 1 Corintios 2:12 | 6.3 | Media | 25 | Espíritu Santo | Y nosotros hemos recibido, no el espíritu del mundo, sino el Espíritu que es de Dios, para que conozcamos lo que Dios nos ha dado; |
| 107 | Romanos 12:1 | 6.3 | Media | 26 | Entrega | Así que, hermanos, os ruego por las misericordias de Dios, que presentéis vuestros cuerpos en sacrificio vivo, santo, agradable á Dios, que es vuestro racional culto. |
| 108 | 1 Corintios 15:58 | 6.3 | Media | 26 | Perseverancia | Así que, hermanos míos amados, estad firmes y constantes, creciendo en la obra del Señor siempre, sabiendo que vuestro trabajo en el Señor no es vano. |
| 109 | Juan 15:5 | 6.4 | Media | 26 | Permanecer | Yo soy la vid, vosotros los pámpanos: el que está en mí, y yo en él, éste lleva mucho fruto; porque sin mí nada podéis hacer. |
| 110 | Proverbios 3:9-10 | 6.4 | Media | 27 | Generosidad | Honra á Jehová de tu sustancia, y de las primicias de todos tus frutos; Y serán llenas tus trojes con abundancia, y tus lagares rebosarán de mosto. |
| 111 | Romanos 12:2 | 6.4 | Media | 28 | Mente renovada | Y no os conforméis á este siglo; mas reformaos por la renovación de vuestro entendimiento, para que experimentéis cuál sea la buena voluntad de Dios, agradable y perfecta. |
| 112 | Hechos 1:8 | 6.4 | Media | 30 | Testimonio | Mas recibiréis la virtud del Espíritu Santo que vendrá sobre vosotros; y me sereís testigos en Jerusalem, y en toda Judea, y Samaria, y hasta lo último de la tierra. |
| 113 | Juan 14:21 | 6.4 | Difícil | 33 | Obediencia | El que tiene mis mandamientos, y los guarda, aquél es el que me ama; y el que me ama, será amado de mi Padre, y yo le amaré, y me manifestaré á él. |
| 114 | 2 Corintios 9:6-7 | 6.4 | Difícil | 40 | Generosidad | Esto empero digo: El que siembra escasamente, también segará escasamente; y el que siembra en bendiciones, en bendiciones también segará. Cada uno dé como propuso en su corazón: no con tristeza, ó por necesidad; porque Dios ama el dador alegre. |
| 115 | Gálatas 2:20 | 6.5 | Difícil | 44 | Vida nueva | Con Cristo estoy juntamente crucificado, y vivo, no ya yo, mas vive Cristo en mí: y lo que ahora vivo en la carne, lo vivo en la fe del Hijo de Dios, el cual me amó, y se entregó á sí mismo por mí. |
| 116 | Mateo 28:19-20 | 6.5 | Difícil | 48 | Misión | Por tanto, id, y doctrinad á todos los Gentiles, bautizándolos en el nombre del Padre, y del Hijo, y del Espíritu Santo: Enseñándoles que guarden todas las cosas que os he mandado: y he aquí, yo estoy con vosotros todos los días, hasta el fin del mundo. Amén. |
| 117 | 1 Juan 2:15-16 | 6.5 | Pasaje | 58 | Mundo | No améis al mundo, ni las cosas que están en el mundo. Si alguno ama al mundo, el amor del Padre no está en él. Porque todo lo que hay en el mundo, la concupiscencia de la carne, y la concupiscencia de los ojos, y la soberbia de la vida, no es del Padre, mas es del mundo. |

### 7. Amor y carácter (20)

| # | Cita | Unidad | Dificultad | Pal. | Tema | Texto RV1909 |
| --- | --- | --- | --- | --- | --- | --- |
| 118 | Levítico 19:11 | 7.1 | Fácil | 11 | Honestidad | No hurtaréis, y no engañaréis, ni mentiréis ninguno á su prójimo. |
| 119 | Proverbios 4:23 | 7.1 | Fácil | 13 | Corazón | Sobre toda cosa guardada guarda tu corazón; porque de él mana la vida. |
| 120 | Juan 15:13 | 7.1 | Fácil | 14 | Amor | Nadie tiene mayor amor que este, que ponga alguno su vida por sus amigos. |
| 121 | 1 Juan 3:18 | 7.1 | Fácil | 15 | Amor | Hijitos míos, no amemos de palabra ni de lengua, sino de obra y en verdad. |
| 122 | Proverbios 22:6 | 7.1 | Fácil | 15 | Familia | Instruye al niño en su carrera: aun cuando fuere viejo no se apartará de ella. |
| 123 | Salmos 51:10 | 7.1 | Media | 16 | Corazón | Crea en mí, oh Dios, un corazón limpio; y renueva un espíritu recto dentro de mí. |
| 124 | Efesios 5:3 | 7.2 | Media | 17 | Pureza | Pero fornicación y toda inmundicia, ó avaricia, ni aun se nombre entre vosotros, como conviene á santos; |
| 125 | Hechos 24:16 | 7.2 | Media | 18 | Honestidad | Y por esto, procuro yo tener siempre conciencia sin remordimiento acerca de Dios y acerca de los hombres. |
| 126 | 1 Pedro 2:11 | 7.2 | Media | 20 | Pureza | Amados, yo os ruego como á extranjeros y peregrinos, os abstengáis de los deseos carnales que batallan contra el alma, |
| 127 | 1 Corintios 13:13 | 7.2 | Media | 20 | Amor | Y ahora permanecen la fe, la esperanza, y la caridad, estas tres: empero la mayor de ellas es la caridad. |
| 128 | Gálatas 5:22-23 | 7.2 | Media | 21 | Fruto del Espíritu | Mas el fruto del Espíritu es: caridad, gozo, paz, tolerancia, benignidad, bondad, fe, Mansedumbre, templanza: contra tales cosas no hay ley. |
| 129 | Efesios 4:32 | 7.2 | Media | 22 | Perdón | Antes sed los unos con los otros benignos, misericordiosos, perdonándoos los unos á los otros, como también Dios os perdonó en Cristo. |
| 130 | Mateo 5:16 | 7.3 | Media | 24 | Buenas obras | Así alumbre vuestra luz delante de los hombres, para que vean vuestras obras buenas, y glorifiquen á vuestro Padre que está en los cielos. |
| 131 | Miqueas 6:8 | 7.3 | Media | 29 | Justicia | Oh hombre, él te ha declarado qué sea lo bueno, y qué pida de ti Jehová: solamente hacer juicio, y amar misericordia, y humillarte para andar con tu Dios. |
| 132 | Romanos 4:20-21 | 7.3 | Difícil | 32 | Fe | Tampoco en la promesa de Dios dudó con desconfianza: antes fué esforzado en fe, dando gloria á Dios, Plenamente convencido de que todo lo que había prometido, era también poderoso para hacerlo. |
| 133 | Filipenses 2:3-4 | 7.3 | Difícil | 35 | Humildad | Nada hagáis por contienda ó por vanagloria; antes bien en humildad, estimándoos inferiores los unos á los otros: No mirando cada uno á lo suyo propio, sino cada cual también á lo de los otros. |
| 134 | Gálatas 6:9-10 | 7.3 | Difícil | 35 | Buenas obras | No nos cansemos, pues, de hacer bien; que á su tiempo segaremos, si no hubiéremos desmayado. Así que, entre tanto que tenemos tiempo, hagamos bien á todos, y mayormente á los domésticos de la fe. |
| 135 | Filipenses 4:8 | 7.3 | Difícil | 38 | Pensamientos | Por lo demás, hermanos, todo lo que es verdadero, todo lo honesto, todo lo justo, todo lo puro, todo lo amable, todo lo que es de buen nombre; si hay virtud alguna, si alguna alabanza, en esto pensad. |
| 136 | Juan 13:34-35 | 7.4 | Difícil | 40 | Amor | Un mandamiento nuevo os doy: Que os améis unos á otros: como os he amado, que también os améis los unos á los otros. En esto conocerán todos que sois mis discípulos, si tuviereis amor los unos con los otros. |
| 137 | 1 Pedro 5:5-6 | 7.4 | Difícil | 44 | Humildad | Igualmente, mancebos, sed sujetos á los ancianos; y todos sumisos unos á otros, revestíos de humildad; porque Dios resiste á los soberbios, y da gracia á los humildes. Humillaos pues bajo la poderosa mano de Dios, para que él os ensalce cuando fuere tiempo; |

### 8. Alabanza (14)

| # | Cita | Unidad | Dificultad | Pal. | Tema | Texto RV1909 |
| --- | --- | --- | --- | --- | --- | --- |
| 138 | Proverbios 16:3 | 8.1 | Fácil | 10 | Planes | Encomienda á Jehová tus obras, y tus pensamientos serán afirmados. |
| 139 | Salmos 34:8 | 8.1 | Fácil | 14 | Bondad de Dios | Gustad, y ved que es bueno Jehová: dichoso el hombre que confiará en él. |
| 140 | Salmos 37:4 | 8.1 | Fácil | 15 | Deleite | Pon asimismo tu delicia en Jehová, y él te dará las peticiones de tu corazón. |
| 141 | Salmos 139:14 | 8.1 | Media | 16 | Identidad | Te alabaré; porque formidables, maravillosas son tus obras: estoy maravillado, y mi alma lo conoce mucho. |
| 142 | Eclesiastés 3:1 | 8.1 | Media | 18 | Tiempos | Para todas las cosas hay sazón, y todo lo que se quiere debajo del cielo, tiene su tiempo: |
| 143 | Génesis 1:27 | 8.1 | Media | 19 | Identidad | Y crió Dios al hombre á su imagen, á imagen de Dios lo crió; varón y hembra los crió. |
| 144 | Sofonías 3:17 | 8.2 | Media | 22 | Amor de Dios | Jehová en medio de ti, poderoso, él salvará; gozaráse sobre ti con alegría, callará de amor, se regocijará sobre ti con cantar. |
| 145 | Salmos 103:1-2 | 8.2 | Media | 25 | Alabanza | Bendice, alma mía, á Jehová; y bendigan todas mis entrañas su santo nombre. Bendice, alma mía á Jehová, y no olvides ninguno de sus beneficios. |
| 146 | Efesios 3:20 | 8.2 | Media | 27 | Poder de Dios | Y á Aquel que es poderoso para hacer todas las cosas mucho más abundantemente de lo que pedimos ó entendemos, por la potencia que obra en nosotros, |
| 147 | Isaías 9:6 | 8.2 | Media | 29 | Jesús | Porque un niño nos es nacido, hijo nos es dado; y el principado sobre su hombro: y llamaráse su nombre Admirable, Consejero, Dios fuerte, Padre eterno, Príncipe de paz. |
| 148 | Números 6:24-26 | 8.2 | Media | 29 | Bendición | Jehová te bendiga, y te guarde: Haga resplandecer Jehová su rostro sobre ti, y haya de ti misericordia: Jehová alce á ti su rostro, y ponga en ti paz. |
| 149 | Efesios 6:10-11 | 8.2 | Difícil | 33 | Victoria | Por lo demás, hermanos míos, confortaos en el Señor, y en la potencia de su fortaleza. Vestíos de toda la armadura de Dios, para que podáis estar firmes contra las asechanzas del diablo. |
| 150 | Isaías 55:8-9 | 8.3 | Difícil | 39 | Grandeza de Dios | Porque mis pensamientos no son vuestros pensamientos, ni vuestros caminos mis caminos, dijo Jehová. Como son más altos los cielos que la tierra, así son mis caminos más altos que vuestros caminos, y mis pensamientos más que vuestros pensamientos. |
| 151 | Hebreos 12:1-2 | 8.3 | Pasaje | 66 | Perseverancia | Por tanto nosotros también, teniendo en derredor nuestro una tan grande nube de testigos, dejando todo el peso del pecado que nos rodea, corramos con paciencia la carrera que nos es propuesta, Puestos los ojos en al autor y consumador de la fe, en Jesús; el cual, habiéndole sido propuesto gozo, sufrió la cruz, menospreciando la vergüenza, y sentóse á la diestra del trono de Dios. |

### 9. Pasajes completos (8)

| # | Cita | Unidad | Dificultad | Pal. | Tema | Texto RV1909 |
| --- | --- | --- | --- | --- | --- | --- |
| 152 | Mateo 22:37-39 | 9.1 | Difícil | 46 | Gran mandamiento | Y Jesús le dijo: Amarás al Señor tu Dios de todo tu corazón, y de toda tu alma, y de toda tu mente. Este es el primero y el grande mandamiento. Y el segundo es semejante á éste: Amarás á tu prójimo como á ti mismo. |
| 153 | 1 Corintios 13:4-7 | 9.1 | Pasaje | 57 | El amor | La caridad es sufrida, es benigna; la caridad no tiene envidia, la caridad no hace sinrazón, no se ensancha; No es injuriosa, no busca lo suyo, no se irrita, no piensa el mal; No se huelga de la injusticia, mas se huelga de la verdad; Todo lo sufre, todo lo cree, todo lo espera, todo lo soporta. |
| 154 | Juan 14:1-3 | 9.1 | Pasaje | 60 | Esperanza | No se turbe vuestro corazón: creéis en Dios, creed también en mí. En la casa de mi Padre muchas moradas hay: de otra manera os lo hubiera dicho: voy, pues, á preparar lugar para vosotros. Y si me fuere, y os aparejare lugar, vendré otra vez, y os tomaré á mí mismo: para que donde yo estoy, vosotros también estéis. |
| 155 | Salmos 1:1-3 | 9.1 | Pasaje | 72 | Salmo 1 | Bienaventurado el varón que no anduvo en consejo de malos, ni estuvo en camino de pecadores, ni en silla de escarnecedores se ha sentado; Antes en la ley de Jehová está su delicia, y en su ley medita de día y de noche. Y será como el árbol plantado junto á arroyos de aguas, que da su fruto en su tiempo, y su hoja no cae; y todo lo que hace, prosperará. |
| 156 | Mateo 6:9-13 | 9.1 | Pasaje | 73 | Padre Nuestro | Vosotros pues, oraréis así: Padre nuestro que estás en los cielos, santificado sea tu nombre. Venga tu reino. Sea hecha tu voluntad, como en el cielo, así también en la tierra. Danos hoy nuestro pan cotidiano. Y perdónanos nuestras deudas, como también nosotros perdonamos á nuestros deudores. Y no nos metas en tentación, mas líbranos del mal: porque tuyo es el reino, y el poder, y la gloria, por todos los siglos. Amén. |
| 157 | Mateo 5:3-10 | 9.1 | Pasaje | 91 | Bienaventuranzas | Bienaventurados los pobres en espíritu: porque de ellos es el reino de los cielos. Bienaventurados los que lloran: porque ellos recibirán consolación. Bienaventurados los mansos: porque ellos recibirán la tierra por heredad. Bienaventurados los que tienen hambre y sed de justicia: porque ellos serán hartos. Bienaventurados los misericordiosos: porque ellos alcanzarán misericordia. Bienaventurados los de limpio corazón: porque ellos verán á Dios. Bienaventurados los pacificadores: porque ellos serán llamados hijos de Dios. Bienaventurados los que padecen persecución por causa de la justicia: porque de ellos es el reino de los cielos. |
| 158 | Salmos 121:1-8 | 9.2 | Pasaje | 94 | Salmo 121 | Alzaré mis ojos á los montes, de donde vendrá mi socorro. Mi socorro viene de Jehová, que hizo los cielos y la tierra. No dará tu pie al resbaladero; ni se dormirá el que te guarda. He aquí, no se adormecerá ni dormirá el que guarda á Israel. Jehová es tu guardador: Jehová es tu sombra á tu mano derecha. El sol no te fatigará de día, ni la luna de noche. Jehová te guardará de todo mal: él guardará tu alma. Jehová guardará tu salida y tu entrada, desde ahora y para siempre. |
| 159 | Salmos 23:1-6 | 9.2 | Pasaje | 102 | Salmo 23 | Jehová es mi pastor; nada me faltará. En lugares de delicados pastos me hará yacer: junto á aguas de reposo me pastoreará. Confortará mi alma; guiaráme por sendas de justicia por amor de su nombre. Aunque ande en valle de sombra de muerte, no temeré mal alguno; porque tú estarás conmigo: tu vara y tu cayado me infundirán aliento. Aderezarás mesa delante de mí, en presencia de mis angustiadores: ungiste mi cabeza con aceite: mi copa está rebosando. Ciertamente el bien y la misericordia me seguirán todos los días de mi vida: y en la casa de Jehová moraré por largos días. |
---

## 9. Archivos del lienzo de diseño

Lienzo: https://claude.ai/artifact/Q1yhiTy729RPx3mbydwT63 — «TriBlia — Leo y primeras pantallas». Los archivos fuente van en `triblia_lienzo.zip`.

### Propuesta 1

| Archivo | Pantalla | Tamaño | Interactivo |
| --- | --- | --- | --- |
| Main.dc.html | Leo — hoja de personaje | 1280×760 | No |
| Leo.dc.html | Leo (componente) | 200×200 | No |
| Camino.dc.html | Camino | 390×844 | No |
| Leccion.dc.html | Lección | 390×844 | No |
| Celebracion.dc.html | Lección completa y racha | 390×844 | No |

### Propuesta 2

| Archivo | Pantalla | Tamaño | Interactivo |
| --- | --- | --- | --- |
| Leo2.dc.html | Leo v2 (componente) | 240×240 | No |
| Mapa2.dc.html | Mapa — Mundo 1: El Jardín | 390×844 | Sí |
| Leccion2.dc.html | Lección | 390×844 | Sí |
| Victoria2.dc.html | Victoria y racha | 390×844 | Sí |

### Propuesta 3 (adultos)

| Archivo | Pantalla | Tamaño | Interactivo |
| --- | --- | --- | --- |
| Leo3.dc.html | Leo — emblema (componente) | 240×240 | No |
| Inicio3.dc.html | Inicio | 390×844 | Sí |
| Leccion3.dc.html | Lección | 390×844 | Sí |
| Logro3.dc.html | Versículo dominado | 390×844 | Sí |

### Propuesta 4 (Leo + elenco)

| Archivo | Pantalla | Tamaño | Interactivo |
| --- | --- | --- | --- |
| Leo4.dc.html | Leo provisional (componente) | 260×320 | No |
| Emociones4.dc.html | Leo — hoja de emociones | 1280×720 | No |
| Leccion4.dc.html | Lección jugable — dale Play | 390×844 | Sí |
| Persona5.dc.html | Persona provisional (componente) | 200×220 | No |
| Elenco5.dc.html | Elenco | 1280×860 | No |
| Camino5.dc.html | Camino (inicio) — toca el nodo naranja | 390×844 | Sí |

Paleta P4: UI blanca, tipografía Nunito, azul #3B82F6, verde #22C55E, rojo #EF4444, naranja fuego #FF6A1A.
