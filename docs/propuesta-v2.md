# Propuesta v2: reestructurar TriBlia

Estado: propuesta para revisar antes de construir (28/11/2026). Lo que es decisión tuya va marcado **[decidir]**.

**Avance (28/11/2026):** la fase A está construida para revisar. Decidido: se sale solo con la RV1909 mientras se tramitan las licencias (RVR1960, NTV y NVI aparecen en la app como "muy pronto"); los 4 niveles y las 12 categorías se construyeron tal como están aquí para verlos en la app. El banco se arma con `content/tools/build_bank.py` desde `content/tools/curriculo.py`. Los niveles no se asignan solo por largo: cada categoría se reparte en tercios entre Semilla, Raíz y Tronco (la fama adelanta), y los pasajes de más de 50 palabras van a Fruto. Así cada categoría tiene unidad en cada nivel.

Base de esta propuesta:
- [El estudio REA de Duolingo](laboratorio/duolingo-compras-retencion.md).
- Un estudio de los juegos con más retención (Candy Crush, Clash Royale, Preguntados, Wordle, Royal Match, Monopoly Go, Pokémon GO, Kahoot, Subway Surfers), hecho con análisis publicados porque los juegos no están instalados para hacerles REA. Las fuentes están en la sección 11.
- Una investigación de métodos para memorizar Escritura, de los versículos más leídos y de las licencias de las tres versiones.

Regla de todo el documento: **nos basamos, no copiamos.** De cada juego se toma la lógica que hace volver a la gente. Nombres, arte, textos, personajes y sonidos son nuestros.

---

## 1. Qué tomamos de cada uno

| De | Tomamos | No tomamos |
| --- | --- | --- |
| **Duolingo** | Camino con un solo paso encendido, lecciones cortas, racha con protector, ligas semanales, motor de repaso, la regla de pedir que el usuario recuerde en vez de solo reconocer | Energía que frena al que acierta, XP fácil que no enseña |
| **Candy Crush** | Mapa por episodios donde siempre se ve el siguiente nodo. Dificultad ajustada con datos, para que un nivel sea difícil sin dejar de ser divertido: King mide cuánta gente pasa y cuánta abandona, y cada mes corrige los peores niveles. Obstáculos nuevos de a uno. Estrellas por nivel. Festejo final grande | Vender movimientos en el momento de frustración, vidas que bloquean |
| **Clash Royale** | Partidas de 3 minutos, colección de cartas que suben de nivel, metas por arenas, clanes que se ayudan, temporadas con pista de premios | Cofres con temporizador para obligar a volver, y suerte (Supercell mismo los retiró en 2025) |
| **Preguntados** (hit latinoamericano) | Duelos asíncronos, coronas por categoría | La ruleta al azar |
| **Wordle** | Un reto al día igual para todos, con resultado para compartir sin revelar la respuesta | — |
| **Pokémon GO** | Sellos que no tienen que ser seguidos: 7 de 10 días, sin miedo a romper nada | — |
| **Kahoot** | Juego en vivo en grupo con podio por equipos | — |
| **Monopoly Go** | Álbum por temporada | Venta y presión de fecha límite |

La lección de aprendizaje que une todo: **recordar de memoria vale más que volver a leer, y la dificultad sale de quitar pistas, nunca del azar** (Roediger y Karpicke 2006).

---

## 2. Versiones de la Biblia: eliges una y todo sale en esa

### Cómo funciona para el usuario

1. Al abrir la app por primera vez eliges la versión: **Reina-Valera 1960, Nueva Traducción Viviente o Nueva Versión Internacional**.
2. Desde ahí, Jessica, que eligió NTV, ve y practica **todo** en NTV: lecciones, ejercicios, audio, duelos y reto diario.
3. Puedes cambiar de versión en Ajustes. **[decidir]** qué pasa con el progreso al cambiar. Propuesta: el camino se conserva (sigues en la misma unidad), pero la memoria es por versión, porque memorizar palabra por palabra en NVI no es lo mismo que en RVR1960. Los versículos que dominabas pasan a "por reforzar" en la nueva versión, y el motor de repaso los trae pronto.

