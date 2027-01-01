#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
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

REPORTS_DIR := $(ACTIVE_REP)

## test-aunit: Kompiluje i uruchamia niezależną uprząż testów AUnit (tests/tests.gpr)
test-aunit:
	$(call print_banner,make test-aunit)
	@if [ ! -f "$(WORK_DIR)/$(TEST_GPR)" ]; then \
		printf "$(C_RED)Błąd: Brak pliku $(TEST_GPR) — utwórz środowisko testowe AUnit.$(C_RESET)\n"; exit 1; \
	fi
	@printf "$(C_BLUE)==> Kompilacja i uruchomienie testów jednostkowych AUnit...$(C_RESET)\n"
	@printf "    $(C_GRAY)Środowisko testowe (AUnit) : $(TEST_GPR) -> raport w $(REPORTS_DIR)/aunit.txt$(C_RESET)\n"
	@mkdir -p $(REPORTS_DIR)
	@(cd "$(WORK_DIR)" && alr exec gprbuild -- -p -P $(TEST_GPR) -j0)
	@bash -o pipefail -c '(cd "$(WORK_DIR)" && $(TEST_RUNNER)) | tee $(REPORTS_DIR)/aunit.txt' || { \
		_rc=$$?; \
		if grep -q "erroneous memory access" "$(REPORTS_DIR)/aunit.txt" 2>/dev/null && \
		   grep -q "27\.0\.0" "$(WORK_DIR)/alire/alire.lock" "$(WORK_DIR)/alire.lock" 2>/dev/null; then \
			printf "$(C_YELLOW)[UWAGA AMU] Wykryto znany błąd aunit 27.0.0 (Tested_Line=0 -> CONSTRAINT_ERROR).$(C_RESET)\n"; \
			printf "$(C_YELLOW)Ustaw w alire.toml: aunit = \"<27.0.0\" (powrót do 26.x) i wykonaj: alr -n update$(C_RESET)\n"; \
		fi; \
		exit $$_rc; \
	}
	@printf "$(C_GREEN)==> Wszystkie testy jednostkowe AUnit zakończone sukcesem.$(C_RESET)\n"
	@printf "\n$(C_YELLOW)Następny krok: make prove-l1 (analiza przepływu danych SPARK)$(C_RESET)\n"

## test: Uruchamia testy jednostkowe AUnit (skrót dla make test-aunit)
test:
	$(call print_banner,make test)
	@printf "$(C_BLUE)==> Uruchamianie testów jednostkowych AUnit (test-aunit)...$(C_RESET)\n"
	@$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 SCOPE=$(SCOPE) test-aunit

## test-sanitized: Kompiluje i uruchamia testy AUnit z ASan + UBSan (BUILD_MODE=sanitized)
test-sanitized:
	$(call print_banner,make test-sanitized)
	@if [ ! -f "$(WORK_DIR)/$(TEST_GPR)" ]; then \
		printf "$(C_RED)Błąd: Brak pliku $(TEST_GPR).$(C_RESET)\n"; exit 1; \
	fi
	@if ! grep -q '"sanitized"' "$(WORK_DIR)/$(TEST_GPR)" 2>/dev/null; then \
		printf "$(C_YELLOW)UWAGA: $(TEST_GPR) nie definiuje jeszcze trybu 'sanitized'.$(C_RESET)\n"; exit 1; \
	fi
	@mkdir -p $(REPORTS_DIR)
	@printf "$(C_BLUE)==> Testy AUnit z sanitizerami (ASan + UBSan)...$(C_RESET)\n"
	@if ! (cd "$(WORK_DIR)" && alr exec gprbuild -- -p -P $(TEST_GPR) -j0 -XBUILD_MODE=sanitized); then \
		printf "$(C_YELLOW)Wskazówka: na macOS ARM64 część paczek FSF GNAT nie zawiera libasan/libubsan (działa na Linuksie/CI).$(C_RESET)\n"; \
		exit 1; \
	fi
	@bash -o pipefail -c '(cd "$(WORK_DIR)" && $(TEST_RUNNER)) | tee $(REPORTS_DIR)/aunit_sanitized.txt'
	@printf "$(C_GREEN)==> Testy AUnit (sanitized) zakończone sukcesem.$(C_RESET)\n"

