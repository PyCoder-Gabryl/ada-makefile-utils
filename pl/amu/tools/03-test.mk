#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Moduł weryfikacji jakości: testy AUnit, dowody formalne
#                    SPARK L1-L3, analiza pokrycia GNATcov i bramka verify.
#  -----------------------------------------------------------------------------
#  PATH:             pl/amu/tools/03-test.mk
#  CREATED:          2026-12-14
#  =============================================================================

# MSG
MSG_AUNIT_START   := ==> Kompilacja i uruchomienie testów AUnit...
MSG_AUNIT_OK      := ==> Testy jednostkowe AUnit zakończone sukcesem.
MSG_PROVE1_START  := ==> SPARK L1: Analiza przepływu danych (Data Flow)...
MSG_PROVE2_START  := ==> SPARK L2: Dowód braku błędów wykonania (AoRTE)...
MSG_PROVE3_START  := ==> SPARK L3: Weryfikacja kontraktów Pre/Post...
MSG_COV_START     := ==> Analiza pokrycia kodu GNATcov (uprząż testów AUnit)...
# MSG END

REPORTS_DIR := $(DUMP_DIR)/reports

## test-aunit: Kompiluje i uruchamia niezależną uprząż testów AUnit (tests/tests.gpr)
test-aunit:
	$(call print_banner,make test-aunit)
	@if [ ! -f "$(TEST_GPR)" ]; then \
		echo "$(C_RED)Błąd: Brak pliku $(TEST_GPR) - utwórz uprząż testową.$(C_RESET)"; exit 1; \
	fi
	@echo "$(C_BLUE)$(MSG_AUNIT_START)$(C_RESET)"
	@mkdir -p $(REPORTS_DIR)
	@alr exec gprbuild -- -p -P $(TEST_GPR) -j0
	@$(TEST_RUNNER) | tee $(REPORTS_DIR)/aunit.txt
	@echo "$(C_GREEN)$(MSG_AUNIT_OK)$(C_RESET)"

## test: Uruchamia testy skonfigurowane w manifeście Alire (alr test)
test:
	$(call print_banner,make test)
	@alr test

## prove-l1: SPARK Poziom 1 — analiza przepływu danych (Data Flow)
prove-l1:
	$(call print_banner,make prove-l1)
	$(call check_gpr)
	@echo "$(C_BLUE)$(MSG_PROVE1_START)$(C_RESET)"
	@mkdir -p $(REPORTS_DIR)
	@alr exec gnatprove -- -P $(GPR_FILE) --no-subprojects --level=1 -j0 \
		-XSPARK_MODE=On --timeout=$(PROVE_TIMEOUT) | tee $(REPORTS_DIR)/spark_l1.txt
	@echo "$(C_GREEN)==> SPARK L1: Analiza przepływu danych poprawna.$(C_RESET)"

## prove-l2: SPARK Poziom 2 — dowód braku błędów wykonania (AoRTE, Alias: prove)
prove-l2 prove:
	$(call print_banner,make prove-l2)
	$(call check_gpr)
	@echo "$(C_BLUE)$(MSG_PROVE2_START)$(C_RESET)"
	@mkdir -p $(REPORTS_DIR)
	@alr exec gnatprove -- -P $(GPR_FILE) --no-subprojects --level=2 -j0 \
		-XSPARK_MODE=On --timeout=$(PROVE_TIMEOUT) | tee $(REPORTS_DIR)/spark_l2.txt
	@echo "$(C_GREEN)==> SPARK L2: Brak błędów wykonania udowodniony matematycznie.$(C_RESET)"

## prove-l3: SPARK Poziom 3 — weryfikacja kontraktów funkcyjnych Pre/Post
prove-l3:
	$(call print_banner,make prove-l3)
	$(call check_gpr)
	@echo "$(C_BLUE)$(MSG_PROVE3_START)$(C_RESET)"
	@mkdir -p $(REPORTS_DIR)
	@alr exec gnatprove -- -P $(GPR_FILE) --no-subprojects --level=3 -j0 \
		-XSPARK_MODE=On --timeout=$(PROVE_TIMEOUT) | tee $(REPORTS_DIR)/spark_l3.txt
	@echo "$(C_GREEN)==> SPARK L3: Kontrakty funkcyjne udowodnione pomyślnie.$(C_RESET)"

## test-all: Szybka automatyczna weryfikacja (test-aunit -> prove-l1)
test-all:
	$(call print_banner,make test-all)
	@$(MAKE) --no-print-directory test-aunit
	@$(MAKE) --no-print-directory prove-l1