### Cómo se construye

- El banco guarda **un texto por versión** para cada versículo, con su conteo de palabras por versión. El generador de ejercicios de la API ya arma las lecciones a partir del texto, así que sirve igual para cualquier versión: los distractores, el orden y las primeras letras salen de la versión elegida.
- Un versículo puede cambiar de tamaño según la versión. Filipenses 4:13 tiene 8 palabras en RVR1960 y unas 14 en NTV. El currículo es el mismo, y las reglas de nivel y de "bonus corto" (sección 4) se aplican con el conteo de la versión elegida.

### Licencias: el punto que define la fecha

Ya lo habíamos visto al principio, pero se confirmó con más detalle. **Las tres versiones tienen derechos, y ninguna permite usarse gratis en una app que cobra suscripción.** El límite gratuito de cada una (unos 500 versículos) es solo para usos no comerciales o citas en libros.

| Versión | Dueño | Para una app | Viabilidad |
| --- | --- | --- | --- |
| **NTV** | Tyndale | Está en la lista de licencia comercial de API.Bible (plan Pro desde 29 USD/mes más una tarifa por usuarios), o directo con Tyndale | **La más viable** |
| **RVR1960** | Sociedades Bíblicas Unidas (la tramita la American Bible Society) | Apps móviles requieren permiso escrito: formulario a licensing@americanbible.org con pasajes, porcentaje del texto, distribución y precio. El nombre "Reina-Valera 1960" es marca registrada | Posible, con trámite |
| **NVI** | Biblica | No está en API.Bible comercial. Hay indicios de que Biblica no licencia uso sin conexión en apps móviles (no se pudo confirmar: su página bloquea) | **La más difícil** |

YouVersion Platform y Bible Brain son gratis, pero **prohíben** apps con suscripción o muros de pago, así que no sirven con TriBlia Plus.

**Recomendación:**
1. Construir la app ya con selección de versión.
2. Pedir las tres licencias en paralelo, empezando por NTV.
3. Mientras llegan, lanzar con RV1909 (dominio público, la de hoy) y una versión moderna de licencia abierta como segunda opción: *Palabra de Dios para ti* (CC BY, solo pide atribución) o *Biblica Open Nueva Biblia Viva* (CC BY-SA).

**[decidir]** si salimos con dos versiones abiertas mientras llegan las licencias, o esperamos.

---

## 3. "¿En qué nivel estás?": prueba de ubicación

En el onboarding, después de elegir versión y meta diaria, hay una prueba de unos 2 minutos. Son 6 versículos de dificultad creciente en tu versión (Juan 3:16, Salmo 23:1, Jeremías 29:11, Proverbios 3:5-6, Josué 1:9 y Salmo 23:1-3). Hay que completar los huecos.

| Nivel | Qué tiene | Palabras | Entras si aciertas |
| --- | --- | --- | --- |
| **Semilla** | Los más conocidos, una sola idea | 10–20 | 0–2 |
| **Raíz** | Conocidos, con dos partes o paralelismo | 15–30 | 3–4 |
| **Tronco** | Menos familiares o con promesa y condición, en 2–3 versículos | 25–50 | 5 |
| **Fruto** | Pasajes completos: Salmo 23, Salmo 1, Salmo 121, Padre Nuestro, 1 Corintios 13:4-7, Isaías 53:4-6, Bienaventuranzas | 50+ | 6 |

- Lo que aciertas en la prueba entra directo al repaso: la app ya sabe que te lo sabes.
- El nivel se cambia en Ajustes cuando quieras.
- Los nombres de los niveles son propuesta **[decidir]**.

---

## 4. El banco nuevo: por categorías, con los versículos que todo cristiano debería saber

### Lo que cambia

