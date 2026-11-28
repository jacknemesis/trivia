package memory

import (
	"math"
	"testing"
	"time"
)

var t0 = time.Date(2026, 11, 27, 9, 0, 0, 0, time.UTC)

func TestRecallHalvesEachHalfLife(t *testing.T) {
	s := New("juan-3-16", t0)
	for days, want := range map[int]float64{0: 1, 1: 0.5, 2: 0.25} {
		got := s.Recall(t0.Add(time.Duration(days) * 24 * time.Hour))
		if math.Abs(got-want) > 1e-9 {
			t.Errorf("día %d: p = %v, want %v", days, got, want)
		}
	}
	if s.Due(t0.Add(23*time.Hour)) || !s.Due(t0.Add(25*time.Hour)) {
		t.Error("debe tocar repaso al pasar una vida media")
	}
}

func TestReview(t *testing.T) {
	s := New("v", t0)
	s = s.Review(true, t0.Add(24*time.Hour))
	if s.HalfLife != 48*time.Hour {
		t.Fatalf("acierto a tiempo: h = %v, want 48h", s.HalfLife)
	}
	s = s.Review(false, s.LastReview.Add(72*time.Hour))
	if s.HalfLife != 24*time.Hour || s.Lapses != 1 {
		t.Fatalf("fallo: h = %v lapses = %d", s.HalfLife, s.Lapses)
	}
	// Repetir enseguida casi no suma.
	s2 := s.Review(true, s.LastReview.Add(time.Minute))
	if s2.HalfLife >= 2*s.HalfLife {
		t.Fatalf("repetir enseguida no debe duplicar la vida media: %v", s2.HalfLife)
	}
}

func TestBounds(t *testing.T) {
	s := New("v", t0)
	for range 10 {
		s = s.Review(false, s.LastReview.Add(time.Hour))
	}
	if s.HalfLife != MinHalfLife {
		t.Errorf("mínimo: %v", s.HalfLife)
	}
	now := t0
	for range 20 {
		now = s.NextDue()
		s = s.Review(true, now)
	}
	if s.HalfLife != MaxHalfLife || !s.Mastered() {
		t.Errorf("máximo: %v", s.HalfLife)
	}
}
