// Package httpapi expone el camino, las lecciones y el motor de repaso.
package httpapi

import (
	"encoding/json"
	"log/slog"
	"net/http"
	"regexp"
	"strconv"
	"time"

	"github.com/jacknemesis/trivia/backend/internal/lesson"
	"github.com/jacknemesis/trivia/backend/internal/memory"
	"github.com/jacknemesis/trivia/content"
)

type Server struct {
	Bank    *content.Bank
	Lessons *lesson.Builder
	Memory  memory.Store
	Now     func() time.Time
	Log     *slog.Logger
}

func New(bank *content.Bank, store memory.Store, log *slog.Logger) *Server {
	return &Server{Bank: bank, Lessons: lesson.NewBuilder(bank), Memory: store, Now: time.Now, Log: log}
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
			s.Log.Info("http", "method", r.Method, "path", r.URL.Path, "status", rec.code, "ms", time.Since(start).Milliseconds())
		}
	})
}
