# TriBlia

App para memorizar versículos bíblicos (texto y cita) con la mecánica de Duolingo: lecciones cortas, un camino, racha de aciertos y un motor de repaso. Primero iOS nativo; después Android y web.

El origen del proyecto, las decisiones y los documentos base están en [docs/origen/TriBlia](docs/origen/TriBlia): [TriBlia_conversacion.md](docs/origen/TriBlia/TriBlia_conversacion.md), notas, reverse engineering de Duolingo, fundamentos científicos y el banco de versículos.

## Estructura

```
go.mod                  módulo Go del monorepo (github.com/jacknemesis/trivia)
content/                contenido canónico, única fuente de verdad
  verses/rv1909_fase1.json   159 versículos RV1909 en 9 secciones y 30 unidades
  content.go                 lo embebe para el backend
  tools/normalize.py         lo regenera desde docs/origen/.../bank.json
backend/
  cmd/api               servidor HTTP
  cmd/lessondump        imprime lecciones generadas para revisar contenido
  internal/lesson       arma la lección de un versículo (ejercicios y distractores)
  internal/memory       motor de repaso: vida media, p = 2^(-Δ/h)
  internal/httpapi      rutas /v1
apps/ios/               app SwiftUI (iOS 26+), proyecto con XcodeGen
assets/personajes/      ilustraciones provisionales del elenco
docs/origen/            material de producto y diseño
```

## Cómo correrlo

```bash
make api          # API en http://localhost:8080
make test         # pruebas de Go (en el build-runner)
make ios-gen      # genera apps/ios/TriBlia.xcodeproj
make ios-build    # compila para el simulador
make ios-test     # pruebas de iOS en el simulador "TriBlia iPhone"
make lessons V="juan-3-16 salmos-23-1"   # revisar lecciones generadas
```

Con la API corriendo, abre `apps/ios/TriBlia.xcodeproj` y ejecuta en un simulador: la app la busca en `localhost:8080` (`TRIBLIA_API_URL` en `project.yml`).

En Debug, la app acepta argumentos para abrir cualquier estado sin tocar la pantalla y sacar capturas (ver `apps/ios/TriBlia/App/DebugLaunch.swift`):

```bash
xcrun simctl launch "TriBlia iPhone" app.triblia.ios -tribliaOpen juan-3-16 -tribliaAutoplay 5 -tribliaShow correct
```

## API

| Método | Ruta | Qué hace |
| --- | --- | --- |
| GET | `/v1/path` | Secciones, unidades y versículos del camino |
| GET | `/v1/verses/{id}` | Un versículo |
| GET | `/v1/verses/{id}/lesson?seed=` | Lección del versículo: leer, completar, ordenar, ¿dónde está?, primeras letras y de memoria, más repasos de la unidad |
| POST | `/v1/users/{user}/reviews` | `{verseId, correct}`: actualiza la memoria del versículo |
| GET | `/v1/users/{user}/memory` | Estado de memoria: vida media, probabilidad de recordar, si toca repaso |

El usuario todavía es un id anónimo del dispositivo y la memoria vive en RAM (`memory.MemStore`). La base de datos implementa la misma interfaz `memory.Store`.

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