## prove-l1: SPARK Poziom 1 — analiza przepływu danych (Data Flow)
prove-l1:
	$(call print_banner,make prove-l1)
	$(call check_gpr)
	@printf "$(C_BLUE)==> SPARK Poziom 1: Analiza przepływu danych (Data Flow)...$(C_RESET)\n"
	@printf "    $(C_GRAY)Weryfikacja: brak niezainicjalizowanych zmiennych, spójność "; \
	printf "Global/Depends -> $(REPORTS_DIR)/spark_l1.txt$(C_RESET)\n"
	@mkdir -p $(REPORTS_DIR)
	@bash -o pipefail -c '(cd "$(WORK_DIR)" && alr exec gnatprove -- -P $(ACTIVE_GPR) \
		--no-subprojects --level=1 -j0 -XSPARK_MODE=On \
		--timeout=$(PROVE_TIMEOUT)) | tee $(REPORTS_DIR)/spark_l1.txt'; \
	_rc=$$?; \
	if command -v python3 >/dev/null 2>&1 && [ -f "$(AMU_SCRIPTS_DIR)/amu-spark-summary.py" ]; then \
		python3 -B "$(AMU_SCRIPTS_DIR)/amu-spark-summary.py" --work-dir "$(WORK_DIR)" --level L1 --report "$(REPORTS_DIR)/spark_l1.txt" || true; \
	fi; \
	exit $$_rc
	@printf "$(C_GREEN)==> SPARK L1: Analiza przepływu danych zakończona pomyślnie.$(C_RESET)\n"
	@printf "\n$(C_YELLOW)Następny krok: make prove-l2 (dowód braku błędów wykonania "; \
	printf "AoRTE)$(C_RESET)\n"

## prove-l2: SPARK Poziom 2 — dowód braku błędów wykonania (AoRTE, Alias: prove)
prove-l2 prove:
	$(call print_banner,make prove-l2)
	$(call check_gpr)
	@printf "$(C_BLUE)==> SPARK Poziom 2: Dowód braku błędów wykonania (AoRTE)...$(C_RESET)\n"
	@printf "    $(C_GRAY)Weryfikacja: brak przepełnień buforów, dzielenia przez zero i naruszeń "; \
	printf "zakresów -> $(REPORTS_DIR)/spark_l2.txt$(C_RESET)\n"
	@mkdir -p $(REPORTS_DIR)
	@bash -o pipefail -c '(cd "$(WORK_DIR)" && alr exec gnatprove -- -P $(ACTIVE_GPR) \
		--no-subprojects --level=2 -j0 -XSPARK_MODE=On \
		--timeout=$(PROVE_TIMEOUT)) | tee $(REPORTS_DIR)/spark_l2.txt'; \
	_rc=$$?; \
	if command -v python3 >/dev/null 2>&1 && [ -f "$(AMU_SCRIPTS_DIR)/amu-spark-summary.py" ]; then \
		python3 -B "$(AMU_SCRIPTS_DIR)/amu-spark-summary.py" --work-dir "$(WORK_DIR)" --level L2 --report "$(REPORTS_DIR)/spark_l2.txt" || true; \
	fi; \
	exit $$_rc
	@printf "$(C_GREEN)==> SPARK L2: Brak błędów wykonania udowodniony matematycznie.$(C_RESET)\n"
	@printf "\n$(C_YELLOW)Następny krok: make prove-l3 (weryfikacja kontraktów Pre/Post) lub make "; \
	printf "verify$(C_RESET)\n"

