# Diseño: compras dentro de la app (StoreKit 2 + API en Go)

Estado: propuesta, 28/11/2026. Parte del [estudio de Duolingo](laboratorio/duolingo-compras-retencion.md) y de la regla del primer estudio: primero el hábito, después el cobro. El camino de versículos es gratis siempre; se paga por quitar fricción y por funciones extra.

Las decisiones que todavía son tuyas están marcadas con **[decidir]**.

## 1. Qué se vende

### Un plan, tres productos

Un solo grupo de suscripción en App Store Connect, **TriBlia Plus** **[decidir el nombre]**:

| Producto | ID | Período | Prueba | Precio inicial (hipótesis) |
| --- | --- | --- | --- | --- |
| Plus mensual | `app.triblia.ios.plus.monthly` | 1 mes | No | ~$19.900 COP |
| Plus anual | `app.triblia.ios.plus.annual` | 1 año | 7 días | ~$139.900 COP (sale a ~$11.700/mes) |
| Plus familiar | `app.triblia.ios.plus.family` | 1 año | 7 días | ~$209.900 COP |

- Los precios son puntos de partida para medir, no decisiones. Apple obliga a usar sus escalones de precio en pesos; se toma el más cercano. Como referencia, Súper de Duolingo cuesta entre $189.900 y $274.900 al año en Colombia. **[decidir]**
- **Familiar** usa Compartir en Familia de Apple (hasta 6 personas) en vez de invitaciones propias. Es menos código y Apple se encarga de quién entra y quién sale. Ojo: una vez activado en un producto no se puede desactivar.
- Los tres van en el mismo grupo para que Apple maneje subir o bajar de plan con prorrateo.
- **Sin compras consumibles al inicio.** Vender la moneda del juego empuja a pagar para ganar. Se evalúa después con datos.

### Qué da el plan

Lo definido en el primer estudio:

| Beneficio | Dónde se valida | Nota |
| --- | --- | --- |
| Repaso personalizado de versículos débiles | API (`/memory`) | El motor ya existe; Plus abre la sesión de repaso dirigido |
| Más versiones de la Biblia | API (contenido) | Hoy solo RV1909 |
| Modo audio | App | Escuchar y recitar sin mirar la pantalla |
| Protectores de racha que se recargan solos | API (billetera) | El tope sigue en 2: no se vende racha infinita |
| Sin anuncios | App | Solo si algún día hay anuncios |

Lo que **no** se vende: recuperar una racha perdida (eso se gana con el desafío de repaso), ni el camino ni ningún versículo.

## 2. Arquitectura

```
iPhone (StoreKit 2)                      API en Go                     Apple
───────────────────                      ─────────                     ─────
Product.products ───────────────────────────────────────────────────▶  App Store
purchase(appAccountToken) ──────────────────────────────────────────▶
   │ Transaction (JWS)
   ├──▶ POST /v1/users/{u}/purchases ──▶ verifica JWS ─▶ Store
   │                                         ▲
Transaction.updates (renovaciones, otro      │  POST /v1/appstore/notifications
dispositivo, reembolsos) ─▶ mismo POST       └──────────────────────────────  Notificaciones V2
                                             App Store Server API (JWT .p8) ─▶ historial, estado
GET /v1/users/{u}/entitlements ◀── la app pregunta qué tiene el usuario
GET /v1/users/{u}/offer?placement= ◀── qué plan mostrar, con qué prueba
```

Tres reglas:

1. **La compra se verifica en el servidor.** La app manda la transacción firmada y la API comprueba la firma de Apple antes de dar nada que dependa del servidor.
2. **La app no se queda sin lo pagado si la API se cae.** Para lo que vive en el teléfono (modo audio), la app usa `Transaction.currentEntitlements`, que StoreKit ya verifica. Para lo que vive en la API (repaso dirigido, versiones), manda la API.
3. **El catálogo y la oferta los decide la API.** La app sabe dibujar los planes, pero la API dice cuáles mostrar, cuál resaltar, con qué prueba y en qué momento. Así se experimenta sin publicar otra versión.

