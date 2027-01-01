#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Makefile trybu developerskiego repozytorium AMU Builder.
#  -----------------------------------------------------------------------------
#  PATH:             amu-builder/amu-dev.mk
#  CREATED:          2026-12-18
#  =============================================================================

AMU_DEV_VER := $(shell cat VERSION 2>/dev/null || echo "3.9.1")
DUMP_DIR    := dump-txt

.DEFAULT_GOAL := help-amu-dev

help-amu-dev help:
	@printf "\033[36m╔══════════════════════════════════════════════════════════════════════════════╗\n"
	@printf "║     Ada Makefile Utils Framework (AMU Builder)  v%-5s – 2026                ║\n" "$(AMU_DEV_VER)"
	@printf "║                    [TRYB DEVELOPERSKI FRAMEWORKA]                            ║\n"
	@printf "╚══════════════════════════════════════════════════════════════════════════════╝\033[0m\n\n"
	@printf "Dostępne cele w repozytorium frameworka AMU:\n"
	@printf "  \033[33mmake amu-install\033[0m            - Instalacja frameworka (lub TARGET=/sciezka)\n"
	@printf "  \033[33mmake amu-clone DEST=x\033[0m       - Klonowanie czystego AMU do nowego katalogu\n"
	@printf "  \033[33mmake amu-global-install\033[0m     - Instalacja globalnego CLI 'amu' i cache ~/.amu/\n"
	@printf "  \033[33mmake amu-status\033[0m             - Sprawdzenie wersji i integralności AMU\n"
	@printf "  \033[33mmake amu-info [OUT=x]\033[0m       - Raport Buildera (zapis w dump-txt/reports/)\n"
	@printf "  \033[33mmake amu-doctor\033[0m             - Diagnostyka narzędzi, Ady, IDE i spójności\n"
	@printf "  \033[33mmake test-pl / test-en\033[0m      - Autotesty instalatora i Engine w /tmp\n"
	@printf "  \033[33mmake check-parity\033[0m           - Kontrola parzystości amu-engine/pl <-> en\n"
	@printf "  \033[33mmake test-suite [SUITE=x]\033[0m  - System tests-amu/ (builder|installer|init|engine|all)\n"
	@printf "  \033[33mmake test-live\033[0m              - Pełne testy live TUI z sieci (alr build)\n"
	@printf "  \033[33mmake test-live-gui\033[0m          - Testy live GUI (ada_gui, gnoga, sdlada)\n"
	@printf "  \033[36mmake dump\033[0m                   - Menu zrzutów Buildera (dump-txt/snapshots/)\n"
	@printf "  \033[36mmake dump-builder (dump-all)\033[0m- Pełny zrzut repozytorium (Opcje: COMPACT=1 CLIP=1)\n"
	@printf "  \033[32;1mmake dump-builder-newchat\033[0m   - Zrzut dla nowego czatu (PL + pełne drzewo -> schowek)\n"
	@printf "  \033[32;1mmake dump-builder-translate-en\033[0m- Zrzut do translacji EN (tylko pliki PL <-> EN -> schowek)\n"
	@printf "  \033[36mmake dump-diff [CLIP=1]\033[0m     - Zrzut bieżących zmian git diff\n"
	@printf "  \033[36mmake dump-builder-installer\033[0m - Sam Builder (amu-builder/ + root)\n"
	@printf "  \033[36mmake dump-engine-pl / en\033[0m    - Zrzut amu-engine/pl lub amu-engine/en\n"
	@printf "  \033[36mmake dump-builder-pl / tree\033[0m - Builder+PL (bez licencji) / drzewo i statystyki\n"
	@printf "  \033[36mmake dump-clean [ALL=1]\033[0m     - Czyści snapshots/build (ALL=1 usuwa cały dump-txt/)\n"
	@printf "\n\033[33mAliasy (Builder / CLI):\033[0m\n"
	@printf "  help -> help-amu-dev | amu-new -> amu-clone | amu-how -> amu-workhelp\n"
	@printf "  amu-migrate -> amu-update (niekompatybilne; kompatybilne = update)\n"
	@printf "  dump-all -> dump-builder | CLI: upgrade/migrate -> update, how -> workhelp\n\n"
	@printf "  \033[90m(Pełny 'make help' projektu Ada działa w katalogu zainstalowanego projektu)\033[0m\n\n"

amu-install:
	@bash amu-builder/amu-install.sh "$(TARGET)"

amu-update amu-migrate:
	@TGT="$(TARGET)"; SRC_R="$(or $(SRC),$(CURDIR))"; \
	[ -n "$$TGT" ] || { printf "Podaj TARGET=/sciezka/do/projektu\n"; exit 1; }; \
	python3 -B amu-builder/amu-migrate.py --project-dir "$$TGT" --src-root "$$SRC_R" \
		$(if $(filter 1,$(DRY)),--dry-run,) $(if $(filter 1,$(FORCE)),--force,) \
		$(if $(filter 1,$(AUTO)),--non-interactive,)

