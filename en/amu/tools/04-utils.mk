#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Moduł narzędzi diagnostycznych, analizy i formatowania.
#  -----------------------------------------------------------------------------
#  PATH:             pl/amu/tools/04-utils.mk
#  CREATED:          2026-12-14
#  =============================================================================

# MSG
MSG_DOC_START     := ==> Diagnostyka środowiska programistycznego Ada / Alire...
MSG_SYN_START     := ==> Sprawdzanie składni i semantyki jednostek Ada (gnatc)...
MSG_FMT_START     := ==> Formatowanie kodu źródłowego Ada (gnatpp: 3 spacje, UTF-8)...
MSG_FMT_CHK_START := ==> Weryfikacja formatowania i reguł stylu (tryb Read-Only)...
MSG_METRICS_START := ==> Analiza metryk kodu i złożoności McCabe'a (gnatmetric)...
# MSG END

REPORTS_DIR := $(DUMP_DIR)/reports

## doctor: Pełna diagnostyka narzędzi systemowych, Alire, SDK i spójności projektu
doctor:
	$(call print_banner,make doctor)
	@echo "$(C_BLUE)$(MSG_DOC_START)$(C_RESET)"
	@MISS=0; \
	for t in alr git gh python3 fzf zip; do \
		if command -v $$t >/dev/null 2>&1; then \
			printf "  $(C_GREEN)[OK]  $(C_RESET) %-12s %s\n" "$$t" "$$(command -v $$t)"; \
		else \
			printf "  $(C_YELLOW)[BRAK]$(C_RESET) %-12s (opcjonalne lub zalecane)\n" "$$t"; \
		fi; \
	done; \
	for t in gprbuild gnatprove gnatcov; do \
		if command -v $$t >/dev/null 2>&1 || alr exec -- command -v $$t >/dev/null 2>&1; then \
			printf "  $(C_GREEN)[OK]  $(C_RESET) %-12s (w środowisku GNAT/Alire)\n" "$$t"; \
		else \
			printf "  $(C_RED)[BRAK]$(C_RESET) %-12s (wymagane: alr toolchain)\n" "$$t"; MISS=$$((MISS + 1)); \
		fi; \
	done; \
	echo "  ------------------------------------------------------------------"; \
	printf "  Plik projektu (.gpr)  : %s\n" "$(GPR_FILE)"; \
	printf "  Nazwa projektu        : %s\n" "$(PROJECT_NAME)"; \
	printf "  Wersja projektu       : %s\n" "$(VERSION)"; \
	printf "  Wersja silnika AMU    : %s\n" "$(AMU_VERSION)"; \
	if [ -f alire.toml ]; then \
		printf "  Manifest Alire        : %s\n" "alire.toml [OK]"; \
	else \
		printf "  Manifest Alire        : %s\n" "$(C_YELLOW)brak alire.toml$(C_RESET)"; \
	fi; \
	if [ -f .git/hooks/commit-msg ] && [ -f .git/hooks/pre-push ]; then \
		printf "  Hooki Git             : %s\n" "commit-msg, pre-push [OK]"; \
	else \
		printf "  Hooki Git             : %s\n" "$(C_YELLOW)niezainstalowane (uruchom: make git-init)$(C_RESET)"; \
	fi; \
	if [ "$$(uname -s)" = "Darwin" ]; then \
		if [ -d "/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk" ]; then \
			printf "  macOS SDK             : %s\n" "CommandLineTools MacOSX.sdk [OK]"; \
		else \
			printf "  macOS SDK             : %s\n" "$(C_YELLOW)sprawdź xcode-select --install$(C_RESET)"; \
		fi; \
	fi; \
	echo "  ------------------------------------------------------------------"; \
	if [ $$MISS -gt 0 ]; then \
		echo "$(C_YELLOW)==> Liczba brakujących kluczowych narzędzi: $$MISS$(C_RESET)"; \
	else \
		echo "$(C_GREEN)==> Wszystkie wymagane narzędzia są skonfigurowane.$(C_RESET)"; \
	fi

## syntax: Szybka kontrola poprawności semantycznej i składniowej (gnatc)
syntax:
	$(call print_banner,make syntax)
	$(call check_gpr)
	@echo "$(C_BLUE)$(MSG_SYN_START)$(C_RESET)"
	@alr exec gprbuild -- -c -gnatc -P $(GPR_FILE)
	@echo "$(C_GREEN)==> Składnia i semantyka jednostek Ada są poprawne.$(C_RESET)"

## format: Automatyczne formatowanie kodu w src/ (gnatpp, 3 spacje, UTF-8)
format:
	$(call print_banner,make format)
	$(call check_gpr)
	@echo "$(C_BLUE)$(MSG_FMT_START)$(C_RESET)"
	@FILES=$$(find src -type f \( -name "*.ads" -o -name "*.adb" \) 2>/dev/null); \
	if [ -n "$$FILES" ]; then \
		alr exec gnatpp -- -P $(GPR_FILE) -rf -W8 $$FILES; \
	fi
	@find src -type f -name "*.npp" -delete 2>/dev/null || true
	@echo "$(C_GREEN)==> Formatowanie kodu źródłowego zakończone pomyślnie.$(C_RESET)"