- **Fuera los versículos de 3 palabras como lección.** "Y lloró Jesús" y "Orad sin cesar" pasan a ser **bonus**: rondas rápidas de emparejar cita y texto (ver "Chispas" en la sección 5).
- **Regla:** si en la versión elegida tiene menos de 12 palabras, es bonus o va en pareja con otro (Génesis 1:1 con Juan 1:1, "En el principio"). Si tiene 12 o más, es lección.
- **Orden por fama, no por longitud.** Cada unidad abre con el versículo más conocido, para que reconozcas algo y ganes confianza.
- **Mucho más Antiguo Testamento.** En el top 100 de Bible Gateway 2025, los 23 primeros son del AT (Salmo 23, Jeremías 29:11, Salmo 91). El banco nuevo tiene unos 55 del AT de unos 100.

### 12 categorías

Las referencias son candidatas. El texto se toma de la versión elegida.

| # | Categoría | Versículos (AT en negrita) |
| --- | --- | --- |
| 1 | Ánimo y valentía | **Jos 1:9 · Is 41:10 · Dt 31:6 · Sal 27:1 · Sal 27:14 · Is 43:1-2** · 2 Tim 1:7 · Jn 16:33 |
| 2 | Fortaleza | **Is 40:31 · Is 40:29 · Sal 46:1 · Sal 73:26 · Hab 3:19** · Fil 4:13 · 2 Co 12:9 · Ef 6:10 |
| 3 | Paz y ansiedad | **Is 26:3 · Sal 4:8 · Sal 55:22** · Fil 4:6-7 · 1 Pe 5:7 · Jn 14:27 · Mt 6:34 · Mt 11:28-30 |
| 4 | Refugio y protección | **Sal 23 · Sal 91:1-2 · Sal 91:11 · Sal 121 · Pr 18:10 · Nah 1:7 · Sal 34:18 · Sal 46:10** |
| 5 | Confianza y dirección | **Pr 3:5-6 · Jer 29:11 · Sal 37:5 · Pr 16:9 · Sal 32:8 · Is 55:8-9** · Ro 8:28 · Mt 6:33 |
| 6 | El evangelio | **Is 53:5 · Is 53:6** · Jn 3:16 · Ro 3:23 · Ro 6:23 · Ro 5:8 · Ro 10:9-10 · Ef 2:8-9 · Jn 14:6 |
| 7 | Amor y fidelidad de Dios | **Lm 3:22-23 · Sof 3:17 · Jer 31:3 · Nm 23:19 · Is 54:10 · Sal 103:8** · Ro 8:38-39 · 1 Jn 4:9-10 |
| 8 | Creador e identidad | **Gn 1:1 · Gn 1:27 · Sal 19:1 · Sal 8:3-4 · Sal 139:13-14 · Is 43:1** · Ef 2:10 · 1 Pe 2:9 |
| 9 | Cómo vivir | **Dt 6:4-5 · Miq 6:8 · Pr 4:23 · Sal 51:10** · Mt 22:37-39 · Jn 13:34-35 · Gá 5:22-23 · Ro 12:2 · 1 Co 13:4-7 |
| 10 | La Palabra y la oración | **Sal 119:105 · Sal 119:11 · Jos 1:8 · Is 40:8 · Jer 33:3 · 2 Cr 7:14 · Sal 1:1-3** · 2 Tim 3:16-17 · Heb 4:12 · Mt 6:9-13 |
| 11 | Alabanza y gratitud | **Sal 100 · Sal 103:1-2 · Sal 118:24 · Sal 34:8 · Is 6:3 · Sal 136:1** · 1 Tes 5:16-18 · Ap 4:11 |
| 12 | Esperanza y vida eterna | **Is 9:6 · Is 43:19 · Job 19:25 · Sal 16:11** · Jn 11:25-26 · Jn 14:1-3 · Ap 21:4 · Ro 15:13 |

**Cómo se cruzan categorías y niveles:** cada categoría tiene unidades en cada nivel. En Semilla ves Isaías 41:10 en Ánimo y Génesis 1:1 en Creador; el Salmo 23 completo llega en Fruto, dentro de Refugio. Así, al cerrar la lección 1 la app puede decirte "llevas 3 versículos de Ánimo". La categoría se vuelve una colección que dan ganas de completar.

