// Package billing verifica las compras del App Store y guarda qué plan tiene
// cada usuario.
//
// Apple firma cada transacción como un JWS (ES256) con una cadena de
// certificados en la cabecera x5c: hoja → intermedio → Apple Root CA - G3.
// Aquí se verifica con la biblioteca estándar, contra una raíz que trae el
// servidor y nunca contra la raíz que viene en el mensaje.
package billing

import (
	"bytes"
	"crypto/ecdsa"
	"crypto/elliptic"
	"crypto/sha256"
	"crypto/x509"
	_ "embed"
	"encoding/asn1"
	"encoding/base64"
	"encoding/hex"
	"encoding/json"
	"errors"
	"fmt"
	"math/big"
	"strings"
	"time"
)

// AppleRootG3SHA256 es la huella SHA-256 del certificado Apple Root CA - G3
// (https://www.apple.com/certificateauthority/AppleRootCA-G3.cer, descargado
// el 28/11/2026; vence el 30/04/2039). AppleRoots no acepta otro archivo.
const AppleRootG3SHA256 = "63343abfb89a6a03ebb57e9b3f5fa7be7c4f5c756f3017b3a8c488c3653e9179"

//go:embed AppleRootCA-G3.cer
var appleRootG3 []byte

// Extensiones que Apple pone en los certificados que firman compras.
var (
	oidAppleLeaf         = asn1.ObjectIdentifier{1, 2, 840, 113635, 100, 6, 11, 1}
	oidAppleIntermediate = asn1.ObjectIdentifier{1, 2, 840, 113635, 100, 6, 2, 1}
)

// ErrInvalidSignature cubre todo lo que impide confiar en un JWS: forma,
// algoritmo, cadena de certificados o firma.
var ErrInvalidSignature = errors.New("billing: firma de Apple inválida")

// Verifier comprueba los JWS que firma el App Store.
type Verifier struct {
	// Roots son las raíces de confianza: en producción, solo Apple Root CA - G3.
	Roots *x509.CertPool
	// BundleID que deben traer las transacciones (app.triblia.ios).
	BundleID string
}

// AppleRoots devuelve la raíz de Apple que va embebida en el binario, después
// de comprobar su huella.
func AppleRoots() (*x509.CertPool, error) { return rootPool(appleRootG3) }

func rootPool(der []byte) (*x509.CertPool, error) {
	sum := sha256.Sum256(der)
	if got := hex.EncodeToString(sum[:]); got != AppleRootG3SHA256 {
		return nil, fmt.Errorf("billing: el certificado no es Apple Root CA - G3 (huella %s)", got)
	}
	cert, err := x509.ParseCertificate(der)
	if err != nil {
		return nil, err
	}
	pool := x509.NewCertPool()
	pool.AddCert(cert)
	return pool, nil
}

type jwsHeader struct {
	Alg string   `json:"alg"`
	X5C []string `json:"x5c"`
}

// verify comprueba la firma de un JWS compacto de Apple y decodifica su
// cuerpo en dst.
func (v *Verifier) verify(token string, dst any) error {
	if v == nil || v.Roots == nil {
		return fmt.Errorf("%w: el verificador no tiene raíz de confianza", ErrInvalidSignature)
	}
	parts := strings.Split(token, ".")
	if len(parts) != 3 {
		return fmt.Errorf("%w: no tiene tres partes", ErrInvalidSignature)
	}
	headerJSON, err := base64.RawURLEncoding.DecodeString(parts[0])
	if err != nil {
		return fmt.Errorf("%w: cabecera: %v", ErrInvalidSignature, err)
	}
	var h jwsHeader
	if err := json.Unmarshal(headerJSON, &h); err != nil {
		return fmt.Errorf("%w: cabecera: %v", ErrInvalidSignature, err)
	}
	if h.Alg != "ES256" {
		return fmt.Errorf("%w: algoritmo %q", ErrInvalidSignature, h.Alg)
	}
	if len(h.X5C) < 2 {
		return fmt.Errorf("%w: la cadena x5c debe traer hoja e intermedio", ErrInvalidSignature)
	}
	certs := make([]*x509.Certificate, len(h.X5C))
	for i, c := range h.X5C {
		der, err := base64.StdEncoding.DecodeString(c)
		if err != nil {
			return fmt.Errorf("%w: certificado %d: %v", ErrInvalidSignature, i, err)
		}
		if certs[i], err = x509.ParseCertificate(der); err != nil {
			return fmt.Errorf("%w: certificado %d: %v", ErrInvalidSignature, i, err)
		}
	}
	leaf, intermediate := certs[0], certs[1]
	if !hasExtension(leaf, oidAppleLeaf) || !hasExtension(intermediate, oidAppleIntermediate) {
		return fmt.Errorf("%w: los certificados no son de compras de Apple", ErrInvalidSignature)
	}

	payload, err := base64.RawURLEncoding.DecodeString(parts[1])
	if err != nil {
		return fmt.Errorf("%w: cuerpo: %v", ErrInvalidSignature, err)
	}
	// La cadena se valida en la fecha en que Apple firmó: una transacción
	// vieja sigue siendo válida aunque el certificado ya haya vencido.
	var signed struct {
		SignedDate int64 `json:"signedDate"`
	}
	if err := json.Unmarshal(payload, &signed); err != nil || signed.SignedDate == 0 {
		return fmt.Errorf("%w: cuerpo sin signedDate", ErrInvalidSignature)
	}
	inter := x509.NewCertPool()
	inter.AddCert(intermediate)
	_, err = leaf.Verify(x509.VerifyOptions{
		Roots:         v.Roots,
		Intermediates: inter,
		CurrentTime:   time.UnixMilli(signed.SignedDate),
		KeyUsages:     []x509.ExtKeyUsage{x509.ExtKeyUsageAny},
	})
	if err != nil {
		return fmt.Errorf("%w: cadena: %v", ErrInvalidSignature, err)
	}

	key, ok := leaf.PublicKey.(*ecdsa.PublicKey)
	if !ok || key.Curve != elliptic.P256() {
		return fmt.Errorf("%w: la hoja no tiene clave P-256", ErrInvalidSignature)
	}
	sig, err := base64.RawURLEncoding.DecodeString(parts[2])
	if err != nil || len(sig) != 64 {
		return fmt.Errorf("%w: firma mal formada", ErrInvalidSignature)
	}
	digest := sha256.Sum256([]byte(parts[0] + "." + parts[1]))
	r, s := new(big.Int).SetBytes(sig[:32]), new(big.Int).SetBytes(sig[32:])
	if !ecdsa.Verify(key, digest[:], r, s) {
		return fmt.Errorf("%w: la firma no corresponde", ErrInvalidSignature)
	}

	dec := json.NewDecoder(bytes.NewReader(payload))
	if err := dec.Decode(dst); err != nil {
		return fmt.Errorf("%w: cuerpo: %v", ErrInvalidSignature, err)
	}
	return nil
}

func hasExtension(c *x509.Certificate, oid asn1.ObjectIdentifier) bool {
	for _, e := range c.Extensions {
		if e.Id.Equal(oid) {
			return true
		}
	}
	return false
}
