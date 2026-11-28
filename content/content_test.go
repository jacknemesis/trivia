package content

import "testing"

func TestLoad(t *testing.T) {
	b, err := Load()
	if err != nil {
		t.Fatal(err)
	}
	if got := len(b.Verses); got != 159 {
		t.Fatalf("versículos = %d, want 159", got)
	}
	v, ok := b.Verse("juan-11-35")
	if !ok || v.Text != "Y lloró Jesús." || v.Book != "Juan" {
		t.Fatalf("juan-11-35 = %+v", v)
	}
	units := 0
	for _, s := range b.Sections {
		for _, u := range s.Units {
			if len(b.UnitVerses(u)) == 0 {
				t.Errorf("unidad %s vacía", u)
			}
			units++
		}
	}
	if units != 30 {
		t.Fatalf("unidades = %d, want 30", units)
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