## prove-l3: SPARK Poziom 3 — weryfikacja kontraktów funkcyjnych Pre/Post
prove-l3:
	$(call print_banner,make prove-l3)
	$(call check_gpr)
	@printf "$(C_BLUE)==> SPARK Poziom 3: Weryfikacja kontraktów funkcyjnych Pre/Post...$(C_RESET)\n"
	@printf "    $(C_GRAY)Weryfikacja: formalna zgodność implementacji ze specyfikacją Pre/Post "; \
	printf -- "-> $(REPORTS_DIR)/spark_l3.txt$(C_RESET)\n"
	@mkdir -p $(REPORTS_DIR)
	@bash -o pipefail -c '(cd "$(WORK_DIR)" && alr exec gnatprove -- -P $(ACTIVE_GPR) \
		--no-subprojects --level=3 -j0 -XSPARK_MODE=On \
		--timeout=$(PROVE_TIMEOUT)) | tee $(REPORTS_DIR)/spark_l3.txt'; \
	_rc=$$?; \
	if command -v python3 >/dev/null 2>&1 && [ -f "$(AMU_SCRIPTS_DIR)/amu-spark-summary.py" ]; then \
		python3 -B "$(AMU_SCRIPTS_DIR)/amu-spark-summary.py" --work-dir "$(WORK_DIR)" --level L3 --report "$(REPORTS_DIR)/spark_l3.txt" || true; \
	fi; \
	exit $$_rc
	@printf "$(C_GREEN)==> SPARK L3: Kontrakty funkcyjne udowodnione pomyślnie.$(C_RESET)\n"

## test-all: Zbiorcza szybka weryfikacja (test-aunit -> prove-l1)
test-all:
	$(call print_banner,make test-all)
	@printf "$(C_BLUE)==> Zbiorcza szybka weryfikacja (test-aunit -> prove-l1)...$(C_RESET)\n"
	@printf "$(C_BLUE)[1/2] Testy jednostkowe AUnit...$(C_RESET)\n"
	@$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 test-aunit
	@printf "$(C_BLUE)[2/2] Analiza przepływu danych SPARK L1...$(C_RESET)\n"
	@$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 prove-l1
	@printf "$(C_GREEN)==> Pakiet test-all zakończony pełnym sukcesem.$(C_RESET)\n"

## bench: Buduje (-O2) i uruchamia mikrobenchmarki Ada.Real_Time (bench/)
bench:
	$(call print_banner,make bench)
	$(call check_gpr)
	@if [ ! -f "$(WORK_DIR)/bench/bench.gpr" ]; then \
		LANG_V="$$(grep '^LANG=' "$(AMU_DIR)/.amu-meta" 2>/dev/null | cut -d= -f2 || echo "pl")"; \
		TROOT="$(HOME)/.amu/amu-engine/$$LANG_V/ada-init/bench"; \
		[ -d "$$TROOT" ] || TROOT="$(CURDIR)/amu-engine/$$LANG_V/ada-init/bench"; \
		if [ "$(INIT)" != "1" ]; then \
			if [ ! -t 0 ]; then \
				printf "$(C_YELLOW)Brak bench/bench.gpr — uruchom: make bench INIT=1$(C_RESET)\n"; exit 0; \
			fi; \
			printf "$(C_CYAN)Brak katalogu bench/ — utworzyć starter mikrobenchmarków (Ada.Real_Time)? [T/n]: $(C_RESET)"; \
			if ! read -r _ba; then printf "\nPrzerwano (Ctrl+D).\n"; exit 130; fi; \
			case "$$_ba" in ""|t|T|tak|Tak|y|Y|yes) : ;; *) exit 0 ;; esac; \
		fi; \
		[ -d "$$TROOT" ] || { printf "$(C_RED)Brak szablonów ada-init/bench.$(C_RESET)\n"; exit 1; }; \
		mkdir -p "$(WORK_DIR)/bench/src"; \
		GPR_ID="$$(grep -iE '^[[:space:]]*(library[[:space:]]+)?project[[:space:]]+' "$(WORK_DIR)/$(ACTIVE_GPR)" 2>/dev/null | awk '{for(i=1;i<=NF;i++) if(tolower($$i)=="project"){print $$(i+1); exit}}')"; \
		[ -n "$$GPR_ID" ] || GPR_ID="$(ACTIVE_NAME)"; \
		sed -e "s|@PROJECT@|$$GPR_ID|g" -e "s|@PROJECT_LOWER@|$(ACTIVE_NAME)|g" "$$TROOT/bench.gpr.tpl" > "$(WORK_DIR)/bench/bench.gpr"; \
		sed -e "s|@PROJECT@|$$GPR_ID|g" -e "s|@PROJECT_LOWER@|$(ACTIVE_NAME)|g" "$$TROOT/bench_runner.adb.tpl" > "$(WORK_DIR)/bench/src/bench_runner.adb"; \
		printf "$(C_GREEN)==> Utworzono starter mikrobenchmarków w $(WORK_DIR)/bench/.$(C_RESET)\n"; \
	fi
	@mkdir -p $(REPORTS_DIR)
	@printf "$(C_BLUE)==> Kompilacja (-O2) i uruchomienie benchmarków (bench/)...$(C_RESET)\n"
	@(cd "$(WORK_DIR)" && alr exec gprbuild -- -p -P bench/bench.gpr -j0)
	@bash -o pipefail -c '(cd "$(WORK_DIR)" && ./bench/bin/bench_runner) | tee $(REPORTS_DIR)/bench.txt'
	@printf "$(C_GREEN)==> Raport zapisany w $(REPORTS_DIR)/bench.txt$(C_RESET)\n"

