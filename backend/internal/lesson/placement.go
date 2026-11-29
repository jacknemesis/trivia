package lesson

import (
	"math/rand/v2"
	"slices"
	"strings"
	"unicode"

	"github.com/jacknemesis/trivia/content"
)

// La prueba de ubicación ("¿en qué nivel estás?"): un versículo por paso, de
// más fácil a más difícil, con dos huecos que se completan eligiendo la
// palabra. Hay que acertar los dos para que cuente: adivinar al azar sale
// bien 1 de cada 16 veces.

// PlacementBlank es un hueco con sus cuatro opciones.
type PlacementBlank struct {
	Answer  string   `json:"answer"`
	Options []string `json:"options"`
}

type PlacementItem struct {
	VerseID string `json:"verseId"`
	Ref     string `json:"ref"`
	Level   string `json:"level"`
	// Prompt trae un Blank por cada hueco, en el orden de Blanks.
	Prompt string           `json:"prompt"`
	Blanks []PlacementBlank `json:"blanks"`
}

type Placement struct {
	Version string          `json:"version"`
	Items   []PlacementItem `json:"items"`
}

// excerptWords: los pasajes largos se muestran hasta el primer final de
// frase después de esta palabra.
const excerptWords = 25

// Placement arma la prueba con los versículos del banco en esa versión.
func (b *Builder) Placement(version string, seed uint64) (Placement, error) {
	r := rand.New(rand.NewPCG(seed, 0x75626963)) // "ubic"
	out := Placement{Version: version}
	for _, id := range b.bank.Placement {
		v, err := b.verse(id, version)
		if err != nil {
			return Placement{}, err
		}
		text := Excerpt(v.Text)
		keys := keywordsOf(text)
		// Las dos palabras más largas, en el orden en que aparecen.
		ranked := slices.Clone(keys)
		r.Shuffle(len(ranked), func(i, j int) { ranked[i], ranked[j] = ranked[j], ranked[i] })
		slices.SortStableFunc(ranked, func(a, b string) int { return letterLen(b) - letterLen(a) })
		chosen := ranked[:min(2, len(ranked))]
		slices.SortFunc(chosen, func(a, b string) int { return slices.Index(keys, a) - slices.Index(keys, b) })

		item := PlacementItem{VerseID: v.ID, Ref: v.Ref, Level: v.Level, Prompt: text}
		for _, key := range chosen {
			prompt, ok := blankOut(item.Prompt, key)
			if !ok {
				continue
			}
			opts := b.distractors(r, version, key, v.Text, 3)
			if len(opts) < 3 {
				continue
			}
			opts = append(opts, key)
			r.Shuffle(len(opts), func(i, j int) { opts[i], opts[j] = opts[j], opts[i] })
			item.Prompt = prompt
			item.Blanks = append(item.Blanks, PlacementBlank{Answer: key, Options: opts})
		}
		out.Items = append(out.Items, item)
	}
	return out, nil
}

// Excerpt corta los pasajes largos en el primer final de frase después de
// excerptWords palabras: "Jehová es mi pastor; … por amor de su nombre…".
func Excerpt(text string) string {
	words := strings.Fields(text)
	if len(words) <= excerptWords+15 {
		return text
	}
	for i := excerptWords; i < len(words)-1; i++ {
		w := words[i]
		last, _ := lastRune(w)
		if last == '.' || last == ';' || last == ':' {
			return strings.TrimRightFunc(strings.Join(words[:i+1], " "), unicode.IsPunct) + "…"
		}
	}
	return text
}

func lastRune(s string) (rune, bool) {
	rs := []rune(s)
	if len(rs) == 0 {
		return 0, false
	}
	return rs[len(rs)-1], true
}

// PlacementLevel dice en qué nivel entra quien acertó correct de los 6:
// 0–2 Semilla, 3–4 Raíz, 5 Tronco, 6 Fruto.
func PlacementLevel(levels []content.Level, correct int) string {
	idx := 0
	switch {
	case correct >= 6:
		idx = 3
	case correct == 5:
		idx = 2
	case correct >= 3:
		idx = 1
	}
	return levels[min(idx, len(levels)-1)].ID
}
