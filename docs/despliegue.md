# Despliegue de la API

La API corre en la VM **triblia-api** de LookerHost (cuenta Cloud City
Colombia, nodo `apoyo`, IP interna 192.168.4.26, service id
`6b0b234bbe68ed28018a6bfd`).

- URL pública: https://triblia-api-018a6bfd.vps.lookerhost.com (TLS en el
  Caddy de LookerHost, que reenvía al puerto 80 de la VM).
- La API va en Docker (`deploy/docker-compose.yml`), con el puerto 80 de la
  VM apuntando al 8080 del contenedor.
- Push: el certificado APNs (sandbox y producción) está solo en el servidor,
  en `/opt/triblia/apns.pem`, legible por el usuario del contenedor.

## Despliegue continuo

Jenkins corre en la misma VM (`deploy/jenkins/`) y escucha solo en
`127.0.0.1:8090`. Revisa `main` cada 2 minutos y ejecuta el `Jenkinsfile`:

1. `go vet` y `go test` dentro de la imagen (etapa `test`).
2. Construye la imagen nueva.
3. La levanta y espera a que `/healthz` responda. Si no responde, el job falla
   y muestra los logs.

**Todo commit en `main` llega a producción en unos 3 minutos**, aunque solo
toque la app de iOS.

Para entrar a Jenkins, abre un túnel y usa el usuario `admin`. La contraseña
está en `/opt/triblia/jenkins.env`, solo en el servidor.

    ssh -i ~/.ssh/triblia_vps -L 8090:127.0.0.1:8090 cliente@192.168.4.26

## Pendiente

- Los datos viven en memoria: cada despliegue borra el progreso de los
  usuarios y los tokens de push. Hace falta una base de datos antes de abrir
  la app a más gente.
- La app de iOS apunta aquí desde el build 2 de TestFlight (rama
  `testflight/2`); en `main`, Release todavía apunta a localhost.
