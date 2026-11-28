// Package content expone el banco de versículos canónico (content/verses).
// Es la única fuente de verdad del contenido: el backend lo embebe y las
// herramientas lo regeneran con content/tools/normalize.py.
package content

import (
	_ "embed"
	"encoding/json"
	"fmt"
	"sort"
)

//go:embed verses/rv1909_fase1.json
var rv1909 []byte

type Translation struct {
	ID      string `json:"id"`
	Name    string `json:"name"`
	License string `json:"license"`
}

type Section struct {
	ID    int      `json:"id"`
	Title string   `json:"title"`
	Units []string `json:"units"`
}

type Difficulty string

const (
	Easy    Difficulty = "easy"
	Medium  Difficulty = "medium"
	Hard    Difficulty = "hard"
	Passage Difficulty = "passage"
)

type Verse struct {
	ID         string     `json:"id"`
	Ref        string     `json:"ref"`
	Book       string     `json:"book"`
	Location   string     `json:"location"`
	Section    int        `json:"section"`
	Unit       string     `json:"unit"`
	Order      int        `json:"order"`
	Theme      string     `json:"theme"`
	Text       string     `json:"text"`
	Words      int        `json:"words"`
	Difficulty Difficulty `json:"difficulty"`
	Source     string     `json:"source"`
	Status     string     `json:"status"`
}

// Bank es inmutable después de Load y seguro para uso concurrente.
type Bank struct {
	Translation Translation `json:"translation"`
	Sections    []Section   `json:"sections"`
	Verses      []Verse     `json:"verses"`

	byID   map[string]int
	byUnit map[string][]int
}

// Load lee el banco RV1909 embebido.
func Load() (*Bank, error) { return Parse(rv1909) }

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
	return &b, nil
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
