SHELL := /usr/bin/env bash
.DEFAULT_GOAL := help

# Store y snapshot: mismas convenciones que kaku-board-data, sin depender de ese repo.
STORE      ?= /z/kaku-board/OpenBoard.sqlite
SNAP_DIR   ?= snapshots
DEV_STORE  ?= $(CURDIR)/.dev/OpenBoard.sqlite
TAG        ?=

.PHONY: help sync report build test store-snapshot dev install-check release

help: ## Lista los targets disponibles
	@awk 'BEGIN {FS = ":.*## "} /^[a-z-]+:.*## / {printf "  %-16s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

# El espejo upstream es la rama remota upstream/master. La rama local `upstream`
# vive en su propio worktree y no se toca desde acá.
sync: ## Espejo upstream ff-only y rebase de personal sobre origin/personal (sin push)
	@test "$$(git branch --show-current)" = "personal" || { printf "ERROR: sync solo corre en personal.\n" >&2; exit 1; }
	git fetch --prune origin
	git fetch --prune upstream
	git rebase origin/personal

report: ## Estado de ramas, último tag y cherry-picks pendientes
	@git fetch --prune origin upstream >/dev/null 2>&1 || true
	@printf "Rama: %s\n" "$$(git branch --show-current)"
	@git status -sb
	@printf "\nÚltimo tag: %s\n" "$$(git describe --tags --abbrev=0 2>/dev/null || echo '(ninguno)')"
	@printf "\npersonal vs upstream/master (upstream/HEAD): " && git rev-list --left-right --count upstream/master...HEAD || true
	@printf "personal vs origin/personal (origin/HEAD): " && git rev-list --left-right --count origin/personal...HEAD 2>/dev/null || echo "sin origin/personal"
	@printf "\nCandidatos a cherry-pick (en upstream/master, no en personal):\n" && git log --oneline --no-decorate HEAD..upstream/master | head -20 || true

build: ## Compila la app Linux en release
	cd linux && cargo build --release --locked

test: ## Corre los tests de la app Linux
	cd linux && cargo test --locked

store-snapshot: ## Copia atómica del store a snapshots/
	@test -f "$(STORE)" || { printf "ERROR: no existe STORE=%s\n" "$(STORE)" >&2; exit 1; }
	@command -v sqlite3 >/dev/null || { printf "ERROR: falta sqlite3.\n" >&2; exit 1; }
	@mkdir -p "$(SNAP_DIR)"
	@ts="$$(date +%Y%m%d-%H%M%S)"; dest="$(SNAP_DIR)/OpenBoard-$$ts.sqlite"; \
	sqlite3 -cmd ".timeout 5000" "$(STORE)" ".backup '$$dest'"; \
	printf "OK: snapshot en %s\n" "$$dest"

dev: ## Corre la app con un store de desarrollo aparte
	@mkdir -p "$(dir $(DEV_STORE))"
	cd linux && OPENBOARD_STORE="$(DEV_STORE)" cargo run

install-check: build ## Instala a un DESTDIR temporal y verifica el layout
	@tmp="$$(mktemp -d)"; trap 'rm -rf "$$tmp"' EXIT; \
	DESTDIR="$$tmp" PREFIX=/usr CARGO_TARGET_DIR=target sh linux/install.sh; \
	test -x "$$tmp/usr/bin/kaku-board" || { printf "ERROR: falta el binario.\n" >&2; exit 1; }; \
	test -f "$$tmp/usr/share/applications/io.github.kaku.Board.desktop" || { printf "ERROR: falta el .desktop.\n" >&2; exit 1; }; \
	test -s "$$tmp/usr/share/icons/hicolor/256x256/apps/io.github.kaku.Board.png" || { printf "ERROR: falta el ícono 256x256.\n" >&2; exit 1; }; \
	test -s "$$tmp/usr/share/icons/hicolor/48x48/apps/io.github.kaku.Board.png" || { printf "ERROR: falta el ícono 48x48.\n" >&2; exit 1; }; \
	printf "OK: instalación verificada en %s\n" "$$tmp"

release: ## Crea y publica un tag anotado (TAG=vX.Y.Z)
	@test -n "$(TAG)" || { printf "ERROR: usá make release TAG=v0.2.0\n" >&2; exit 1; }
	@test "$$(git branch --show-current)" = "personal" || { printf "ERROR: release solo desde personal.\n" >&2; exit 1; }
	@test -z "$$(git status --porcelain)" || { printf "ERROR: árbol sucio; commiteá o descartá cambios.\n" >&2; exit 1; }
	@! git rev-parse -q --verify "refs/tags/$(TAG)" >/dev/null || { printf "ERROR: el tag %s ya existe.\n" "$(TAG)" >&2; exit 1; }
	$(MAKE) --no-print-directory test
	@if [ -n "$$(git config user.signingkey)" ]; then git tag -s "$(TAG)" -m "KakuBoard $(TAG)"; else git tag -a "$(TAG)" -m "KakuBoard $(TAG)"; fi
	git push origin "$(TAG)"
