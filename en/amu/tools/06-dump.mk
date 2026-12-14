#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Modularny podsystem zrzutów kontekstu i kodu (dump-txt/).
#  -----------------------------------------------------------------------------
#  PATH:             pl/amu/tools/06-dump.mk
#  CREATED:          2026-12-14
#  =============================================================================

DUMP_DIR        := dump-txt
DUMP_CODE_DIR   := $(DUMP_DIR)/code
DUMP_TESTS_DIR  := $(DUMP_DIR)/tests
DUMP_MAKE_DIR   := $(DUMP_DIR)/makefile
DUMP_PROJ_DIR   := $(DUMP_DIR)/project
DUMP_ENV_DIR    := $(DUMP_DIR)/env

define print_dump_stats
	@if [ -f "$1" ]; then \
		lines=$$(wc -l < "$1" | tr -d ' '); \
		bytes=$$(wc -c < "$1" | tr -d ' '); \
		kb=$$(awk "BEGIN {printf \"%.1f\", $$bytes/1024}"); \
		tokens=$$(awk "BEGIN {printf \"%d\", $$lines * 7}"); \
		printf "  $(C_GREEN)Plik docelowy : $(C_RESET)%s\n" "$1"; \
		printf "  Liczba linii  : %s | Rozmiar: %s KB | Szacowane tokeny AI: ~%s\n\n" "$$lines" "$$kb" "$$tokens"; \
	fi
endef

## dump: Interaktywne menu wyboru zrzutu kontekstu projektu
dump:
	$(call print_banner,make dump)
	@printf "%s\n" \
		"1. Pełny zrzut kodu i konfiguracji (dump-full)" \
		"2. Tylko kod źródłowy aplikacji (dump-src)" \
		"3. Tylko specyfikacje pakietów .ads (dump-ads)" \
		"4. Wybrany podkatalog z src/ (dump-dir)" \
		"5. Własna lista plików wklejona z AI (dump-list)" \
		"6. Pakiety i uprząż testowa (dump-tests)" \
		"7. System automatyzacji Makefile (dump-makefile)" \
		"8. Metadane projektu i dokumentacja (dump-project)" \
		"9. Środowisko, sprzęt i narzędzia (dump-env)" \
		"10. Audyt nagłówków plików Ada (dump-headers)" \
	| if command -v fzf >/dev/null 2>&1; then \
		choice=$$(fzf --prompt="Wybierz typ zrzutu > " --height=40% --reverse); \
		case "$$choice" in \
			1.*) $(MAKE) --no-print-directory dump-full ;; \
			2.*) $(MAKE) --no-print-directory dump-src ;; \
			3.*) $(MAKE) --no-print-directory dump-ads ;; \
			4.*) $(MAKE) --no-print-directory dump-dir ;; \
			5.*) $(MAKE) --no-print-directory dump-list ;; \
			6.*) $(MAKE) --no-print-directory dump-tests ;; \
			7.*) $(MAKE) --no-print-directory dump-makefile ;; \
			8.*) $(MAKE) --no-print-directory dump-project ;; \
			9.*) $(MAKE) --no-print-directory dump-env ;; \
			10.*) $(MAKE) --no-print-directory dump-headers ;; \
		esac; \
	else \
		echo "Wybierz numer opcji (1-10): "; read -r ans; \
		case "$$ans" in \
			1) $(MAKE) --no-print-directory dump-full ;; \
			2) $(MAKE) --no-print-directory dump-src ;; \
			3) $(MAKE) --no-print-directory dump-ads ;; \
			4) $(MAKE) --no-print-directory dump-dir ;; \
			5) $(MAKE) --no-print-directory dump-list ;; \
			6) $(MAKE) --no-print-directory dump-tests ;; \
			7) $(MAKE) --no-print-directory dump-makefile ;; \
			8) $(MAKE) --no-print-directory dump-project ;; \
			9) $(MAKE) --no-print-directory dump-env ;; \
			10) $(MAKE) --no-print-directory dump-headers ;; \
		esac; \
	fi

