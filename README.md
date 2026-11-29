# TriBlia

App para memorizar versículos bíblicos (texto y cita) con la mecánica de Duolingo: lecciones cortas, un camino, racha de aciertos y un motor de repaso. Primero iOS nativo; después Android y web.

El origen del proyecto, las decisiones y los documentos base están en [docs/origen/TriBlia](docs/origen/TriBlia): [TriBlia_conversacion.md](docs/origen/TriBlia/TriBlia_conversacion.md), notas, reverse engineering de Duolingo, fundamentos científicos y el banco de versículos.

## Estructura

```
go.mod                  módulo Go del monorepo (github.com/jacknemesis/trivia)
content/                contenido canónico, única fuente de verdad
  verses/banco.json          banco v2: 126 versículos RV1909 (26 bonus) en 4 niveles,
                             12 categorías y 43 unidades, con texto por versión
  content.go                 lo embebe para el backend
  tools/curriculo.py         categorías, bonus y prueba de ubicación (lo que se edita a mano)
  tools/build_bank.py        arma banco.json desde el currículo (make content)
  tools/fetch_rva.py         baja el texto RV1909 que falte de BibleGateway (RVA)
  fuentes/                   texto de origen: el banco de la fase 1 y lo bajado de BibleGateway
backend/
  cmd/api               servidor HTTP
  cmd/lessondump        imprime lecciones generadas para revisar contenido
  internal/lesson       arma la lección de un versículo (ejercicios y distractores)
  internal/memory       motor de repaso: vida media, p = 2^(-Δ/h)
  internal/push         tokens de dispositivos y envío por APNs
  internal/billing      verifica compras del App Store (JWS) y guarda suscripciones
  internal/httpapi      rutas /v1
apps/ios/               app SwiftUI (iOS 26+), proyecto con XcodeGen
assets/personajes/      ilustraciones provisionales del elenco
assets/sonidos/         sonidos provisionales (generar.py los sintetiza; app/ va en el bundle)
docs/origen/            material de producto y diseño
```

## Cómo correrlo

```bash
make api          # API en http://localhost:8080
make test         # pruebas de Go (en el build-runner)
make ios-gen      # genera apps/ios/TriBlia.xcodeproj
make ios-build    # compila para el simulador
make ios-test     # pruebas de iOS en el simulador "TriBlia iPhone"
make lessons V="juan-3-16 salmos-23-1-6"   # revisar lecciones generadas
```

Con la API corriendo, abre `apps/ios/TriBlia.xcodeproj` y ejecuta en un simulador: la app la busca en `localhost:8080` (`TRIBLIA_API_URL` en `project.yml`).

En Debug, la app acepta argumentos para abrir cualquier estado sin tocar la pantalla y sacar capturas (ver `apps/ios/TriBlia/App/DebugLaunch.swift`):

```bash
xcrun simctl launch "TriBlia iPhone" app.triblia.ios -tribliaOpen juan-3-16 -tribliaAutoplay 5 -tribliaShow correct
```

## API

| Método | Ruta | Qué hace |
| --- | --- | --- |
| GET | `/v1/path?version=` | Niveles (secciones), categorías (unidades) y versículos del camino en esa versión, más la lista de versiones y categorías |
| GET | `/v1/placement?version=&seed=` | Prueba de ubicación: 6 versículos con 2 huecos cada uno |
| GET | `/v1/verses/{id}` | Un versículo |
| GET | `/v1/verses/{id}/lesson?version=&seed=` | Lección del versículo: leer, completar, ordenar, ¿dónde está?, primeras letras y de memoria, más repasos de la unidad |
| POST | `/v1/users/{user}/reviews` | `{verseId, correct}`: actualiza la memoria del versículo |
| PUT | `/v1/users/{user}/devices/{token}` | `{environment: sandbox\|production}`: registra el token de APNs del dispositivo |
| POST | `/v1/users/{user}/push/test` | Manda una notificación de prueba a sus dispositivos. Solo con `APNS_TEST_ROUTE=1` |
| GET | `/v1/users/{user}/memory` | Estado de memoria: vida media, probabilidad de recordar, si toca repaso |
| POST | `/v1/users/{user}/purchases` | `{signedTransaction}`: verifica la firma de Apple y guarda la suscripción |
| GET | `/v1/users/{user}/entitlements` | `{plus, active, subscriptions}`: si tiene TriBlia Plus y cuál suscripción se lo da |