**Versículos cortos, solo para bonus (28):** Jn 11:35 · 1 Tes 5:16 · 1 Tes 5:17 · 1 Tes 5:19 · Lc 17:32 · Éx 20:3 · Éx 20:13 · Éx 20:14 · Éx 20:15 · Dt 6:4 · Gn 1:3 · Lc 1:37 · Éx 14:14 · Sal 56:3 · Sal 150:6 · Jn 10:30 · Jn 3:30 · Jn 8:32 · 1 Jn 4:19 · Fil 4:4 · Pr 16:3 · 1 Co 16:14 · Heb 13:8 · Mt 5:5 · Mt 5:8 · Mt 5:9 (y Sal 23:1 e Is 40:29 cuando quedan cortos en la versión elegida).

### Unidad y orden

- **Una unidad = 4 versículos nuevos + 1 repaso mezclado + el Gigante** (el jefe del final, sección 5). Hoy son 6 versículos. Con práctica diaria sale una unidad por semana, al ritmo que usan los métodos más probados para memorizar palabra por palabra: los Navegantes, 2 por semana; Fighter Verses, 1.
- **Dentro de la unidad:**
  1. Abre el más famoso.
  2. Siguen los demás de menor a mayor.
  3. Los versículos van en parejas AT + NT sobre la misma idea (Is 41:10 con Fil 4:13).
  4. Hay un mini repaso a la mitad.
  5. Al final, repaso mezclado con unidades anteriores.
  6. Cierra con un bonus corto.
- **Versículos de más de 30 palabras** se parten en trozos de 8 a 12 palabras, repartidos en dos lecciones.
- **Pasajes:** un versículo nuevo por lección, recitando todo lo que llevas acumulado.

---

## 5. Ejercicios y modos de juego

### Base que se mantiene (ya existe en la app)

Leer → completar con opciones → ordenar → ¿dónde está? → primeras letras → de memoria. Es una **escalera de pistas**: cada paso quita ayuda.

Se suman dos ejercicios básicos que hoy faltan:
- **Escuchar:** Ana lee y tú tocas o escribes lo que falta.
- **Hablar:** recitas en voz alta y el reconocimiento de voz va iluminando las palabras.

### Modos de juego nuevos

Cada modo mezcla mecánicas de varios juegos, así que no es copia de ninguno. Lo que hace cada uno:

