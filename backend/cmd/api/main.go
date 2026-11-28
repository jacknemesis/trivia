// Comando api: servidor HTTP de TriBlia.
//
//	PORT=8080 go run ./backend/cmd/api
//
// Notificaciones push (opcional):
//
//	APNS_CERT_PEM   PEM con el certificado APNs y su clave privada
//	                (~/Certificados/Triblia-APNs/triblia-apns.pem).
//	APNS_TOPIC      bundle ID; por defecto app.triblia.ios.
//	APNS_TEST_ROUTE=1 habilita POST /v1/users/{user}/push/test (solo desarrollo).
//
// Compras (opcional; sin esto POST /purchases responde 503):
//
//	APPSTORE_ROOT_CA  certificado Apple Root CA - G3 (.cer); se comprueba su huella.
//	APPSTORE_BUNDLE_ID bundle de las transacciones; por defecto app.triblia.ios.
package main

import (
	"context"
	"errors"
	"log/slog"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"

	"github.com/jacknemesis/trivia/backend/internal/billing"
	"github.com/jacknemesis/trivia/backend/internal/httpapi"
	"github.com/jacknemesis/trivia/backend/internal/memory"
	"github.com/jacknemesis/trivia/backend/internal/push"
	"github.com/jacknemesis/trivia/content"
)

func main() {
	log := slog.New(slog.NewTextHandler(os.Stderr, nil))
	if err := run(log); err != nil {
		log.Error("api", "err", err)
		os.Exit(1)
	}
}

func run(log *slog.Logger) error {
	bank, err := content.Load()
	if err != nil {
		return err
	}
	port := os.Getenv("PORT")
	if port == "" {
		port = "8080"
	}
	api := httpapi.New(bank, memory.NewMemStore(), log)
	if pem := os.Getenv("APNS_CERT_PEM"); pem != "" {
		topic := os.Getenv("APNS_TOPIC")
		if topic == "" {
			topic = "app.triblia.ios"
		}
		client, err := push.NewClient(topic, pem, pem)
		if err != nil {
			return err
		}
		api.Push = client
		log.Info("push activo", "topic", topic)
	}
	api.PushTestRoute = os.Getenv("APNS_TEST_ROUTE") == "1"
	if path := os.Getenv("APPSTORE_ROOT_CA"); path != "" {
		roots, err := billing.LoadAppleRoot(path)
		if err != nil {
			return err
		}
		bundle := os.Getenv("APPSTORE_BUNDLE_ID")
		if bundle == "" {
			bundle = "app.triblia.ios"
		}
		api.Verifier = &billing.Verifier{Roots: roots, BundleID: bundle}
		log.Info("compras activas", "bundle", bundle)
	}
	srv := &http.Server{
		Addr:              ":" + port,
		Handler:           api.Handler(),
		ReadHeaderTimeout: 5 * time.Second,
	}
	ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
	defer stop()
	go func() {
		<-ctx.Done()
		shut, cancel := context.WithTimeout(context.Background(), 10*time.Second)
		defer cancel()
		_ = srv.Shutdown(shut)
	}()
	log.Info("api escuchando", "addr", srv.Addr, "versiculos", len(bank.Verses), "traduccion", bank.Translation.ID)
	if err := srv.ListenAndServe(); !errors.Is(err, http.ErrServerClosed) {
		return err
	}
	return nil
}
