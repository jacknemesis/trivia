package lesson

import (
	"errors"
	"reflect"
	"slices"
	"strings"
	"testing"

	"github.com/jacknemesis/trivia/content"
)

func TestPlacement(t *testing.T) {
	lb, bank := builder(t)
	p, err := lb.Placement(content.DefaultVersion, 9)
	if err != nil {
		t.Fatal(err)
	}
	if len(p.Items) != 6 {
		t.Fatalf("items = %d, want 6", len(p.Items))
	}
	wantLevels := []string{"semilla", "semilla", "raiz", "raiz", "tronco", "fruto"}
	for i, it := range p.Items {
		if it.Level != wantLevels[i] {
			t.Errorf("item %d (%s) es de %s, want %s", i, it.Ref, it.Level, wantLevels[i])
		}
		if len(it.Blanks) != 2 || strings.Count(it.Prompt, Blank) != 2 {
			t.Fatalf("%s: quiero 2 huecos, hay %d en %q", it.Ref, len(it.Blanks), it.Prompt)
		}
		// Rellenar los huecos con las respuestas reconstruye el texto (o
		// su comienzo, en los pasajes largos).
		filled := it.Prompt
		for _, bl := range it.Blanks {
			if len(bl.Options) != 4 || !slices.Contains(bl.Options, bl.Answer) || len(uniq(bl.Options)) != 4 {
				t.Errorf("%s: opciones %v para %q", it.Ref, bl.Options, bl.Answer)
			}
			filled = strings.Replace(filled, Blank, bl.Answer, 1)
		}
		v, _ := bank.Verse(it.VerseID)
		if !strings.HasPrefix(v.Text, strings.TrimSuffix(filled, "…")) {
			t.Errorf("%s: %q no es el comienzo de %q", it.Ref, filled, v.Text)
		}
		if len(strings.Fields(it.Prompt)) > 45 {
			t.Errorf("%s: el enunciado es muy largo (%d palabras)", it.Ref, len(strings.Fields(it.Prompt)))
		}
	}
	again, _ := lb.Placement(content.DefaultVersion, 9)
	if !reflect.DeepEqual(p, again) {
		t.Error("misma semilla, pruebas distintas")
	}
	if _, err := lb.Placement("NTV", 9); !errors.Is(err, ErrNoText) {
		t.Errorf("NTV sin texto: err = %v", err)
	}
}

func TestExcerpt(t *testing.T) {
	short := "Porque de tal manera amó Dios al mundo."
	if Excerpt(short) != short {
		t.Error("un versículo corto no se corta")
	}
	_, bank := builder(t)
	v, _ := bank.Verse("salmos-23-1-6")
	got := Excerpt(v.Text)
	if !strings.HasSuffix(got, "nombre…") || !strings.HasPrefix(got, "Jehová es mi pastor") {
		t.Errorf("Excerpt(Salmo 23) = %q", got)
	}
}

func TestPlacementLevel(t *testing.T) {
	_, bank := builder(t)
	want := []string{"semilla", "semilla", "semilla", "raiz", "raiz", "tronco", "fruto"}
	for correct, w := range want {
		if got := PlacementLevel(bank.Levels, correct); got != w {
			t.Errorf("PlacementLevel(%d) = %s, want %s", correct, got, w)
		}
	}
}

func TestBuildInUnknownVersion(t *testing.T) {
	lb, _ := builder(t)
	if _, err := lb.BuildIn("juan-3-16", "NVI", 1); !errors.Is(err, ErrNoText) {
		t.Errorf("err = %v, want ErrNoText", err)
	}
	if _, err := lb.BuildIn("no-existe", content.DefaultVersion, 1); !errors.Is(err, ErrNotFound) {
		t.Errorf("err = %v, want ErrNotFound", err)
	}
}
