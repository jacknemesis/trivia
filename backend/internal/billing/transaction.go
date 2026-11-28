package billing

import (
	"errors"
	"fmt"
	"strings"
	"time"
)

// Environment es el entorno del App Store donde ocurrió la compra. La API
// acepta los dos: App Review compra en Sandbox contra la API de producción.
type Environment string

const (
	Sandbox    Environment = "Sandbox"
	Production Environment = "Production"
)

// Ownership dice si el usuario compró el plan o lo recibe por Compartir en
// Familia.
type Ownership string

const (
	Purchased    Ownership = "PURCHASED"
	FamilyShared Ownership = "FAMILY_SHARED"
)

// Transaction es el cuerpo de un JWSTransaction de Apple, con los campos que
// usa TriBlia. Las fechas vienen en milisegundos desde 1970.
type Transaction struct {
	TransactionID         string      `json:"transactionId"`
	OriginalTransactionID string      `json:"originalTransactionId"`
	BundleID              string      `json:"bundleId"`
	ProductID             string      `json:"productId"`
	Type                  string      `json:"type"`
	PurchaseDate          int64       `json:"purchaseDate"`
	ExpiresDate           int64       `json:"expiresDate"`
	SignedDate            int64       `json:"signedDate"`
	RevocationDate        int64       `json:"revocationDate"`
	IsUpgraded            bool        `json:"isUpgraded"`
	InAppOwnershipType    Ownership   `json:"inAppOwnershipType"`
	AppAccountToken       string      `json:"appAccountToken"`
	Environment           Environment `json:"environment"`
}

// AutoRenewable es el valor de Type para las suscripciones.
const AutoRenewable = "Auto-Renewable Subscription"

var ErrWrongBundle = errors.New("billing: la transacción es de otra app")

// VerifyTransaction comprueba la firma de una transacción y que sea de esta
// app y de una suscripción.
func (v *Verifier) VerifyTransaction(signed string) (Transaction, error) {
	var tx Transaction
	if err := v.verify(signed, &tx); err != nil {
		return Transaction{}, err
	}
	if tx.BundleID != v.BundleID {
		return Transaction{}, fmt.Errorf("%w: %q", ErrWrongBundle, tx.BundleID)
	}
	if tx.Type != AutoRenewable {
		return Transaction{}, fmt.Errorf("billing: tipo de compra no soportado: %q", tx.Type)
	}
	if tx.OriginalTransactionID == "" || tx.TransactionID == "" || tx.ExpiresDate == 0 {
		return Transaction{}, errors.New("billing: a la transacción le faltan campos")
	}
	if tx.Environment != Sandbox && tx.Environment != Production {
		return Transaction{}, fmt.Errorf("billing: entorno no soportado: %q", tx.Environment)
	}
	return tx, nil
}

// AccountToken devuelve el appAccountToken que la app pone en la compra para
// un usuario: el UUID de su id anónimo (ios-<uuid>), en minúsculas.
func AccountToken(user string) string {
	return strings.ToLower(strings.TrimPrefix(user, "ios-"))
}

func millis(ms int64) time.Time {
	if ms == 0 {
		return time.Time{}
	}
	return time.UnixMilli(ms).UTC()
}
