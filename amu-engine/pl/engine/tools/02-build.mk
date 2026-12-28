#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Moduł kompilacji, uruchamiania i wielopoziomowego czyszczenia.
#  -----------------------------------------------------------------------------
#  PATH:             pl/amu/tools/02-build.mk
#  CREATED:          2026-12-14
#  =============================================================================

## build: Buduje projekt w trybie deweloperskim (debug: -O0, asercje, symbole)
build:
	$(call print_banner,make build)
	$(call check_gpr)
	@printf "$(C_BLUE)==> Kompilacja deweloperska projektu $(PROJECT_NAME) (debug)...$(C_RESET)\n"
	@printf "    $(C_GRAY)Konfiguracja : symbole debuggera (-g), asercje (-gnata), brak "; \
	printf "optymalizacji (-O0)$(C_RESET)\n"
	@if [ "$(ACTIVE_LIB)" = "1" ]; then \
		printf "    $(C_GRAY)Cel wyjściowy: biblioteka w lib/$(C_RESET)\n"; \
	else \
		printf "    $(C_GRAY)Cel wyjściowy: bin/%s$(C_RESET)\n" "$(EXE_NAME)"; \
	fi
	@(cd "$(WORK_DIR)" && alr build -- -j0 -XBUILD_MODE=debug)
	@printf "$(C_GREEN)==> Kompilacja deweloperska zakończona sukcesem.$(C_RESET)\n"
	@if [ "$(ACTIVE_LIB)" = "1" ]; then \
		printf "\n$(C_YELLOW)Następny krok: make test-aunit lub make prove-l1$(C_RESET)\n"; \
	else \
		printf "\n$(C_YELLOW)Następny krok: make run lub make test-aunit$(C_RESET)\n"; \
	fi

	$(call check_amu_updates)

## build-release: Buduje zoptymalizowaną wersję produkcyjną (-O2, -gnatwe, -gnatn)
build-release build-prod:
	$(call print_banner,make build-release)
	$(call check_gpr)
	@printf "$(C_BLUE)==> Kompilacja produkcyjna projektu $(PROJECT_NAME) (release)...$(C_RESET)\n"
	@printf "    $(C_GRAY)Konfiguracja : optymalizacja (-O2), inlining (-gnatn), ostrzeżenia "; \
	printf "jako błędy (-gnatwe)$(C_RESET)\n"
	@(cd "$(WORK_DIR)" && alr build --release -- -j0 -XBUILD_MODE=release)
	@printf "$(C_GREEN)==> Kompilacja produkcyjna zakończona sukcesem.$(C_RESET)\n"
	@if [ "$(ACTIVE_LIB)" != "1" ]; then \
		printf "\n$(C_YELLOW)Następny krok: make run-bin (bezpośrednie uruchomienie "; \
		printf "./bin/$(EXE_NAME))$(C_RESET)\n"; \
	fi

## build-sanitized: Buduje projekt z sanitizerami pamięci (ASan + UBSan, -O1 -g)
build-sanitized:
	$(call print_banner,make build-sanitized)
	$(call check_gpr)
	@if ! grep -q '"sanitized"' "$(WORK_DIR)/$(ACTIVE_GPR)" 2>/dev/null; then \
		printf "$(C_YELLOW)UWAGA: Ten plik .gpr nie zawiera jeszcze trybu 'sanitized' w Build_Mode_Type.$(C_RESET)\n"; exit 1; \
	fi
	@printf "$(C_BLUE)==> Kompilacja diagnostyczna projektu $(PROJECT_NAME) (sanitized: ASan + UBSan)...$(C_RESET)\n"
	@(cd "$(WORK_DIR)" && alr build -- -j0 -XBUILD_MODE=sanitized)
	@printf "$(C_GREEN)==> Kompilacja sanitized zakończona sukcesem.$(C_RESET)\n"

## rebuild: Czysta rekompilacja projektu (clean -> build)
rebuild:
	$(call print_banner,make rebuild)
	@printf "$(C_BLUE)==> Zbiorcza rekompilacja projektu (clean -> build)...$(C_RESET)\n"
	@printf "$(C_BLUE)[1/2] Czyszczenie poprzednich artefaktów...$(C_RESET)\n"
	@$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 clean
	@printf "$(C_BLUE)[2/2] Świeża kompilacja deweloperska...$(C_RESET)\n"
	@$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 build

## run: Uruchamia program przez środowisko Alire
run:
	$(call print_banner,make run)
	$(call check_gpr)
	@if [ "$(ACTIVE_LIB)" = "1" ] && [ "$(HAS_EXAMPLE)" = "1" ]; then \
		$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 SCOPE=example run; \
	elif [ "$(ACTIVE_LIB)" = "1" ]; then \
		printf "$(C_YELLOW)==> Projekt $(PROJECT_NAME) jest PAKIETEM / BIBLIOTEKĄ (brak "; \
		printf "binarki).$(C_RESET)\n"; \
		printf "    Polecenie 'make run' nie ma tu zastosowania.\n"; \
		printf "    Użyj: $(C_CYAN)make test-aunit$(C_RESET) | $(C_CYAN)make prove-l1$(C_RESET) | "; \
		printf "$(C_CYAN)make coverage$(C_RESET)\n"; \
	else \
		printf "$(C_BLUE)==> Uruchamianie $(PROJECT_NAME) przez środowisko Alire (alr "; \
		printf "run)...$(C_RESET)\n"; \
		(cd "$(WORK_DIR)" && alr run); \
	fi