| Modo | Qué haces | Dónde vive | Personaje |
| --- | --- | --- | --- |
| **Racimo** | Un tablero de palabras. Trazas cadenas de casillas vecinas que formen el siguiente trozo del versículo. Al acertar, la cadena estalla, caen palabras nuevas y las cadenas seguidas multiplican. Las trampas son sinónimos: solo gana quien recuerda el texto exacto | En la lección y como evento semanal | Sara |
| **Pergaminos** | Cada versículo dominado es una carta: bronce → plata → oro → grabado. Sube solo si lo recuerdas bien en los repasos (a 1, 3, 7 y 21 días). Si no la repasas se destiñe, y repasando vuelve | Pestaña de colección | Rut |
| **Duelo** | Uno contra uno, a tu ritmo (hasta 24 h). En cada una de las 3 rondas lanzas una carta de tu mazo de 8 y el rival debe completar ese versículo. Solo puedes lanzar los que dominas | Duelos con amigos o al azar | Elías |
| **La Banca** | En vivo, 5 minutos: el líder proyecta en la iglesia y cada fila de bancas es un equipo que responde desde el teléfono. Gana el equipo con más precisión, no el más rápido, así el mayor no pierde frente al joven | Célula, jóvenes, escuela dominical | Don Noé |
| **El Rollo** | Un versículo oculto al día, igual para todos. Ves las iniciales y tienes 6 intentos para reconstruirlo. Compartes una cuadrícula de lámparas encendidas sin revelar cuál era | Reto diario, por WhatsApp | Daniel |
| **Sobremesa** | Una conversación tipo chat: Tomás plantea algo real ("¿y si Dios no me escucha?"), Sara y Rut opinan, y tú respondes completando el versículo que encaja. La historia sigue según aciertes. Aprendes **cuándo** usar el versículo | Una por unidad | Tomás |
| **La Radio de Ana** | Un episodio de 3 minutos donde Ana y Don Noé conversan. En cada pausa dices o tocas la palabra que sigue. Se juega sin mirar: en el bus, cocinando | Episodio semanal | Ana |
| **En voz alta** | Recitas y en cada intento se borran más palabras de la pantalla. Las estrellas dependen de cuántas pistas te quedaban | En la lección y en el Gigante | Daniel |
| **Compás** | Las palabras bajan por 3 carriles al ritmo natural del versículo, por grupos de sentido. Tocas la correcta en el pulso. El tempo sube; si fallas, baja el ritmo pero sigues | Contrarreloj y bonus | Sara |
| **El Gigante** | El jefe al final de cada unidad: 4 fases, una por escalón de la escalera de pistas, con los versículos de la unidad. Cada acierto le quita una piedra. Ganar sella la unidad; si pierdes, repites solo la fase que fallaste | Fin de unidad | Abraham |
| **Chispas** | Rondas de 20 segundos con los versículos cortos: emparejar texto y cita lo más rápido posible | Cuando se enciende Leo (5 seguidos) o al cerrar la lección | Leo |
| **Brújula** | Ves un versículo y giras 3 diales (libro, capítulo, versículo) para abrir un cofre en 30 segundos. Cada dial te dice "frío" o "caliente" | En la lección y en duelos | Don Noé |
| **Huellas** | Solo ves las iniciales y lo escribes o lo dices; cada palabra correcta pinta una huella en el camino | Penúltimo paso de cada versículo | Rut |
| **Expedición** | Una travesía de 7 paradas por un libro (Salmos, Proverbios). Basta con 7 sellos en 10 días, sin necesidad de días seguidos. La parada final es un mini jefe | Evento de fin de semana | Abraham |
| **Cadena** | El grupo o la iglesia tiene una meta común ("500 repasos esta semana"). Puedes regalarle una pista a quien está atascado | Grupo, semanal | Rut y Elías |

**[decidir]** cuáles entran primero. Propuesta de orden por impacto y esfuerzo:
1. Escuchar y hablar.
2. Chispas.
3. El Gigante.
4. Pergaminos.
5. El Rollo.
6. Sobremesa.
7. Duelo.
8. Racimo.

La Banca, Radio, Compás, Expedición y Cadena quedan para después.

---

## 6. La estructura del juego

| Capa | Cómo queda |
| --- | --- |
| **Mapa** | El camino se agrupa en travesías de 10 a 15 nodos por categoría. Cada nodo es un versículo con su escalera de pistas, y la travesía cierra con el Gigante. Estrellas de 1 a 3 según las pistas usadas: se puede repetir para mejorar, pero nunca es obligatorio |
| **Dificultad con datos** | Medir intentos y abandonos por nodo y cada mes corregir los 20 con más abandonos. Los nodos más difíciles, más cortos |
| **Premios** | Cofres que se abren al momento y dicen antes qué traen (marcos, frases de Leo, temas del mapa). Si hay sorpresa, es de algo gratis. Sin temporizadores para obligar a volver |
| **Colección** | El álbum de Pergaminos por temporada; completar una página temática da insignia |
| **Temporadas** | De 4 a 6 semanas, siguiendo el calendario cristiano (Cuaresma y Semana Santa, Pentecostés, Adviento y Navidad), con pista de premios gratis. Plus agrega cosméticos y modos, nunca ventajas en duelos |
| **Ligas** | Semanales por XP, y además una liga de iglesias por promedio de repasos |
| **Racha** | La diaria que ya existe, más protector ganado jugando y la opción de **descanso dominical** que no la rompe **[decidir]**. Sellos semanales que no exigen días seguidos |
| **Combo** | El que ya existe (5 seguidos encienden a Leo y duplican el XP) ahora abre Chispas. Responder bien pero lento nunca rompe el combo |