El usuario todavía es un id anónimo del dispositivo y la memoria vive en RAM (`memory.MemStore`). La base de datos implementa la misma interfaz `memory.Store`.

## Compras

Diseño completo en [docs/diseno-compras.md](docs/diseno-compras.md). La API verifica cada transacción contra Apple Root CA - G3, un certificado público que va embebido en el binario (`backend/internal/billing/AppleRootCA-G3.cer`, vence en 2039); al arrancar se comprueba su huella SHA-256. Las transacciones de Sandbox y de Production se aceptan las dos (App Review compra en Sandbox); las del entorno Xcode (archivo `.storekit` local) se rechazan porque no las firma Apple.

### En la app

TriBlia Plus está apagado (`TRIBLIA_PLUS_ENABLED: NO` en `project.yml`). Para verlo en el simulador, con las compras de `apps/ios/TriBlia.storekit`:

```bash
xcrun simctl launch "TriBlia iPhone" app.triblia.ios -tribliaPaywall settings
```

`Purchases` (StoreKit 2) desbloquea con lo que dice StoreKit y manda cada transacción a `POST /purchases`. Antes de publicar falta: crear los productos en App Store Connect y publicar una política de privacidad (`TRIBLIA_PRIVACY_URL`).

## Notificaciones push

La app está en App Store Connect como «Triblia» (Apple ID 6840240204, bundle `app.triblia.ios`; «Trivia Biblia» ya estaba tomado como nombre de tienda). En el iPhone se llama «Trivia Biblia».

- La app pide permiso al terminar la primera lección y manda su token a la API en cada arranque. Las builds Debug registran tokens de sandbox; TestFlight y la App Store, de producción.
- La API envía con el certificado APNs (Sandbox & Production, vence el 28/12/2027). El certificado, la clave y el `.p12` están fuera del repo, en `~/Certificados/Triblia-APNs/`; la contraseña del `.p12` está en el llavero (servicio «Triblia APNs p12»).
- Prueba de punta a punta en el simulador:

```bash
APNS_CERT_PEM=~/Certificados/Triblia-APNs/triblia-apns.pem APNS_TEST_ROUTE=1 make api
xcrun simctl launch "TriBlia iPhone" app.triblia.ios -tribliaPush YES   # pide el permiso al abrir
curl -X POST localhost:8080/v1/users/<deviceID>/push/test
```

El `deviceID` está en las preferencias de la app (`triblia.progress.v1`). Las capturas del simulador no muestran avisos ni banners del sistema: para ver la notificación, abre el Centro de notificaciones.

## Diseño

Dirección aprobada: propuesta 4, «Leo reacciona». UI blanca, azul `#3B82F6` para la acción, verde y rojo para el resultado, naranja fuego `#FF6A1A` cuando la racha llega a 5 y el XP se duplica. Tipografía: Nunito (Regular, SemiBold, Bold, ExtraBold y Black, licencia OFL, en `apps/ios/TriBlia/Resources/Fonts`), usada con `Font.tb(tamaño, peso)`.

## Personajes y Masko

Leo es la mascota; el elenco humano (Tomás, Sara, Daniel, Elías…) tiene un papel en la app según la nota 05. Las imágenes actuales son provisionales.

Las animaciones de los avatares se harán con [Masko](https://masko.ai). El MCP está registrado para todos los proyectos (`claude mcp add --transport http --scope user masko https://masko.ai/api/mcp`) y requiere autenticarse una vez con `/mcp`.

En la app, todo pasa por `CharacterAvatar` (`apps/ios/TriBlia/Characters`). Los recursos se nombran `<personaje>-<emoción>` (`leo-feliz`, `leo-triste`, `leo-enfuego`…). Si falta una emoción, se usa `<personaje>` y la emoción se sugiere con movimiento. Cuando lleguen los clips de Masko, ese es el único lugar que cambia.

## Pendiente

- Animaciones de Masko por emoción, y versiones con transparencia para quitar el truco del fondo blanco.
- Ejercicio de decirlo en voz alta (reconocimiento de voz) y la voz de Ana.
- Cuentas, base de datos y repasos mezclados entre unidades.
- Bundle id definitivo (hoy `app.triblia.ios`) y equipo de firma.
- Aprobar el banco de versículos (todos están «por revisar») y licencias de RVR1960, NTV y NVI.
