// Package httpapi expone el camino, las lecciones y el motor de repaso.
package httpapi

import (
	"context"
	"encoding/json"
	"errors"
	"log/slog"
	"net/http"
	"regexp"
	"strconv"
	"time"

	"github.com/jacknemesis/trivia/backend/internal/billing"
	"github.com/jacknemesis/trivia/backend/internal/lesson"
	"github.com/jacknemesis/trivia/backend/internal/memory"
	"github.com/jacknemesis/trivia/backend/internal/push"
	"github.com/jacknemesis/trivia/content"
)

type Server struct {
	Bank    *content.Bank
	Lessons *lesson.Builder
	Memory  memory.Store
	Devices push.Store
	// Push envía por APNs; nil si la API corre sin certificado.
	Push Sender
	// PushTestRoute habilita POST /v1/users/{user}/push/test, que manda una
	// notificación de prueba. Solo para desarrollo: no tiene autenticación.
	PushTestRoute bool
	// Purchases guarda las suscripciones; Verifier comprueba la firma de
	// Apple (main lo arma con la raíz embebida). Sin Verifier, POST /purchases
	// responde 503.
	Purchases billing.Store
	Verifier  *billing.Verifier
	Now       func() time.Time
	Log       *slog.Logger
}

// Sender es lo que la API necesita de push.Client.
type Sender interface {
	Send(ctx context.Context, d push.Device, a push.Alert) (string, error)
}

func New(bank *content.Bank, store memory.Store, log *slog.Logger) *Server {
	return &Server{Bank: bank, Lessons: lesson.NewBuilder(bank), Memory: store, Devices: push.NewMemStore(), Purchases: billing.NewMemStore(), Now: time.Now, Log: log}
}

func (s *Server) Handler() http.Handler {
	mux := http.NewServeMux()
	mux.HandleFunc("GET /healthz", func(w http.ResponseWriter, _ *http.Request) {
		writeJSON(w, http.StatusOK, map[string]bool{"ok": true})
	})
	mux.HandleFunc("GET /v1/path", s.path)
	mux.HandleFunc("GET /v1/verses/{id}", s.verse)
	mux.HandleFunc("GET /v1/verses/{id}/lesson", s.lesson)
	mux.HandleFunc("GET /v1/users/{user}/memory", s.userMemory)
	mux.HandleFunc("POST /v1/users/{user}/reviews", s.review)
	mux.HandleFunc("PUT /v1/users/{user}/devices/{token}", s.putDevice)
	mux.HandleFunc("POST /v1/users/{user}/purchases", s.postPurchase)
	mux.HandleFunc("GET /v1/users/{user}/entitlements", s.entitlements)
	if s.PushTestRoute {
		mux.HandleFunc("POST /v1/users/{user}/push/test", s.pushTest)
	}
	return s.logRequests(mux)
}

// --- Camino ---------------------------------------------------------------

type pathVerse struct {
	ID         string             `json:"id"`
	Ref        string             `json:"ref"`
	Theme      string             `json:"theme"`
	Words      int                `json:"words"`
	Difficulty content.Difficulty `json:"difficulty"`
}

type pathUnit struct {
	ID     string      `json:"id"`
	Verses []pathVerse `json:"verses"`
}

type pathSection struct {
	ID    int        `json:"id"`
	Title string     `json:"title"`
	Units []pathUnit `json:"units"`
}

type pathResponse struct {
	Translation content.Translation `json:"translation"`
	Sections    []pathSection       `json:"sections"`
}

func (s *Server) path(w http.ResponseWriter, _ *http.Request) {
	resp := pathResponse{Translation: s.Bank.Translation}
	for _, sec := range s.Bank.Sections {
		ps := pathSection{ID: sec.ID, Title: sec.Title}
		for _, u := range sec.Units {
			pu := pathUnit{ID: u}
			for _, v := range s.Bank.UnitVerses(u) {
				pu.Verses = append(pu.Verses, pathVerse{v.ID, v.Ref, v.Theme, v.Words, v.Difficulty})
			}
			ps.Units = append(ps.Units, pu)
		}
		resp.Sections = append(resp.Sections, ps)
	}
	writeJSON(w, http.StatusOK, resp)
}

func (s *Server) verse(w http.ResponseWriter, r *http.Request) {
	v, ok := s.Bank.Verse(r.PathValue("id"))
	if !ok {
		writeError(w, http.StatusNotFound, "Ese versículo no está en el banco.")
		return
	}
	writeJSON(w, http.StatusOK, v)
}

// --- Lecciones ------------------------------------------------------------

func (s *Server) lesson(w http.ResponseWriter, r *http.Request) {
	seed := uint64(s.Now().UnixNano())
	if q := r.URL.Query().Get("seed"); q != "" {
		n, err := strconv.ParseUint(q, 10, 64)
		if err != nil {
			writeError(w, http.StatusBadRequest, "seed debe ser un número entero positivo.")
			return
		}
		seed = n
	}
	l, err := s.Lessons.Build(r.PathValue("id"), seed)
	if err != nil {
		writeError(w, http.StatusNotFound, "Ese versículo no está en el banco.")
		return
	}
	writeJSON(w, http.StatusOK, l)
}

