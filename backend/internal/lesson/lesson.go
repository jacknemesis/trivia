// Package lesson arma la lección de un versículo siguiendo la ficha 1 del
// documento de producto: un versículo nuevo más repasos, con ejercicios que
// van retirando pistas (texto completo → huecos → primeras letras → nada).
package lesson

import (
	"errors"
	"fmt"
	"math/rand/v2"
	"sort"
	"strings"
	"unicode"

	"github.com/jacknemesis/trivia/content"
)

type Kind string

const (
	// Read muestra el versículo completo (y más adelante lo lee en voz alta).
	Read Kind = "read"
	// FillChoice: elegir la palabra que falta entre cuatro opciones.
	FillChoice Kind = "fill_choice"
	// Order: ordenar los fragmentos del versículo.
	Order Kind = "order"
	// Where: elegir la cita correcta del versículo.
	Where Kind = "where"
	// FirstLetters: escribirlo viendo solo la primera letra de cada palabra.
	FirstLetters Kind = "first_letters"
	// Recall: escribirlo de memoria, sin ayudas.
	Recall Kind = "recall"
)

// xp sigue la regla 1 de diseño: recordar vale más que reconocer.
var xp = map[Kind]int{Read: 0, FillChoice: 10, Where: 10, Order: 20, FirstLetters: 30, Recall: 50}

// Blank es el marcador del hueco en los ejercicios de completar.
const Blank = "____"

type Exercise struct {
	ID      string   `json:"id"`
	Kind    Kind     `json:"kind"`
	VerseID string   `json:"verseId"`
	Ref     string   `json:"ref"`
	Prompt  string   `json:"prompt"`
	Hint    string   `json:"hint,omitempty"`
	Options []string `json:"options,omitempty"`
	// Fragments viene desordenado; Answer es el texto correcto.
	Fragments []string `json:"fragments,omitempty"`
	Answer    string   `json:"answer"`
	Review    bool     `json:"review"`
	XP        int      `json:"xp"`
}

type Lesson struct {
	VerseID   string     `json:"verseId"`
	Ref       string     `json:"ref"`
	Text      string     `json:"text"`
	Seed      uint64     `json:"seed"`
	Exercises []Exercise `json:"exercises"`
}

// Builder genera lecciones; es seguro para uso concurrente.
type Builder struct {
	bank *content.Bank
	// keywords: por versión, los núcleos de palabra candidatos a hueco de
	// todo el banco, para sacar distractores con forma parecida.
	keywords map[string][]string
}

func NewBuilder(bank *content.Bank) *Builder {
	seen := map[string]map[string]bool{}
	kw := map[string][]string{}
	for _, v := range bank.Verses {
		for version, text := range v.Texts {
			if seen[version] == nil {
				seen[version] = map[string]bool{}
			}
			for _, w := range keywordsOf(text) {
				if k := strings.ToLower(w); !seen[version][k] {
					seen[version][k] = true
					kw[version] = append(kw[version], w)
				}
			}
		}
	}
	for _, words := range kw {
		sort.Strings(words)
	}
	return &Builder{bank: bank, keywords: kw}
}

// ErrNoText: el versículo no tiene texto en esa versión.
var ErrNoText = errors.New("lesson: el versículo no está en esa versión")

// maxRecallWords es el tope de palabras para pedir el texto entero de memoria;
// los pasajes largos se practican por partes.
const maxRecallWords = 40

// Build arma la lección del versículo id en la versión por defecto.
func (b *Builder) Build(id string, seed uint64) (Lesson, error) {
	return b.BuildIn(id, content.DefaultVersion, seed)
}

// ErrNotFound: el versículo no está en el banco.
var ErrNotFound = errors.New("lesson: el versículo no existe")

// verse busca el versículo con el texto de la versión pedida.
func (b *Builder) verse(id, version string) (content.Verse, error) {
	v, ok := b.bank.Verse(id)
	if !ok {
		return content.Verse{}, fmt.Errorf("%w: %q", ErrNotFound, id)
	}
	if v, ok = v.In(version); !ok {
		return content.Verse{}, fmt.Errorf("%w: %s en %s", ErrNoText, id, version)
	}
	return v, nil
}

