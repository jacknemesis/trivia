// Package content expone el banco de versículos canónico (content/verses).
// Es la única fuente de verdad del contenido: el backend lo embebe y las
// herramientas lo regeneran con content/tools/build_bank.py.
//
// El banco v2 se ordena en niveles (Semilla, Raíz, Tronco, Fruto), que son
// las secciones del camino, y en 12 categorías: cada unidad es una
// categoría dentro de un nivel. Los versículos cortos son bonus al final de
// su unidad. El texto se guarda por versión de la Biblia.
package content

import (
	_ "embed"
	"encoding/json"
	"fmt"
	"sort"
	"strings"
)

//go:embed verses/banco.json
var banco []byte

// DefaultVersion es la versión que usa todo lo que no pide otra.
const DefaultVersion = "RV1909"

type Translation struct {
	ID      string `json:"id"`
	Name    string `json:"name"`
	License string `json:"license"`
}

// Version es una versión de la Biblia que el usuario puede elegir.
// Available es false mientras no tengamos el texto (licencia en trámite).
type Version struct {
	ID        string `json:"id"`
	Name      string `json:"name"`
	Short     string `json:"short"`
	License   string `json:"license"`
	Available bool   `json:"available"`
}

type Level struct {
	ID    string `json:"id"`
	Title string `json:"title"`
	Blurb string `json:"blurb"`
}

type Category struct {
	ID    string `json:"id"`
	Title string `json:"title"`
}

// Section es un nivel del camino.
type Section struct {
	ID    int      `json:"id"`
	Level string   `json:"level"`
	Title string   `json:"title"`
	Blurb string   `json:"blurb"`
	Units []string `json:"units"`
}

// Unit es una categoría dentro de un nivel.
type Unit struct {
	ID       string `json:"id"`
	Level    string `json:"level"`
	Category string `json:"category"`
	Title    string `json:"title"`
}

type Difficulty string

const (
	Easy    Difficulty = "easy"
	Medium  Difficulty = "medium"
	Hard    Difficulty = "hard"
	Passage Difficulty = "passage"
)

type Verse struct {
	ID       string `json:"id"`
	Ref      string `json:"ref"`
	Book     string `json:"book"`
	Location string `json:"location"`
	Section  int    `json:"section"`
	Unit     string `json:"unit"`
	Order    int    `json:"order"`
	Category string `json:"category"`
	Level    string `json:"level"`
	// Bonus: versículo corto que se juega como ronda rápida.
	Bonus bool `json:"bonus"`
	// Theme es el nombre de la categoría.
	Theme string `json:"theme"`
	// Text y Words son los de DefaultVersion; Texts tiene todas.
	Text       string            `json:"text"`
	Words      int               `json:"words"`
	Texts      map[string]string `json:"texts"`
	Difficulty Difficulty        `json:"difficulty"`
	Source     string            `json:"source"`
	Status     string            `json:"status"`
}

// In devuelve el versículo con el texto de esa versión, o false si no está.
func (v Verse) In(version string) (Verse, bool) {
	t, ok := v.Texts[version]
	if !ok {
		return Verse{}, false
	}
	v.Text = t
	v.Words = len(strings.Fields(t))
	return v, true
}

// Bank es inmutable después de Load y seguro para uso concurrente.
type Bank struct {
	Translation Translation `json:"translation"`
	Versions    []Version   `json:"versions"`
	Levels      []Level     `json:"levels"`
	Categories  []Category  `json:"categories"`
	// Placement son los versículos de la prueba de ubicación, de más
	// fácil a más difícil.
	Placement []string  `json:"placement"`
	Sections  []Section `json:"sections"`
	Units     []Unit    `json:"units"`
	Verses    []Verse   `json:"verses"`

	byID   map[string]int
	byUnit map[string][]int
}

// Load lee el banco embebido.
func Load() (*Bank, error) { return Parse(banco) }

// Parse construye un banco desde JSON canónico.
func Parse(data []byte) (*Bank, error) {
	var b Bank
	if err := json.Unmarshal(data, &b); err != nil {
		return nil, fmt.Errorf("content: %w", err)
	}
	sort.SliceStable(b.Verses, func(i, j int) bool { return b.Verses[i].Order < b.Verses[j].Order })
	b.byID = make(map[string]int, len(b.Verses))
	b.byUnit = make(map[string][]int)
	for i, v := range b.Verses {
		if _, dup := b.byID[v.ID]; dup {
			return nil, fmt.Errorf("content: id duplicado %q", v.ID)
		}
		b.byID[v.ID] = i
		b.byUnit[v.Unit] = append(b.byUnit[v.Unit], i)
	}
	for _, id := range b.Placement {
		if _, ok := b.byID[id]; !ok {
			return nil, fmt.Errorf("content: la prueba de ubicación usa %q, que no está en el banco", id)
		}
	}
	return &b, nil
}

// Version busca una versión por id.
func (b *Bank) Version(id string) (Version, bool) {
	for _, v := range b.Versions {
		if v.ID == id {
			return v, true
		}
	}
	return Version{}, false
}

// Unit busca una unidad por id.
func (b *Bank) Unit(id string) (Unit, bool) {
	for _, u := range b.Units {
		if u.ID == id {
			return u, true
		}
	}
	return Unit{}, false
}

func (b *Bank) Verse(id string) (Verse, bool) {
	i, ok := b.byID[id]
	if !ok {
		return Verse{}, false
	}
	return b.Verses[i], true
}

// UnitVerses devuelve los versículos de una unidad en orden del camino.
func (b *Bank) UnitVerses(unit string) []Verse {
	idx := b.byUnit[unit]
	out := make([]Verse, len(idx))
	for i, k := range idx {
		out[i] = b.Verses[k]
	}
	return out
}

// span devuelve capítulo y rango de versículos: "5:16-18" -> 5, 16, 18.
func (v Verse) span() (ch, from, to int) {
	var err error
	if _, err = fmt.Sscanf(v.Location, "%d:%d-%d", &ch, &from, &to); err != nil {
		to = from
	}
	return ch, from, to
}

// Overlaps dice si dos citas comparten algún versículo (Juan 3:16 y
// Juan 3:16-17, por ejemplo). Sirve para no ofrecer como distractor una
// cita que también sería correcta.
func (v Verse) Overlaps(o Verse) bool {
	if v.Book != o.Book {
		return false
	}
	c1, a1, b1 := v.span()
	c2, a2, b2 := o.span()
	return c1 == c2 && a1 <= b2 && a2 <= b1
}
