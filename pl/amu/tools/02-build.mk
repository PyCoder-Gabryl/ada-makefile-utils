#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Moduł kompilacji, uruchamiania i czyszczenia projektu.
#  -----------------------------------------------------------------------------
#  PATH:             pl/amu/tools/02-build.mk
#  CREATED:          2026-12-14
#  =============================================================================

# MSG
MSG_BUILD_START   := ==> Kompilacja deweloperska (debug: -O0, asercje, symbole)...
MSG_BUILD_OK      := ==> Kompilacja deweloperska zakończona sukcesem.
MSG_PROD_START    := ==> Kompilacja produkcyjna (release: -O2, inlining, rygor błędów)...
MSG_PROD_OK       := ==> Kompilacja produkcyjna zakończona sukcesem.
MSG_CLEAN_START   := ==> Czyszczenie artefaktów kompilacji i śladów testowych...
MSG_CLEAN_OK      := ==> Katalogi obiektowe i raporty zostały usunięte.
# MSG END

## build: Buduje projekt w trybie deweloperskim (debug)
build:
	$(call print_banner,make build)
	$(call check_gpr)
	@echo "$(C_BLUE)$(MSG_BUILD_START)$(C_RESET)"
	@alr build -- -j0 -XBUILD_MODE=debug
	@echo "$(C_GREEN)$(MSG_BUILD_OK)$(C_RESET)"
	@echo "$(C_YELLOW)Następny krok: make run lub make test-aunit$(C_RESET)"

## build-release: Buduje zoptymalizowaną binarkę produkcyjną (Alias: build-prod)
build-release build-prod:
	$(call print_banner,make build-release)
	$(call check_gpr)
	@echo "$(C_BLUE)$(MSG_PROD_START)$(C_RESET)"
	@alr build --release -- -j0 -XBUILD_MODE=release
	@echo "$(C_GREEN)$(MSG_PROD_OK)$(C_RESET)"
	@echo "$(C_YELLOW)Następny krok: make run-bin$(C_RESET)"

## rebuild: Czysta rekompilacja projektu (clean -> build)
rebuild:
	$(call print_banner,make rebuild)
	@$(MAKE) --no-print-directory clean
	@$(MAKE) --no-print-directory build

## run: Uruchamia program przez środowisko Alire
run:
	$(call print_banner,make run)
	@alr run

## run-bin: Uruchamia skompilowaną binarkę bezpośrednio z bin/
run-bin:
	@if [ -f "bin/$(EXE_NAME)" ]; then \
		./bin/$(EXE_NAME); \
	else \
		echo "$(C_RED)Błąd: Brak pliku bin/$(EXE_NAME) - wykonaj: make build$(C_RESET)"; exit 1; \
	fi

## clean: Usuwa pliki obiektowe, raporty testów, ślady i pliki tymczasowe
clean:
	@echo "$(C_YELLOW)$(MSG_CLEAN_START)$(C_RESET)"
	@find . ~/.local/share/alire/builds -type f \
		\( -name "*.stdout" -o -name "*.stderr" -o -name "*.cswi" -o -name "*.lexch" \) \
		-delete 2>/dev/null || true
	@find src tests -type f -name "*.npp" -delete 2>/dev/null || true
	@$(RM) obj bin tests/obj tests/bin $(COV_REPORT) $(COV_RTS_DIR) gnatcov_rts.gpr
	@$(RM) *.trace *.srctrace *.map *_metrics.txt context.txt
	@alr clean 2>&1 | grep -v "could not be removed" || true
	@echo "$(C_GREEN)$(MSG_CLEAN_OK)$(C_RESET)"

## clean-logs: Usuwa pliki dziennika zdarzeń (logs/)
clean-logs:
	@echo "$(C_YELLOW)==> Usuwanie plików dziennika zdarzeń (logs/)...$(C_RESET)"
	@$(RM) logs *.log
	@echo "$(C_GREEN)==> Dzienniki zdarzeń zostały usunięte.$(C_RESET)"

## clean-reports: Usuwa raporty testów, metryk i pokrycia z dump-txt/reports/
clean-reports:
	@echo "$(C_YELLOW)==> Czyszczenie raportów (dump-txt/reports/)...$(C_RESET)"
	@$(RM) dump-txt/reports/*
	@echo "$(C_GREEN)==> Raporty zostały wyczyszczone.$(C_RESET)"

## clean-all: Gruntowne czyszczenie deweloperskie z konfiguracją i zrzutami
clean-all:
	$(call print_banner,make clean-all)
	@$(MAKE) --no-print-directory clean
	@$(MAKE) --no-print-directory clean-logs
	@$(MAKE) --no-print-directory clean-reports
	@$(RM) dump-txt dist share config *_install_manifest.xml
	@echo "$(C_GREEN)==> Gruntowne czyszczenie projektu zakończone.$(C_RESET)"

.PHONY: build build-release build-prod rebuild run run-bin clean clean-logs clean-reports clean-all
