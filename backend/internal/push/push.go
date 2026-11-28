// Package push guarda los tokens de los dispositivos y envía notificaciones
// por APNs (Apple Push Notification service) con el certificado de la app.
//
// Usa solo la biblioteca estándar: APNs habla HTTP/2 sobre TLS con
// certificado de cliente, y net/http negocia HTTP/2 por sí solo.
package push

import (
	"bytes"
	"context"
	"crypto/tls"
	"encoding/json"
	"errors"
	"fmt"
	"net/http"
	"regexp"
	"sort"
	"sync"
	"time"
)

// Environment es el entorno de APNs al que pertenece un token. Las builds de
// Xcode (Debug) reciben tokens de sandbox; TestFlight y la App Store, de
// producción. Un token solo sirve en su entorno.
type Environment string

const (
	Sandbox    Environment = "sandbox"
	Production Environment = "production"
)

func (e Environment) Valid() bool { return e == Sandbox || e == Production }

// Hosts de APNs por entorno.
var Hosts = map[Environment]string{
	Sandbox:    "https://api.sandbox.push.apple.com",
	Production: "https://api.push.apple.com",
}

var tokenPattern = regexp.MustCompile(`^[0-9a-f]{64,200}$`)

// ValidToken dice si el token tiene forma de token de APNs (hex en minúsculas).
func ValidToken(t string) bool { return tokenPattern.MatchString(t) }

// Device es un dispositivo registrado para recibir notificaciones.
type Device struct {
	Token       string      `json:"token"`
	Environment Environment `json:"environment"`
	UpdatedAt   time.Time   `json:"updatedAt"`
}

// Store guarda los dispositivos de cada usuario. La base de datos
// implementará la misma interfaz.
type Store interface {
	Put(user string, d Device)
	List(user string) []Device
	Remove(user, token string)
}

// MemStore guarda los dispositivos en RAM, como memory.MemStore.
type MemStore struct {
	mu   sync.Mutex
	data map[string]map[string]Device
}

func NewMemStore() *MemStore { return &MemStore{data: map[string]map[string]Device{}} }

func (m *MemStore) Put(user string, d Device) {
	m.mu.Lock()
	defer m.mu.Unlock()
	if m.data[user] == nil {
		m.data[user] = map[string]Device{}
	}
	m.data[user][d.Token] = d
}

func (m *MemStore) List(user string) []Device {
	m.mu.Lock()
	defer m.mu.Unlock()
	out := make([]Device, 0, len(m.data[user]))
	for _, d := range m.data[user] {
		out = append(out, d)
	}
	sort.Slice(out, func(i, j int) bool { return out[i].Token < out[j].Token })
	return out
}

func (m *MemStore) Remove(user, token string) {
	m.mu.Lock()
	defer m.mu.Unlock()
	delete(m.data[user], token)
}

// Alert es una notificación visible: título, texto y sonido por defecto.
type Alert struct {
	Title string
	Body  string
}

// ErrUnregistered indica que APNs ya no acepta el token (la app se desinstaló
// o el token caducó): hay que borrarlo.
var ErrUnregistered = errors.New("push: token no registrado en APNs")

// Client envía notificaciones a APNs.
type Client struct {
	// Topic es el bundle ID de la app: app.triblia.ios.
	Topic string
	// Hosts permite apuntar a un servidor de prueba; por defecto, los de Apple.
	Hosts map[Environment]string
	HTTP  *http.Client
}

// NewClient carga el certificado de cliente desde un PEM con el certificado
// y la clave privada (los dos pueden estar en el mismo archivo).
func NewClient(topic, certPEM, keyPEM string) (*Client, error) {
	cert, err := tls.LoadX509KeyPair(certPEM, keyPEM)
	if err != nil {
		return nil, fmt.Errorf("push: certificado APNs: %w", err)
	}
	tr := &http.Transport{
		TLSClientConfig:   &tls.Config{Certificates: []tls.Certificate{cert}, MinVersion: tls.VersionTLS12},
		ForceAttemptHTTP2: true,
		IdleConnTimeout:   5 * time.Minute,
	}
	return &Client{Topic: topic, Hosts: Hosts, HTTP: &http.Client{Transport: tr, Timeout: 15 * time.Second}}, nil
}

type apsAlert struct {
	Title string `json:"title,omitempty"`
	Body  string `json:"body"`
}

type payload struct {
	APS struct {
		Alert apsAlert `json:"alert"`
		Sound string   `json:"sound"`
	} `json:"aps"`
}

// Send entrega una alerta a un dispositivo. Devuelve el apns-id que asignó
// Apple, útil para rastrear la entrega en la consola de push de Apple.
func (c *Client) Send(ctx context.Context, d Device, a Alert) (string, error) {
	host, ok := c.Hosts[d.Environment]
	if !ok {
		return "", fmt.Errorf("push: entorno desconocido %q", d.Environment)
	}
	var p payload
	p.APS.Alert = apsAlert{Title: a.Title, Body: a.Body}
	p.APS.Sound = "default"
	body, err := json.Marshal(p)
	if err != nil {
		return "", err
	}
	req, err := http.NewRequestWithContext(ctx, http.MethodPost, host+"/3/device/"+d.Token, bytes.NewReader(body))
	if err != nil {
		return "", err
	}
	req.Header.Set("apns-topic", c.Topic)
	req.Header.Set("apns-push-type", "alert")
	req.Header.Set("apns-priority", "10")
	req.Header.Set("content-type", "application/json")
	resp, err := c.HTTP.Do(req)
	if err != nil {
		return "", fmt.Errorf("push: APNs: %w", err)
	}
	defer resp.Body.Close()
	id := resp.Header.Get("apns-id")
	if resp.StatusCode == http.StatusOK {
		return id, nil
	}
	var reason struct {
		Reason string `json:"reason"`
	}
	_ = json.NewDecoder(resp.Body).Decode(&reason)
	if resp.StatusCode == http.StatusGone || reason.Reason == "BadDeviceToken" || reason.Reason == "Unregistered" {
		return id, fmt.Errorf("%w (%d %s)", ErrUnregistered, resp.StatusCode, reason.Reason)
	}
	return id, fmt.Errorf("push: APNs respondió %d %s", resp.StatusCode, reason.Reason)
}
