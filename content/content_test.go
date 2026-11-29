package content

import (
	"strings"
	"testing"
)

func TestLoad(t *testing.T) {
	b, err := Load()
	if err != nil {
		t.Fatal(err)
	}
	if len(b.Verses) < 120 {
		t.Fatalf("versículos = %d, want al menos 120", len(b.Verses))
	}
	if len(b.Sections) != 4 || b.Sections[0].Title != "Semilla" || b.Sections[3].Title != "Fruto" {
		t.Fatalf("niveles = %+v", b.Sections)
	}
	if len(b.Categories) != 12 {
		t.Fatalf("categorías = %d, want 12", len(b.Categories))
	}
	v, ok := b.Verse("juan-3-16")
	if !ok || v.Level != "semilla" || v.Category != "evangelio" || v.Bonus || !strings.HasPrefix(v.Text, "Porque de tal manera") {
		t.Fatalf("juan-3-16 = %+v", v)
	}
	if v, _ := b.Verse("juan-11-35"); !v.Bonus || v.Text != "Y lloró Jesús." {
		t.Fatalf("juan-11-35 debería ser bonus: %+v", v)
	}
	units := 0
	for _, s := range b.Sections {
		for _, u := range s.Units {
			vs := b.UnitVerses(u)
			if len(vs) == 0 {
				t.Errorf("unidad %s vacía", u)
			} else if vs[0].Bonus {
				t.Errorf("unidad %s abre con un bonus", u)
			}
			units++
		}
	}
	if units != len(b.Units) {
		t.Fatalf("unidades en secciones = %d, en el banco = %d", units, len(b.Units))
	}
}

// Las reglas de la propuesta v2 que el banco tiene que cumplir.
func TestBankRules(t *testing.T) {
	b, _ := Load()
	perCategory := map[string]map[string]bool{}
	for _, v := range b.Verses {
		if v.Texts[DefaultVersion] != v.Text || v.Text == "" {
			t.Errorf("%s: el texto RV1909 no coincide con Text", v.ID)
		}
		if strings.ContainsAny(v.Text, "<>") || strings.Contains(v.Text, "  ") {
			t.Errorf("%s: texto sucio: %q", v.ID, v.Text)
		}
		if !v.Bonus && v.Words < 12 {
			t.Errorf("%s: %d palabras y no es bonus", v.ID, v.Words)
		}
		if perCategory[v.Category] == nil {
			perCategory[v.Category] = map[string]bool{}
		}
		perCategory[v.Category][v.Level] = true
	}
	// Cada categoría tiene unidad en Semilla, Raíz y Tronco.
	for _, c := range b.Categories {
		for _, l := range []string{"semilla", "raiz", "tronco"} {
			if !perCategory[c.ID][l] {
				t.Errorf("categoría %s sin versículos en %s", c.ID, l)
			}
		}
	}
	if len(b.Placement) != 6 {
		t.Fatalf("prueba de ubicación con %d versículos, want 6", len(b.Placement))
	}
	if v, ok := b.Version("NTV"); !ok || v.Available {
		t.Errorf("NTV debería existir y no estar disponible todavía: %+v", v)
	}
}

func TestVerseIn(t *testing.T) {
	b, _ := Load()
	v, _ := b.Verse("filipenses-4-13")
	if got, ok := v.In("RV1909"); !ok || got.Words != 8 {
		t.Fatalf("In(RV1909) = %+v, %v", got, ok)
	}
	if _, ok := v.In("NTV"); ok {
		t.Fatal("In(NTV) no debería tener texto todavía")
	}
}
func TestOverlaps(t *testing.T) {
	v := func(book, loc string) Verse { return Verse{Book: book, Location: loc} }
	cases := []struct {
		a, b Verse
		want bool
	}{
		{v("1 Tesalonicenses", "5:17"), v("1 Tesalonicenses", "5:16-18"), true},
		{v("Juan", "3:16"), v("Juan", "3:16"), true},
		{v("Juan", "3:16"), v("Juan", "3:17-18"), false},
		{v("Juan", "3:16"), v("Juan", "4:16"), false},
		{v("Juan", "3:16"), v("1 Juan", "3:16"), false},
	}
	for _, c := range cases {
		if got := c.a.Overlaps(c.b); got != c.want {
			t.Errorf("%v.Overlaps(%v) = %v", c.a, c.b, got)
		}
	}
}
