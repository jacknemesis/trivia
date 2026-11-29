// Comando lessondump imprime las lecciones generadas para revisar el
// contenido a ojo:  go run ./backend/cmd/lessondump juan-3-16 salmos-23-1-6
package main

import (
	"fmt"
	"os"
	"strings"

	"github.com/jacknemesis/trivia/backend/internal/lesson"
	"github.com/jacknemesis/trivia/content"
)

func main() {
	bank, err := content.Load()
	if err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
	b := lesson.NewBuilder(bank)
	for _, id := range os.Args[1:] {
		l, err := b.Build(id, 5)
		if err != nil {
			fmt.Fprintln(os.Stderr, err)
			os.Exit(1)
		}
		fmt.Printf("== %s — %s\n", l.Ref, l.Text)
		for _, e := range l.Exercises {
			extra := strings.Join(e.Options, " / ")
			if len(e.Fragments) > 0 {
				extra = strings.Join(e.Fragments, " | ")
			}
			if e.Hint != "" {
				extra = e.Hint
			}
			rev := " "
			if e.Review {
				rev = "R"
			}
			fmt.Printf("%-13s %s %-60.60s  [%s]  => %.40s\n", e.Kind, rev, e.Prompt, extra, e.Answer)
		}
		fmt.Println()
	}
}