### Usuario sin cuenta

Hoy el usuario es `ios-<uuid>` (`PlayerProgress.deviceID`).

- `appAccountToken` = el UUID de ese id (se quita el prefijo `ios-`). Apple lo devuelve en cada transacción y notificación, así que la API sabe de quién es la compra sin cuentas.
- **Reinstalar** genera otro id. Al abrir, la app manda sus `currentEntitlements`; la API reconoce el `originalTransactionId` y pasa la suscripción al id nuevo.
- **Varios iPhone con el mismo Apple ID** comparten la suscripción. La API permite un `originalTransactionId` en varios usuarios; no es fraude, es como funciona Apple.
- Cuando existan cuentas, el `appAccountToken` pasa a ser el UUID de la cuenta y se migra por `originalTransactionId`.

## 3. API en Go

Un paquete nuevo, `backend/internal/billing`, con la misma forma que `memory` y `push`: solo biblioteca estándar, una interfaz `Store` con `MemStore` ahora y base de datos después.

### Rutas

| Método | Ruta | Qué hace |
| --- | --- | --- |
| POST | `/v1/users/{user}/purchases` | `{signedTransaction}`: verifica, guarda y devuelve los derechos |
| GET | `/v1/users/{user}/entitlements` | Plan activo, vence, renovación, gracia, origen (compra o familia) |
| GET | `/v1/users/{user}/offer?placement=` | Si mostrar el muro, qué productos, cuál resaltar, variante del experimento |
| POST | `/v1/users/{user}/cancel-survey` | `{reason}`: guarda el motivo y responde si hay oferta para quedarse |
| POST | `/v1/users/{user}/offers/{offerId}/signature` | Firma una oferta promocional (JWS) para retener o recuperar |
| POST | `/v1/appstore/notifications` | Notificaciones V2 de Apple (`{signedPayload}`) |

`/v1/appstore/notifications` necesita una URL pública con HTTPS: hoy la API solo corre en `localhost`. Hay que publicarla antes de activar las notificaciones en App Store Connect (una URL para sandbox y otra para producción). **[decidir dónde se despliega]**

### Modelo

```go
type Entitlement struct {
    User                  string
    ProductID             string
    OriginalTransactionID string
    Plan                  Plan          // monthly, annual, family
    Ownership             Ownership     // purchased, familyShared
    ExpiresAt             time.Time
    AutoRenew             bool
    InGracePeriod         bool          // Apple reintenta el cobro y el usuario sigue con acceso
    InBillingRetry        bool          // reintento sin acceso
    RevokedAt             *time.Time    // reembolso o salió de la familia
    Environment           Environment   // Sandbox o Production
    UpdatedAt             time.Time
}

// Active dice si el usuario tiene Plus en este momento.
func (e Entitlement) Active(now time.Time) bool {
    return e.RevokedAt == nil && (now.Before(e.ExpiresAt) || e.InGracePeriod)
}

type Store interface {
    Upsert(e Entitlement)
    ForUser(user string) []Entitlement
    LinkUser(originalTransactionID, user string) // reinstalación o cuenta nueva
    SeenNotification(uuid string) bool          // idempotencia
}
```

### Verificar la firma de Apple (JWS)

Sin bibliotecas externas, como `push`:

1. Separar el JWS en sus tres partes y leer la cabecera: `alg` debe ser `ES256` y `x5c` traer tres certificados.
2. Verificar la cadena: hoja → intermedio → **Apple Root CA - G3**, que va embebido en el binario (no se confía en la raíz que trae el mensaje). Comprobar las extensiones de Apple: `1.2.840.113635.100.6.11.1` en la hoja y `1.2.840.113635.100.6.2.1` en el intermedio.
3. Verificar la firma ECDSA de la hoja sobre `cabecera.cuerpo`.
4. Comprobar `bundleId == app.triblia.ios` y que el entorno sea el esperado.
5. Para la fecha de validez de la cadena se usa `signedDate` del mensaje, así una notificación que llega tarde sigue siendo válida.