// BuildIn arma la lección del versículo id con el texto de version. Con la
// misma semilla devuelve siempre la misma lección.
func (b *Builder) BuildIn(id, version string, seed uint64) (Lesson, error) {
	v, err := b.verse(id, version)
	if err != nil {
		return Lesson{}, err
	}
	r := rand.New(rand.NewPCG(seed, 0x7269626c6961)) // "riblia"

	var reviews []content.Verse
	for _, u := range b.bank.UnitVerses(v.Unit) {
		if u.Order < v.Order {
			if u, ok := u.In(version); ok {
				reviews = append(reviews, u)
			}
		}
	}
	r.Shuffle(len(reviews), func(i, j int) { reviews[i], reviews[j] = reviews[j], reviews[i] })

	keys := keywordsOf(v.Text)
	r.Shuffle(len(keys), func(i, j int) { keys[i], keys[j] = keys[j], keys[i] })
	sort.SliceStable(keys, func(i, j int) bool { return letterLen(keys[i]) > letterLen(keys[j]) })

	var ex []Exercise
	add := func(e Exercise, ok bool) {
		if ok {
			e.ID = fmt.Sprintf("%s-%d", v.ID, len(ex)+1)
			e.XP = xp[e.Kind]
			ex = append(ex, e)
		}
	}

	add(Exercise{Kind: Read, VerseID: v.ID, Ref: v.Ref, Prompt: v.Text, Answer: v.Text}, true)
	if len(keys) > 0 {
		add(b.fillChoice(r, version, v, keys[0]))
	}
	add(b.order(r, v))
	add(b.where(r, v))
	if len(reviews) > 0 {
		rv := reviews[0]
		if rk := keywordsOf(rv.Text); len(rk) > 0 {
			e, ok := b.fillChoice(r, version, rv, rk[r.IntN(len(rk))])
			e.Review = true
			add(e, ok)
		}
	}
	if len(keys) > 1 {
		add(b.fillChoice(r, version, v, keys[1]))
	}
	add(Exercise{Kind: FirstLetters, VerseID: v.ID, Ref: v.Ref, Prompt: v.Ref, Hint: FirstLettersHint(v.Text), Answer: v.Text}, true)
	if len(reviews) > 1 {
		e, ok := b.where(r, reviews[1])
		e.Review = true
		add(e, ok)
	}
	if v.Words <= maxRecallWords {
		add(Exercise{Kind: Recall, VerseID: v.ID, Ref: v.Ref, Prompt: v.Ref, Answer: v.Text}, true)
	}

	return Lesson{VerseID: v.ID, Ref: v.Ref, Text: v.Text, Seed: seed, Exercises: ex}, nil
}

func (b *Builder) fillChoice(r *rand.Rand, version string, v content.Verse, key string) (Exercise, bool) {
	prompt, ok := blankOut(v.Text, key)
	if !ok {
		return Exercise{}, false
	}
	opts := b.distractors(r, version, key, v.Text, 3)
	if len(opts) < 3 {
		return Exercise{}, false
	}
	opts = append(opts, key)
	r.Shuffle(len(opts), func(i, j int) { opts[i], opts[j] = opts[j], opts[i] })
	return Exercise{Kind: FillChoice, VerseID: v.ID, Ref: v.Ref, Prompt: prompt, Options: opts, Answer: key}, true
}

// distractors elige palabras del banco con forma parecida a key: largo
// similar, misma mayúscula inicial y, si se puede, la misma terminación.
func (b *Builder) distractors(r *rand.Rand, version, key, text string, n int) []string {
	inText := map[string]bool{}
	for _, w := range strings.Fields(text) {
		inText[strings.ToLower(core(w))] = true
	}
	upper := startsUpper(key)
	type cand struct {
		w     string
		score int
	}
	var cs []cand
	for _, w := range b.keywords[version] {
		lw := strings.ToLower(w)
		if inText[lw] || startsUpper(w) != upper || abs(letterLen(w)-letterLen(key)) > 3 {
			continue
		}
		cs = append(cs, cand{w, sharedSuffix(strings.ToLower(key), lw)})
	}
	r.Shuffle(len(cs), func(i, j int) { cs[i], cs[j] = cs[j], cs[i] })
	sort.SliceStable(cs, func(i, j int) bool { return min(cs[i].score, 3) > min(cs[j].score, 3) })
	// Tomamos de entre los mejores, no siempre los mismos.
	pool := cs[:min(len(cs), n*3)]
	r.Shuffle(len(pool), func(i, j int) { pool[i], pool[j] = pool[j], pool[i] })
	out := make([]string, 0, n)
	for _, c := range pool[:min(len(pool), n)] {
		out = append(out, c.w)
	}
	return out
}

