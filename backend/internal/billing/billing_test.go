package billing_test

import (
	"errors"
	"strings"
	"testing"
	"time"

	"github.com/jacknemesis/trivia/backend/internal/billing"
	"github.com/jacknemesis/trivia/backend/internal/billing/billingtest"
)

const bundle = "app.triblia.ios"

var (
	t0      = time.Date(2026, 11, 1, 12, 0, 0, 0, time.UTC)
	monthly = "app.triblia.ios.plus.monthly"
	annual  = "app.triblia.ios.plus.annual"
)

func verifier(s *billingtest.Signer) *billing.Verifier {
	return &billing.Verifier{Roots: s.Roots, BundleID: bundle}
}

func TestVerifyTransaction(t *testing.T) {
	s := billingtest.NewSigner(t, billingtest.Options{})
	v := verifier(s)
	jws := s.Sign(t, billingtest.Transaction(bundle, monthly, "2", "1", t0, t0.AddDate(0, 1, 0)))
	tx, err := v.VerifyTransaction(jws)
	if err != nil {
		t.Fatal(err)
	}
	if tx.OriginalTransactionID != "1" || tx.ProductID != monthly || tx.Environment != billing.Sandbox {
		t.Fatalf("transacción inesperada: %+v", tx)
	}
}

func TestVerifyRejects(t *testing.T) {
	good := billingtest.NewSigner(t, billingtest.Options{})
	payload := billingtest.Transaction(bundle, monthly, "2", "1", t0, t0.AddDate(0, 1, 0))
	jws := good.Sign(t, payload)
	parts := strings.Split(jws, ".")

	other := billingtest.NewSigner(t, billingtest.Options{})
	noOIDs := billingtest.NewSigner(t, billingtest.Options{SkipAppleOIDs: true})
	expiredLeaf := billingtest.NewSigner(t, billingtest.Options{
		LeafNotBefore: time.Date(2024, 1, 1, 0, 0, 0, 0, time.UTC),
		LeafNotAfter:  time.Date(2025, 1, 1, 0, 0, 0, 0, time.UTC),
	})
	tampered := billingtest.Transaction(bundle, annual, "2", "1", t0, t0.AddDate(1, 0, 0))

	cases := []struct {
		name string
		v    *billing.Verifier
		jws  string
	}{
		{"otra raíz", verifier(other), jws},
		{"sin extensiones de Apple", &billing.Verifier{Roots: noOIDs.Roots, BundleID: bundle}, noOIDs.Sign(t, payload)},
		{"hoja vencida al firmar", &billing.Verifier{Roots: expiredLeaf.Roots, BundleID: bundle}, expiredLeaf.Sign(t, payload)},
		{"cuerpo cambiado", verifier(good), parts[0] + "." + strings.Split(good.Sign(t, tampered), ".")[1] + "." + parts[2]},
		{"firma cortada", verifier(good), parts[0] + "." + parts[1] + "." + parts[2][:20]},
		{"dos partes", verifier(good), parts[0] + "." + parts[1]},
		{"sin raíz", &billing.Verifier{BundleID: bundle}, jws},
	}
	for _, c := range cases {
		t.Run(c.name, func(t *testing.T) {
			if _, err := c.v.VerifyTransaction(c.jws); !errors.Is(err, billing.ErrInvalidSignature) {
				t.Fatalf("debía fallar la firma, dio %v", err)
			}
		})
	}

	t.Run("otra app", func(t *testing.T) {
		p := billingtest.Transaction("com.otra.app", monthly, "2", "1", t0, t0.AddDate(0, 1, 0))
		if _, err := verifier(good).VerifyTransaction(good.Sign(t, p)); !errors.Is(err, billing.ErrWrongBundle) {
			t.Fatalf("debía rechazar el bundle, dio %v", err)
		}
	})
	t.Run("no es suscripción", func(t *testing.T) {
		p := billingtest.Transaction(bundle, monthly, "2", "1", t0, t0.AddDate(0, 1, 0))
		p["type"] = "Consumable"
		if _, err := verifier(good).VerifyTransaction(good.Sign(t, p)); err == nil {
			t.Fatal("debía rechazar un consumible")
		}
	})
	t.Run("entorno Xcode", func(t *testing.T) {
		p := billingtest.Transaction(bundle, monthly, "2", "1", t0, t0.AddDate(0, 1, 0))
		p["environment"] = "Xcode"
		if _, err := verifier(good).VerifyTransaction(good.Sign(t, p)); err == nil {
			t.Fatal("debía rechazar transacciones de Xcode")
		}
	})
}

func TestAppleRootsEmbedded(t *testing.T) {
	if _, err := billing.AppleRoots(); err != nil {
		t.Fatalf("la raíz embebida debe ser Apple Root CA - G3: %v", err)
	}
	// Una transacción firmada por otra raíz no pasa con la de Apple.
	s := billingtest.NewSigner(t, billingtest.Options{})
	roots, _ := billing.AppleRoots()
	jws := s.Sign(t, billingtest.Transaction(bundle, monthly, "2", "1", t0, t0.AddDate(0, 1, 0)))
	if _, err := (&billing.Verifier{Roots: roots, BundleID: bundle}).VerifyTransaction(jws); !errors.Is(err, billing.ErrInvalidSignature) {
		t.Fatalf("debía rechazar una cadena que no es de Apple, dio %v", err)
	}
}