**Semana tipo:**
- Todos los días: El Rollo.
- Lunes: arranca la liga.
- Miércoles: torneo de duelos.
- Viernes y sábado: noche de La Banca.
- Fin de semana: Expedición.
- Domingo: descanso protegido.

**Riesgo a vigilar:** quien entra solo por la racha se va cuando la rompe. Por eso la colección de Pergaminos tiene que ser el motivo principal para volver, por encima de la racha.

---

## 7. Sonidos

### Lo que se aprendió (análisis del REA de Duolingo, sin usar sus sonidos)

Duolingo usa 8 sonidos de juego más 5 escalones de combo:
- Las respuestas suenan al instante y duran alrededor de 1 segundo, a la mitad del volumen de los logros.
- El acierto sube dos notas agudas; el error baja.
- Al emparejar, cada acierto seguido sube un escalón y el quinto remata.
- La lección completa es un arpegio de unos 2,4 segundos.

Kahoot muestra además que el audio es lo que más mejora la dinámica en grupo.

### Nuestra identidad (provisional, ya en la app)

- **Timbre:** marimba de madera para responder, glockenspiel para premiar y un colchón suave en los momentos grandes. Duolingo suena más electrónico; nosotros, más cálidos.
- **Tonalidad:** Re mayor pentatónico. Nada choca aunque suenen dos a la vez.
- **Intervalos propios:** el acierto sube una cuarta (La→Re); el error son dos golpes apagados que bajan un semitono, más bajos de volumen que el acierto, para que corrija sin castigar.
- **Combo:** sube un escalón pentatónico por acierto seguido y, al quinto, Leo se enciende con una ráfaga, chispas y un acorde.

| Sonido | Cuándo |
| --- | --- |
| toque | Tocar una opción o una palabra |
| acierto | Primera respuesta correcta |
| combo 1–5 | Cada acierto seguido después |
| en fuego | 5 seguidos: Leo se enciende |
| error | Respuesta incorrecta |
| lección completa | Fin de la lección |
| racha | La lección suma un día a la racha |
| recompensa | Cofre o compra de Plus |
| lección sin terminar | Salir antes de acabar |
| dominado | Un versículo pasa a "en tu corazón" |
| nivel | Subir de nivel o sellar una unidad |
| reloj / reloj final | Modos contra el tiempo |

- Los archivos están en `assets/sonidos/`: `provisionales/` (WAV) y `app/` (AAC, lo que lleva la app).
- `generar.py` los fabrica desde cero. No usa muestras ni sonidos de otras apps.
- **Para cambiarlos por los definitivos** basta poner un archivo con el mismo nombre en `assets/sonidos/app/`, sin tocar código.
- Hoy suenan: toque, acierto, combo, en fuego, error, lección completa, racha y recompensa. Los demás se conectan cuando existan sus modos.

---

## 8. Perfil y ajustes

### Perfil (icono en la barra del camino)

- **Foto de perfil:** subir una foto o elegir uno de los personajes del elenco como avatar.
- Nombre visible, versión de la Biblia, nivel, racha y versículos dominados por categoría (la colección).
- **Cuenta.** Hoy la app no tiene cuentas: el usuario es un id anónimo del teléfono. Para cambiar contraseña, primero hay que crear cuentas. Propuesta:
  - Iniciar sesión con Apple (Apple lo exige si hay otros inicios de sesión sociales) y con correo y contraseña.
  - "Cambiar contraseña" y "olvidé mi contraseña" en las cuentas con correo.
  - Se crea la cuenta como "guarda tu progreso" después de las primeras lecciones, no antes.
  - **[decidir]** si también entra Google.
- **Borrar cuenta** dentro de la app: Apple lo exige para aprobarla.

### Ajustes

