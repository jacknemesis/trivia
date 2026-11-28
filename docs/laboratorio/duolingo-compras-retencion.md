# Laboratorio: compras, niveles y retención de Duolingo (REA, 28/11/2026)

Segundo estudio de Duolingo. El primero ([03_doc_duolingo.md](../origen/TriBlia/documentos/03_doc_duolingo.md)) reunió lo que Duolingo publica. Este mira el código: cómo están armadas la tienda, la suscripción, las vidas, la racha, las misiones y las ligas, y qué de eso conviene llevar a TriBlia.

## Qué se analizó y con qué

| Fuente | Cómo | Qué dio |
| --- | --- | --- |
| App web `es.duolingo.com` | REA `analyze_web_bundle` sobre la página abierta en un Chrome aislado, y los 299 módulos del manifiesto de webpack bajados como texto (23 MB, sin ejecutar) | 128 rutas, la capa de API, los reductores de estado de vidas, ligas y misiones, y los identificadores de la tienda |
| Tabla de textos en español | Módulo `12579` del paquete | 3.833 textos de la interfaz: nombres de productos, reglas visibles y pantallas |
| Ficha del App Store (Colombia) | Página pública | Precios en pesos, calificación, versión y condiciones de la suscripción |

**Límites.** La app de iOS no está instalada en este Mac y su binario viene cifrado por Apple, así que no se desarmó. La web y el iPhone comparten servidor y casi todas las reglas, pero los números finos (precios en gemas, tamaño real de cada liga) los manda el servidor a cada usuario y no están en el código. Lo que sigue marca qué es un dato del código y qué es inferencia.

---

## 1. Cómo funciona el sistema de compras

### Dos economías separadas

1. **Suscripción con dinero real.** Súper (sin anuncios, vidas ilimitadas, un restaurador de racha al mes, desafíos sin gemas) y Max (lo de Súper más funciones con IA, como videollamada). Ambas tienen plan mensual, anual y familiar de 6 cuentas.
2. **Moneda virtual (gemas).** Se ganan jugando (cofres, misiones, ligas) y también se compran. Con gemas se pagan los consumibles de la tienda.

El usuario gratis vive en la segunda economía. La suscripción sirve para no depender de ella.

### El catálogo lo decide el servidor

- El cliente pide `GET /users/{id}/subscription-catalog` y manda el país de facturación y qué "diseños" de oferta sabe dibujar: `STANDARD`, `NEW_YEARS_2027`, `DUOLINGO_MAX_MVP` y `THIRTY_DAY_WINBACK`. El servidor responde con los planes que le tocan a esa persona.
- Cada plan trae: precio en centavos, moneda, meses del período, días de prueba gratis, precio sin descuento y si es familiar.
- Con eso el cliente arma tres precios:
  - **Precio mensual equivalente** de un plan anual: divide entre 12 y redondea hacia el número que termina en 49 o 99 (un precio "psicológico").
  - **Precio anual tachado**: 12 veces el precio del plan mensual, para que el anual se vea como ahorro.
  - **Precio sin descuento** cuando hay una oferta, como la de Año Nuevo.
- `POST /purchase-subscription-preview` muestra cuánto se va a cobrar antes de confirmar; existe el cambio de plan con prorrateo.

**Para TriBlia:** el precio y la oferta nunca van fijos en la app. La API dice qué plan mostrar, con qué prueba y con qué descuento. Así se puede experimentar sin publicar otra versión.

### La tienda de consumibles

- `GET /shop-items` trae el catálogo. `POST /users/{id}/shop-items {itemName}` compra un artículo; el servidor descuenta las gemas y devuelve el artículo. La compra reintenta sola si el servidor falla (errores 5xx).
- Artículos que aparecen en el código:

| Familia | Artículos |
| --- | --- |
| Vidas | `health_refill` (llena todo), `health_refill_partial_1` a `_4`, `health_refill_reactive` (la que se ofrece justo al quedarse sin vidas), `health_refill_discounted`, `health_segment` |
| Racha | `streak_freeze`, `streak_freeze_gift` (regalar a un amigo), `streak_repair_gems`, `streak_repair_instant`, `society_streak_freeze` |
| Experiencia | `xp_boost_15` (multiplicador por 15 minutos), `general_xp_boost`, `xp_boost_15_gift` |
| Apuesta | `gem_wager` (apostar gemas a mantener la racha unos días) |

- En el iPhone, los paquetes de gemas son compras dentro de la app. En la ficha de Colombia aparece el "barril" de 1.200 gemas a $24.900.

### Precios en el App Store de Colombia

