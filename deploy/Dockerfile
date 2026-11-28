# Imagen de producción de la API: binario estático sobre distroless.
FROM golang:1.27-alpine AS build
WORKDIR /src
COPY go.mod ./
RUN go mod download
COPY backend backend
COPY content content
RUN CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o /out/triblia-api ./backend/cmd/api

# Etapa de pruebas (Jenkins: docker build --target test).
FROM build AS test
RUN go vet ./... && go test ./...

FROM gcr.io/distroless/static-debian12:nonroot
COPY --from=build /out/triblia-api /triblia-api
ENV PORT=8080 TZ=America/Bogota
EXPOSE 8080
USER nonroot
ENTRYPOINT ["/triblia-api"]