| Sección | Opciones |
| --- | --- |
| Aprendizaje | Versión de la Biblia · Nivel (o repetir la prueba de ubicación) · Meta diaria |
| Sonido y vibración | Sonidos sí/no · Vibración sí/no |
| Recordatorios | Activar · Hora |
| TriBlia Plus | Ver plan · Administrar · Restaurar compras |
| Progreso | **Reiniciar progreso**, con doble confirmación; reinicia el camino o una sola categoría **[decidir]** |
| Cuenta | Perfil · Contraseña · Cerrar sesión · Borrar cuenta |
| Legal | Términos · Privacidad · Créditos (licencias de las versiones bíblicas, música y sonidos) |

---

## 9. Más ideas para ampliar la app

1. **Widget del versículo del día** en la pantalla de inicio y en la de bloqueo, que se pueda tocar para repasarlo.
2. **Actividad en vivo de la racha** cuando quedan pocas horas para perderla. Es una sola, nunca después de las 9 p. m.
3. **Apple Watch:** repaso de 1 minuto con primeras letras y voz.
4. **Atajo de Siri:** "Repasa mis versículos" abre la Radio de Ana.
5. **Tarjetas para compartir:** un versículo dominado como imagen bonita con Leo, para estados de WhatsApp e Instagram, con enlace de invitación.
6. **Planes por situación:** "ansiedad", "duelo", "decisiones" o "matrimonio" como travesías cortas de 7 versículos, armadas con las categorías.
7. **Modo iglesia:** el pastor arma la lista de la serie de prédicas y la congregación la memoriza esa semana, con tablero del grupo.
8. **Modo familia:** retos de padres e hijos con un versículo semanal compartido. Si se hace para niños, sin ligas con desconocidos ni chat.
9. **Sin conexión:** las lecciones de la semana quedan descargadas (depende de lo que permita cada licencia).
10. **Recordatorios con personaje:** Daniel avisa a la hora en que sueles practicar, con 30 a 50 frases propias que van rotando.
11. **Resumen del año:** versículos dominados, categoría favorita y racha más larga, para compartir.
12. **Rachas compartidas** entre dos amigos o esposos: una racha que es de los dos.

---

## 10. Límites que no se negocian

1. No se usa dinero en nada de azar: ni cajas sorpresa pagas, ni ruletas de pago, ni presión de fecha límite para vender.
2. Nunca se castiga una respuesta correcta. La lentitud o una variante válida no rompen el combo ni la racha.
3. Las sesiones terminan: al cumplir la meta, Leo dice "suficiente por hoy" y lo demás es opcional. No hay vidas que bloqueen el aprendizaje.
4. Cuando te faltó poco, se usa para enseñar ("te faltó una palabra, mírala"), nunca para vender.
5. Nada de culpa espiritual en los mensajes, ni notificaciones después de las 9 p. m.
6. En los duelos no se gana pagando.
7. No se copia: ni nombres, ni arte, ni personajes, ni textos ni sonidos de los juegos estudiados.

---

## 11. Orden de trabajo sugerido

| Fase | Qué | Depende de |
| --- | --- | --- |
| A | Banco nuevo multiversión (RV1909 + una abierta) con niveles, categorías y bonus cortos; prueba de ubicación; selección de versión | Tu visto bueno al banco y a las versiones |
| B | Ajustes (versión, nivel, meta, sonidos, reiniciar) y perfil local con avatar de personaje | A |
| C | Ejercicios de escuchar y hablar, Chispas y el Gigante | A |
| D | Cuentas (Apple y correo), contraseña, foto de perfil, borrar cuenta | API publicada |
| E | Pergaminos y El Rollo | C |
| F | Sobremesa, Duelo y Racimo | E y los personajes animados |
| G | Licencias de NTV, RVR1960 y NVI | Trámite en paralelo, desde ya |

## Decisiones pendientes

