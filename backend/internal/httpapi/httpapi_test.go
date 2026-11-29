package httpapi

import (
	"context"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
	"time"

	"github.com/jacknemesis/trivia/backend/internal/billing"
	"github.com/jacknemesis/trivia/backend/internal/billing/billingtest"
	"github.com/jacknemesis/trivia/backend/internal/memory"
	"github.com/jacknemesis/trivia/backend/internal/push"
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
	if len(p.Sections) != 4 || p.Sections[0].Title != "Semilla" || p.Sections[0].Units[0].Verses[0].ID != "josue-1-9" {
		t.Fatalf("camino inesperado: %+v", p.Sections[0])
	}
	if u := p.Sections[0].Units[0]; u.Title != "Ánimo y valentía" || u.Category != "animo" {
		t.Fatalf("unidad sin categoría: %+v", u)
	}
	if p.Version != "RV1909" || len(p.Versions) != 4 || len(p.Categories) != 12 {
		t.Fatalf("versiones o categorías: %q %d %d", p.Version, len(p.Versions), len(p.Categories))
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
	if code := do(t, h, "POST", "/v1/users/"+user+"/reviews", `{"verseId":"juan-3-16","correct":true}`, &v); code != 200 {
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
	do(t, h, "POST", "/v1/users/"+user+"/reviews", `{"verseId":"juan-3-16","correct":true}`, &v)
	if v.HalfLifeDays != 2 {
		t.Fatalf("tras acertar a tiempo: %+v", v)
	}
	for _, bad := range []struct {
		url, body string
		code      int
	}{
		{"/v1/users/x/reviews", `{"verseId":"juan-3-16","correct":true}`, 400},
		{"/v1/users/" + user + "/reviews", `{"verseId":"nope","correct":true}`, 404},
		{"/v1/users/" + user + "/reviews", `{"verse":"juan-3-16"}`, 400},
	} {
		if code := do(t, h, "POST", bad.url, bad.body, nil); code != bad.code {
			t.Errorf("%s %s: %d, want %d", bad.url, bad.body, code, bad.code)
		}
	}
}

const apnsToken = "a1b2c3d4e5f60718293a4b5c6d7e8f90a1b2c3d4e5f60718293a4b5c6d7e8f90"

type fakeSender struct {
	sent []push.Device
	err  error
}

func (f *fakeSender) Send(_ context.Context, d push.Device, _ push.Alert) (string, error) {
	f.sent = append(f.sent, d)
	return "ID-1", f.err
}

func TestPutDevice(t *testing.T) {
	s, h, _ := server(t)
	url := "/v1/users/ios-abcdef12/devices/" + apnsToken
	var d push.Device
	if code := do(t, h, "PUT", url, `{"environment":"sandbox"}`, &d); code != http.StatusOK || d.Environment != push.Sandbox {
		t.Fatalf("PUT = %d %+v", code, d)
	}
	if got := s.Devices.List("ios-abcdef12"); len(got) != 1 || got[0].Token != apnsToken {
		t.Fatalf("Devices = %+v", got)
	}
	for _, c := range []struct{ url, body string }{
		{url, `{"environment":"staging"}`},
		{url, `{"environment":"sandbox","extra":1}`},
		{"/v1/users/ios-abcdef12/devices/NOHEX", `{"environment":"sandbox"}`},
		{"/v1/users/x/devices/" + apnsToken, `{"environment":"sandbox"}`},
	} {
		if code := do(t, h, "PUT", c.url, c.body, nil); code != http.StatusBadRequest {
			t.Errorf("PUT %s %s = %d, quiero 400", c.url, c.body, code)
		}
	}
}

func TestPushTestRoute(t *testing.T) {
	s, _, _ := server(t)
	// Sin PushTestRoute la ruta no existe.
	if code := do(t, s.Handler(), "POST", "/v1/users/ios-abcdef12/push/test", "", nil); code != http.StatusNotFound && code != http.StatusMethodNotAllowed {
		t.Fatalf("ruta de prueba sin habilitar = %d", code)
	}
	s.PushTestRoute = true
	h := s.Handler()
	if code := do(t, h, "POST", "/v1/users/ios-abcdef12/push/test", "", nil); code != http.StatusServiceUnavailable {
		t.Fatalf("sin certificado = %d, quiero 503", code)
	}
	f := &fakeSender{}
	s.Push = f
	if code := do(t, h, "POST", "/v1/users/ios-abcdef12/push/test", "", nil); code != http.StatusNotFound {
		t.Fatalf("sin dispositivos = %d, quiero 404", code)
	}
	s.Devices.Put("ios-abcdef12", push.Device{Token: apnsToken, Environment: push.Sandbox})
	if code := do(t, h, "POST", "/v1/users/ios-abcdef12/push/test", "", nil); code != http.StatusOK || len(f.sent) != 1 {
		t.Fatalf("envío = %d, enviados %d", code, len(f.sent))
	}
	// Apple ya no acepta el token: se borra.
	f.err = push.ErrUnregistered
	do(t, h, "POST", "/v1/users/ios-abcdef12/push/test", "", nil)
	if got := s.Devices.List("ios-abcdef12"); len(got) != 0 {
		t.Fatalf("el token no aceptado sigue registrado: %+v", got)
	}
}

func TestPurchases(t *testing.T) {
	s, _, now := server(t)
	user := "ios-1e3a5b7c-0000-4000-8000-abcdef012345"
	h := s.Handler()
	body := func(jws string) string { return `{"signedTransaction":"` + jws + `"}` }

	// Sin raíz de Apple, las compras están apagadas.
	if code := do(t, h, "POST", "/v1/users/"+user+"/purchases", body("x.y.z"), nil); code != http.StatusServiceUnavailable {
		t.Fatalf("sin verificador = %d, quiero 503", code)
	}

	signer := billingtest.NewSigner(t, billingtest.Options{})
	s.Verifier = &billing.Verifier{Roots: signer.Roots, BundleID: "app.triblia.ios"}
	h = s.Handler()

	var e entitlementsResponse
	if code := do(t, h, "GET", "/v1/users/"+user+"/entitlements", "", &e); code != http.StatusOK || e.Plus || len(e.Subscriptions) != 0 {
		t.Fatalf("antes de comprar = %d %+v", code, e)
	}
	jws := signer.Sign(t, billingtest.Transaction("app.triblia.ios", "app.triblia.ios.plus.annual", "7", "7", now.Add(-time.Hour), now.AddDate(1, 0, 0)))
	if code := do(t, h, "POST", "/v1/users/"+user+"/purchases", body(jws), &e); code != http.StatusOK || !e.Plus || e.Active.Plan != billing.Annual {
		t.Fatalf("compra = %d %+v", code, e)
	}
	do(t, h, "GET", "/v1/users/"+user+"/entitlements", "", &e)
	if !e.Plus || len(e.Subscriptions) != 1 {
		t.Fatalf("después de comprar: %+v", e)
	}
	// Pasado el vencimiento ya no tiene el plan.
	*now = now.AddDate(1, 0, 1)
	e = entitlementsResponse{}
	do(t, h, "GET", "/v1/users/"+user+"/entitlements", "", &e)
	if e.Plus || e.Active != nil || len(e.Subscriptions) != 1 {
		t.Fatalf("vencida: %+v", e)
	}

	other := billingtest.NewSigner(t, billingtest.Options{})
	forged := other.Sign(t, billingtest.Transaction("app.triblia.ios", "app.triblia.ios.plus.annual", "8", "8", *now, now.AddDate(1, 0, 0)))
	for _, c := range []struct {
		url, body string
		code      int
	}{
		{"/v1/users/" + user + "/purchases", body(forged), http.StatusUnprocessableEntity},
		{"/v1/users/" + user + "/purchases", `{"signedTransaction":""}`, http.StatusBadRequest},
		{"/v1/users/" + user + "/purchases", `{"jws":"a"}`, http.StatusBadRequest},
		{"/v1/users/x/purchases", body(jws), http.StatusBadRequest},
	} {
		if code := do(t, h, "POST", c.url, c.body, nil); code != c.code {
			t.Errorf("POST %s %s = %d, quiero %d", c.url, c.body, code, c.code)
		}
	}
}

func TestVersionsAndPlacement(t *testing.T) {
	_, h, _ := server(t)
	cases := []struct {
		url  string
		code int
	}{
		{"/v1/path?version=RV1909", 200},
		{"/v1/path?version=NTV", 409},
		{"/v1/path?version=XYZ", 404},
		{"/v1/verses/juan-3-16/lesson?version=NVI", 409},
		{"/v1/placement?seed=1", 200},
		{"/v1/placement?version=RVR1960", 409},
		{"/v1/placement?seed=-1", 400},
	}
	for _, c := range cases {
		if code := do(t, h, "GET", c.url, "", nil); code != c.code {
			t.Errorf("%s: %d, want %d", c.url, code, c.code)
		}
	}
	var p struct {
		Version string `json:"version"`
		Items   []struct {
			VerseID string `json:"verseId"`
			Prompt  string `json:"prompt"`
			Blanks  []struct {
				Answer  string   `json:"answer"`
				Options []string `json:"options"`
			} `json:"blanks"`
		} `json:"items"`
	}
	do(t, h, "GET", "/v1/placement?seed=4", "", &p)
	if p.Version != "RV1909" || len(p.Items) != 6 || p.Items[0].VerseID != "juan-3-16" || len(p.Items[0].Blanks) != 2 {
		t.Fatalf("placement = %+v", p)
	}
}