func tx(id, original, product string, purchase, expires time.Time) billing.Transaction {
	return billing.Transaction{
		TransactionID: id, OriginalTransactionID: original, ProductID: product,
		PurchaseDate: purchase.UnixMilli(), ExpiresDate: expires.UnixMilli(),
		InAppOwnershipType: billing.Purchased, Environment: billing.Production,
	}
}

func TestMergeRenewalsOutOfOrder(t *testing.T) {
	first := tx("10", "10", monthly, t0, t0.AddDate(0, 1, 0))
	renewal := tx("11", "10", monthly, t0.AddDate(0, 1, 0), t0.AddDate(0, 2, 0))

	e, _ := billing.Merge(nil, renewal, t0)
	e, changed := billing.Merge(&e, first, t0)
	if changed || e.TransactionID != "11" {
		t.Fatalf("una transacción vieja no debe pisar la renovación: %+v", e)
	}
	if !e.Active(t0.AddDate(0, 1, 15)) || e.Active(t0.AddDate(0, 2, 1)) {
		t.Fatalf("vigencia equivocada: vence %v", e.ExpiresAt)
	}
	if e.Plan != billing.Monthly {
		t.Fatalf("plan: %q", e.Plan)
	}
}

func TestMergeRefund(t *testing.T) {
	buy := tx("20", "20", annual, t0, t0.AddDate(1, 0, 0))
	e, _ := billing.Merge(nil, buy, t0)
	refunded := buy
	refunded.RevocationDate = t0.AddDate(0, 0, 3).UnixMilli()
	e, changed := billing.Merge(&e, refunded, t0)
	if !changed || e.Active(t0.AddDate(0, 0, 4)) || e.RevokedAt == nil {
		t.Fatalf("el reembolso debe quitar el acceso: %+v", e)
	}
	if _, changed := billing.Merge(&e, refunded, t0); changed {
		t.Fatal("la misma revocación dos veces no es un cambio")
	}
}

func TestMergeUpgrade(t *testing.T) {
	m := tx("30", "30", monthly, t0, t0.AddDate(0, 1, 0))
	e, _ := billing.Merge(nil, m, t0)
	up := tx("31", "30", annual, t0.AddDate(0, 0, 10), t0.AddDate(1, 0, 10))
	e, _ = billing.Merge(&e, up, t0)
	old := m
	old.IsUpgraded = true
	e, changed := billing.Merge(&e, old, t0)
	if changed || e.Plan != billing.Annual {
		t.Fatalf("el plan reemplazado no debe volver: %+v", e)
	}
	if only, _ := billing.Merge(nil, old, t0); only.Active(t0) {
		t.Fatal("una transacción reemplazada sola no da acceso")
	}
}

func TestUnknownProductGivesNoAccess(t *testing.T) {
	e, _ := billing.Merge(nil, tx("40", "40", "app.triblia.ios.otro", t0, t0.AddDate(0, 1, 0)), t0)
	if e.Active(t0) {
		t.Fatal("un producto fuera del catálogo no da acceso")
	}
}

func TestRecordLinksUsersAndPicksBest(t *testing.T) {
	st := billing.NewMemStore()
	now := t0.AddDate(0, 0, 1)
	billing.Record(st, "ios-a", tx("50", "50", monthly, t0, t0.AddDate(0, 1, 0)), now)
	// Reinstaló la app: el id nuevo manda la misma suscripción.
	billing.Record(st, "ios-b", tx("50", "50", monthly, t0, t0.AddDate(0, 1, 0)), now)
	for _, u := range []string{"ios-a", "ios-b"} {
		if got := st.ForUser(u); len(got) != 1 || got[0].OriginalTransactionID != "50" {
			t.Fatalf("%s: %+v", u, got)
		}
	}
	// Un plan familiar compartido que vence después.
	fam := tx("60", "60", "app.triblia.ios.plus.family", t0, t0.AddDate(1, 0, 0))
	fam.InAppOwnershipType = billing.FamilyShared
	billing.Record(st, "ios-b", fam, now)
	best, ok := billing.Best(st.ForUser("ios-b"), now)
	if !ok || best.Plan != billing.Family || best.Ownership != billing.FamilyShared {
		t.Fatalf("mejor suscripción: %+v %v", best, ok)
	}
	if _, ok := billing.Best(st.ForUser("ios-nadie"), now); ok {
		t.Fatal("un usuario sin compras no tiene plan")
	}
}

func TestAccountToken(t *testing.T) {
	if got := billing.AccountToken("ios-1E3A5B7C-0000-4000-8000-ABCDEF012345"); got != "1e3a5b7c-0000-4000-8000-abcdef012345" {
		t.Fatalf("token: %q", got)
	}
}