Las pruebas usan una raíz propia generada en la prueba; la raíz de Apple se inyecta igual que `Now` en `Server`.

### Notificaciones V2: qué hace cada una

| Tipo (subtipo) | Efecto |
| --- | --- |
| `SUBSCRIBED` (`INITIAL_BUY`, `RESUBSCRIBE`) | Crea o reactiva el derecho |
| `DID_RENEW` (`BILLING_RECOVERY`) | Mueve `ExpiresAt`; quita gracia y reintento |
| `DID_CHANGE_RENEWAL_STATUS` | Actualiza `AutoRenew` (desactivó la renovación: señal para la oferta de quedarse) |
| `DID_CHANGE_RENEWAL_PREF` | Cambio de plan programado |
| `DID_FAIL_TO_RENEW` (`GRACE_PERIOD`) | `InGracePeriod = true`; la app avisa que actualice el pago |
| `GRACE_PERIOD_EXPIRED`, `EXPIRED` | Cierra el derecho; guarda el motivo para la oferta de regreso |
| `REFUND`, `REVOKE` | `RevokedAt`; quita acceso al instante |
| `REFUND_REVERSED` | Devuelve el acceso |
| `OFFER_REDEEMED` | Registra qué oferta funcionó |
| `TEST` | Responde 200 para probar la URL |

Cada notificación trae un `notificationUUID`: si ya se procesó, se responde 200 sin hacer nada. Si la API responde error, Apple reintenta varias veces durante unos días.

Antes de implementar, confirmar la lista vigente de tipos y subtipos en la referencia `notificationType` de Apple: cambia de un año a otro.

### App Store Server API

Cliente HTTP con un JWT ES256 firmado con la **clave de compras dentro de la app** (`.p8`, ID de clave e ID de emisor de App Store Connect). Se usa para:

- **Reconciliar:** una vez al día, pedir el estado de las suscripciones de quien tiene `AutoRenew` o gracia, por si se perdió una notificación.
- **Firmar ofertas promocionales** con la misma clave (ver sección 6).
- **Pedir una notificación de prueba** al configurar la URL.

La `.p8` se guarda como el certificado de push: fuera del repo, en `~/Certificados/Triblia-IAP/`, con la ruta en una variable de entorno (`APPSTORE_KEY_P8`, `APPSTORE_KEY_ID`, `APPSTORE_ISSUER_ID`).

## 4. App iOS

### `Store` (nuevo, `Model/Store.swift`)

`@MainActor @Observable`, inyectado con `.environment` como `PlayerProgress`:

- **Al abrir:**
  - Empieza a escuchar `Transaction.updates` en una tarea que vive toda la sesión.
  - Recorre `Transaction.currentEntitlements` y calcula `plan`.
  - Manda cada transacción a la API.
- **`products`:** `Product.products(for:)` con los tres IDs, cargados una vez.
- **`purchase(_ product:)`:**
  1. Llama `product.purchase(options: [.appAccountToken(uuid)])`.
  2. Si sale `.success(.verified(tx))`, manda la transacción a la API, actualiza `plan` y recién entonces llama `tx.finish()`.
  3. Si la API no responde, termina la transacción igual (StoreKit ya la verificó) y la reenvía en el próximo arranque.
  4. `.pending` (por ejemplo, Pedir la compra en familia) muestra un aviso y espera a `Transaction.updates`.
  5. `.userCancelled` no muestra error.
- **Restaurar:** `AppStore.sync()` desde ajustes. Casi nunca hace falta: `currentEntitlements` ya se actualiza solo.
- **`hasPlus`:** `plan != nil`. Las funciones que viven en el teléfono la consultan; las que viven en la API, preguntan a la API.