amu-reinstall:
	@bash amu-builder/amu-reinstall.sh "$(TARGET)"

amu-clone amu-new:
	@bash amu-builder/amu-clone.sh "$(DEST)"

amu-global-install:
	@BIN_DIR="$${BIN_DIR:-$$HOME/.local/bin}"; 	CACHE="$$HOME/.amu"; 	mkdir -p "$$BIN_DIR" "$$CACHE"; 	if [ -d "$$CACHE/pl" ] && [ ! -d "$$CACHE/amu-engine" ]; then 		BKP="$$CACHE/backup-v2"; mkdir -p "$$BKP"; 		for old in pl en scripts Makefile VERSION; do 			[ -e "$$CACHE/$$old" ] && mv "$$CACHE/$$old" "$$BKP/"; 		done; 		printf "\033[33m==> Przeniesiono stary cache v2.x do %s\033[0m\n" "$$BKP"; 	fi; 	mkdir -p "$$CACHE/amu-builder" "$$CACHE/amu-engine"; 	cp -Rf amu-engine/* "$$CACHE/amu-engine/"; 	cp -Rf amu-builder/* "$$CACHE/amu-builder/"; 	cp -f Makefile VERSION "$$CACHE/"; [ -d docs ] && { rm -rf "$$CACHE/docs"; cp -Rf docs "$$CACHE/docs"; }; 	chmod +x "$$CACHE/amu-builder/"*.sh "$$CACHE/amu-builder/"*.py 2>/dev/null || true; 	cp -f amu-builder/amu.sh "$$BIN_DIR/amu" && chmod +x "$$BIN_DIR/amu"; 	printf "\033[32m==> Zainstalowano globalne polecenie: %s/amu\033[0m\n" "$$BIN_DIR"; 	case ":$$PATH:" in *":$$BIN_DIR:"*) : ;; *) 		printf "\033[33mUwaga: dodaj %s do PATH (np. export PATH=\"%s:\$PATH\")\033[0m\n" "$$BIN_DIR" "$$BIN_DIR" ;; 	esac

amu-global-uninstall:
	@BIN_P="$${BIN_DIR:-$$HOME/.local/bin}/amu"; CACHE="$$HOME/.amu"; \
	printf "\033[33mUWAGA: Usunie globalne CLI (%s) oraz cache (%s).\033[0m\n" "$$BIN_P" "$$CACHE"; \
	if [ "$(CONFIRM)" != "1" ]; then \
		printf "\033[1;35mAby potwierdzić usunięcie, wpisz KASUJ lub DELETE: \033[0m"; if ! read -r _c; then printf "\nPrzerwano (Ctrl+D).\n"; exit 130; fi; \
		if [ "$$_c" != "KASUJ" ] && [ "$$_c" != "DELETE" ]; then printf "Anulowano.\n"; exit 0; fi; \
	fi; \
	rm -f "$$BIN_P"; rm -rf "$$CACHE"; \
	printf "\033[32m==> Usunięto globalne CLI 'amu' oraz ~/.amu/.\033[0m\n"

amu-workhelp amu-how:
	@bash amu-builder/amu-workhelp.sh

amu-status:
	@bash amu-builder/amu-status.sh "$(TARGET)"

amu-info:
	@python3 -B amu-builder/amu-info.py --target-dir "$(CURDIR)" $(if $(OUT),--out "$(OUT)")

amu-doctor:
	@bash amu-builder/amu-doctor.sh "$(CURDIR)"

doctor:
	@printf "\033[33mInformacja:\033[0m 'make doctor' służy do diagnostyki projektów Ada (AMU Engine).\n"
	@printf "Dla repozytorium AMU Builder uruchom: \033[36mmake amu-doctor\033[0m lub \033[36mmake amu-info\033[0m\n"

test-pl:
	@bash amu-builder/amu-self-test.sh pl

test-en:
	@bash amu-builder/amu-self-test.sh en

test-suite:
	@python3 -B tests-amu/run-tests.py --suite "$(or $(SUITE),all)" --lang "$(or $(LANG_TEST),both)" $(if $(filter 1,$(KEEP)),--keep-on-fail,)

test-live:
	@python3 -B tests-amu/run-tests.py --suite live --lang "$(or $(LANG_TEST),pl)" $(if $(filter 1,$(KEEP)),--keep-on-fail,)

test-live-gui:
	@python3 -B tests-amu/run-tests.py --suite live-gui --lang "$(or $(LANG_TEST),pl)" $(if $(filter 1,$(KEEP)),--keep-on-fail,)

check-parity:
	@bash amu-builder/amu-check-parity.sh

DUMP_FLAGS := $(if $(filter 1,$(COMPACT)),--compact,)               $(if $(filter 1,$(FULL_HEADERS)),--full-headers,)               $(if $(filter 1,$(CLIP)),--clip,)

dump:
	@printf "%s\n" \
		"1. Pełny zrzut Buildera (379 plików)         (dump-builder)" \
		"2. Zrzut dla nowego czatu (PL + pełne drzewo)(dump-builder-newchat)" \
		"3. Zrzut do translacji EN (tylko PL <-> EN)  (dump-builder-translate-en)" \
		"4. Sam Builder / instalator                  (dump-builder-installer)" \
		"5. Pakiet Engine + szablony PL               (dump-engine-pl)" \
		"6. Pakiet Engine + szablony EN               (dump-engine-en)" \
		"7. Bieżące zmiany git diff                   (dump-diff)" \
		"8. Drzewo i statystyka plików                (dump-builder-tree)" \
		"9. Czyszczenie snapshots/build               (dump-clean)" \
	| if command -v fzf >/dev/null 2>&1; then \
		ch=$$(fzf --prompt="Zrzut AMU Builder > " --height=50% --reverse); \
		case "$$ch" in \
			1.*) $(MAKE) --no-print-directory dump-builder ;; \
			2.*) $(MAKE) --no-print-directory dump-builder-newchat ;; \
			3.*) $(MAKE) --no-print-directory dump-builder-translate-en ;; \
			4.*) $(MAKE) --no-print-directory dump-builder-installer ;; \
			5.*) $(MAKE) --no-print-directory dump-engine-pl ;; \
			6.*) $(MAKE) --no-print-directory dump-engine-en ;; \
			7.*) $(MAKE) --no-print-directory dump-diff ;; \
			8.*) $(MAKE) --no-print-directory dump-builder-tree ;; \
			9.*) $(MAKE) --no-print-directory dump-clean ;; \
		esac; \
	else \
		while true; do printf "Wybierz opcję (1-9, 0=anuluj): "; if ! read -r ans; then printf "\nPrzerwano (Ctrl+D).\n"; exit 130; fi; case "$$ans" in 0|q|Q) break ;; 1) $(MAKE) --no-print-directory dump-builder; break ;; 2) $(MAKE) --no-print-directory dump-builder-newchat; break ;; 3) $(MAKE) --no-print-directory dump-builder-translate-en; break ;; 4) $(MAKE) --no-print-directory dump-builder-installer; break ;; 5) $(MAKE) --no-print-directory dump-engine-pl; break ;; 6) $(MAKE) --no-print-directory dump-engine-en; break ;; 7) $(MAKE) --no-print-directory dump-diff; break ;; 8) $(MAKE) --no-print-directory dump-builder-tree; break ;; 9) $(MAKE) --no-print-directory dump-clean; break ;; *) printf "\033[33mNieprawidłowy wybór (wpisz 1-9 lub 0).\033[0m\n" ;; esac; done; \
	fi

dump-builder dump-all:
	@python3 -B amu-builder/amu-dump.py --mode builder $(DUMP_FLAGS)
dump-builder-newchat:
	@python3 -B amu-builder/amu-dump.py --mode builder-newchat $(DUMP_FLAGS)
dump-builder-translate-en:
	@python3 -B amu-builder/amu-dump.py --mode builder-translate-en $(DUMP_FLAGS)

dump-builder-installer:
	@python3 -B amu-builder/amu-dump.py --mode builder-installer $(DUMP_FLAGS)

dump-engine-pl:
	@python3 -B amu-builder/amu-dump.py --mode engine-pl $(DUMP_FLAGS)

dump-engine-en:
	@python3 -B amu-builder/amu-dump.py --mode engine-en $(DUMP_FLAGS)

dump-builder-pl:
	@python3 -B amu-builder/amu-dump.py --mode builder-pl $(DUMP_FLAGS)

dump-builder-tree:
	@python3 -B amu-builder/amu-dump.py --mode builder-tree $(DUMP_FLAGS)

dump-diff:
	@python3 -B amu-builder/amu-dump.py --mode diff $(DUMP_FLAGS)

dump-clean:
	@if [ "$(ALL)" = "1" ]; then 		rm -rf $(DUMP_DIR); 		printf "\033[32m==> Wyczyszczono cały katalog $(DUMP_DIR)/. \033[0m\n"; 	else 		rm -rf $(DUMP_DIR)/snapshots $(DUMP_DIR)/build; 		printf "\033[32m==> Wyczyszczono $(DUMP_DIR)/snapshots/ i build/ (reports/ i backup/ zachowane).\033[0m\n"; 	fi

clean:
	@rm -rf dump/ $(DUMP_DIR)/snapshots $(DUMP_DIR)/build $(DUMP_DIR)/tests logs/ tmp/ context.txt *.log
	@printf "\033[32m==> Wyczyszczono zrzuty robocze i logi testowe (backup/ i reports/ zachowane).\033[0m\n"

.PHONY: help-amu-dev help amu-install amu-update amu-reinstall amu-clone         amu-global-install amu-workhelp amu-how amu-status amu-info amu-doctor         doctor test-pl test-en test-suite test-live check-parity dump dump-builder dump-all         dump-builder-installer dump-engine-pl dump-engine-en dump-builder-pl         dump-builder-tree dump-diff dump-clean clean dump-builder-newchat dump-builder-translate-en
