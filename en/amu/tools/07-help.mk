#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Moduł pomocy alfabetycznej, modułowej oraz przewodników.
#  -----------------------------------------------------------------------------
#  PATH:             pl/amu/tools/07-help.mk
#  CREATED:          2026-12-14
#  =============================================================================

## help: Alfabetyczny spis wszystkich dostępnych celów Makefile z opisem
help:
	$(call print_banner,make help)
	@echo "$(C_BLUE)======================================================================$(C_RESET)"
	@echo "$(C_BLUE)       Ada Makefile Utils Framework (AMU v2.0.0) — SPIS CELÓW         $(C_RESET)"
	@echo "$(C_BLUE)======================================================================$(C_RESET)"
	@grep -h '^## ' $(MAKEFILE_LIST) 2>/dev/null | sed 's/^## //' | sort | while IFS= read -r line; do \
		target=$$(printf '%s' "$$line" | cut -d: -f1); \
		desc=$$(printf '%s' "$$line" | cut -d: -f2-); \
		printf "  $(C_CYAN)%-22s$(C_RESET) %s\n" "$$target" "$$desc"; \
	done
	@echo ""
	@echo "Pomoc wg modułów: $(C_YELLOW)make help-modules$(C_RESET) | Przewodnik: $(C_YELLOW)make workflow (wf)$(C_RESET)"

## help-modules: Spis celów pogrupowanych według modułów narzędziowych
help-modules:
	$(call print_banner,make help-modules)
	@echo "$(C_BLUE)======================================================================$(C_RESET)"
	@echo "$(C_BLUE)              MODUŁY FRAMEWORKA AMU (pl/amu/tools/)                   $(C_RESET)"
	@echo "$(C_BLUE)======================================================================$(C_RESET)"
	@echo "  $(C_YELLOW)[01-init]$(C_RESET)   make init-all | setup-project | git-init | gh-repo | new-module"
	@echo "  $(C_YELLOW)[02-build]$(C_RESET)  make build | build-release | rebuild | run | run-bin | clean"
	@echo "  $(C_YELLOW)[03-test]$(C_RESET)   make test-aunit | test-all | verify | prove-l1..l3 | coverage"
	@echo "  $(C_YELLOW)[04-utils]$(C_RESET)  make doctor | syntax | format | format-check | metrics | stats"
	@echo "  $(C_YELLOW)[05-git]$(C_RESET)    make git-getsync | git-branch | git-push-inprogress | gs | gl"
	@echo "  $(C_YELLOW)[06-dump]$(C_RESET)   make dump | dump-full | dump-list | dump-src | dump-ads | dump-env"
	@echo "  $(C_YELLOW)[08-amu]$(C_RESET)    make amu-status | amu-update | amu-reinstall | amu-clone"
	@echo "----------------------------------------------------------------------"
	@echo "Szczegółowa pomoc modułu: $(C_YELLOW)make help-<nazwa>$(C_RESET) (np. make help-test)"

help-init:
	@$(MAKE) --no-print-directory help | grep -E "setup-project|git-init|gh-repo|new-module|header-ada|init-all"

help-build:
	@$(MAKE) --no-print-directory help | grep -E "build|rebuild|run|clean"

help-test:
	@$(MAKE) --no-print-directory help | grep -E "test|prove|verify|coverage"

help-utils:
	@$(MAKE) --no-print-directory help | grep -E "doctor|syntax|format|metrics|stats|todos|bump|check"

help-git:
	@$(MAKE) --no-print-directory help | grep -E "git-"

help-dump:
	@$(MAKE) --no-print-directory help | grep -E "dump"

help-amu:
	@$(MAKE) --no-print-directory help | grep -E "amu-"

## help-all: Interaktywna przeglądarka całej dokumentacji pomocy w fzf
help-all:
	$(call print_banner,make help-all)
	@if command -v fzf >/dev/null 2>&1; then \
		printf "%s\n" \
			"1. Spis alfabetyczny       (make help)" \
			"2. Spis wg modułów         (make help-modules)" \
			"3. Inicjalizacja projektu  (make help-init)" \
			"4. Budowanie i czyszczenie (make help-build)" \
			"5. Testy i SPARK           (make help-test)" \
			"6. Narzędzia i jakość      (make help-utils)" \
			"7. Przepływ pracy Git      (make help-git)" \
			"8. Zrzuty kontekstu        (make help-dump)" \
			"9. Zarządzanie AMU         (make help-amu)" \
			"10. Przewodnik cyklu życia (make workflow)" \
			"11. Procedury testowania   (make workflow-test)" \
		| fzf --ansi --prompt="Wybierz sekcję pomocy > " \
			--height=100% --reverse --preview-window=right:70%:wrap \
			--preview 'case {} in \
				*1.*) $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help ;; \
				*2.*) $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help-modules ;; \
				*3.*) $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help-init ;; \
				*4.*) $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help-build ;; \
				*5.*) $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help-test ;; \
				*6.*) $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help-utils ;; \
				*7.*) $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help-git ;; \
				*8.*) $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help-dump ;; \
				*9.*) $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help-amu ;; \
				*10.*) $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 workflow ;; \
				*11.*) $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 workflow-test ;; \
			esac' || true; \
	else \
		$(MAKE) --no-print-directory help; \
	fi

