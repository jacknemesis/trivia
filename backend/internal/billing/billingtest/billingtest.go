// Package billingtest firma transacciones como lo hace el App Store, con una
// cadena de certificados propia (raíz → intermedio → hoja), para probar la
// verificación sin hablar con Apple.
package billingtest

import (
	"crypto/ecdsa"
	"crypto/elliptic"
	"crypto/rand"
	"crypto/sha256"
	"crypto/x509"
	"crypto/x509/pkix"
	"encoding/asn1"
	"encoding/base64"
	"encoding/json"
	"math/big"
	"testing"
	"time"
)

var (
	OIDLeaf         = asn1.ObjectIdentifier{1, 2, 840, 113635, 100, 6, 11, 1}
	OIDIntermediate = asn1.ObjectIdentifier{1, 2, 840, 113635, 100, 6, 2, 1}
)

// Signer firma JWS con su propia cadena.
type Signer struct {
	Roots        *x509.CertPool
	Chain        [][]byte // DER de hoja, intermedio y raíz, como x5c
	leafKey      *ecdsa.PrivateKey
	Intermediate *x509.Certificate
}

// Options cambia la cadena para probar casos inválidos.
type Options struct {
	// SkipAppleOIDs crea certificados sin las extensiones de Apple.
	SkipAppleOIDs bool
	// NotBefore y NotAfter de la hoja; por defecto 2025–2030.
	LeafNotBefore, LeafNotAfter time.Time
}

func NewSigner(t testing.TB, opt Options) *Signer {
	t.Helper()
	if opt.LeafNotBefore.IsZero() {
		opt.LeafNotBefore = time.Date(2025, 1, 1, 0, 0, 0, 0, time.UTC)
	}
	if opt.LeafNotAfter.IsZero() {
		opt.LeafNotAfter = time.Date(2030, 1, 1, 0, 0, 0, 0, time.UTC)
	}
	from, to := time.Date(2020, 1, 1, 0, 0, 0, 0, time.UTC), time.Date(2040, 1, 1, 0, 0, 0, 0, time.UTC)

	rootKey := key(t)
	root := &x509.Certificate{
		SerialNumber: big.NewInt(1), Subject: pkix.Name{CommonName: "Prueba Root CA"},
		NotBefore: from, NotAfter: to, IsCA: true, BasicConstraintsValid: true,
		KeyUsage: x509.KeyUsageCertSign,
	}
	rootDER := create(t, root, root, &rootKey.PublicKey, rootKey)
	root, _ = x509.ParseCertificate(rootDER)

	interKey := key(t)
	inter := &x509.Certificate{
		SerialNumber: big.NewInt(2), Subject: pkix.Name{CommonName: "Prueba Intermedio"},
		NotBefore: from, NotAfter: to, IsCA: true, BasicConstraintsValid: true,
		KeyUsage: x509.KeyUsageCertSign,
	}
	leaf := &x509.Certificate{
		SerialNumber: big.NewInt(3), Subject: pkix.Name{CommonName: "Prueba Hoja"},
		NotBefore: opt.LeafNotBefore, NotAfter: opt.LeafNotAfter,
		KeyUsage: x509.KeyUsageDigitalSignature,
	}
	if !opt.SkipAppleOIDs {
		inter.ExtraExtensions = []pkix.Extension{{Id: OIDIntermediate, Value: []byte{5, 0}}}
		leaf.ExtraExtensions = []pkix.Extension{{Id: OIDLeaf, Value: []byte{5, 0}}}
	}
	interDER := create(t, inter, root, &interKey.PublicKey, rootKey)
	inter, _ = x509.ParseCertificate(interDER)

	leafKey := key(t)
	leafDER := create(t, leaf, inter, &leafKey.PublicKey, interKey)

	pool := x509.NewCertPool()
	pool.AddCert(root)
	return &Signer{Roots: pool, Chain: [][]byte{leafDER, interDER, rootDER}, leafKey: leafKey, Intermediate: inter}
}

// Sign devuelve el JWS compacto de payload.
func (s *Signer) Sign(t testing.TB, payload any) string {
	t.Helper()
	x5c := make([]string, len(s.Chain))
	for i, c := range s.Chain {
		x5c[i] = base64.StdEncoding.EncodeToString(c)
	}
	h, _ := json.Marshal(map[string]any{"alg": "ES256", "x5c": x5c})
	p, err := json.Marshal(payload)
	if err != nil {
		t.Fatal(err)
	}
	input := base64.RawURLEncoding.EncodeToString(h) + "." + base64.RawURLEncoding.EncodeToString(p)
	digest := sha256.Sum256([]byte(input))
	r, sv, err := ecdsa.Sign(rand.Reader, s.leafKey, digest[:])
	if err != nil {
		t.Fatal(err)
	}
	sig := make([]byte, 64)
	r.FillBytes(sig[:32])
	sv.FillBytes(sig[32:])
	return input + "." + base64.RawURLEncoding.EncodeToString(sig)
}

// Transaction arma el cuerpo de una transacción de suscripción válida.
func Transaction(bundle, product, txID, originalID string, purchase, expires time.Time) map[string]any {
	return map[string]any{
		"transactionId":         txID,
		"originalTransactionId": originalID,
		"bundleId":              bundle,
		"productId":             product,
		"type":                  "Auto-Renewable Subscription",
		"purchaseDate":          purchase.UnixMilli(),
		"expiresDate":           expires.UnixMilli(),
		"signedDate":            purchase.UnixMilli(),
		"inAppOwnershipType":    "PURCHASED",
		"environment":           "Sandbox",
	}
}

func key(t testing.TB) *ecdsa.PrivateKey {
	t.Helper()
	k, err := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	if err != nil {
		t.Fatal(err)
	}
	return k
}

func create(t testing.TB, tmpl, parent *x509.Certificate, pub *ecdsa.PublicKey, priv *ecdsa.PrivateKey) []byte {
	t.Helper()
	der, err := x509.CreateCertificate(rand.Reader, tmpl, parent, pub, priv)
	if err != nil {
		t.Fatal(err)
	}
	return der
}