// --- Memoria --------------------------------------------------------------

// Hasta que haya cuentas, el usuario es un id anónimo que genera el dispositivo.
var userID = regexp.MustCompile(`^[A-Za-z0-9-]{8,64}$`)

type memoryView struct {
	memory.State
	HalfLifeDays float64   `json:"halfLifeDays"`
	Recall       float64   `json:"recall"`
	Due          bool      `json:"due"`
	NextDue      time.Time `json:"nextDue"`
	Mastered     bool      `json:"mastered"`
}

func (s *Server) view(st memory.State) memoryView {
	now := s.Now()
	return memoryView{st, st.HalfLifeDays(), st.Recall(now), st.Due(now), st.NextDue(), st.Mastered()}
}

func (s *Server) userMemory(w http.ResponseWriter, r *http.Request) {
	user := r.PathValue("user")
	if !userID.MatchString(user) {
		writeError(w, http.StatusBadRequest, "El id de usuario debe tener de 8 a 64 letras, números o guiones.")
		return
	}
	states := s.Memory.List(user)
	out := make([]memoryView, len(states))
	for i, st := range states {
		out[i] = s.view(st)
	}
	writeJSON(w, http.StatusOK, map[string]any{"verses": out})
}

type reviewRequest struct {
	VerseID string `json:"verseId"`
	Correct bool   `json:"correct"`
}

func (s *Server) review(w http.ResponseWriter, r *http.Request) {
	user := r.PathValue("user")
	if !userID.MatchString(user) {
		writeError(w, http.StatusBadRequest, "El id de usuario debe tener de 8 a 64 letras, números o guiones.")
		return
	}
	var req reviewRequest
	dec := json.NewDecoder(http.MaxBytesReader(w, r.Body, 4<<10))
	dec.DisallowUnknownFields()
	if err := dec.Decode(&req); err != nil {
		writeError(w, http.StatusBadRequest, "El cuerpo debe ser JSON con verseId y correct.")
		return
	}
	if _, ok := s.Bank.Verse(req.VerseID); !ok {
		writeError(w, http.StatusNotFound, "Ese versículo no está en el banco.")
		return
	}
	now := s.Now()
	st, ok := s.Memory.Get(user, req.VerseID)
	if !ok {
		// Primera vez: completar la lección es aprenderlo; un fallo deja la
		// vida media corta para que vuelva pronto.
		st = memory.New(req.VerseID, now)
		if !req.Correct {
			st = st.Review(false, now)
		}
	} else {
		st = st.Review(req.Correct, now)
	}
	s.Memory.Put(user, st)
	writeJSON(w, http.StatusOK, s.view(st))
}

// --- Notificaciones -------------------------------------------------------

type deviceRequest struct {
	Environment push.Environment `json:"environment"`
}

// putDevice registra (o refresca) el token de APNs de un dispositivo. La app
// lo llama cada vez que abre, porque Apple puede cambiar el token.
func (s *Server) putDevice(w http.ResponseWriter, r *http.Request) {
	user, token := r.PathValue("user"), r.PathValue("token")
	if !userID.MatchString(user) {
		writeError(w, http.StatusBadRequest, "El id de usuario debe tener de 8 a 64 letras, números o guiones.")
		return
	}
	if !push.ValidToken(token) {
		writeError(w, http.StatusBadRequest, "El token de APNs debe ser hexadecimal en minúsculas.")
		return
	}
	var req deviceRequest
	dec := json.NewDecoder(http.MaxBytesReader(w, r.Body, 1<<10))
	dec.DisallowUnknownFields()
	if err := dec.Decode(&req); err != nil || !req.Environment.Valid() {
		writeError(w, http.StatusBadRequest, "El cuerpo debe ser JSON con environment: sandbox o production.")
		return
	}
	d := push.Device{Token: token, Environment: req.Environment, UpdatedAt: s.Now()}
	s.Devices.Put(user, d)
	writeJSON(w, http.StatusOK, d)
}

type pushResult struct {
	Token       string           `json:"token"`
	Environment push.Environment `json:"environment"`
	APNsID      string           `json:"apnsId,omitempty"`
	Error       string           `json:"error,omitempty"`
}