## format-check: Weryfikacja formatowania stylu kodu w trybie Read-Only
format-check:
	$(call print_banner,make format-check)
	$(call check_gpr)
	@echo "$(C_BLUE)$(MSG_FMT_CHK_START)$(C_RESET)"
	@alr exec gprbuild -- -c -gnatc -gnaty -P $(GPR_FILE)
	@echo "$(C_GREEN)==> Styl kodu źródłowego spełnia standardy projektu.$(C_RESET)"

## check: Szybki przegląd jakości kodu w trybie bezpiecznym (doctor -> syntax -> format-check)
check:
	$(call print_banner,make check)
	@$(MAKE) --no-print-directory doctor
	@$(MAKE) --no-print-directory syntax
	@$(MAKE) --no-print-directory format-check

## metrics: Analiza metryk kodu i złożoności McCabe'a (gnatmetric) (Alias: mt)
metrics mt:
	$(call print_banner,make metrics)
	$(call check_gpr)
	@echo "$(C_BLUE)$(MSG_METRICS_START)$(C_RESET)"
	@mkdir -p $(REPORTS_DIR)
	@alr exec gnatmetric -- -P $(GPR_FILE) --no-subprojects
	@if [ -f "obj/debug/$(PROJECT_NAME)_metrics.txt" ]; then \
		cp -f "obj/debug/$(PROJECT_NAME)_metrics.txt" "$(REPORTS_DIR)/$(PROJECT_NAME)_metrics.txt"; \
	elif [ -f "$(PROJECT_NAME)_metrics.txt" ]; then \
		mv -f "$(PROJECT_NAME)_metrics.txt" "$(REPORTS_DIR)/$(PROJECT_NAME)_metrics.txt"; \
	fi
	@cp -f obj/debug/metrix.xml "$(REPORTS_DIR)/metrix.xml" 2>/dev/null || true
	@echo "$(C_GREEN)==> Raport zapisany w $(REPORTS_DIR)/$(PROJECT_NAME)_metrics.txt$(C_RESET)"

## stats-ada: Statystyki linii kodu i konstrukcji języka Ada w src/
stats-ada:
	@SDIR="$(AMU_SCRIPTS_DIR)"; [ -d "$$SDIR" ] || SDIR="$(CURDIR)/pl/amu/scripts"; \
	python3 "$$SDIR/project-stats.py"

## stats-data: Statystyki zasobów i plików w katalogu data/
stats-data:
	@SDIR="$(AMU_SCRIPTS_DIR)"; [ -d "$$SDIR" ] || SDIR="$(CURDIR)/pl/amu/scripts"; \
	python3 "$$SDIR/data-stats.py"

## stats: Łączne statystyki kodu źródłowego Ada oraz zasobów data/
stats:
	$(call print_banner,make stats)
	@$(MAKE) --no-print-directory stats-ada
	@$(MAKE) --no-print-directory stats-data

## todos: Wypisuje wszystkie znaczniki TODO i FIXME w src/ i tests/
todos:
	$(call print_banner,make todos)
	@echo "$(C_BLUE)==> Przegląd znaczników TODO i FIXME...$(C_RESET)"
	@grep -rn -E "TODO|FIXME" src tests 2>/dev/null || echo "$(C_GREEN)Brak znaczników TODO/FIXME.$(C_RESET)"

## bump: Podbija numer wersji projektu (VERSION + alire.toml + .cz.toml) o LEVEL=patch|minor|major
bump:
	$(call print_banner,make bump)
	@case "$(LEVEL)" in patch|minor|major) : ;; *) \
		echo "$(C_RED)Błąd: Użycie: make bump LEVEL=patch|minor|major$(C_RESET)"; exit 1 ;; esac; \
	V=$$(cut -d"+" -f1 < VERSION 2>/dev/null || echo "0.1.0"); \
	MAJ=$$(echo "$$V" | cut -d. -f1); MIN=$$(echo "$$V" | cut -d. -f2); PAT=$$(echo "$$V" | cut -d. -f3); \
	case "$(LEVEL)" in \
		patch) PAT=$$((PAT + 1)) ;; \
		minor) MIN=$$((MIN + 1)); PAT=0 ;; \
		major) MAJ=$$((MAJ + 1)); MIN=0; PAT=0 ;; \
	esac; \
	NV="$$MAJ.$$MIN.$$PAT"; echo "$$NV" > VERSION; \
	if [ -f alire.toml ]; then \
		sed -i.bak -e 's/^version = .*/version = "'$$NV'"/' alire.toml && rm -f alire.toml.bak; \
	fi; \
	if [ -f .cz.toml ]; then \
		sed -i.bak -e 's/^version = .*/version = "'$$NV'"/' .cz.toml && rm -f .cz.toml.bak; \
	fi; \
	echo "$(C_GREEN)==> Numer wersji podbity: $$V -> $$NV$(C_RESET)"; \
	echo "$(C_YELLOW)Następny krok: git commit -am 'release: Wersja $$NV' && git tag v$$NV$(C_RESET)"

.PHONY: doctor syntax format format-check check metrics mt stats-ada stats-data stats todos bump