## dump-full: Szybki zrzut kodu src/ + alire.toml + *.gpr + *.adc bez pytań (Opcja: COMPACT=1)
dump-full:
	$(call print_banner,make dump-full)
	@mkdir -p $(DUMP_CODE_DIR)
	@OUT="$(DUMP_CODE_DIR)/full.txt"; rm -f "$$OUT"; \
	echo "$(C_BLUE)==> Generowanie pełnego zrzutu kodu i konfiguracji...$(C_RESET)"; \
	printf "=== WZORZEC NAGŁÓWKA PLIKU ADA (RAMKA 80 ZNAKÓW) ===\n" >> "$$OUT"; \
	printf -- "--  ============================================================================\n" >> "$$OUT"; \
	printf -- "--  PROJECT:          %s\n" "$(PROJECT_NAME)" >> "$$OUT"; \
	printf -- "--  AUTHOR:           %s\n" "$(AUTHOR)" >> "$$OUT"; \
	printf -- "--  LICENSE:          %s\n" "$(LICENSE)" >> "$$OUT"; \
	printf -- "--  ============================================================================\n\n" >> "$$OUT"; \
	for cfg in alire.toml $(GPR_FILE) $$(find data/configs -name "*.adc" 2>/dev/null); do \
		if [ -f "$$cfg" ]; then \
			printf "================================================================================\n" >> "$$OUT"; \
			printf "FILE: %s\n" "$$cfg" >> "$$OUT"; \
			printf "================================================================================\n" >> "$$OUT"; \
			cat "$$cfg" >> "$$OUT"; printf "\n\n" >> "$$OUT"; \
		fi; \
	done; \
	find src -type f \( -name "*.ads" -o -name "*.adb" \) | sort | while read -r f; do \
		printf "================================================================================\n" >> "$$OUT"; \
		printf "FILE: %s\n" "$$f" >> "$$OUT"; \
		printf "================================================================================\n" >> "$$OUT"; \
		if [ "$(COMPACT)" = "1" ]; then \
			awk 'NR==1 && /^--  ={3,}/{h=1;next} h{if(/^--  ={3,}/){h=0;next}next} !/^[[:space:]]*--/ && !/^[[:space:]]*$$/{print}' "$$f" >> "$$OUT"; \
		else \
			awk 'NR==1 && /^--  ={3,}/{h=1;next} h{if(/^--  ={3,}/){h=0;next}next} {print}' "$$f" >> "$$OUT"; \
		fi; \
		printf "\n\n" >> "$$OUT"; \
	done; \
	$(call print_dump_stats,$$OUT)

## dump-list: Zrzut precyzyjnej listy plików wklejonej z terminala (zakończ pustą linią [Enter])
dump-list:
	$(call print_banner,make dump-list)
	@mkdir -p $(DUMP_CODE_DIR)
	@OUT="$(DUMP_CODE_DIR)/custom_list.txt"; rm -f "$$OUT"; \
	echo "$(C_YELLOW)Wklej listę ścieżek plików (zakończ pustą linią [Enter]):$(C_RESET)"; \
	FILES_LIST=(); \
	while IFS= read -r line; do \
		line=$$(printf '%s' "$$line" | sed 's/^[ \t]*-[ \t]*//; s/^[ \t]*//; s/[ \t]*$$//; s/^\.\///'); \
		[ -z "$$line" ] && break; \
		FILES_LIST+=("$$line"); \
	done; \
	if [ $${#FILES_LIST[@]} -eq 0 ]; then echo "$(C_RED)Brak plików do zrzutu.$(C_RESET)"; exit 0; fi; \
	for f in "$${FILES_LIST[@]}"; do \
		if [ -f "$$f" ]; then \
			printf "================================================================================\n" >> "$$OUT"; \
			printf "FILE: %s\n" "$$f" >> "$$OUT"; \
			printf "================================================================================\n" >> "$$OUT"; \
			awk 'NR==1 && /^--  ={3,}/{h=1;next} h{if(/^--  ={3,}/){h=0;next}next} {print}' "$$f" >> "$$OUT"; \
			printf "\n\n" >> "$$OUT"; \
			echo "  [OK] $$f"; \
		else \
			echo "  $(C_YELLOW)[Pominięto - brak pliku]$(C_RESET) $$f"; \
		fi; \
	done; \
	$(call print_dump_stats,$$OUT)

## dump-src: Zrzut kodu z katalogu src/ (KIND=all|ads|adb, COMPACT=1)
dump-src:
	$(call print_banner,make dump-src)
	@mkdir -p $(DUMP_CODE_DIR)
	@OUT="$(DUMP_CODE_DIR)/src.txt"; rm -f "$$OUT"; \
	KIND_FLAG="$(KIND)"; [ -z "$$KIND_FLAG" ] && KIND_FLAG="all"; \
	echo "$(C_BLUE)==> Generowanie zrzutu src/ [zakres: $$KIND_FLAG]...$(C_RESET)"; \
	case "$$KIND_FLAG" in \
		ads) PATTERN="-name *.ads" ;; \
		adb) PATTERN="-name *.adb" ;; \
		*)   PATTERN="\( -name *.ads -o -name *.adb \)" ;; \
	esac; \
	eval "find src -type f $$PATTERN" | sort | while read -r f; do \
		printf "================================================================================\n" >> "$$OUT"; \
		printf "FILE: %s\n" "$$f" >> "$$OUT"; \
		printf "================================================================================\n" >> "$$OUT"; \
		awk 'NR==1 && /^--  ={3,}/{h=1;next} h{if(/^--  ={3,}/){h=0;next}next} {print}' "$$f" >> "$$OUT"; \
		printf "\n\n" >> "$$OUT"; \
	done; \
	$(call print_dump_stats,$$OUT)