## verify: Rygorystyczna bramka jakości przed scaleniem na main (syntax -> build -> build-release -> aunit -> prove-l2)
verify:
	$(call print_banner,make verify)
	@echo "$(C_BLUE)==> [1/5] Kontrola semantyki i reguł stylu...$(C_RESET)"
	@$(MAKE) --no-print-directory syntax
	@echo "$(C_BLUE)==> [2/5] Czysta kompilacja deweloperska...$(C_RESET)"
	@$(MAKE) --no-print-directory rebuild
	@echo "$(C_BLUE)==> [3/5] Kompilacja produkcyjna (-gnatwe jako błędy)...$(C_RESET)"
	@$(MAKE) --no-print-directory build-release
	@echo "$(C_BLUE)==> [4/5] Uruchomienie testów AUnit...$(C_RESET)"
	@$(MAKE) --no-print-directory test-aunit
	@echo "$(C_BLUE)==> [5/5] Dowód matematyczny SPARK AoRTE (L2)...$(C_RESET)"
	@$(MAKE) --no-print-directory prove-l2
	@echo "$(C_GREEN)======================================================================$(C_RESET)"
	@echo "$(C_GREEN)==> BRAMKA JAKOŚCI ZALICZONA: Kod spełnia wymogi dla gałęzi main.$(C_RESET)"
	@echo "$(C_GREEN)======================================================================$(C_RESET)"

## coverage: Analiza pokrycia kodu testami jednostkowymi AUnit (GNATcov)
coverage cov: clean
	$(call print_banner,make coverage)
	$(call check_gpr)
	@echo "$(C_BLUE)$(MSG_COV_START)$(C_RESET)"
	@mkdir -p $(REPORTS_DIR)/coverage $(COV_RTS_DIR)
	@alr exec -- gnatcov setup --prefix=$(COV_RTS_DIR)
	@alr exec -- sh -c '\
		GPR_PROJECT_PATH="$(COV_RTS_DIR)/share/gpr:$$GPR_PROJECT_PATH" \
		gnatcov instrument -P $(GPR_FILE) --no-subprojects \
		--level=$(COV_LEVEL) --dump-trigger=atexit \
		--projects=$(PROJECT_NAME)'
	@alr exec -- sh -c '\
		GPR_PROJECT_PATH="$(COV_RTS_DIR)/share/gpr:$$GPR_PROJECT_PATH" \
		gprbuild -P $(TEST_GPR) -j0 --src-subdirs=gnatcov-instr \
		--implicit-with=gnatcov_rts.gpr -cargs:Ada -gnatwn -gnatyN'
	@alr exec -- sh -c 'GNATCOV_TRACE_FILE="$(CURDIR)/$(PROJECT_NAME).srctrace" $(TEST_RUNNER)'
	@alr exec -- sh -c '\
		GPR_PROJECT_PATH="$(COV_RTS_DIR)/share/gpr:$$GPR_PROJECT_PATH" \
		gnatcov coverage -P $(GPR_FILE) --no-subprojects \
		--level=$(COV_LEVEL) --annotate=xcov \
		--output-dir=$(REPORTS_DIR)/coverage "$(CURDIR)/$(PROJECT_NAME).srctrace"'
	@echo "$(C_GREEN)==> Raport wygenerowany w $(REPORTS_DIR)/coverage/$(C_RESET)"
	@$(MAKE) --no-print-directory coverage-summary

## coverage-app: Analiza pokrycia przez uruchomienie manualne aplikacji
coverage-app: clean
	$(call print_banner,make coverage-app)
	$(call check_gpr)
	@mkdir -p $(REPORTS_DIR)/coverage $(COV_RTS_DIR)
	@alr exec -- gnatcov setup --prefix=$(COV_RTS_DIR)
	@alr exec -- sh -c '\
		GPR_PROJECT_PATH="$(COV_RTS_DIR)/share/gpr:$$GPR_PROJECT_PATH" \
		gnatcov instrument -P $(GPR_FILE) --no-subprojects \
		--level=$(COV_LEVEL) --dump-trigger=atexit \
		--projects=$(PROJECT_NAME)'
	@alr exec -- sh -c '\
		GPR_PROJECT_PATH="$(COV_RTS_DIR)/share/gpr:$$GPR_PROJECT_PATH" \
		gprbuild -P $(GPR_FILE) -j0 --src-subdirs=gnatcov-instr \
		--implicit-with=gnatcov_rts.gpr -cargs:Ada -gnatwn -gnatyN'
	@echo "$(C_YELLOW)Instrukcja: Przetestuj działanie aplikacji w terminalu i zamknij ją czysto.$(C_RESET)"
	@alr exec -- sh -c 'GNATCOV_TRACE_FILE="$(CURDIR)/$(PROJECT_NAME).srctrace" ./bin/$(EXE_NAME)'
	@alr exec -- sh -c '\
		GPR_PROJECT_PATH="$(COV_RTS_DIR)/share/gpr:$$GPR_PROJECT_PATH" \
		gnatcov coverage -P $(GPR_FILE) --no-subprojects \
		--level=$(COV_LEVEL) --annotate=xcov \
		--output-dir=$(REPORTS_DIR)/coverage "$(CURDIR)/$(PROJECT_NAME).srctrace"'
	@$(MAKE) --no-print-directory coverage-summary