## verify: Bramka jakości przed merge (syntax -> rebuild -> release -> aunit -> l2)
verify:
	$(call print_banner,make verify)
	@printf "$(C_BLUE)==> Rygorystyczna bramka jakości (5 etapów przed scaleniem na "; \
	printf "main)...$(C_RESET)\n"
	@printf "$(C_BLUE)[1/5] Kontrola semantyki i reguł stylu (syntax)...$(C_RESET)\n"
	@$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 syntax
	@printf "$(C_BLUE)[2/5] Czysta kompilacja deweloperska (rebuild)...$(C_RESET)\n"
	@$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 rebuild
	@printf "$(C_BLUE)[3/5] Kompilacja produkcyjna z -gnatwe (build-release)...$(C_RESET)\n"
	@$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 build-release
	@printf "$(C_BLUE)[4/5] Uruchomienie testów jednostkowych AUnit (test-aunit)...$(C_RESET)\n"
	@$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 test-aunit
	@printf "$(C_BLUE)[5/5] Dowód matematyczny SPARK AoRTE L2 (prove-l2)...$(C_RESET)\n"
	@$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 prove-l2
	@printf "\n$(C_GREEN)======================================================================$(C_RESET)\n"
	@printf "$(C_GREEN)==> BRAMKA JAKOŚCI ZALICZONA: Kod spełnia wymogi dla gałęzi main.$(C_RESET)\n"
	@printf "$(C_GREEN)======================================================================$(C_RESET)\n"

	$(call check_amu_updates)

