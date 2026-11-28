package billing

import (
	"sort"
	"sync"
	"time"
)

// Plan es el producto de TriBlia Plus que tiene el usuario.
type Plan string

const (
	Monthly Plan = "monthly"
	Annual  Plan = "annual"
	Family  Plan = "family"
)

// Products relaciona los IDs de App Store Connect con su plan. Un producto
// que no está aquí no da acceso.
var Products = map[string]Plan{
	"app.triblia.ios.plus.monthly": Monthly,
	"app.triblia.ios.plus.annual":  Annual,
	"app.triblia.ios.plus.family":  Family,
}

// Entitlement es una suscripción: la cadena de renovaciones que comparte un
// originalTransactionId, representada por su transacción más reciente.
type Entitlement struct {
	OriginalTransactionID string      `json:"originalTransactionId"`
	TransactionID         string      `json:"transactionId"`
	ProductID             string      `json:"productId"`
	Plan                  Plan        `json:"plan"`
	Ownership             Ownership   `json:"ownership"`
	PurchasedAt           time.Time   `json:"purchasedAt"`
	ExpiresAt             time.Time   `json:"expiresAt"`
	RevokedAt             *time.Time  `json:"revokedAt,omitempty"`
	Environment           Environment `json:"environment"`
	UpdatedAt             time.Time   `json:"updatedAt"`
}

// Active dice si la suscripción da acceso en este momento.
func (e Entitlement) Active(now time.Time) bool {
	return e.Plan != "" && e.RevokedAt == nil && now.Before(e.ExpiresAt)
}

// Merge aplica una transacción verificada sobre la suscripción guardada
// (cur, o nil si es la primera vez) y devuelve el nuevo estado y si cambió.
//
// Las transacciones pueden llegar en cualquier orden: manda la que vence más
// tarde. Una transacción ya guardada puede volver con revocationDate
// (reembolso). Una transacción marcada isUpgraded fue reemplazada por otro
// plan del grupo y no da acceso.
func Merge(cur *Entitlement, tx Transaction, now time.Time) (Entitlement, bool) {
	next := Entitlement{
		OriginalTransactionID: tx.OriginalTransactionID,
		TransactionID:         tx.TransactionID,
		ProductID:             tx.ProductID,
		Plan:                  Products[tx.ProductID],
		Ownership:             tx.InAppOwnershipType,
		PurchasedAt:           millis(tx.PurchaseDate),
		ExpiresAt:             millis(tx.ExpiresDate),
		Environment:           tx.Environment,
		UpdatedAt:             now,
	}
	if tx.RevocationDate != 0 {
		r := millis(tx.RevocationDate)
		next.RevokedAt = &r
	}
	if cur == nil {
		if tx.IsUpgraded {
			next.Plan = ""
		}
		return next, true
	}
	if tx.IsUpgraded {
		return *cur, false
	}
	sameTx := tx.TransactionID == cur.TransactionID
	newer := next.ExpiresAt.After(cur.ExpiresAt)
	if !sameTx && !newer {
		return *cur, false
	}
	if sameTx && next.ExpiresAt.Equal(cur.ExpiresAt) && sameRevocation(next.RevokedAt, cur.RevokedAt) {
		return *cur, false
	}
	return next, true
}

func sameRevocation(a, b *time.Time) bool {
	if a == nil || b == nil {
		return a == b
	}
	return a.Equal(*b)
}

// Best elige, entre las suscripciones de un usuario, la que da acceso y vence
// más tarde. ok es false si ninguna está activa.
func Best(es []Entitlement, now time.Time) (best Entitlement, ok bool) {
	for _, e := range es {
		if e.Active(now) && (!ok || e.ExpiresAt.After(best.ExpiresAt)) {
			best, ok = e, true
		}
	}
	return best, ok
}

// Store guarda las suscripciones y qué usuarios las usan. Una suscripción
// puede estar en varios usuarios: reinstalar la app genera otro id, y varios
// iPhone con el mismo Apple ID comparten la compra.
type Store interface {
	Get(originalTransactionID string) (Entitlement, bool)
	Put(e Entitlement)
	Link(user, originalTransactionID string)
	ForUser(user string) []Entitlement
}

// MemStore guarda todo en RAM, como memory.MemStore.
type MemStore struct {
	mu    sync.RWMutex
	subs  map[string]Entitlement
	users map[string]map[string]bool
}

func NewMemStore() *MemStore {
	return &MemStore{subs: map[string]Entitlement{}, users: map[string]map[string]bool{}}
}

func (m *MemStore) Get(otid string) (Entitlement, bool) {
	m.mu.RLock()
	defer m.mu.RUnlock()
	e, ok := m.subs[otid]
	return e, ok
}

func (m *MemStore) Put(e Entitlement) {
	m.mu.Lock()
	defer m.mu.Unlock()
	m.subs[e.OriginalTransactionID] = e
}

func (m *MemStore) Link(user, otid string) {
	m.mu.Lock()
	defer m.mu.Unlock()
	if m.users[user] == nil {
		m.users[user] = map[string]bool{}
	}
	m.users[user][otid] = true
}

func (m *MemStore) ForUser(user string) []Entitlement {
	m.mu.RLock()
	defer m.mu.RUnlock()
	out := make([]Entitlement, 0, len(m.users[user]))
	for otid := range m.users[user] {
		if e, ok := m.subs[otid]; ok {
			out = append(out, e)
		}
	}
	sort.Slice(out, func(i, j int) bool { return out[i].OriginalTransactionID < out[j].OriginalTransactionID })
	return out
}

// Record aplica una transacción ya verificada (no comprueba firmas), la enlaza
// con el usuario y devuelve la suscripción resultante. Leer y escribir no es
// atómico: dos transacciones de la misma suscripción al mismo tiempo pueden
// pisarse, y la siguiente que llegue lo corrige. La base de datos lo hará en
// una transacción.
func Record(s Store, user string, tx Transaction, now time.Time) Entitlement {
	var cur *Entitlement
	if e, ok := s.Get(tx.OriginalTransactionID); ok {
		cur = &e
	}
	next, changed := Merge(cur, tx, now)
	if changed {
		s.Put(next)
	}
	s.Link(user, tx.OriginalTransactionID)
	return next
}