## workflow: Przewodnik po 4 głównych etapach cyklu życia projektu (Alias: wf)
workflow wf:
	$(call print_banner,make workflow)
	@echo "$(C_BLUE)======================================================================$(C_RESET)"
	@echo "$(C_BLUE)         PRZEWODNIK PO CYKLU ŻYCIA PROJEKTU (4 GŁÓWNE ETAPY)          $(C_RESET)"
	@echo "$(C_BLUE)======================================================================$(C_RESET)"
	@echo "$(C_GREEN)[1/4] INICJACJA I SYNCHRONIZACJA:$(C_RESET)"
	@echo "  make amu-install             - instalacja frameworka i szkieletu projektu"
	@echo "  make git-getsync             - pobranie najnowszego stanu gałęzi (rebase)"
	@echo "  make git-branch NAME=x       - rozpoczęcie pracy na bezpiecznej gałęzi"
	@echo ""
	@echo "$(C_GREEN)[2/4] CODZIENNE WYTWARZANIE OPROGRAMOWANIA:$(C_RESET)"
	@echo "  make build / rebuild         - kompilacja przyrostowa lub czysta"
	@echo "  make run / run-bin           - uruchomienie programu (alr / binarka)"
	@echo "  make new-module NAME=x       - wygenerowanie nowego modułu w src/"
	@echo "  make git-push-inprogress     - bezpieczny transfer stanu roboczego (gałęzie)"
	@echo ""
	@echo "$(C_GREEN)[3/4] WERYFIKACJA JAKOŚCI I TESTY:$(C_RESET)"
	@echo "  make test-aunit              - bieg testów jednostkowych AUnit"
	@echo "  make prove-l1 / prove-l2     - dowody formalne SPARK (Data Flow / AoRTE)"
	@echo "  make verify                  - kompletna bramka jakości przed merge na main"
	@echo "  make coverage                - pomiar pokrycia kodu GNATcov"
	@echo ""
	@echo "$(C_GREEN)[4/4] DIAGNOSTYKA, ZRZUTY DLA AI I WYDANIE:$(C_RESET)"
	@echo "  make dump / dump-full        - przygotowanie czystego kontekstu dla AI"
	@echo "  make bump LEVEL=patch|minor  - podbicie numeru wersji w projekcie"
	@echo "======================================================================"

## workflow-test: Przewodnik po 4 scenariuszach procedury testowania (Alias: wft)
workflow-test wft:
	$(call print_banner,make workflow-test)
	@echo "$(C_BLUE)======================================================================$(C_RESET)"
	@echo "$(C_BLUE)         CZTEROPOZIOMOWA PROCEDURA TESTOWANIA I WERYFIKACJI           $(C_RESET)"
	@echo "$(C_BLUE)======================================================================$(C_RESET)"
	@echo "$(C_CYAN)POZIOM 1 — Szybka pętla deweloperska (co kilka minut):$(C_RESET)"
	@echo "  make syntax -> make build -> make test-aunit"
	@echo "  (Szybka weryfikacja semantyki i asercji bez czyszczenia obiektów)"
	@echo ""
	@echo "$(C_CYAN)POZIOM 2 — Przed zatwierdzeniem commitu roboczego:$(C_RESET)"
	@echo "  make format-check -> make build -> make test-aunit -> make prove-l1"
	@echo "  (Weryfikacja stylu bez nadpisywania plików + analiza przepływu danych SPARK)"
	@echo ""
	@echo "$(C_CYAN)POZIOM 3 — Bramka jakości przed scaleniem do gałęzi main:$(C_RESET)"
	@echo "  make verify"
	@echo "  (Automatyczny łańcuch: syntax -> rebuild -> build-release -> aunit -> prove-l2)"
	@echo ""
	@echo "$(C_CYAN)POZIOM 4 — Pełny audyt kamienia milowego lub wydania:$(C_RESET)"
	@echo "  make verify -> make prove-l3 -> make coverage -> make metrics -> make stats"
	@echo "======================================================================"

.PHONY: help help-modules help-init help-build help-test help-utils help-git \
        help-dump help-amu help-all workflow wf workflow-test wft