### Muro de pago (`Plus/PaywallView.swift`)

Una vista propia, con el diseño de la app (Leo, Nunito y el azul de acción), en vez de `SubscriptionStoreView`, para poder cambiar orden, textos y producto resaltado según lo que diga `/offer`.

Debe cumplir la guía 3.1.2 de Apple:

- Precio y período de cada plan, tomados de `Product.displayPrice`; nunca escritos a mano.
- Qué incluye.
- Duración de la prueba y qué se cobra al terminar.
- Enlaces a términos de uso y privacidad.
- Botón de restaurar.

Precios como hace Duolingo, pero honestos: el anual muestra su equivalente mensual (`price / 12`, con el formato de la moneda) al lado del total. No se muestra un precio "tachado" que nadie paga.

### Dónde aparece el muro

Cada lugar es un `placement` que se manda a `/offer`, y la API decide si toca mostrarlo:

| Placement | Momento | Beneficio al frente |
| --- | --- | --- |
| `lesson_end` | En el carrusel de fin de lección, a partir de la lección N (la API decide N) | El que más usa ese usuario |
| `weak_verses` | Al tocar "Repasar mis versículos débiles" | Repaso personalizado |
| `bible_version` | Al elegir otra versión de la Biblia | Más versiones |
| `audio` | Al tocar el modo audio | Modo audio |
| `streak_shield` | Al gastar el último protector | Protectores que se recargan |
| `settings` | Ajustes → TriBlia Plus | Todos |

Nunca en medio de una lección ni antes de la primera lección terminada.

### Administrar y cancelar

Ajustes → TriBlia Plus muestra el plan, la fecha de renovación y **Administrar suscripción**:

1. Una pantalla opcional pregunta el motivo (caro, no lo uso, solo quería probar, problema técnico, otro). Se puede saltar con un toque.
2. Según el motivo, la API puede ofrecer algo: pasar a mensual, una oferta promocional o nada.
3. Luego se abre `.manageSubscriptionsSheet`, la hoja de Apple, donde se cancela de verdad.

Apple no permite poner trabas para cancelar, así que es un solo paso extra y se puede saltar.

### Modo de capturas

Siguiendo `DebugLaunch`:

- `-tribliaPlus YES` enciende Plus aunque la bandera esté apagada.
- `-tribliaPaywall settings` abre la pantalla de Plus con ese placement (y enciende Plus).

Para probar compras se usa el archivo de configuración StoreKit `apps/ios/TriBlia.storekit`, que el esquema usa al correr en el simulador. Esas compras son del entorno Xcode: StoreKit las da por buenas en el teléfono, pero la API las rechaza (422) porque no las firma Apple. Las compras que la API acepta llegan con sandbox o TestFlight.

## 5. Pruebas

| Nivel | Cómo |
| --- | --- |
| Go | Verificación JWS con una cadena de certificados generada en la prueba; cada tipo de notificación aplicado a un `MemStore`; idempotencia por `notificationUUID`; enlace por `originalTransactionId` al reinstalar |
| iOS unitarias | `SKTestSession` con `TriBlia.storekit`: compra, cancelación, renovación acelerada, reembolso, compra pendiente, `appAccountToken` presente |
| Sandbox | Cuenta de prueba de App Store Connect en un iPhone con TestFlight; renovaciones aceleradas (una "anual" dura una hora) |
| Notificaciones | URL de sandbox apuntando a la API publicada y "Request a Test Notification" desde la App Store Server API |

Lo aprendido con StoreKit Testing (Xcode, simulador en español):

- `Product.price` llega mal escalado (139.900 queda 139,9; 34,99 queda 34), aunque `displayPrice` sale bien. El App Store real no lo hace. Por eso el precio mensual del anual se prueba con una función aparte (`Product.monthly(fromYearly:…)`) y no con el producto de prueba.
- Para que una suscripción venza en la prueba hay que apagar antes su renovación automática; si no, StoreKit la renueva al instante.
- `simctl launch` no usa el archivo `.storekit`, pero el simulador guarda las compras locales de las pruebas: la app las ve al abrirla.
- Si la app se abrió a mano justo antes, el ejecutor de pruebas puede quedarse esperando: se arregla apagando y encendiendo el simulador.

