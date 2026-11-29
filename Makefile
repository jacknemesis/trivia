# TriBlia — atajos del monorepo.
# Las pruebas de Go y los builds pesados van al build-runner (rheavy) o, si
# necesitan macOS, a heavy (ver ~/.claude/CLAUDE.md).

DERIVED := /Volumes/SDD/Cache/DerivedData/TriBlia
IOS     := apps/ios
SIM     ?= TriBlia iPhone

.PHONY: api test content lessons ios-gen ios-build ios-test

api:            ## Levanta la API en :8080
	go run ./backend/cmd/api

test:           ## Pruebas de Go en el build-runner
	rheavy -- go test ./...

content:        ## Regenera content/verses/banco.json desde el currículo
	python3 -I content/tools/build_bank.py

lessons:        ## Imprime lecciones de ejemplo: make lessons V="juan-3-16 salmos-23-1-6"
	go run ./backend/cmd/lessondump $(V)

ios-gen:        ## Genera TriBlia.xcodeproj desde project.yml
	cd $(IOS) && xcodegen generate

ios-build: ios-gen
	heavy -- xcodebuild -project $(IOS)/TriBlia.xcodeproj -scheme TriBlia \
		-destination 'generic/platform=iOS Simulator' -derivedDataPath $(DERIVED) build

ios-test: ios-gen
	heavy -- xcodebuild -project $(IOS)/TriBlia.xcodeproj -scheme TriBlia \
		-destination 'platform=iOS Simulator,name=$(SIM)' -derivedDataPath $(DERIVED) test
