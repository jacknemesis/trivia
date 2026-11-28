package httpapi

import (
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
	"time"

	"github.com/jacknemesis/trivia/backend/internal/memory"
	"github.com/jacknemesis/trivia/content"
)

func server(t *testing.T) (*Server, http.Handler, *time.Time) {
	t.Helper()
	bank, err := content.Load()
	if err != nil {
		t.Fatal(err)
	}
	now := time.Date(2026, 11, 27, 9, 0, 0, 0, time.UTC)
	s := New(bank, memory.NewMemStore(), nil)
	s.Now = func() time.Time { return now }
	return s, s.Handler(), &now
}

func do(t *testing.T, h http.Handler, method, url, body string, out any) int {
	t.Helper()
	req := httptest.NewRequest(method, url, strings.NewReader(body))
	rec := httptest.NewRecorder()
	h.ServeHTTP(rec, req)
	if out != nil {
		if err := json.Unmarshal(rec.Body.Bytes(), out); err != nil {
			t.Fatalf("%s %s: %v\n%s", method, url, err, rec.Body)
		}
	}
	return rec.Code
}

func TestPathAndLesson(t *testing.T) {
	_, h, _ := server(t)
	var p pathResponse
	if code := do(t, h, "GET", "/v1/path", "", &p); code != 200 {
		t.Fatalf("path: %d", code)
	}
	if len(p.Sections) != 9 || p.Sections[0].Units[0].Verses[0].ID != "juan-11-35" {
		t.Fatalf("camino inesperado: %+v", p.Sections[0])
	}
	var l struct {
		VerseID   string `json:"verseId"`
		Exercises []struct {
			Kind string `json:"kind"`
		} `json:"exercises"`
	}
	if code := do(t, h, "GET", "/v1/verses/filipenses-4-13/lesson?seed=3", "", &l); code != 200 || len(l.Exercises) == 0 {
		t.Fatalf("lesson: %d %+v", code, l)
	}
	if code := do(t, h, "GET", "/v1/verses/no-existe/lesson", "", nil); code != 404 {
		t.Fatalf("lección inexistente: %d", code)
	}
	if code := do(t, h, "GET", "/v1/verses/juan-3-16/lesson?seed=x", "", nil); code != 400 {
		t.Fatalf("seed inválida: %d", code)
	}
}

func TestReviewFlow(t *testing.T) {
	_, h, now := server(t)
	user := "dev-0000-aaaa"
	var v memoryView
	if code := do(t, h, "POST", "/v1/users/"+user+"/reviews", `{"verseId":"juan-11-35","correct":true}`, &v); code != 200 {
		t.Fatalf("review: %d", code)
	}
	if v.HalfLifeDays != 1 || v.Due {
		t.Fatalf("recién aprendido: %+v", v)
	}
	*now = now.Add(36 * time.Hour)
	var list struct {
		Verses []memoryView `json:"verses"`
	}
	do(t, h, "GET", "/v1/users/"+user+"/memory", "", &list)
	if len(list.Verses) != 1 || !list.Verses[0].Due {
		t.Fatalf("debería tocar repaso: %+v", list)
	}
	do(t, h, "POST", "/v1/users/"+user+"/reviews", `{"verseId":"juan-11-35","correct":true}`, &v)
	if v.HalfLifeDays != 2 {
		t.Fatalf("tras acertar a tiempo: %+v", v)
	}
	for _, bad := range []struct {
		url, body string
		code      int
	}{
		{"/v1/users/x/reviews", `{"verseId":"juan-11-35","correct":true}`, 400},
		{"/v1/users/" + user + "/reviews", `{"verseId":"nope","correct":true}`, 404},
		{"/v1/users/" + user + "/reviews", `{"verse":"juan-11-35"}`, 400},
	} {
		if code := do(t, h, "POST", bad.url, bad.body, nil); code != bad.code {
			t.Errorf("%s %s: %d, want %d", bad.url, bad.body, code, bad.code)
		}
	}
}