`make test` corre en el build-runner como hoy. Las pruebas de StoreKit van con `make ios-test` en el Mac.

## 6. Ofertas para retener y recuperar

En fase 3, cuando ya haya suscriptores:

- **Oferta introductoria** (la prueba de 7 días): Apple decide quién puede usarla. iOS 26 permite además que la API diga si un usuario es elegible.
- **Ofertas promocionales firmadas:** para quien desactivó la renovación o respondió "muy caro". La API firma la oferta como JWS con la clave `.p8` y la app la pasa en la compra. En iOS 26 esto ya es una opción de compra con JWS compacto.
- **Ofertas de regreso (win-back):** se configuran en App Store Connect para exsuscriptores y Apple decide quién las ve. Es lo equivalente al `THIRTY_DAY_WINBACK` de Duolingo, sin código propio.
- **Códigos de oferta:** para campañas con iglesias o grupos. Se canjean con `.offerCodeRedemption`.

Antes de la fase 3, revisar en la documentación de StoreKit los nombres exactos de las opciones de compra de iOS 26 (ofertas firmadas, elegibilidad introductoria y la vista de ofertas). La sesión de WWDC25 las presenta, pero el detalle de la API se debe confirmar al implementar.

## 7. Medición

Eventos (la analítica todavía no existe; esto define qué mandar cuando exista):

`paywall_shown {placement, variant}` · `paywall_dismissed` · `purchase_started {product}` · `purchase_succeeded {product, trial}` · `purchase_failed {reason}` · `purchase_pending` · `trial_converted` · `renewal_disabled` · `cancel_survey {reason}` · `refund` · `winback_redeemed`

Métricas:

- Conversión a prueba por placement.
- Prueba → pago.
- Retención a 7 días de quien vio el muro contra quien no (para saber si el muro espanta).
- Ingreso por usuario a 30 días.
- Versículos recordados a 30 días, para que cobrar no rompa lo que importa.

## 8. Orden de trabajo

| Fase | Qué | Resultado |
| --- | --- | --- |
| 0 | App Store Connect: grupo, tres productos, precios, prueba, Compartir en Familia en el familiar, clave `.p8`, contrato de apps de pago con datos bancarios e impuestos | Productos listos para sandbox |
| 1 ✅ | `billing` en Go: JWS, `MemStore`, `/purchases`, `/entitlements`, pruebas (28/11/2026) | La API sabe quién pagó |
| 2 ✅ | iOS: `Purchases`, `TriBlia.storekit`, pantalla de Plus (oferta o plan activo) desde el botón Plus del camino, administrar y restaurar, detrás de `TRIBLIA_PLUS_ENABLED` (28/11/2026) | Se compra en el simulador; sandbox cuando existan los productos en App Store Connect |
| 3 | API publicada con HTTPS, notificaciones V2, reconciliación diaria | El estado sigue a Apple sin abrir la app |
| 4 | `/offer` con experimentos y el resto de placements | Se puede medir |
| 5 | Encuesta de cancelación, ofertas firmadas, win-back, códigos | Retener y recuperar |

La bandera de cobro se enciende cuando la retención a 7 días esté estable (primero el hábito). Las fases 1 y 2 se pueden hacer en paralelo: comparten solo el formato de `/purchases`.

## Decisiones pendientes

1. Nombre del plan.
2. Precios y duración de la prueba (7 o 14 días: es el experimento 6 del estudio).
3. ¿Familiar desde el lanzamiento?
4. Dónde se publica la API con HTTPS para recibir notificaciones.
5. Desde qué lección aparece el muro (`lesson_end`): propuesta, la 5.
