#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Moduł deweloperski AMU Builder (aktywny w repozytorium źródłowym).
#  -----------------------------------------------------------------------------
#  PATH:             scripts/amu-dev.mk
#  CREATED:          2026-12-14
#  =============================================================================

AMU_DEV_VER := $(shell cat VERSION 2>/dev/null || echo "2.4.0")

.DEFAULT_GOAL := help-amu-dev

help-amu-dev help:
	@printf "\033[36m╔══════════════════════════════════════════════════════════════════════════════╗\n"
	@printf "║     Ada Makefile Utils Framework (AMU Builder)  v%-5s – 2026                ║\n" "$(AMU_DEV_VER)"
	@printf "║                    [TRYB DEVELOPERSKI FRAMEWORKA]                            ║\n"
	@printf "╚══════════════════════════════════════════════════════════════════════════════╝\033[0m\n\n"
	@printf "Dostępne cele w repozytorium frameworka AMU:\n"
	@printf "  \033[33mmake amu-install\033[0m            - Instalacja frameworka (nowy projekt "; \
	printf "lub TARGET=/sciezka)\n"
	@printf "  \033[33mmake amu-clone DEST=x\033[0m       - Klonowanie czystego AMU do nowego "; \
	printf "wskazanego katalogu\n"
	@printf "  \033[33mmake amu-status\033[0m             - Sprawdzenie wersji i integralności "; \
	printf "plików AMU\n"
	@printf "  \033[33mmake amu-info [OUT=x]\033[0m       - Raport środowiska Buildera (zapis w dump-txt/)\n"
	@printf "  \033[33mmake amu-doctor\033[0m             - Diagnostyka narzędzi i spójności Buildera\n"
	@printf "  \033[33mmake test-pl\033[0m                - Test automatyczny generatora wersji "; \
	printf "polskiej w /tmp\n"
	@printf "  \033[33mmake test-en\033[0m                - Test automatyczny generatora wersji "; \
	printf "angielskiej w /tmp\n"
	@printf "  \033[33mmake check-parity\033[0m           - Weryfikacja zgodności struktury i "; \
	printf "celów między pl/ a en/\n"
	@printf "  \033[33mmake clean\033[0m                  - Czyszczenie tymczasowych zrzutów i "; \
	printf "logów deweloperskich\n"
	@printf "  \033[36mmake dump\033[0m                   - Interaktywne menu zrzutów Buildera (dump/)\n"
	@printf "  \033[36mmake dump-builder (dump-all)\033[0m- Pełny zrzut repozytorium -> dump/dump-builder.txt\n"
	@printf "  \033[36mmake dump-builder-installer\033[0m - Sam Builder (scripts/ + root, bez Engine)\n"
	@printf "  \033[36mmake dump-engine-pl / en\033[0m    - Zrzut paczki pl/ lub en/ (Opcja: COMPACT=1)\n"
	@printf "  \033[36mmake dump-builder-pl / tree\033[0m - Builder+PL (bez licencji) / drzewo i statystyki\n"
	@printf "  \033[90m(Pełny \047make help\047 projektu Ada działa w katalogu sklonowanego i "; \
	printf "zainstalowanego projektu)\033[0m\n\n"

amu-install:
	@bash scripts/amu-install.sh "$(TARGET)"

amu-update:
	@bash scripts/amu-update.sh "$(TARGET)"

amu-reinstall:
	@bash scripts/amu-reinstall.sh "$(TARGET)"

amu-clone:
	@bash scripts/amu-clone.sh "$(DEST)"

amu-global-install:
	@BIN_DIR="$${BIN_DIR:-$$HOME/.local/bin}"; mkdir -p "$$BIN_DIR" "$$HOME/.amu/scripts"; \
	cp -Rf pl en scripts Makefile VERSION "$$HOME/.amu/"; \
	chmod +x "$$HOME/.amu/scripts/"*.sh "$$HOME/.amu/scripts/"*.py 2>/dev/null || true; \
	cp -f scripts/amu.sh "$$BIN_DIR/amu" && chmod +x "$$BIN_DIR/amu"; \
	printf "\033[32m==> Zainstalowano globalne polecenie: %s/amu\033[0m\n" "$$BIN_DIR"; \
	case ":$$PATH:" in *":$$BIN_DIR:"*) : ;; *) \
		printf "\033[33mUwaga: dodaj %s do PATH (np. export PATH=\"%s:\$PATH\" w ~/.zshrc)\033[0m\n" "$$BIN_DIR" "$$BIN_DIR" ;; \
	esac