## coverage: Analiza pokrycia kodu testami jednostkowymi AUnit (GNATcov)
coverage cov:
	$(call print_banner,make coverage)
	$(call check_gpr)
	@printf "$(C_BLUE)==> Analiza pokrycia kodu testami AUnit (GNATcov: $(COV_LEVEL))...$(C_RESET)\n"
	@printf "    $(C_GRAY)[1/5] Czyszczenie poprzednich artefaktów...$(C_RESET)\n"
	@$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 SCOPE=$(SCOPE) clean
	@mkdir -p $(REPORTS_DIR)/coverage $(ACTIVE_RTS)
	@printf "    $(C_GRAY)[2/5] Konfiguracja środowiska GNATcov RTS...$(C_RESET)\n"
	@(cd "$(WORK_DIR)" && alr exec -- gnatcov setup --prefix=$(ACTIVE_RTS))
	@printf "    $(C_GRAY)[3/5] Instrumentacja źródeł projektu $(ACTIVE_NAME)...$(C_RESET)\n"
	@(cd "$(WORK_DIR)" && alr exec -- sh -c 'GPR_PROJECT_PATH="$(ACTIVE_RTS)/share/gpr:$$GPR_PROJECT_PATH" gnatcov instrument -P $(ACTIVE_GPR) --no-subprojects --level=$(COV_LEVEL) --dump-trigger=atexit --projects=$(ACTIVE_NAME)')
	@printf "    $(C_GRAY)[4/5] Kompilacja testów i zbieranie śladu wykonania...$(C_RESET)\n"
	@(cd "$(WORK_DIR)" && alr exec -- sh -c 'GPR_PROJECT_PATH="$(ACTIVE_RTS)/share/gpr:$$GPR_PROJECT_PATH" gprbuild -P $(TEST_GPR) -j0 --src-subdirs=gnatcov-instr --implicit-with=gnatcov_rts.gpr -cargs:Ada -gnatwn -gnatyN')
	@(cd "$(WORK_DIR)" && alr exec -- sh -c 'GNATCOV_TRACE_FILE="$(CURDIR)/$(ACTIVE_NAME).srctrace" $(TEST_RUNNER)')
	@printf "    $(C_GRAY)[5/5] Generowanie raportów .xcov w $(REPORTS_DIR)/coverage/...$(C_RESET)\n"
	@(cd "$(WORK_DIR)" && alr exec -- sh -c 'GPR_PROJECT_PATH="$(ACTIVE_RTS)/share/gpr:$$GPR_PROJECT_PATH" gnatcov coverage -P $(ACTIVE_GPR) --no-subprojects --level=$(COV_LEVEL) --annotate=xcov --output-dir=$(REPORTS_DIR)/coverage "$(CURDIR)/$(ACTIVE_NAME).srctrace"')
	@printf "$(C_GREEN)==> Raport pokrycia wygenerowany w $(REPORTS_DIR)/coverage/$(C_RESET)\n"
	@$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 SCOPE=$(SCOPE) coverage-summary

## coverage-app: Analiza pokrycia przez uruchomienie manualne aplikacji
coverage-app:
	$(call print_banner,make coverage-app)
	$(call check_gpr)
	@if [ "$(ACTIVE_LIB)" = "1" ] && [ "$(HAS_EXAMPLE)" = "1" ]; then \
		$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 SCOPE=example coverage-app; \
	elif [ "$(ACTIVE_LIB)" = "1" ]; then \
		printf "$(C_YELLOW)==> Projekt $(ACTIVE_NAME) jest PAKIETEM / BIBLIOTEKĄ (brak aplikacji do uruchomienia).$(C_RESET)\n"; \
		printf "    Polecenie 'make coverage-app' nie ma tu zastosowania — użyj: $(C_CYAN)make coverage$(C_RESET)\n"; \
	else \
		set -e; \
		printf "$(C_BLUE)==> Analiza pokrycia przez manualne uruchomienie aplikacji...$(C_RESET)\n"; \
		$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 SCOPE=$(SCOPE) clean; \
		mkdir -p $(REPORTS_DIR)/coverage $(ACTIVE_RTS); \
		(cd "$(WORK_DIR)" && alr exec -- gnatcov setup --prefix=$(ACTIVE_RTS) && \
			alr exec -- sh -c 'GPR_PROJECT_PATH="$(ACTIVE_RTS)/share/gpr:$$GPR_PROJECT_PATH" gnatcov instrument -P $(ACTIVE_GPR) --no-subprojects --level=$(COV_LEVEL) --dump-trigger=atexit --projects=$(ACTIVE_NAME)' && \
			alr exec -- sh -c 'GPR_PROJECT_PATH="$(ACTIVE_RTS)/share/gpr:$$GPR_PROJECT_PATH" gprbuild -P $(ACTIVE_GPR) -j0 --src-subdirs=gnatcov-instr --implicit-with=gnatcov_rts.gpr -cargs:Ada -gnatwn -gnatyN'); \
		printf "$(C_YELLOW)Instrukcja: Przetestuj działanie aplikacji w terminalu i zamknij ją czysto.$(C_RESET)\n"; \
		(cd "$(WORK_DIR)" && alr exec -- sh -c 'GNATCOV_TRACE_FILE="$(CURDIR)/$(WORK_DIR)/$(ACTIVE_NAME).srctrace" ./bin/$(ACTIVE_EXE)' && \
			alr exec -- sh -c 'GPR_PROJECT_PATH="$(ACTIVE_RTS)/share/gpr:$$GPR_PROJECT_PATH" gnatcov coverage -P $(ACTIVE_GPR) --no-subprojects --level=$(COV_LEVEL) --annotate=xcov --output-dir=$(REPORTS_DIR)/coverage "$(CURDIR)/$(WORK_DIR)/$(ACTIVE_NAME).srctrace"'); \
		$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 SCOPE=$(SCOPE) coverage-summary; \
	fi

