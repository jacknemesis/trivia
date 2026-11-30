# TriBlia: contexto para trabajar el diseño

Este documento pone en contexto a quien nos ayude con la línea gráfica y la experiencia de TriBlia. La app ya funciona y está en TestFlight. Lo que buscamos ahora es que se vea y se sienta espectacular, sin parecerse a ninguna otra app.

---

## 1. Qué es TriBlia

Una app de iPhone para **memorizar versículos de la Biblia palabra por palabra** jugando. No es una trivia de preguntas sobre la Biblia: el objetivo es que el usuario termine sabiéndose el versículo de memoria, con su cita (libro, capítulo y versículo).

- **Nombre visible en el teléfono:** Trivia Biblia. Nombre del proyecto: TriBlia.
- **Idioma:** español latinoamericano neutro.
- **Público:** cristianos hispanohablantes, sobre todo en Latinoamérica, de todas las edades. Muchos se saben "a medias" los versículos más famosos.
- **Biblia que se usa hoy:** Reina-Valera 1909, que es de dominio público. La RVR1960, la NTV y la NVI están en trámite de licencia y ya aparecen como "muy pronto".

## 2. Lo que ya existe y funciona

- **Plataforma:** app nativa para iOS (SwiftUI, iPhone en vertical) con un servidor propio que arma las lecciones y lleva el repaso espaciado.
- **Bienvenida:**
  1. Eliges la versión de la Biblia.
  2. Te pregunta "¿En qué nivel estás?". Puedes hacer una prueba de ubicación de 6 versículos o empezar desde cero.
  3. Te muestra el resultado.
- **Camino:** 4 niveles (Semilla, Raíz, Tronco y Fruto) y 12 categorías, una unidad por categoría en cada nivel:
  - Ánimo y valentía
  - Fortaleza
  - Paz y ansiedad
  - Refugio y protección
  - Confianza y dirección
  - El evangelio
  - Amor y fidelidad de Dios
  - Creador e identidad
  - Cómo vivir
  - La Palabra y la oración
  - Alabanza y gratitud
  - Esperanza y vida eterna

  En total son 126 versículos; 26 son cortos y van como bonus.
- **Ejercicios de una lección:**
  - Leer el versículo.
  - Completar una palabra eligiendo entre 4 opciones.
  - Ordenar trozos del versículo.
  - Elegir la cita correcta.
  - Escribirlo viendo solo la primera letra de cada palabra.
  - Escribirlo de memoria.
- **Mecánicas:**
  - XP, que da más por recordar que por reconocer.
  - Combo: 5 aciertos seguidos "encienden" a Leo y duplican el XP.
  - Racha de días.
  - Repaso espaciado.
  - Notificaciones.
- **Personajes:**
  - **Leo**, un león de estilo 3D suave y tierno que abraza una Biblia. Es el guía.
  - Un elenco humano: Tomás, Sara, Daniel y Elías.

  Cada uno tiene emociones: feliz, orgulloso, sorprendido, pensando, triste, en fuego y dormido. Se animan con clips cortos.
- **Sonidos:** acierto, error, combo, nivel y otros, hechos para la app (provisionales).
- **TriBlia Plus:** una suscripción ya programada, pero apagada por ahora.

Se puede adjuntar la captura `docs/capturas/fase-a.png`, con 6 pantallas actuales: versión, nivel, prueba, resultado y el camino.

## 3. La línea gráfica actual y por qué no convence

Esto es lo que hay hoy:
- **Fondo y botones:** fondo blanco y botones gruesos con "borde" inferior.
- **Letra:** Nunito, redondeada.
- **Color principal:** azul `#3B82F6`.
- **Tinta:** `#1F2433`.
- **Grises:** `#5A6078`, `#8A90A6` y `#E8EAF1`.
- **Acierto y error:** acierto verde `#22C55E` y error rojo `#EF4444`.
- **Fuego del combo:** `#FF6A1A`.
- **Colores por nivel:**
  - Semilla, ámbar: `#B8761A`
  - Raíz, café: `#7A5634`
  - Tronco, verde: `#4E8A3A`
  - Fruto, granada: `#B52B57`