amu-workhelp amu-how:
	@bash scripts/amu-workhelp.sh

amu-status:
	@bash scripts/amu-status.sh "$(TARGET)"

amu-info:
	@python3 -B scripts/amu-info.py --target-dir "$(CURDIR)" \
		$(if $(OUT),--out "$(OUT)")

amu-doctor:
	@bash scripts/amu-doctor.sh "$(CURDIR)"

doctor:
	@printf "\033[33mInformacja:\033[0m 'make doctor' służy do "; \
	printf "diagnostyki projektów Ada (AMU Engine).\n"
	@printf "Dla repozytorium AMU Builder uruchom: "; \
	printf "\033[36mmake amu-doctor\033[0m lub \033[36mmake amu-info\033[0m\n"

test-pl:
	@bash scripts/amu-self-test.sh pl

test-en:
	@bash scripts/amu-self-test.sh en

check-parity:
	@bash scripts/amu-check-parity.sh

DUMP_FLAGS := $(if $(filter 1,$(COMPACT)),--compact,) $(if $(filter 1,$(FULL_HEADERS)),--full-headers,)

dump:
	@printf "%s\n" \
		"1. Pełny zrzut Buildera       (dump-builder)" \
		"2. Sam Builder / instalator   (dump-builder-installer)" \
		"3. Pakiet Engine + szablony PL(dump-engine-pl)" \
		"4. Pakiet Engine + szablony EN(dump-engine-en)" \
		"5. Builder + PL (bez licencji)(dump-builder-pl)" \
		"6. Drzewo i statystyka plików (dump-builder-tree)" \
		"7. Czyszczenie katalogu dump/ (dump-clean)" \
	| if command -v fzf >/dev/null 2>&1; then \
		ch=$$(fzf --prompt="Zrzut AMU Builder > " --height=40% --reverse); \
		case "$$ch" in \
			1.*) $(MAKE) --no-print-directory dump-builder ;; \
			2.*) $(MAKE) --no-print-directory dump-builder-installer ;; \
			3.*) $(MAKE) --no-print-directory dump-engine-pl ;; \
			4.*) $(MAKE) --no-print-directory dump-engine-en ;; \
			5.*) $(MAKE) --no-print-directory dump-builder-pl ;; \
			6.*) $(MAKE) --no-print-directory dump-builder-tree ;; \
			7.*) $(MAKE) --no-print-directory dump-clean ;; \
		esac; \
	else \
		printf "Wybierz opcję (1-7): "; read -r ans; \
		case "$$ans" in \
			1) $(MAKE) --no-print-directory dump-builder ;; \
			2) $(MAKE) --no-print-directory dump-builder-installer ;; \
			3) $(MAKE) --no-print-directory dump-engine-pl ;; \
			4) $(MAKE) --no-print-directory dump-engine-en ;; \
			5) $(MAKE) --no-print-directory dump-builder-pl ;; \
			6) $(MAKE) --no-print-directory dump-builder-tree ;; \
			7) $(MAKE) --no-print-directory dump-clean ;; \
		esac; \
	fi

dump-builder dump-all:
	@python3 -B scripts/amu-dump.py --mode builder $(DUMP_FLAGS)

dump-builder-installer:
	@python3 -B scripts/amu-dump.py --mode builder-installer $(DUMP_FLAGS)

dump-engine-pl:
	@python3 -B scripts/amu-dump.py --mode engine-pl $(DUMP_FLAGS)

dump-engine-en:
	@python3 -B scripts/amu-dump.py --mode engine-en $(DUMP_FLAGS)

dump-builder-pl:
	@python3 -B scripts/amu-dump.py --mode builder-pl $(DUMP_FLAGS)

dump-builder-tree:
	@python3 -B scripts/amu-dump.py --mode builder-tree

dump-clean:
	@rm -rf dump/
	@printf "\033[32m==> Wyczyszczono katalog dump/.\033[0m\n"

clean:
	@rm -rf dump/ dump-txt/ logs/ tmp/ context.txt *.log

.PHONY: help-amu-dev help amu-install amu-update amu-reinstall amu-clone amu-global-install amu-workhelp amu-how amu-status amu-info amu-doctor doctor test-pl test-en check-parity dump dump-builder dump-all dump-builder-installer dump-engine-pl dump-engine-en dump-builder-pl dump-builder-tree dump-clean clean