1. ¿Salimos con RV1909 + una versión abierta mientras llegan las licencias, o esperamos a NTV/RVR1960/NVI?
2. ¿Qué pasa con la memoria al cambiar de versión? (Propuesta: el camino se conserva y lo dominado pasa a "por reforzar".)
3. Nombres de los niveles: Semilla, Raíz, Tronco, Fruto.
4. Las 12 categorías y su lista de versículos (revisar la tabla de la sección 4).
5. Qué modos de juego entran primero.
6. ¿Descanso dominical en la racha?
7. Inicios de sesión: Apple y correo, ¿y Google?
8. Reiniciar: ¿todo el camino o también por categoría?

## Fuentes

- **Candy Crush:**
  - [MobileGamer: cómo define King un buen nivel](https://mobilegamer.biz/how-king-defines-a-good-candy-crush-saga-level-and-why-it-constantly-prunes-the-bad-ones/)
  - [GDC: Blockers](https://gdcvault.com/play/1026813/Blockers-Analyzing-Difficulty-Drivers-in)
  - [Game Developer: guía de diseño de niveles de King](https://gamedeveloper.com/design/video-king-s-guide-to-level-design-for-casual-games)
  - [Larche et al. 2017, casi-victorias](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC5445157/)
- **Clash Royale:**
  - [Game Developer: deconstrucción](https://www.gamedeveloper.com/business/deconstructing-clash-royale)
  - [Deconstructor of Fun](https://www.deconstructoroffun.com/blog//2016/02/clash-royale-next-billion-dollar-game.html)
  - [RoyaleAPI: fin de los cofres 2025](https://royaleapi.com/blog/rip-chests-2025-q1-update)
  - [RoyaleAPI: encuesta 2025](https://royaleapi.com/blog/player-survey-2025?lang=es)
- **Otros:**
  - [Preguntados, TNW](https://thenextweb.com/insider/2014/11/27/latin-american-mobile-game-trivia-crack-conquered-us-market/)
  - [Wordle, NPR](https://www.npr.org/2022/01/14/1072980440/a-simple-word-game-is-the-newest-social-media-phenomenon)
  - [Royal Match, Naavik](https://naavik.co/digest/royal-match-finding-success-through-iteration/)
  - [Kahoot y audio, NTNU](https://folk.idi.ntnu.no/alfw/publications/ECGBL2016-Effect_of_points_and_audio_in_Kahoot.pdf)
  - [Pokémon GO, sellos](https://bulbapedia.bulbagarden.net/wiki/Research_Breakthrough)
  - [Duolingo, Lenny's](https://www.lennysnewsletter.com/p/how-duolingo-reignited-user-growth)
  - [Roediger y Karpicke 2006](https://psychology.ecu.edu/wp-content/pv-uploads/sites/216/2019/03/Roediger-Karpicke-2006.pdf)
- **Métodos de memorización:**
  - [Navegantes, Topical Memory System](https://www.navigators.org/topical-memory-system/)
  - [Fighter Verses](https://fighter-verses.appspot.com/ios-help.html)
  - [AWANA](https://www.awana.org/2017/10/31/impossible-possible-shortened-verses-cubbies/)
- **Versículos más leídos:**
  - [Bible Gateway 2025](https://www.biblegateway.com/learn/?p=7781)
  - [YouVersion 2025](https://www.christianpost.com/news/youversion-reveals-top-bible-verse-of-2025.html)
- **Licencias:**
  - [ABS / RVR1960](https://bibles.com/pages/american-bible-society-rights-and-permissions)
  - [API.Bible, lista comercial](https://api.bible/bibles?commercialUse=true&page=1&category=Standard+License)
  - [Biblica](https://www.biblica.com/permissions/)
  - [YouVersion Platform](https://www.youversion.com/platform)
  - [Bible Brain](https://www.faithcomesbyhearing.com/bible-brain/license)
  - [eBible, licencias abiertas](https://ebible.org/Scriptures/copyright.php)
- **No verificado:** las condiciones de la NVI para apps (la página de Biblica devuelve error 403), el correo de permisos de Tyndale y si la RVR1960 se tramita por país.