## coverage-summary: Tabela procentowego pokrycia kodu z plików .xcov
coverage-summary cov-sum:
	@COV_PATH="$(REPORTS_DIR)/coverage"; \
	if [ ! -d "$$COV_PATH" ]; then \
		echo "$(C_RED)Brak raportów w $$COV_PATH. Wykonaj: make coverage$(C_RESET)"; exit 1; \
	fi; \
	echo ""; \
	echo "$(C_BLUE)======================================================================$(C_RESET)"; \
	echo "$(C_BLUE)              PODSUMOWANIE POKRYCIA KODU (GNATcov)                    $(C_RESET)"; \
	echo "$(C_BLUE)======================================================================$(C_RESET)"; \
	printf "  %-36s %8s %8s %10s\n" "PLIK ŹRÓDŁOWY" "POKRYTE" "BRAK" "POKRYCIE"; \
	echo "  ------------------------------------------------------------------"; \
	for f in $$COV_PATH/*.xcov; do \
		[ -f "$$f" ] || continue; \
		base=$$(basename "$$f" .xcov); \
		cov=$$(awk '$$2 ~ /^\+:/ {c++} END {print c+0}' "$$f"); \
		uncov=$$(awk '$$2 ~ /^[-!]:/ {c++} END {print c+0}' "$$f"); \
		total=$$((cov + uncov)); \
		if [ $$total -gt 0 ]; then \
			pct=$$((cov * 100 / total)); \
			if [ $$pct -eq 100 ]; then col="$(C_GREEN)"; \
			elif [ $$pct -ge 50 ]; then col="$(C_YELLOW)"; \
			else col="$(C_RED)"; fi; \
			printf "  %-36s %8d %8d $${col}%9d%%$(C_RESET)\n" "$$base" "$$cov" "$$uncov" "$$pct"; \
		else \
			printf "  %-36s %8s %8s %10s\n" "$$base" "-" "-" "brak kodu"; \
		fi; \
	done; \
	echo "  ------------------------------------------------------------------"; \
	echo "$(C_YELLOW)Podgląd TUI: make show-coverage (lub make cov-view)$(C_RESET)"; echo ""

## show-coverage: Przeglądarka TUI raportów pokrycia (.xcov) w fzf
show-coverage cov-view:
	@COV_PATH="$(REPORTS_DIR)/coverage"; \
	if [ ! -d "$$COV_PATH" ]; then \
		echo "$(C_RED)Brak katalogu $$COV_PATH. Najpierw: make coverage$(C_RESET)"; exit 1; \
	fi; \
	if command -v fzf >/dev/null 2>&1; then \
		(cd "$$COV_PATH" && fzf --prompt="Plik raportu > " \
			--height=100% --reverse \
			--header="Strzałki: góra/dół | ESC: wyjście | (+) zielony, (-) czerwony" \
			--preview-window=right:70%:wrap \
			--preview 'awk '\''$$2 ~ /^\+:/ {print "\033[32m" $$0 "\033[0m"} \
				$$2 ~ /^[-!]:/ {print "\033[31;1m" $$0 "\033[0m"} \
				$$2 ~ /^\.:/ {print "\033[90m" $$0 "\033[0m"} \
				$$2 !~ /^[\+\-\!\.]/ {print $$0}'\'' {}' \
		) || true; \
		$(MAKE) --no-print-directory coverage-summary; \
	else \
		if [ "$$(uname -s)" = "Darwin" ]; then open "$$COV_PATH"; else xdg-open "$$COV_PATH"; fi; \
	fi

.PHONY: test-aunit test prove-l1 prove-l2 prove prove-l3 test-all verify \
        coverage cov coverage-app coverage-summary cov-sum show-coverage cov-view