## run-bin: Uruchamia skompilowaną binarkę bezpośrednio z bin/
run-bin:
	$(call print_banner,make run-bin)
	$(call check_gpr)
	@if [ "$(ACTIVE_LIB)" = "1" ] && [ "$(HAS_EXAMPLE)" = "1" ]; then \
		$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 SCOPE=example run; \
	elif [ "$(ACTIVE_LIB)" = "1" ]; then \
		printf "$(C_YELLOW)==> Projekt $(PROJECT_NAME) jest PAKIETEM / BIBLIOTEKĄ (brak binarki w "; \
		printf "bin/).$(C_RESET)\n"; \
		printf "    Polecenie 'make run-bin' nie ma tu zastosowania.\n"; \
		printf "    Użyj: $(C_CYAN)make test-aunit$(C_RESET) | $(C_CYAN)make coverage$(C_RESET)\n"; \
	else \
		BIN="$(WORK_DIR)/bin/$(ACTIVE_EXE)"; [ -f "$$BIN.exe" ] && BIN="$$BIN.exe"; \
		if [ -f "$$BIN" ]; then \
			printf "$(C_BLUE)==> Bezpośrednie uruchomienie binarki: ./%s...$(C_RESET)\n" "$$BIN"; \
			"./$$BIN"; \
		else \
			printf "$(C_RED)Błąd: Brak pliku bin/$(EXE_NAME) — najpierw wykonaj: make build$(C_RESET)\n"; exit 1; \
		fi; \
	fi

## clean: Usuwa pliki obiektowe, binaria, ślady wykonania i pliki tymczasowe
clean:
	$(call print_banner,make clean)
	@printf "$(C_YELLOW)==> Czyszczenie artefaktów kompilacji i śladów testowych...$(C_RESET)\n"
	@printf "    $(C_GRAY)Usuwanie: obj/, bin/, lib/, tests/obj/, tests/bin/, *.trace, *.map, "; \
	printf "*.npp$(C_RESET)\n"
	@find . ~/.local/share/alire/builds -type f \
		\( -name "*.stdout" -o -name "*.stderr" -o -name "*.cswi" -o -name "*.lexch" \) \
		-delete 2>/dev/null || true
	@find src tests -type f -name "*.npp" -delete 2>/dev/null || true
	@(cd "$(WORK_DIR)" && $(RM) obj bin lib tests/obj tests/bin bench/obj bench/bin gnatcov_rts gnatcov_rts.gpr) && $(RM) "$(ACTIVE_REP)/coverage"
	@$(RM) *.trace *.srctrace *.map *_metrics.txt context.txt
	@(cd "$(WORK_DIR)" && alr clean) 2>&1 | grep -v "could not be removed" || true
	@printf "$(C_GREEN)==> Katalogi obiektowe i ślady zostały usunięte.$(C_RESET)\n"

## clean-logs: Usuwa pliki dziennika zdarzeń (logs/, *.log)
clean-logs:
	$(call print_banner,make clean-logs)
	@printf "$(C_YELLOW)==> Usuwanie plików dziennika zdarzeń (logs/, *.log)...$(C_RESET)\n"
	@$(RM) logs *.log
	@printf "$(C_GREEN)==> Dzienniki zdarzeń zostały usunięte.$(C_RESET)\n"

## clean-reports: Usuwa raporty testów, metryk i pokrycia z dump-txt/reports/
clean-reports:
	$(call print_banner,make clean-reports)
	@printf "$(C_YELLOW)==> Czyszczenie raportów (dump-txt/reports/)...$(C_RESET)\n"
	@$(RM) $(ACTIVE_REP)/aunit.txt $(ACTIVE_REP)/spark_*.txt \
		$(ACTIVE_REP)/*_metrics.txt $(ACTIVE_REP)/metrix.xml \
		$(ACTIVE_REP)/coverage 2>/dev/null || true
	@printf "$(C_GREEN)==> Raporty zostały wyczyszczone.$(C_RESET)\n"

## clean-all: Gruntowne czyszczenie (clean -> clean-logs -> clean-reports -> zrzuty/config)
clean-all:
	$(call print_banner,make clean-all)
	@printf "$(C_YELLOW)==> Gruntowne czyszczenie środowiska deweloperskiego...$(C_RESET)\n"
	@$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 clean
	@$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 clean-logs
	@$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 clean-reports
	@$(RM) dump-txt/snapshots dump-txt/build dump-txt/tests \
		dist share config *_install_manifest.xml
	@printf "$(C_GREEN)==> Gruntowne czyszczenie projektu zakończone.$(C_RESET)\n"

.PHONY: build build-release build-prod build-sanitized rebuild run run-bin clean clean-logs clean-reports clean-all