Súper aparece con varios precios a la vez: $30.000, $189.900, $219.000 y $274.900 (este último repetido muchas veces). Son los planes y ofertas distintos que el servidor asigna a cada grupo. La prueba gratis anunciada es de 14 días. La app tiene 4,8 estrellas con 295.000 calificaciones, es la número 1 en Educación y va en la versión 7.149.2.

### Muros de pago según el contexto

La compra se ofrece en el momento en que el usuario siente el límite, y el mensaje cambia según desde dónde llega:

- Al quedarse sin vidas en una lección.
- Al final de la lección, como una pantalla más del carrusel de cierre.
- Al intentar el nivel legendario (cuesta gemas o se juega sin límite con Súper).
- En el repaso de errores, que es una función de pago.
- Al perder la racha.
- En la barra lateral, en ajustes y en la página de la suscripción.

### Retener al que paga

- **Cancelar tiene un flujo propio:** primero una encuesta de motivo (muy caro, no lo usé, solo quería probar, problemas técnicos), luego un mensaje para quedarse y un botón grande para seguir. A veces aparece una oferta con descuento.
- **Volver a captar:** existe el diseño de oferta `THIRTY_DAY_WINBACK` para quien canceló hace un mes.
- **Otras puertas:** suscripciones de regalo de un año sin renovación, códigos canjeables, pases de referidos, plan familiar con invitaciones y descuento por cupón (`/plus-coupon-codes`, `/referral-passes`, `/users/{id}/plus-discounts`).

---

## 2. Vidas (y la energía que las reemplaza)

Valores por defecto del cliente; el servidor puede cambiarlos:

- **5 vidas como máximo.** Cada error resta una.
- **Una vida nueva cada 5 horas** (`secondsPerHeartSegment = 18000`). El reloj arranca cuando pierdes la primera vida, no antes.
- **Recargas parciales:** de 1 a 4 vidas, o la recarga completa. Tienen precios distintos en gemas y hay una versión con descuento.
- **Ganar vidas practicando:** sin vidas, el usuario puede repasar para recuperar una sin pagar. También existe una recarga gratis para quien cumple ciertas condiciones.
- **Modo sin vidas (inferencia):** existe un modo de sesión que no guarda el historial de errores (`isZombieMode`); por el nombre, parece ser el de quien sigue jugando sin vidas.
- **Súper da vidas ilimitadas.** El usuario puede apagarlas y volver a las 5 vidas, por reto propio.

La energía ya convive con las vidas en el código ("energía ilimitada" es beneficio de Max, y existe `/users/{id}/energy-info`). Como dice el primer estudio, ese cambio fue el más rechazado por los usuarios.

---

## 3. Niveles y progreso

- **El camino:** secciones, unidades y niveles. Cada unidad mezcla lecciones, cuentos, cofres y un repaso final.
- **El nivel legendario** es un desafío extra sobre una unidad ya terminada. Se paga con gemas o es libre con Súper. Da un estado visible (dorado) en el camino.
- **Cofres en el camino:** dan gemas, protectores de racha o un multiplicador de experiencia de 15 minutos. Hay un cofre especial cuando se cumple un objetivo.
- **La experiencia (XP)** se gana con cada lección y suma más por terminar con vidas, por lecciones perfectas y por rachas de aciertos seguidas (combo). Alimenta las ligas.
- **Las metas visibles** usan precisión: lecciones con 80 % o 90 % de aciertos.

---

## 4. El sistema de retención

Duolingo no confía en una sola mecánica. Hay una capa para cada horizonte de tiempo:

| Horizonte | Mecánica | Qué hace volver |
| --- | --- | --- |
| Minutos | Combo, multiplicador de 15 min, carrusel de fin de lección | Una lección más |
| Día | Racha, meta diaria, misiones diarias, recordatorio | Volver mañana |
| Semana | Ligas, misión con amigos, reporte semanal | Volver toda la semana |
| Mes | Misión mensual con insignia, restaurador de racha mensual de Súper | No cortar el hábito |
| Año | Resumen del año, hitos de racha (Sociedad de la racha) | Identidad: "soy alguien que practica" |

### Racha (lo más trabajado)

- **Protector de racha:** cubre un día sin práctica. **Máximo 2 guardados a la vez**, que es lo que Duolingo midió como mejor.
- **Protectores de regalo:** al lograr el objetivo de racha que eligió el usuario se le regalan 3. También se regalan a amigos.
- **Objetivo de racha:** el usuario elige una meta de días y ve puntos de control hasta llegar (las cifras las manda el servidor).
- **Recuperar una racha perdida, tres caminos:**
  1. Repararla con gemas.
  2. Repararla al instante (pagando o con Súper, un restaurador al mes).
  3. **Ganársela de vuelta:** tiene 1 o 2 días para completar un desafío de 3 a 6 lecciones. Si lo logra, recupera la racha completa. Un banner le muestra cuánto le falta.
