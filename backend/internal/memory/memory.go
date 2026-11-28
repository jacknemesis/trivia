// Package memory es el motor de repaso (ficha 3). Empieza con la regla
// simple de Duolingo 2012: la vida media se duplica al acertar y se reduce a
// la mitad al fallar. La probabilidad de recordar es p = 2^(-Δ/h). Cuando
// tengamos datos propios se reemplaza por half-life regression.
package memory

import (
	"math"
	"sort"
	"sync"
	"time"
)

const (
	InitialHalfLife = 24 * time.Hour
	MinHalfLife     = 6 * time.Hour
	MaxHalfLife     = 365 * 24 * time.Hour
	// MasteredAt: un versículo cuya vida media pasa de 30 días se considera
	// dominado (queda como gema en el camino y vuelve de vez en cuando).
	MasteredAt = 30 * 24 * time.Hour
	// DueBelow: se repasa cuando la probabilidad de recordar baja de aquí.
	DueBelow = 0.5
)

type State struct {
	VerseID    string        `json:"verseId"`
	HalfLife   time.Duration `json:"-"`
	LastReview time.Time     `json:"lastReview"`
	Reviews    int           `json:"reviews"`
	Lapses     int           `json:"lapses"`
}

// New es el estado de un versículo recién aprendido.
func New(verseID string, now time.Time) State {
	return State{VerseID: verseID, HalfLife: InitialHalfLife, LastReview: now}
}

// Recall estima la probabilidad de que el usuario recuerde el versículo.
func (s State) Recall(now time.Time) float64 {
	d := now.Sub(s.LastReview)
	if d <= 0 {
		return 1
	}
	return math.Exp2(-float64(d) / float64(s.HalfLife))
}

func (s State) Due(now time.Time) bool { return s.Recall(now) < DueBelow }
func (s State) Mastered() bool         { return s.HalfLife >= MasteredAt }
func (s State) HalfLifeDays() float64  { return s.HalfLife.Hours() / 24 }
func (s State) NextDue() time.Time     { return s.LastReview.Add(s.HalfLife) } // p = 0.5

// Review aplica el resultado de un repaso. Acertar antes de tiempo (cuando
// aún lo recordaba casi seguro) cuenta poco, para que repetir la misma
// lección varias veces en un día no infle la vida media.
func (s State) Review(correct bool, now time.Time) State {
	p := s.Recall(now)
	s.Reviews++
	if correct {
		growth := 2.0
		if p > 0.9 {
			growth = 1.2
		}
		s.HalfLife = time.Duration(float64(s.HalfLife) * growth)
	} else {
		s.Lapses++
		s.HalfLife /= 2
	}
	s.HalfLife = min(max(s.HalfLife, MinHalfLife), MaxHalfLife)
	s.LastReview = now
	return s
}

// Store guarda el estado de memoria por usuario. MemStore sirve para
// desarrollo; la versión con base de datos implementa la misma interfaz.
type Store interface {
	Get(user, verseID string) (State, bool)
	Put(user string, s State)
	List(user string) []State
}

type MemStore struct {
	mu   sync.RWMutex
	data map[string]map[string]State
}

func NewMemStore() *MemStore { return &MemStore{data: map[string]map[string]State{}} }

func (m *MemStore) Get(user, verseID string) (State, bool) {
	m.mu.RLock()
	defer m.mu.RUnlock()
	s, ok := m.data[user][verseID]
	return s, ok
}

func (m *MemStore) Put(user string, s State) {
	m.mu.Lock()
	defer m.mu.Unlock()
	if m.data[user] == nil {
		m.data[user] = map[string]State{}
	}
	m.data[user][s.VerseID] = s
}

func (m *MemStore) List(user string) []State {
	m.mu.RLock()
	defer m.mu.RUnlock()
	out := make([]State, 0, len(m.data[user]))
	for _, s := range m.data[user] {
		out = append(out, s)
	}
	sort.Slice(out, func(i, j int) bool { return out[i].VerseID < out[j].VerseID })
	return out
}