Opinión del dueño del producto:
- **Le gusta:** lo minimalista y limpio. La base se queda.
- **No le gusta:**
  - Se ve **demasiado básica y fea**: iconos genéricos, círculos planos y nada de ilustración rica.
  - **Se parece demasiado a Duolingo**: camino de nodos en zigzag, lección en tarjetas con franja verde o roja abajo, la misma bienvenida.
  - No tiene momentos de premio que emocionen.

**Ya se probó y se descartó:**
- Un "huerto", con plantas por categoría en vez del camino.
- Una lección en "pizarra" de tiza, con letra serif y colores tierra, dibujada con figuras simples.

El veredicto fue "horrible": no queremos ilustraciones hechas con figuras básicas ni una estética rústica.

## 4. Lo que queremos

**La referencia de calidad es Duolingo:** minimalista, una acción clara por pantalla, mucho aire, letra grande, ilustraciones con estilo propio, micro-animaciones en cada toque, sonido y vibración. Tomamos la **calidad**, no la forma. Nada de camino de nodos, tarjetas con franja abajo ni su bienvenida.

**Clash Royale "desarmado":** tomar sus mecánicas de fondo, no su apariencia. Esta es la propuesta en discusión, todavía no aprobada:

| En Clash Royale | El principio que hay debajo | Cómo quedaría en TriBlia |
|---|---|---|
| Cartas que coleccionas y suben de nivel | Lo ganado es tuyo, lo ves y lo mejoras | Cada versículo es una carta. Se gana al decirlo sin errores y sube de nivel con cada repaso a tiempo |
| Rareza de las cartas | No todo vale lo mismo | Rareza según el largo y la etapa del versículo |
| Mazo de 8 cartas | Eliges con qué juegas | Tu mazo de repaso de la semana |
| Elixir que se gasta y se recarga | Un recurso limitado obliga a pensar | Pistas que cuestan "elixir" y se recargan. Reemplazan las vidas |
| Batalla corta con 1 a 3 coronas | Un reto breve con resultado claro | Duelo de repaso de 2 minutos contra Leo u otro jugador, con coronas por precisión |
| Arenas | El avance se ve como un lugar nuevo | Cada etapa del currículo es una arena con su escenario |
| Cofres y su apertura | Anticipación y ceremonia del premio | Un cofre al terminar la práctica del día. Premios cosméticos, sin relojes que obliguen a volver |
| Clanes y donaciones | Jugar con otros te sostiene | El grupo o la célula de la iglesia; el discipulador escucha y aprueba tu versículo |

**Candy Crush:** que siempre se vea el siguiente paso, que la dificultad se ajuste con datos y que el festejo final sea grande.

**Arte:** los objetos del juego (cartas, cofres, arenas, coronas, fondos) deben ser **ilustración de calidad, coherente con el estilo 3D suave de Leo**. Nunca figuras hechas en código.

## 5. La metodología de memorización (en discusión)

Las lecciones actuales son demasiado ambiciosas:
- Se pretende aprender un versículo entero en una sola lección.
- El primer versículo de cada unidad es el más largo, porque se ordenaron por fama.
- Se puede avanzar aunque la lección salga mal.

La propuesta es basarse en un currículo que ya existe: el de **Los Navegantes**, distribuido en español por PLSAL.

1. **Comenzando con Cristo:** 5 versículos, las 5 seguridades del creyente.
   - Salvación: 1 Juan 5:11-12
   - Oración contestada: Juan 16:24
   - Victoria: 1 Corintios 10:13
   - Perdón: 1 Juan 1:9
   - Dirección: Proverbios 3:5-6
2. **Adelante con Cristo:** 8 versículos.
   - 1 Pedro 3:15
   - Juan 15:5
   - 2 Corintios 9:7
   - 1 Juan 1:7
   - Hechos 20:32
   - Romanos 8:14
   - 1 Juan 4:11
   - 2 Corintios 5:7
3. **Sistema de Memorización por Temas:** 60 versículos en 5 series.

**Método del folleto:**
- Partir el versículo en frases y sumarlas de a una.
- Decir la cita antes y después del versículo.
- No pasar al siguiente versículo hasta decir los anteriores sin errores.
- Repasar todo a diario.

**Ritmo de los programas conocidos:** de 1 a 2 versículos por semana. Cada versículo se practica unos minutos al día durante varios días y luego entra al repaso espaciado.