- **Apuesta de gemas:** apostar gemas a que mantendrá la racha varios días seguidos.
- **Racha con amigos** y **Sociedad de la racha** (premios a partir de rachas largas).
- **Calendario de racha** en un panel desplegable, con el mes y los días practicados.
- **Al día siguiente de usar un protector**, aparece un aviso de que hoy depende del usuario.
- El cierre de lección muestra la racha cuando faltan 1 o 2 días para un hito.

### Misiones

- **Misiones diarias:** tres por día: la de la meta diaria, una normal y una difícil. El servidor las elige de un catálogo de metas:

| Meta | Normal | Difícil |
| --- | --- | --- |
| Lecciones perfectas | ✓ | ✓ |
| Lecciones con 80 % o 90 % de aciertos | ✓ | ✓ |
| Aciertos seguidos (5 o 10) | 5 | 10 |
| Experiencia ganada en combos | ✓ | ✓ |
| Minutos practicados | ✓ | ✓ |
| Ejercicios de escuchar o de hablar | | ✓ |
| Extender la racha (meta diaria) | ✓ | |

- **Recompensas:** cofres que se abren en pantalla (gemas, protectores, multiplicador de experiencia).
- **Misión con amigos:** una meta semanal compartida entre dos personas, con regalo al terminar y un recordatorio para empujar al amigo.
- **Misión mensual:** con tema e insignia coleccionable.

### Ligas

- **10 divisiones**, de Bronce a Diamante: Bronce, Plata, Oro, Zafiro, Rubí, Esmeralda, Amatista, Perla, Obsidiana y Diamante, más un torneo para los primeros de Diamante.
- **Se desbloquean** después de completar algunas lecciones (el texto pide 10). Así el usuario nuevo primero forma el hábito y luego compite.
- **Las reglas llegan del servidor** para cada semana (`ruleset`): tamaño del grupo (el cliente supone 50), cuántos suben y cuántos bajan **en cada división** (son listas, una cifra por división), cuántos ganan y cuántos pierden.
- **Visual:** zona de ascenso y zona de descenso con separadores, colores para el 1.º, 2.º y 3.º lugar, avisos de "subiste X puestos" o "estás a X puestos del descenso", y reacciones entre participantes.
- **Premios** en gemas para el top 3 de la semana.
- **Cuenta regresiva** al cierre del domingo.

### Fin de lección: un carrusel de pantallas

Después de cada lección no aparece una pantalla, sino una secuencia que el cliente arma según el estado: experiencia ganada, cofre o recompensa, racha (con hito si toca), progreso de misiones, avance en la liga, un logro desbloqueado y, para el usuario gratis, un anuncio o la oferta de Súper (con o sin prueba). Cada pantalla es una razón más para empezar otra lección.

### Datos para compararse

El reporte semanal dice si ganaste más o menos experiencia que la semana anterior y qué porcentaje de usuarios superaste. El resumen del año cierra el ciclo y se comparte.

### Experimentos por todas partes

El cliente se registra en experimentos (`PATCH /users/{id}/experiments/{nombre}`), dice qué diseños de oferta sabe dibujar y nombra cada evento con su variante. Casi cada pantalla tiene un evento de "se mostró", "se tocó" y "se cerró".

---

## 5. Qué llevar a TriBlia

Todo es versión propia: mecánicas parecidas, con nombres, textos y arte nuestros. Siguen vigentes los límites del primer estudio: nada de castigar al que acierta, nada de culpa espiritual, nada de apuestas con dinero real, y el camino de versículos siempre gratis.

### Economía propuesta

| Pieza | Duolingo | TriBlia | Cuándo |
| --- | --- | --- | --- |
| Experiencia | Esfuerzo, alimenta ligas | Igual, pero recitar de memoria da mucho más que tocar opciones | Ya existe |
| Moneda | Gemas | Una moneda propia que se gana jugando y se gasta en protectores y en repasos extra | MVP |
| Vidas | 5, una cada 5 h, recargas parciales | Sin vidas en el MVP. Si entran, como experimento: castigan el error, se recuperan repasando y nunca bloquean el repaso de versículos | Después |
| Protector de racha | Máximo 2, se compra con gemas | Máximo 2, uno gratis al empezar, regalo al cumplir el objetivo de racha | MVP |
| Recuperar racha | Gemas, pago o desafío | Solo ganándola de vuelta: un desafío de repaso de 3 versículos en 48 horas | MVP |
| Suscripción | Súper y Max | Un plan: sin anuncios, protectores ilimitados, repaso personalizado de versículos débiles, más versiones de la Biblia y modo audio. Mensual, anual y familiar | Después del hábito |
| Moneda con dinero real | Paquetes de gemas | No al inicio: vender la moneda empuja a "pagar para ganar" | Evaluar después |