## dump-ads: Szybki zrzut wyłącznie specyfikacji pakietów (.ads)
dump-ads:
	@$(MAKE) --no-print-directory dump-src KIND=ads

## dump-adb: Szybki zrzut wyłącznie implementacji pakietów (.adb)
dump-adb:
	@$(MAKE) --no-print-directory dump-src KIND=adb

## dump-dir: Zrzut wybranego podkatalogu z src/ (np. DIR=core)
dump-dir:
	$(call print_banner,make dump-dir)
	@D="$(DIR)"; \
	if [ -z "$$D" ]; then \
		echo "Dostępne podkatalogi w src/:"; \
		find src -mindepth 1 -maxdepth 1 -type d | sed 's|^src/||' | cat -n; \
		printf "Wpisz nazwę podkatalogu: "; read -r D; \
	fi; \
	if [ ! -d "src/$$D" ]; then echo "$(C_RED)Brak katalogu src/$$D$(C_RESET)"; exit 1; fi; \
	mkdir -p $(DUMP_CODE_DIR); OUT="$(DUMP_CODE_DIR)/$$D.txt"; rm -f "$$OUT"; \
	find "src/$$D" -type f \( -name "*.ads" -o -name "*.adb" \) | sort | while read -r f; do \
		printf "================================================================================\n" >> "$$OUT"; \
		printf "FILE: %s\n" "$$f" >> "$$OUT"; \
		printf "================================================================================\n" >> "$$OUT"; \
		awk 'NR==1 && /^--  ={3,}/{h=1;next} h{if(/^--  ={3,}/){h=0;next}next} {print}' "$$f" >> "$$OUT"; \
		printf "\n\n" >> "$$OUT"; \
	done; \
	$(call print_dump_stats,$$OUT)

## dump-tests: Zrzut uprzęży testowej i przypadków AUnit (tests/)
dump-tests:
	$(call print_banner,make dump-tests)
	@mkdir -p $(DUMP_TESTS_DIR); OUT="$(DUMP_TESTS_DIR)/tests.txt"; rm -f "$$OUT"; \
	find tests -type f \( -name "*.gpr" -o -name "*.ads" -o -name "*.adb" \) | sort | while read -r f; do \
		printf "================================================================================\n" >> "$$OUT"; \
		printf "FILE: %s\n" "$$f" >> "$$OUT"; \
		printf "================================================================================\n" >> "$$OUT"; \
		cat "$$f" >> "$$OUT"; printf "\n\n" >> "$$OUT"; \
	done; \
	$(call print_dump_stats,$$OUT)

## dump-makefile: Zrzut pliku Makefile oraz modułów frameworka amu/tools/
dump-makefile dump-make:
	$(call print_banner,make dump-makefile)
	@mkdir -p $(DUMP_MAKE_DIR); OUT="$(DUMP_MAKE_DIR)/makefile.txt"; rm -f "$$OUT"; \
	for f in Makefile $$(find amu/tools -name "*.mk" 2>/dev/null | sort) $$(find pl/amu/tools -name "*.mk" 2>/dev/null | sort); do \
		if [ -f "$$f" ]; then \
			printf "================================================================================\n" >> "$$OUT"; \
			printf "FILE: %s\n" "$$f" >> "$$OUT"; \
			printf "================================================================================\n" >> "$$OUT"; \
			cat "$$f" >> "$$OUT"; printf "\n\n" >> "$$OUT"; \
		fi; \
	done; \
	$(call print_dump_stats,$$OUT)

