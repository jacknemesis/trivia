package lesson

import (
	"reflect"
	"slices"
	"strings"
	"testing"

	"github.com/jacknemesis/trivia/content"
)

func builder(t *testing.T) (*Builder, *content.Bank) {
	t.Helper()
	b, err := content.Load()
	if err != nil {
		t.Fatal(err)
	}
	return NewBuilder(b), b
}

// Cada versículo del banco debe producir una lección válida.
func TestEveryVerseBuilds(t *testing.T) {
	lb, bank := builder(t)
	for _, v := range bank.Verses {
		l, err := lb.Build(v.ID, 42)
		if err != nil {
			t.Fatalf("%s: %v", v.ID, err)
		}
		if len(l.Exercises) < 4 {
			t.Errorf("%s: solo %d ejercicios", v.ID, len(l.Exercises))
		}
		if l.Exercises[0].Kind != Read {
			t.Errorf("%s: la lección debe abrir mostrando el versículo", v.ID)
		}
		ids := map[string]bool{}
		for _, e := range l.Exercises {
			if ids[e.ID] {
				t.Errorf("%s: id repetido %s", v.ID, e.ID)
			}
			ids[e.ID] = true
			switch e.Kind {
			case FillChoice, Where:
				if len(e.Options) != 4 || !slices.Contains(e.Options, e.Answer) {
					t.Errorf("%s/%s: opciones %v sin la respuesta %q", v.ID, e.Kind, e.Options, e.Answer)
				}
				if dup := uniq(e.Options); len(dup) != 4 {
					t.Errorf("%s/%s: opciones repetidas %v", v.ID, e.Kind, e.Options)
				}
			case Order:
				sorted := slices.Clone(e.Fragments)
				if strings.Join(Fragments(strings.Fields(e.Answer)), " ") != e.Answer {
					t.Errorf("%s: los fragmentos no reconstruyen el texto", v.ID)
				}
				if len(sorted) < 3 {
					t.Errorf("%s: pocos fragmentos %v", v.ID, sorted)
				}
			}
			if e.Kind == Where {
				ev, _ := bank.Verse(e.VerseID)
				for _, o := range bank.Verses {
					if o.ID != ev.ID && o.Overlaps(ev) && slices.Contains(e.Options, o.Ref) {
						t.Errorf("%s: la opción %s también sería correcta", e.VerseID, o.Ref)
					}
				}
			}
			if e.Kind == FillChoice && !strings.Contains(e.Prompt, Blank) {
				t.Errorf("%s: el enunciado no tiene hueco: %q", v.ID, e.Prompt)
			}
		}
	}
}

func TestDeterministic(t *testing.T) {
	lb, _ := builder(t)
	a, _ := lb.Build("salmos-23-1", 7)
	b, _ := lb.Build("salmos-23-1", 7)
	if !reflect.DeepEqual(a, b) {
		t.Fatal("misma semilla, lecciones distintas")
	}
}

func TestReviewsComeFromEarlierInUnit(t *testing.T) {
	lb, bank := builder(t)
	unit := bank.UnitVerses("1.1")
	last := unit[len(unit)-1]
	l, _ := lb.Build(last.ID, 1)
	found := false
	for _, e := range l.Exercises {
		if !e.Review {
			continue
		}
		found = true
		rv, _ := bank.Verse(e.VerseID)
		if rv.Unit != last.Unit || rv.Order >= last.Order {
			t.Errorf("repaso %s no es anterior en la unidad", e.VerseID)
		}
	}
	if !found {
		t.Error("el último versículo de la unidad debería traer repasos")
	}
	first, _ := lb.Build(unit[0].ID, 1)
	for _, e := range first.Exercises {
		if e.Review {
			t.Error("el primer versículo no tiene nada que repasar")
		}
	}
}

func TestFirstLettersHint(t *testing.T) {
	cases := map[string]string{
		"Orad sin cesar.":                       "O s c.",
		"Jehová es mi pastor; nada me faltará.": "J e m p; n m f.",
		"¿Quién nos apartará?":                  "¿Q n a?",
	}
	for in, want := range cases {
		if got := FirstLettersHint(in); got != want {
			t.Errorf("FirstLettersHint(%q) = %q, want %q", in, got, want)
		}
	}
}

func uniq(s []string) map[string]bool {
	m := map[string]bool{}
	for _, x := range s {
		m[x] = true
	}
	return m
}
