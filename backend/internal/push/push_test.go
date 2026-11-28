package push

import (
	"context"
	"encoding/json"
	"errors"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
)

const token = "a1b2c3d4e5f60718293a4b5c6d7e8f90a1b2c3d4e5f60718293a4b5c6d7e8f90"

func fakeAPNs(t *testing.T, status int, reason string) (*Client, *http.Request) {
	t.Helper()
	var got http.Request
	srv := httptest.NewUnstartedServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if r.ProtoMajor != 2 {
			t.Errorf("APNs exige HTTP/2, llegó %s", r.Proto)
		}
		var p map[string]map[string]any
		if err := json.NewDecoder(r.Body).Decode(&p); err != nil {
			t.Errorf("cuerpo: %v", err)
		}
		alert, _ := p["aps"]["alert"].(map[string]any)
		if alert["body"] != "Toca repasar Juan 3:16" || p["aps"]["sound"] != "default" {
			t.Errorf("payload = %v", p)
		}
		got = *r
		w.Header().Set("apns-id", "ID-1")
		w.WriteHeader(status)
		if reason != "" {
			_ = json.NewEncoder(w).Encode(map[string]string{"reason": reason})
		}
	}))
	srv.EnableHTTP2 = true
	srv.StartTLS()
	t.Cleanup(srv.Close)
	c := &Client{Topic: "app.triblia.ios", Hosts: map[Environment]string{Sandbox: srv.URL}, HTTP: srv.Client()}
	return c, &got
}

func TestSendDelivers(t *testing.T) {
	c, got := fakeAPNs(t, http.StatusOK, "")
	id, err := c.Send(context.Background(), Device{Token: token, Environment: Sandbox}, Alert{Title: "Triblia", Body: "Toca repasar Juan 3:16"})
	if err != nil || id != "ID-1" {
		t.Fatalf("Send = %q, %v", id, err)
	}
	if got.URL.Path != "/3/device/"+token {
		t.Errorf("ruta = %s", got.URL.Path)
	}
	for h, want := range map[string]string{"apns-topic": "app.triblia.ios", "apns-push-type": "alert", "apns-priority": "10"} {
		if v := got.Header.Get(h); v != want {
			t.Errorf("%s = %q, quiero %q", h, v, want)
		}
	}
}

func TestSendGoneMeansUnregistered(t *testing.T) {
	c, _ := fakeAPNs(t, http.StatusGone, "Unregistered")
	_, err := c.Send(context.Background(), Device{Token: token, Environment: Sandbox}, Alert{Body: "Toca repasar Juan 3:16"})
	if !errors.Is(err, ErrUnregistered) {
		t.Fatalf("err = %v, quiero ErrUnregistered", err)
	}
}

func TestSendOtherErrorKeepsToken(t *testing.T) {
	c, _ := fakeAPNs(t, http.StatusForbidden, "InvalidProviderToken")
	_, err := c.Send(context.Background(), Device{Token: token, Environment: Sandbox}, Alert{Body: "Toca repasar Juan 3:16"})
	if err == nil || errors.Is(err, ErrUnregistered) || !strings.Contains(err.Error(), "InvalidProviderToken") {
		t.Fatalf("err = %v", err)
	}
}

func TestSendUnknownEnvironment(t *testing.T) {
	c, _ := fakeAPNs(t, http.StatusOK, "")
	if _, err := c.Send(context.Background(), Device{Token: token, Environment: Production}, Alert{Body: "x"}); err == nil {
		t.Fatal("quiero error: el cliente de prueba no tiene host de producción")
	}
}

func TestMemStore(t *testing.T) {
	s := NewMemStore()
	s.Put("u1", Device{Token: token, Environment: Sandbox})
	s.Put("u1", Device{Token: token, Environment: Production}) // mismo token: reemplaza
	if l := s.List("u1"); len(l) != 1 || l[0].Environment != Production {
		t.Fatalf("List = %+v", l)
	}
	s.Remove("u1", token)
	if l := s.List("u1"); len(l) != 0 {
		t.Fatalf("tras Remove, List = %+v", l)
	}
}

func TestValidToken(t *testing.T) {
	if !ValidToken(token) || ValidToken("ABC") || ValidToken(strings.ToUpper(token)) {
		t.Fatal("ValidToken")
	}
}