## dump-project: Zrzut dokumentacji i metadanych projektu (README, ROADMAP, VERSION, LICENSE, NOTICE)
dump-project:
	$(call print_banner,make dump-project)
	@mkdir -p $(DUMP_PROJ_DIR); OUT="$(DUMP_PROJ_DIR)/project.txt"; rm -f "$$OUT"; \
	for f in README.md ROADMAP.md CONTRIBUTING.md VERSION LICENSE NOTICE alire.toml $(GPR_FILE); do \
		if [ -f "$$f" ]; then \
			printf "================================================================================\n" >> "$$OUT"; \
			printf "FILE: %s\n" "$$f" >> "$$OUT"; \
			printf "================================================================================\n" >> "$$OUT"; \
			cat "$$f" >> "$$OUT"; printf "\n\n" >> "$$OUT"; \
		fi; \
	done; \
	$(call print_dump_stats,$$OUT)

## dump-env: Zrzut informacji o sprzęcie, architekturze OS, wersjach narzędzi i środowisku IDE
dump-env:
	$(call print_banner,make dump-env)
	@mkdir -p $(DUMP_ENV_DIR); OUT="$(DUMP_ENV_DIR)/environment.txt"; rm -f "$$OUT"; \
	echo "=== ŚRODOWISKO SYSTEMOWE I SPRZĘTOWE ($(shell date)) ===" > "$$OUT"; \
	printf "System operacyjny : %s\n" "$$(uname -srm)" >> "$$OUT"; \
	if [ "$$(uname -s)" = "Darwin" ]; then \
		printf "Wersja macOS      : %s\n" "$$(sw_vers -productVersion 2>/dev/null)" >> "$$OUT"; \
	fi; \
	printf "Powłoka ($$SHELL)   : %s\n" "$$SHELL" >> "$$OUT"; \
	printf "Terminal ($$TERM)   : %s (%s)\n\n" "$$TERM" "$$TERM_PROGRAM" >> "$$OUT"; \
	echo "=== WERSJE NARZĘDZI TOOLCHAINU ===" >> "$$OUT"; \
	for t in alr gprbuild gnatprove gnatcov git gh python3 make; do \
		if command -v $$t >/dev/null 2>&1; then \
			printf "%-12s: %s\n" "$$t" "$$($$t --version 2>&1 | head -n 1)" >> "$$OUT"; \
		fi; \
	done; \
	$(call print_dump_stats,$$OUT)

## dump-headers: Zrzut wyłącznie samych nagłówków plików Ada do audytu spójności
dump-headers:
	$(call print_banner,make dump-headers)
	@mkdir -p $(DUMP_CODE_DIR); OUT="$(DUMP_CODE_DIR)/headers.txt"; rm -f "$$OUT"; \
	find src tests -type f \( -name "*.ads" -o -name "*.adb" \) | sort | while read -r f; do \
		printf "================================================================================\n" >> "$$OUT"; \
		printf "FILE: %s\n" "$$f" >> "$$OUT"; \
		printf "================================================================================\n" >> "$$OUT"; \
		awk 'NR==1 && /^--  ={3,}/{h=1;print;next} h{print;if(/^--  ={3,}/){exit}}' "$$f" >> "$$OUT"; \
		printf "\n\n" >> "$$OUT"; \
	done; \
	$(call print_dump_stats,$$OUT)

## dump-clean: Usuwa wygenerowane pliki ze wszystkich podkatalogów dump-txt/
dump-clean:
	@echo "$(C_YELLOW)==> Czyszczenie katalogu zrzutów $(DUMP_DIR)...$(C_RESET)"
	@$(RM) $(DUMP_DIR)
	@echo "$(C_GREEN)==> Katalog $(DUMP_DIR) został usunięty.$(C_RESET)"

.PHONY: dump dump-full dump-list dump-src dump-ads dump-adb dump-dir dump-tests \
        dump-makefile dump-make dump-project dump-env dump-headers dump-clean