## coverage-summary: Tabela procentowego pokrycia kodu z plików .xcov
coverage-summary cov-sum:
	$(call print_banner,make coverage-summary)
	@COV_PATH="$(REPORTS_DIR)/coverage"; \
	if [ ! -d "$$COV_PATH" ]; then \
		printf "$(C_RED)Brak raportów w $$COV_PATH. Wykonaj najpierw: make coverage$(C_RESET)\n"; exit 1; \
	fi; \
	printf "\n$(C_BLUE)======================================================================$(C_RESET)\n"; \
	printf "$(C_BLUE)              PODSUMOWANIE POKRYCIA KODU (GNATcov)                    "; \
	printf "$(C_RESET)\n"; \
	printf "$(C_BLUE)======================================================================$(C_RESET)\n"; \
	printf "  %-36s %8s %8s %10s\n" "PLIK ŹRÓDŁOWY" "POKRYTE" "BRAK" "POKRYCIE"; \
	printf "  %s\n" "------------------------------------------------------------------"; \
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
	printf "  %s\n" "------------------------------------------------------------------"; \
	printf "  $(C_GRAY)Legenda: (+) instrukcja wykonana | (-/!) brak pokrycia | .ads bez "; \
	printf "kodu$(C_RESET)\n"; \
	printf "$(C_YELLOW)Podgląd TUI linia po linii: make show-coverage (alias: make "; \
	printf "cov-view)$(C_RESET)\n\n"

## show-coverage: Przeglądarka TUI raportów pokrycia (.xcov) w fzf
show-coverage cov-view:
	$(call print_banner,make show-coverage)
	@COV_PATH="$(REPORTS_DIR)/coverage"; \
	if [ ! -d "$$COV_PATH" ]; then \
		printf "$(C_RED)Brak katalogu $$COV_PATH. Najpierw wykonaj: make coverage$(C_RESET)\n"; exit 1; \
	fi; \
	if command -v fzf >/dev/null 2>&1; then \
		(cd "$$COV_PATH" && fzf --prompt="Plik raportu > " \
			--height=100% --reverse \
			--header="Strzałki: góra/dół | ESC: wyjście | (+) zielony, (-) czerwony" \
			--preview-window=right:70%:wrap \
			--preview 'awk '\'$$2 ~ /^\+:/ {print "\033[32m" $$0 "\033[0m"} \
				$$2 ~ /^[-!]:/ {print "\033[31;1m" $$0 "\033[0m"} \
				$$2 ~ /^\.:/ {print "\033[90m" $$0 "\033[0m"} \
				$$2 !~ /^[\+\-\!\.]/ {print $$0}'\' {}' \
		) || true; \
		$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 coverage-summary; \
	else \
		if [ "$$(uname -s)" = "Darwin" ]; then open "$$COV_PATH"; else xdg-open "$$COV_PATH"; fi; \
	fi

.PHONY: test-aunit test test-sanitized prove-l1 prove-l2 prove prove-l3 test-all verify \
        bench coverage cov coverage-app coverage-summary cov-sum show-coverage cov-view