**Pendiente de decidir:**
- Si se adopta esta secuencia.
- Si el ritmo es de 1 o 2 por semana.
- Cómo se ve la regla de "no avanzar sin decirlo bien".

## 6. Límites que no se negocian

1. Nada de dinero en el azar: ni cajas sorpresa pagas, ni ruletas, ni presión de fecha límite para vender.
2. Nunca se castiga una respuesta correcta. Ser lento o usar una variante válida no rompe el combo ni la racha.
3. Las sesiones terminan. Al cumplir la meta del día, lo demás es opcional. No hay vidas que bloqueen el aprendizaje.
4. Cuando faltó poco, eso se usa para enseñar, nunca para vender.
5. Nada de culpa espiritual en los mensajes, ni notificaciones después de las 9 p. m.
6. En los duelos no se gana pagando.
7. **No se copia nada de otros juegos:** ni nombres, ni arte, ni personajes, ni textos, ni sonidos. Se toman principios, no apariencias.
8. El versículo tiene que leerse siempre perfecto. Es texto sagrado para el usuario: nada de letras decorativas que dificulten leerlo.

## 7. Restricciones para que el diseño se pueda construir

- **Pantalla:** iPhone en vertical, de 375 a 440 puntos de ancho, respetando la isla dinámica y la barra de inicio.
- **Construcción:** se hace en SwiftUI. Conviene diseñar con componentes que se repitan, no pantallas pintadas como un póster.
- **Letra:** con licencia libre (por ejemplo, de Google Fonts). Tiene que aguantar versículos de hasta 100 palabras y crecer con el tamaño de letra del sistema.
- **Contraste:** nivel AA como mínimo. Tiene que funcionar con VoiceOver y sin depender solo del color.
- **Imágenes:** PNG con fondo transparente a @3x, o vectores.
- **Animaciones:** en Lottie o Rive, o clips cortos con fondo transparente (HEVC con alfa), como los de Leo.
- **Modo oscuro:** deseable, no obligatorio en la primera versión.

## 8. Pantallas para diseñar, en orden de prioridad

1. **Inicio:** reemplaza el camino. Muestra dónde vas, qué toca hoy y tu progreso.
2. **La práctica de un versículo nuevo,** frase por frase, con pistas que se retiran de a poco.
3. **El momento de ganar un versículo:** la carta o el premio.
4. **El repaso o duelo corto.**
5. **La colección de versículos guardados.**
6. **La apertura del premio del día.**
7. **La bienvenida:** elegir versión y "¿cuáles de estos ya te sabes?".
8. **El perfil y los ajustes:** versión, ritmo, sonidos y notificaciones.

## 9. Qué te pedimos y cómo entregarlo

Te pedimos que propongas **2 o 3 direcciones visuales distintas** que cumplan todo lo anterior. Para cada una:

1. **Concepto:** una o dos frases y por qué encaja con memorizar la Biblia.
2. **Colores:** de 6 a 10 colores en hexadecimal, con su uso (fondo, tinta, principal, acierto, error, rarezas y niveles).
3. **Tipografías:** nombre, pesos y tamaños por uso (título, versículo, cuerpo y botones).
4. **Formas y detalles:** radios, sombras, bordes y cómo se ven los botones en reposo y al tocarlos.
5. **Pantallas:** las de la sección 8, con descripción, distribución de elementos y los **textos finales en español**. Si puedes, también imágenes de maqueta.
6. **Lista de piezas de arte:** nombre, tamaño, fondo transparente o no y el **prompt para generarla**, coherente con el estilo 3D suave de Leo.
7. **Momentos animados:** ganar un versículo, abrir el premio, combo y fin del día. Qué se mueve, cuánto dura y qué suena.

Con eso lo pasamos a la app tal cual. Las decisiones de mecánica (sección 4) y de método (sección 5) también están abiertas a sugerencias, siempre dentro de los límites de la sección 6.

## Glosario

- **Versículo guardado:** el que el usuario ya dice de memoria sin errores.
- **Cita:** libro, capítulo y versículo, por ejemplo "Juan 3:16".
- **Repaso espaciado:** volver a practicar un versículo a los pocos días, luego a la semana y luego al mes, para no olvidarlo.
- **Discipulador:** la persona de la iglesia que acompaña a alguien nuevo en la fe y le toma los versículos.