// pushTest manda una notificación de prueba a todos los dispositivos del
// usuario y borra los tokens que Apple ya no acepta.
func (s *Server) pushTest(w http.ResponseWriter, r *http.Request) {
	user := r.PathValue("user")
	if !userID.MatchString(user) {
		writeError(w, http.StatusBadRequest, "El id de usuario debe tener de 8 a 64 letras, números o guiones.")
		return
	}
	if s.Push == nil {
		writeError(w, http.StatusServiceUnavailable, "La API corre sin certificado de APNs (APNS_CERT_PEM).")
		return
	}
	devices := s.Devices.List(user)
	if len(devices) == 0 {
		writeError(w, http.StatusNotFound, "Ese usuario no tiene dispositivos registrados.")
		return
	}
	alert := push.Alert{Title: "Trivia Biblia", Body: "Notificación de prueba: el push funciona."}
	out := make([]pushResult, 0, len(devices))
	for _, d := range devices {
		id, err := s.Push.Send(r.Context(), d, alert)
		res := pushResult{Token: d.Token, Environment: d.Environment, APNsID: id}
		if err != nil {
			res.Error = err.Error()
			if errors.Is(err, push.ErrUnregistered) {
				s.Devices.Remove(user, d.Token)
			}
		}
		out = append(out, res)
	}
	writeJSON(w, http.StatusOK, map[string]any{"results": out})
}

// --- Compras ----------------------------------------------------------------

type purchaseRequest struct {
	SignedTransaction string `json:"signedTransaction"`
}

type entitlementsResponse struct {
	// Plus dice si el usuario tiene el plan ahora; Active es la suscripción
	// que se lo da (la que vence más tarde).
	Plus          bool                  `json:"plus"`
	Active        *billing.Entitlement  `json:"active,omitempty"`
	Subscriptions []billing.Entitlement `json:"subscriptions"`
}

func (s *Server) entitlementsFor(user string) entitlementsResponse {
	subs := s.Purchases.ForUser(user)
	resp := entitlementsResponse{Subscriptions: subs}
	if best, ok := billing.Best(subs, s.Now()); ok {
		resp.Plus, resp.Active = true, &best
	}
	return resp
}

// postPurchase recibe una transacción firmada por Apple que la app obtuvo de
// StoreKit (compra, renovación o restauración), la verifica y la guarda.
// Sin cuentas, quien tiene el JWS puede asociarlo a su id: el JWS solo existe
// en los dispositivos del Apple ID que compró.
func (s *Server) postPurchase(w http.ResponseWriter, r *http.Request) {
	user := r.PathValue("user")
	if !userID.MatchString(user) {
		writeError(w, http.StatusBadRequest, "El id de usuario debe tener de 8 a 64 letras, números o guiones.")
		return
	}
	if s.Verifier == nil {
		writeError(w, http.StatusServiceUnavailable, "La API corre sin verificador de compras: las compras están desactivadas.")
		return
	}
	var req purchaseRequest
	dec := json.NewDecoder(http.MaxBytesReader(w, r.Body, 32<<10))
	dec.DisallowUnknownFields()
	if err := dec.Decode(&req); err != nil || req.SignedTransaction == "" {
		writeError(w, http.StatusBadRequest, "El cuerpo debe ser JSON con signedTransaction.")
		return
	}
	tx, err := s.Verifier.VerifyTransaction(req.SignedTransaction)
	if err != nil {
		if s.Log != nil {
			s.Log.Warn("compra rechazada", "err", err)
		}
		writeError(w, http.StatusUnprocessableEntity, "La transacción no es una suscripción de TriBlia con firma válida de Apple.")
		return
	}
	if s.Log != nil && tx.AppAccountToken != "" && tx.AppAccountToken != billing.AccountToken(user) {
		// Otro id del mismo Apple ID (reinstalación u otro iPhone): se enlaza igual.
		s.Log.Info("compra de otro id", "product", tx.ProductID)
	}
	billing.Record(s.Purchases, user, tx, s.Now())
	writeJSON(w, http.StatusOK, s.entitlementsFor(user))
}

func (s *Server) entitlements(w http.ResponseWriter, r *http.Request) {
	user := r.PathValue("user")
	if !userID.MatchString(user) {
		writeError(w, http.StatusBadRequest, "El id de usuario debe tener de 8 a 64 letras, números o guiones.")
		return
	}
	writeJSON(w, http.StatusOK, s.entitlementsFor(user))
}

// --- utilidades -----------------------------------------------------------

func writeJSON(w http.ResponseWriter, code int, v any) {
	w.Header().Set("Content-Type", "application/json; charset=utf-8")
	w.WriteHeader(code)
	_ = json.NewEncoder(w).Encode(v)
}

func writeError(w http.ResponseWriter, code int, msg string) {
	writeJSON(w, code, map[string]string{"error": msg})
}

type statusRecorder struct {
	http.ResponseWriter
	code int
}

func (r *statusRecorder) WriteHeader(code int) { r.code = code; r.ResponseWriter.WriteHeader(code) }

func (s *Server) logRequests(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		start := time.Now()
		rec := &statusRecorder{ResponseWriter: w, code: http.StatusOK}
		next.ServeHTTP(rec, r)
		if s.Log != nil {
			// El patrón de la ruta y no la ruta: así el log no guarda ids de
			// usuario ni tokens de APNs.
			route := r.Pattern
			if route == "" {
				route = r.URL.Path
			}
			s.Log.Info("http", "method", r.Method, "route", route, "status", rec.code, "ms", time.Since(start).Milliseconds())
		}
	})
}
