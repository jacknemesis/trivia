# Despliegue de la API

La API de Go corre en la VM **triblia-api** de LookerHost (cuenta Cloud City Colombia).

| Qué | Dónde |
|---|---|
| URL pública | https://triblia-api-018a6bfd.vps.lookerhost.com (el Caddy de LookerHost pone el TLS y reenvía al puerto 80) |
| VM | `6b0b234bbe68ed28018a6bfd`, vmid 148, nodo `apoyo`, 192.168.4.26, 2 vCPU, 2 GB + 2 GB de swap, 20 GB |
| Entrar | `ssh -i ~/.ssh/triblia_vps cliente@192.168.4.26` (red de LookerHost o VPN) |
| Código en el servidor | `/opt/triblia/src` (copia de `main`, solo para el primer arranque) |
| Secretos | `/opt/triblia/apns.pem` (certificado APNs, legible por el contenedor) y `/opt/triblia/jenkins.env` (contraseña de `admin` de Jenkins). Nunca en el repo. |

## Despliegue continuo

Jenkins corre en la misma VM (`deploy/jenkins/`, solo en `127.0.0.1:8090`) y revisa `main` cada 2 minutos. Por cada commit:

1. **Pruebas**: `docker build --target test` corre `go vet` y `go test` dentro de la imagen.
2. **Imagen**: construye `triblia-api:latest`.
3. **Desplegar**: `docker compose up -d` y espera a que `/healthz` responda; si no, muestra los logs y falla. Cada despliegue tarda unos 3 minutos.

Un push a `main` llega solo a producción, también los commits que solo tocan la app. **La memoria de repaso y los tokens de push viven en RAM, así que se pierden en cada despliegue** hasta que haya base de datos.

Para abrir Jenkins desde el Mac:

```bash
ssh -i ~/.ssh/triblia_vps -L 8090:127.0.0.1:8090 cliente@192.168.4.26
```

Después se abre http://127.0.0.1:8090 con el usuario `admin`. La contraseña se lee en el servidor con `sudo cat /opt/triblia/jenkins.env`.

Si cambias algo en `deploy/jenkins/`, Jenkins no se reconstruye solo:

```bash
cd /opt/triblia/src && sudo git pull && sudo DOCKER_GID=$(getent group docker | cut -d: -f3) docker compose -f deploy/jenkins/compose.yml up -d --build
```

## La app

La configuración Release de iOS (TestFlight y tienda) apunta a la URL pública. La rama de cada build de TestFlight es `testflight/<n>`. Debug sigue usando `http://localhost:8080`.