### Arquitectura de compras con StoreKit 2

Hoy no hay nada de StoreKit en la app. Propuesta basada en lo que hace bien Duolingo:

1. **App Store Connect:** un grupo de suscripción con plan mensual, anual y familiar (Compartir en Familia), oferta de prueba gratis para nuevos y ofertas promocionales para reactivar a quien canceló.
2. **App:** StoreKit 2 (`Product.products`, `product.purchase()`, `Transaction.updates`), con `appAccountToken` igual al id del usuario.
3. **API en Go:** las compras se verifican en el servidor, no se confía en el dispositivo:
   - `POST /v1/users/{id}/purchases` recibe la transacción firmada (JWS) y la verifica con la App Store Server Library.
   - `POST /v1/appstore/notifications` recibe las notificaciones de servidor V2: renovación, cancelación, reembolso, reintento de cobro y período de gracia.
   - `GET /v1/users/{id}/entitlements` dice qué tiene el usuario: plan, vence, protectores y moneda.
   - `GET /v1/users/{id}/offer` elige qué plan, prueba y descuento mostrar. Es la versión propia del catálogo de Duolingo y permite experimentar sin publicar.
4. **Muros de pago contextuales:** al final de la lección número N, al usar el último protector, al pedir el repaso de versículos débiles y en ajustes. Cada uno con un beneficio distinto al frente.
5. **Flujo de cancelación propio** dentro de la app antes de mandar a los ajustes de Apple: una pregunta de motivo y, según la respuesta, una oferta (otro plan o un descuento). Apple exige que cancelar siga siendo fácil, así que es solo un paso.

### Retención: orden sugerido

1. **Protector de racha con tope de 2 y el desafío para ganar la racha de vuelta.** Es lo que más protege la primera semana.
2. **Misiones diarias** (3 por día) sacadas de un catálogo propio: versículos recitados sin pistas, aciertos seguidos, minutos de repaso, decir un versículo en voz alta. Con cofre de recompensa.
3. **Carrusel de fin de lección:** experiencia, racha, misión, liga y, al final, la oferta del plan.
4. **Ligas semanales** que se abren tras 10 lecciones, con reglas desde la API (tamaño del grupo, cuántos suben y bajan por división) y nombres propios del mundo bíblico.
5. **Misión con un amigo** y protectores de regalo.
6. **Reporte semanal** (versículos recordados, no solo experiencia) y resumen del año.

### Experimentos para el laboratorio

Cada uno contra un grupo de control, midiendo usuarios que vuelven al día siguiente y versículos recordados a 30 días:

| # | Experimento | Métrica principal |
| --- | --- | --- |
| 1 | Protector gratis al empezar contra sin protector | Retención a 7 días |
| 2 | Tope de 1 contra tope de 2 protectores | Días practicados por semana |
| 3 | Desafío de recuperar racha de 3 contra 5 repasos | Usuarios que recuperan la racha y siguen 7 días |
| 4 | Ligas abiertas desde la lección 1 contra desde la lección 10 | Retención a 14 días |
| 5 | Oferta del plan en la lección 3 contra la lección 10 | Conversión a prueba y retención a 7 días |
| 6 | Prueba de 7 contra 14 días | Conversión a pago al terminar la prueba |
| 7 | Plan anual con precio mensual equivalente contra precio anual solo | Porcentaje que elige el anual |

---

## 6. Qué falta analizar

- **App de iOS:** para ver las pantallas reales de compra y los textos del iPhone hace falta un IPA descifrado; con eso REA puede leer storyboards, recursos y el binario.
- **App de Android:** con un teléfono por `adb`, REA puede bajar el APK y leer la tienda, las misiones y los anuncios desde el código Kotlin. Es la vía más directa para confirmar lo que aquí es inferencia.
- **Sesión con cuenta en la web:** abrir la web con una cuenta de prueba mostraría el catálogo real de planes y artículos con precios en gemas para Colombia (`subscription-catalog`, `shop-items`) y las reglas de liga de esa semana.

## Fuentes de este estudio

- Paquete web de Duolingo, capturado el 28/11/2026 (`app-13cb9ef3.js` y 299 módulos del manifiesto `manifest-41485d8b.js`).
- [Duolingo en el App Store de Colombia](https://apps.apple.com/co/app/duolingo-aprende-idiomas/id570060128), consultada el 28/11/2026.
- Primer estudio: [03_doc_duolingo.md](../origen/TriBlia/documentos/03_doc_duolingo.md).
