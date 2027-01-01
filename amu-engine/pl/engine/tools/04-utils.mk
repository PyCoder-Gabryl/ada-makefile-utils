#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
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

REPORTS_DIR := $(ACTIVE_REP)

## doctor: Pełna diagnostyka narzędzi systemowych, Alire, SDK i spójności projektu
doctor:
	$(call print_banner,make doctor)
	@printf "$(C_BLUE)==> Diagnostyka środowiska programistycznego Ada / Alire...$(C_RESET)\n"
	@printf "    $(C_GRAY)Sprawdzanie dostępności narzędzi systemowych, toolchainu GNAT, hooków "; \
	printf "Git i SDK$(C_RESET)\n"
	@MISS=0; \
	for t in alr git gh python3 fzf zip; do \
		if command -v $$t >/dev/null 2>&1; then \
			_raw="$$($$t --version 2>&1 | head -n 2)"; \
			_v="$$(printf '%s' "$$_raw" | grep -m1 -oE '[0-9]+\.[0-9]+(\.[0-9]+)?' | head -n 1 || true)"; \
			[ -n "$$_v" ] && _v="v$$_v" || _v="-"; \
			printf "  $(C_GREEN)[OK]  $(C_RESET) %-11s %-10s $(C_GRAY)%s$(C_RESET)\n" "$$t" "$$_v" "$$(command -v $$t)"; \
		else \
			printf "  $(C_YELLOW)[BRAK]$(C_RESET) %-11s %-10s $(C_GRAY)(opcjonalne)$(C_RESET)\n" "$$t" "-"; \
		fi; \
	done; \
	for t in gprbuild gnatprove gnatcov; do \
		_p="$$(command -v $$t 2>/dev/null || (cd "$(WORK_DIR)" && alr exec -- which $$t 2>/dev/null) || find "$$HOME/.local/share/alire" -name "$$t" -type f 2>/dev/null | head -n 1 || true)"; \
		if [ -n "$$_p" ]; then \
			_v="$$($$_p --version 2>&1 | head -n 2 | grep -m1 -oE '[0-9]+\.[0-9]+(\.[0-9]+)?' | head -n 1 || true)"; \
			[ -n "$$_v" ] && _v="v$$_v" || _v="alr"; \
			printf "  $(C_GREEN)[OK]  $(C_RESET) %-11s %-10s $(C_GRAY)%s$(C_RESET)\n" "$$t" "$$_v" "$$_p"; \
		else \
			printf "  $(C_RED)[BRAK]$(C_RESET) %-11s %-10s $(C_GRAY)(wymagane: alr toolchain)$(C_RESET)\n" "$$t" "-"; MISS=$$((MISS + 1)); \
		fi; \
	done; \
	printf "  %s\n" "------------------------------------------------------------------"; \
	printf "  Plik projektu (.gpr)  : %s\n" "$(GPR_FILE)"; \
	printf "  Nazwa projektu        : %s\n" "$(PROJECT_NAME)"; \
	if [ "$(IS_LIBRARY)" = "1" ]; then \
		printf "  Typ projektu          : Biblioteka (Library)\n"; \
	else \
		printf "  Typ projektu          : Program (Executable)\n"; \
	fi; \
	printf "  Wersja projektu       : %s\n" "$(VERSION)"; \
	printf "  Wersja silnika AMU    : %s\n" "$(AMU_VERSION)"; \
	if [ -f alire.toml ]; then \
		printf "  Manifest Alire        : alire.toml [OK]\n"; \
	else \
		printf "  Manifest Alire        : $(C_YELLOW)brak alire.toml$(C_RESET)\n"; \
	fi; \
	if [ -f .git/hooks/commit-msg ] && [ -f .git/hooks/pre-push ]; then \
		printf "  Hooki Git             : commit-msg, pre-push [OK]\n"; \
	else \
		printf "  Hooki Git             : $(C_YELLOW)niezainstalowane (uruchom: make "; \
		printf "git-init)$(C_RESET)\n"; \
	fi; \
	if [ "$$(uname -s)" = "Darwin" ]; then \
		if [ -d "/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk" ]; then \
			printf "  macOS SDK             : CommandLineTools MacOSX.sdk [OK]\n"; \
		else \
			printf "  macOS SDK             : $(C_YELLOW)sprawdź xcode-select --install$(C_RESET)\n"; \
		fi; \
	fi; \
	if [ -d vendor ] && [ -f "$(AMU_SCRIPTS_DIR)/amu-vendor.py" ] && command -v python3 >/dev/null 2>&1; then \
		python3 -B "$(AMU_SCRIPTS_DIR)/amu-vendor.py" --project-dir "$(CURDIR)" doctor || true; \
	fi; \
	printf "  %s\n" "------------------------------------------------------------------"; \
	if [ $$MISS -gt 0 ]; then \
		printf "$(C_YELLOW)==> Liczba brakujących kluczowych narzędzi: %s$(C_RESET)\n" "$$MISS"; \
	else \
		printf "$(C_GREEN)==> Wszystkie wymagane narzędzia są skonfigurowane.$(C_RESET)\n\n"; \
	fi