func (b *Builder) where(r *rand.Rand, v content.Verse) (Exercise, bool) {
	// Preferimos citas del mismo libro y de la misma sección: obligan a
	// recordar capítulo y versículo, no solo el libro.
	var same, near, rest []string
	for _, o := range b.bank.Verses {
		switch {
		case o.ID == v.ID || o.Overlaps(v):
		case o.Book == v.Book:
			same = append(same, o.Ref)
		case o.Section == v.Section:
			near = append(near, o.Ref)
		default:
			rest = append(rest, o.Ref)
		}
	}
	for _, s := range [][]string{same, near, rest} {
		r.Shuffle(len(s), func(i, j int) { s[i], s[j] = s[j], s[i] })
	}
	pick := append([]string{}, same[:min(len(same), 2)]...)
	pick = append(pick, near...)
	pick = append(pick, rest...)
	if len(pick) < 3 {
		return Exercise{}, false
	}
	opts := append([]string{v.Ref}, pick[:3]...)
	r.Shuffle(len(opts), func(i, j int) { opts[i], opts[j] = opts[j], opts[i] })
	return Exercise{Kind: Where, VerseID: v.ID, Ref: v.Ref, Prompt: v.Text, Options: opts, Answer: v.Ref}, true
}

func (b *Builder) order(r *rand.Rand, v content.Verse) (Exercise, bool) {
	words := strings.Fields(v.Text)
	// Con menos de 6 palabras no salen 3 trozos: los bonus cortos no ordenan.
	if len(words) < 6 {
		return Exercise{}, false
	}
	frags := Fragments(words)
	shuffled := append([]string(nil), frags...)
	for range 8 {
		r.Shuffle(len(shuffled), func(i, j int) { shuffled[i], shuffled[j] = shuffled[j], shuffled[i] })
		if !equal(shuffled, frags) {
			break
		}
	}
	return Exercise{Kind: Order, VerseID: v.ID, Ref: v.Ref, Prompt: v.Ref, Fragments: shuffled, Answer: v.Text}, true
}

// Fragments parte el versículo en 3 a 6 trozos de largo parecido.
func Fragments(words []string) []string {
	n := len(words)
	count := min(6, max(3, n/3))
	size := (n + count - 1) / count
	var out []string
	for i := 0; i < n; i += size {
		out = append(out, strings.Join(words[i:min(n, i+size)], " "))
	}
	return out
}

// FirstLettersHint: "Orad sin cesar." -> "O s c."
func FirstLettersHint(text string) string {
	words := strings.Fields(text)
	out := make([]string, 0, len(words))
	for _, w := range words {
		var sb strings.Builder
		first := true
		for _, c := range w {
			if unicode.IsLetter(c) || unicode.IsNumber(c) {
				if first {
					sb.WriteRune(c)
					first = false
				}
				continue
			}
			sb.WriteRune(c)
		}
		out = append(out, sb.String())
	}
	return strings.Join(out, " ")
}

var stop = map[string]bool{}

func init() {
	for _, w := range strings.Fields(`para porque como sobre entre todo toda todos todas pues cuando donde
		este esta esto estos estas aquel aquella sino mientras también tambien será sera serán seran
		ellos ellas nosotros vosotros vuestro vuestra vuestros nuestro nuestra nuestros cual cuales
		quien quienes desde hasta otro otra otros otras mismo misma tanto tanta aquí allí ahora
		siempre nunca hacia contra según sean está están estaba había sido tiene tienen hace`) {
		stop[w] = true
	}
}

// keywordsOf devuelve las palabras del texto que valen como hueco.
func keywordsOf(text string) []string {
	var out []string
	seen := map[string]bool{}
	for _, w := range strings.Fields(text) {
		c := core(w)
		lc := strings.ToLower(c)
		if letterLen(c) < 4 || stop[lc] || seen[lc] {
			continue
		}
		seen[lc] = true
		out = append(out, c)
	}
	return out
}

// blankOut reemplaza la primera aparición de key (palabra completa).
func blankOut(text, key string) (string, bool) {
	words := strings.Fields(text)
	for i, w := range words {
		if core(w) == key {
			words[i] = strings.Replace(w, key, Blank, 1)
			return strings.Join(words, " "), true
		}
	}
	return "", false
}

// core quita la puntuación de los bordes: «¿Señor?» -> Señor.
func core(w string) string {
	return strings.TrimFunc(w, func(c rune) bool { return !unicode.IsLetter(c) && !unicode.IsNumber(c) })
}

func letterLen(s string) int { return len([]rune(s)) }

func startsUpper(s string) bool {
	for _, c := range s {
		return unicode.IsUpper(c)
	}
	return false
}

func sharedSuffix(a, b string) int {
	ra, rb := []rune(a), []rune(b)
	n := 0
	for n < len(ra) && n < len(rb) && ra[len(ra)-1-n] == rb[len(rb)-1-n] {
		n++
	}
	return n
}

func abs(x int) int {
	if x < 0 {
		return -x
	}
	return x
}

func equal(a, b []string) bool {
	if len(a) != len(b) {
		return false
	}
	for i := range a {
		if a[i] != b[i] {
			return false
		}
	}
	return true
}
