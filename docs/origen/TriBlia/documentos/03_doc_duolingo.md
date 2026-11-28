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