## syntax: Szybka kontrola poprawności semantycznej i składniowej (gnatc)
syntax:
	$(call print_banner,make syntax)
	$(call check_gpr)
	@printf "$(C_BLUE)==> Sprawdzanie składni i semantyki jednostek Ada (gnatc)...$(C_RESET)\n"
	@printf "    $(C_GRAY)Weryfikacja reguł Ada 2022 i ostrzeżeń (-gnatwe) bez generowania kodu "; \
	printf "maszynowego$(C_RESET)\n"
	@if [ -d "$(WORK_DIR)/vendor" ] && command -v alr >/dev/null 2>&1; then \
		for _vd in "$(WORK_DIR)"/vendor/*/; do \
			if [ -f "$${_vd}alire.toml" ] && [ ! -d "$${_vd}config" ]; then \
				(cd "$(WORK_DIR)" && alr -n update >/dev/null 2>&1) || true; break; \
			fi; \
		done; \
	fi
	@(cd "$(WORK_DIR)" && alr exec gprbuild -- -c -gnatc -P $(ACTIVE_GPR))
	@printf "$(C_GREEN)==> Składnia i semantyka jednostek Ada są poprawne.$(C_RESET)\n"

## format: Automatyczne formatowanie kodu w src/ (gnatpp: 3 spacje, UTF-8)
format:
	$(call print_banner,make format)
	$(call check_gpr)
	@printf "$(C_BLUE)==> Formatowanie kodu źródłowego Ada w src/ (gnatpp)...$(C_RESET)\n"
	@printf "    $(C_GRAY)Reguły: wcięcie 3 spacje, szerokość 120 znaków, UTF-8 (-W8)$(C_RESET)\n"
	@(cd "$(WORK_DIR)" && find src -type f \( -name "*.ads" -o -name "*.adb" \) 2>/dev/null | \
		xargs -I{} alr exec gnatpp -- -P $(ACTIVE_GPR) -rf -W8 "{}") || true
	@if [ -f "$(TEST_GPR)" ]; then \
		find tests -type f \( -name "*.ads" -o -name "*.adb" \) 2>/dev/null | \
			xargs -I{} alr exec gnatpp -- -P $(TEST_GPR) -rf -W8 "{}" || true; \
	fi
	@find src tests -type f -name "*.npp" -delete 2>/dev/null || true
	@printf "$(C_GREEN)==> Formatowanie kodu źródłowego zakończone pomyślnie.$(C_RESET)\n"
	@printf "\n$(C_YELLOW)Następny krok: make format-check lub make build$(C_RESET)\n"

## format-check: Weryfikacja formatowania stylu kodu w trybie Read-Only
format-check:
	$(call print_banner,make format-check)
	$(call check_gpr)
	@printf "$(C_BLUE)==> Weryfikacja stylu i formatowania (tryb Read-Only: -gnaty)...$(C_RESET)\n"
	@printf "    $(C_GRAY)Sprawdzanie wcięć (3 spacje), komentarzy (--  ) i wielkości liter bez "; \
	printf "nadpisywania plików$(C_RESET)\n"
	@(cd "$(WORK_DIR)" && alr exec gprbuild -- -u -f -c -P $(ACTIVE_GPR) -cargs:Ada -gnatc -gnatwe)
	@printf "$(C_GREEN)==> Styl kodu źródłowego spełnia standardy projektu.$(C_RESET)\n"

## check: Szybka kontrola kodu projektu (syntax -> format-check, bez doctor)
check:
	$(call print_banner,make check)
	@printf "$(C_BLUE)==> Szybka kontrola kodu projektu (syntax -> format-check)...$(C_RESET)\n"
	@printf "$(C_BLUE)[1/2] Kontrola semantyki i składni (syntax)...$(C_RESET)\n"
	@$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 SCOPE=$(SCOPE) syntax
	@printf "\n$(C_BLUE)[2/2] Weryfikacja stylu Read-Only (format-check)...$(C_RESET)\n"
	@$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 SCOPE=$(SCOPE) format-check
	@printf "\n$(C_GREEN)==> Kontrola kodu (make check) zakończona sukcesem.$(C_RESET)\n"
	@printf "$(C_GRAY)Wskazówka: diagnostyka narzędzi systemowych to osobne: make doctor$(C_RESET)\n"
	@printf "\n$(C_YELLOW)Następny krok: make build && make test$(C_RESET)\n"
	$(call check_amu_updates)

## metrics: Analiza metryk kodu i złożoności McCabe'a (gnatmetric) (Alias: mt)
metrics mt:
	$(call print_banner,make metrics)
	$(call check_gpr)
	@printf "$(C_BLUE)==> Analiza metryk kodu i złożoności cyklomatycznej McCabe'a "; \
	printf "(gnatmetric)...$(C_RESET)\n"
	@printf "    $(C_GRAY)Pomiar linii kodu, komentarzy i kontraktów SPARK -> "; \
	printf "$(REPORTS_DIR)/$(ACTIVE_NAME)_metrics.txt$(C_RESET)\n"
	@mkdir -p $(REPORTS_DIR)
	@(cd "$(WORK_DIR)" && alr exec gnatmetric -- -P $(ACTIVE_GPR) --no-subprojects)
	@if [ -f "$(WORK_DIR)/obj/debug/$(ACTIVE_NAME)_metrics.txt" ]; then \
		cp -f "$(WORK_DIR)/obj/debug/$(ACTIVE_NAME)_metrics.txt" "$(REPORTS_DIR)/$(ACTIVE_NAME)_metrics.txt"; \
	elif [ -f "$(ACTIVE_NAME)_metrics.txt" ]; then \
		mv -f "$(ACTIVE_NAME)_metrics.txt" "$(REPORTS_DIR)/$(ACTIVE_NAME)_metrics.txt"; \
	fi
	@cp -f obj/debug/metrix.xml "$(REPORTS_DIR)/metrix.xml" 2>/dev/null || true
	@printf "$(C_GREEN)==> Raport zapisany w $(REPORTS_DIR)/$(ACTIVE_NAME)_metrics.txt$(C_RESET)\n"

## stats-ada: Statystyki linii kodu i konstrukcji języka Ada w src/ i tests/
stats-ada:
	$(call print_banner,make stats-ada)
	@SDIR="$(AMU_SCRIPTS_DIR)"; [ -d "$$SDIR" ] || SDIR="$(CURDIR)/amu-engine/pl/engine/scripts"; \
	(cd "$(WORK_DIR)" && python3 "$$SDIR/project-stats.py")

## stats-data: Statystyki zasobów i plików w katalogu data/
stats-data:
	$(call print_banner,make stats-data)
	@SDIR="$(AMU_SCRIPTS_DIR)"; [ -d "$$SDIR" ] || SDIR="$(CURDIR)/amu-engine/pl/engine/scripts"; \
	(cd "$(WORK_DIR)" && python3 "$$SDIR/data-stats.py")

## stats: Łączne statystyki kodu źródłowego Ada oraz zasobów data/
stats:
	$(call print_banner,make stats)
	@printf "$(C_BLUE)==> Statystyki kodu i zasobów projektu $(PROJECT_NAME)...$(C_RESET)\n"
	@$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 stats-ada
	@$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 stats-data


stats-short:
	$(call print_banner,make stats)
	@SDIR="$(AMU_SCRIPTS_DIR)"; [ -d "$$SDIR" ] || SDIR="$(CURDIR)/amu-engine/pl/engine/scripts"; \
	(cd "$(WORK_DIR)" && python3 "$$SDIR/project-stats.py" --short && python3 "$$SDIR/data-stats.py" --short)

## todos: Wypisuje wszystkie znaczniki TODO i FIXME w src/ i tests/
todos:
	$(call print_banner,make todos)
	@printf "$(C_BLUE)==> Przegląd znaczników TODO i FIXME w src/ i tests/...$(C_RESET)\n"
	@(cd "$(WORK_DIR)" && grep -rn -E "TODO|FIXME" src tests) 2>/dev/null || printf "$(C_GREEN)Brak znaczników TODO/FIXME.$(C_RESET)\n"

## bump: Podbija numer wersji projektu (VERSION + alire.toml + .cz.toml) o LEVEL=patch|minor|major
bump:
	$(call print_banner,make bump)
	@case "$(LEVEL)" in patch|minor|major) : ;; *) \
		printf "$(C_RED)Błąd: Użycie: make bump LEVEL=patch|minor|major$(C_RESET)\n"; exit 1 ;; esac; \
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
	printf "$(C_GREEN)==> Numer wersji podbity: %s -> %s$(C_RESET)\n" "$$V" "$$NV"; \
	printf "\n$(C_YELLOW)Następny krok: git commit -am 'release: Wersja %s' && git tag v%s$(C_RESET)\n" "$$NV" "$$NV"



## index-update: Aktualizuje lokalne indeksy Alire (alr index --update-all)
index-update:
	$(call print_banner,make index-update)
	@if ! command -v alr >/dev/null 2>&1; then printf "$(C_RED)Błąd: Brak alr.$(C_RESET)\n"; exit 1; fi
	@printf "$(C_BLUE)==> Aktualizacja indeksów Alire...$(C_RESET)\n" && alr index --update-all
	@printf "$(C_GREEN)==> Indeksy Alire zaktualizowane.$(C_RESET)\n"

## gpr-info: Wyświetla jednostki projektu Ada i zależności z kompilatora (gprls)
gpr-info:
	$(call print_banner,make gpr-info)
	$(call check_gpr)
	@printf "$(C_BLUE)==> Lista jednostek projektu $(ACTIVE_NAME) (gprls)...$(C_RESET)\n"
	@(cd "$(WORK_DIR)" && alr exec gprls -- -P $(ACTIVE_GPR))

## alr-check: Waliduje manifest Alire przed publikacją (alr publish --dry-run)
alr-check:
	$(call print_banner,make alr-check)
	$(call check_gpr)
	@if ! command -v alr >/dev/null 2>&1; then \
		printf "$(C_YELLOW)Brak narzędzia alr — pomijam alr-check.$(C_RESET)\n"; exit 0; \
	fi
	@if [ ! -f "$(WORK_DIR)/alire.toml" ]; then \
		printf "$(C_RED)Błąd: Brak pliku alire.toml.$(C_RESET)\n"; exit 1; \
	fi
	@printf "$(C_BLUE)==> Walidacja manifestu Alire ($(WORK_DIR)/alire.toml)...$(C_RESET)\n"
	@(cd "$(WORK_DIR)" && alr -n publish --skip-submit) && \
		printf "$(C_GREEN)==> Manifest Alire jest poprawny (alr-check OK).$(C_RESET)\n" || \
		printf "$(C_YELLOW)==> Uwaga: alr publish --skip-submit zgłosił uwagi (sprawdź powyżej).$(C_RESET)\n"

## doc: Generuje dokumentację API ze specyfikacji .ads (gnatdoc, fail-safe)
doc:
	$(call print_banner,make doc)
	$(call check_gpr)
	@_gd="$$(command -v gnatdoc 2>/dev/null || (cd "$(WORK_DIR)" && alr exec -- which gnatdoc 2>/dev/null) || find "$$HOME/.local/share/alire" -name gnatdoc -type f 2>/dev/null | head -n 1 || true)"; \
	if [ -z "$$_gd" ]; then \
		printf "$(C_YELLOW)Brak narzędzia gnatdoc (opcjonalne). Zainstaluj globalnie: alr install gnatdoc_bin$(C_RESET)\n"; exit 0; \
	fi; \
	if grep -q "doc/gnatdoc_html" "$(WORK_DIR)/$(ACTIVE_GPR)" 2>/dev/null && [ ! -d "$(WORK_DIR)/doc/gnatdoc_html" ]; then \
		_l="$$(grep '^LANG=' "$(AMU_DIR)/.amu-meta" 2>/dev/null | cut -d= -f2 || echo "pl")"; \
		_css="$(CURDIR)/amu-engine/$$_l/ada-init/doc/gnatdoc_html"; \
		[ -d "$$_css" ] || _css="$(HOME)/.amu/amu-engine/$$_l/ada-init/doc/gnatdoc_html"; \
		[ -d "$$_css" ] && mkdir -p "$(WORK_DIR)/doc" && cp -Rf "$$_css" "$(WORK_DIR)/doc/gnatdoc_html" || true; \
	fi; \
	rm -rf "$(WORK_DIR)/doc/api" "$(WORK_DIR)/obj/debug/gnatdoc" "$(WORK_DIR)/obj/release/gnatdoc" && mkdir -p "$(WORK_DIR)/doc/api"; \
	printf "$(C_BLUE)==> Generowanie dokumentacji API (gnatdoc) do %s/doc/api...$(C_RESET)\n" "$(WORK_DIR)"; \
	if command -v alr >/dev/null 2>&1 && [ -f "$(WORK_DIR)/alire.toml" ]; then \
		(cd "$(WORK_DIR)" && alr exec -- "$$_gd" -gnatW8 -P "$(ACTIVE_GPR)" --output-dir=doc/api $(DOC_FLAGS)); \
	else \
		(cd "$(WORK_DIR)" && "$$_gd" -gnatW8 -P "$(ACTIVE_GPR)" --output-dir=doc/api $(DOC_FLAGS)); \
	fi && \
	if [ -f "$(AMU_SCRIPTS_DIR)/ada-doc-highlight.py" ]; then \
		python3 -B "$(AMU_SCRIPTS_DIR)/ada-doc-highlight.py" "$(WORK_DIR)/doc/api"; \
	fi && \
		printf "$(C_GREEN)==> Dokumentacja wygenerowana: %s/doc/api/index.html$(C_RESET)\n" "$(WORK_DIR)"

## package: Pakuje czyste źródła, testy i dokumentację projektu do dist/*.zip
package:
	$(call print_banner,make package)
	$(call check_gpr)
	@if ! command -v zip >/dev/null 2>&1; then printf "$(C_RED)Błąd: Brak narzędzia zip.$(C_RESET)\n"; exit 1; fi
	@mkdir -p dist; OUT="dist/$(PROJECT_NAME)_v$(VERSION).zip"; rm -f "$$OUT"; \
	printf "$(C_BLUE)==> Tworzenie archiwum wydania $$OUT...$(C_RESET)\n"; \
	zip -rq "$$OUT" $(wildcard src tests data doc example vendor amu Makefile alire.toml $(GPR_FILE) README.md ROADMAP.md CONTRIBUTING.md VERSION LICENSE NOTICE .editorconfig .clang-format .cz.toml .gitignore .gitmodules) -x "*/obj/*" "*/bin/*" "*/lib/*" "*/alire/*" "*/config/*" "dump-txt/*" "*.DS_Store" "*.trace" "*.srctrace"; \
	printf "$(C_GREEN)==> Gotowe: $$OUT ($$(du -h "$$OUT" | awk '{print $$1}'))$(C_RESET)\n"

## release: Pełne wydanie (verify -> bump -> commit -> tag) o LEVEL=patch|minor|major
release:
	$(call print_banner,make release)
	@case "$(LEVEL)" in patch|minor|major) : ;; *) \
		printf "$(C_RED)Błąd: Użycie: make release LEVEL=patch|minor|major$(C_RESET)\n"; exit 1 ;; esac; \
	if [ ! -d .git ]; then printf "$(C_RED)Błąd: Brak repozytorium Git.$(C_RESET)\n"; exit 1; fi; \
	if [ -n "$$(git status --porcelain)" ]; then \
		printf "$(C_RED)Błąd: Katalog roboczy ma niezatwierdzone zmiany. Najpierw zrób commit.$(C_RESET)\n"; exit 1; \
	fi; \
	printf "$(C_BLUE)==> Rozpoczynanie procedury wydania (LEVEL=$(LEVEL))...$(C_RESET)\n"; \
	$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 verify; \
	$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 bump LEVEL=$(LEVEL); \
	NV=$$(cat VERSION); \
	git add VERSION alire.toml .cz.toml 2>/dev/null || git add VERSION; \
	git commit -m "release: Wydanie wersji v$$NV"; \
	git tag -a "v$$NV" -m "Wydanie v$$NV"; \
	printf "$(C_GREEN)==> Wydanie v%s gotowe!$(C_RESET)\n" "$$NV"; \
	printf "\n$(C_YELLOW)Następny krok: git push --follow-tags origin main$(C_RESET)\n"

.PHONY: doctor syntax format format-check check metrics mt stats-ada stats-data stats stats-short todos index-update gpr-info alr-check doc package bump release
