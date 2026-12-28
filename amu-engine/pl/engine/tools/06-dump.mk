#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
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
DUMP_CODE_DIR   := $(ACTIVE_SNAP)
DUMP_TESTS_DIR  := $(ACTIVE_SNAP)
DUMP_MAKE_DIR   := $(ACTIVE_SNAP)
DUMP_PROJ_DIR   := $(ACTIVE_SNAP)
DUMP_ENV_DIR    := $(ACTIVE_SNAP)

define print_dump_stats
	if [ -f "$1" ]; then \
		_lines=$$(wc -l < "$1" | tr -d ' '); \
		_bytes=$$(wc -c < "$1" | tr -d ' '); \
		_kb=$$(awk "BEGIN {printf \"%.1f\", $$_bytes/1024}"); \
		_tokens=$$(( _lines * 7 )); \
		printf "  $(C_GREEN)Plik docelowy : $(C_RESET)%s\n" "$1"; \
		if [ "$(CLIP)" = "1" ]; then \
			if command -v pbcopy >/dev/null 2>&1; then pbcopy < "$1"; \
			elif command -v wl-copy >/dev/null 2>&1; then wl-copy < "$1"; \
			elif command -v xclip >/dev/null 2>&1; then xclip -selection clipboard < "$1"; fi; \
		fi; \
		printf "  $(C_GRAY)Liczba linii  : %s | Rozmiar: %s KB | Szacowane tokeny AI: ~%s$(C_RESET)\n\n" "$$_lines" "$$_kb" "$$_tokens"; \
	fi
endef

## dump: Interaktywne menu wyboru zrzutu kontekstu projektu
dump:
	$(call print_banner,make dump)
	@printf "%s\n" \
		"1.  Pełny zrzut kodu i konfiguracji (dump-full)" \
		"2.  Tylko kod źródłowy aplikacji (dump-src)" \
		"3.  Tylko specyfikacje pakietów .ads (dump-ads)" \
		"4.  Tylko implementacje pakietów .adb (dump-adb)" \
		"5.  Wybrany podkatalog z src/ (dump-dir)" \
		"6.  Własna lista plików wklejona z AI (dump-list)" \
		"7.  Pakiety i uprząż testowa (dump-tests)" \
		"8.  Dane i konfiguracja z data/ (dump-data)" \
		"9.  Drzewo plików projektu (dump-tree)" \
		"10. System automatyzacji Makefile (dump-makefile)" \
		"11. Metadane projektu i dokumentacja (dump-project)" \
		"12. Konfiguracja edytorów i formaterów (dump-editor)" \
		"13. Środowisko, sprzęt i narzędzia (dump-env)" \
		"14. Audyt nagłówków plików Ada (dump-headers)" \
	| if command -v fzf >/dev/null 2>&1; then \
		choice=$$(fzf --prompt="Wybierz typ zrzutu > " --height=55% --reverse); \
		case "$$choice" in \
			1.*)  $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 dump-full ;; \
			2.*)  $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 dump-src ;; \
			3.*)  $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 dump-ads ;; \
			4.*)  $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 dump-adb ;; \
			5.*)  $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 dump-dir ;; \
			6.*)  $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 dump-list ;; \
			7.*)  $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 dump-tests ;; \
			8.*)  $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 dump-data ;; \
			9.*)  $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 dump-tree ;; \
			10.*) $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 dump-makefile ;; \
			11.*) $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 dump-project ;; \
			12.*) $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 dump-editor ;; \
			13.*) $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 dump-env ;; \
			14.*) $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 dump-headers ;; \
		esac; \
	else \
		while true; do \
			printf "\nWybierz numer opcji (1-14, 0=anuluj): "; if ! read -r ans; then [ -t 0 ] && { printf "\nPrzerwano / Aborted (Ctrl+D).\n"; exit 130; } || ans="0"; fi; \
			case "$$ans" in \
				0|q|Q) break ;; \
			1)  $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 dump-full; break ;; \
			2)  $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 dump-src; break ;; \
			3)  $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 dump-ads; break ;; \
			4)  $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 dump-adb; break ;; \
			5)  $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 dump-dir; break ;; \
			6)  $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 dump-list; break ;; \
			7)  $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 dump-tests; break ;; \
			8)  $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 dump-data; break ;; \
			9)  $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 dump-tree; break ;; \
			10) $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 dump-makefile; break ;; \
			11) $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 dump-project; break ;; \
			12) $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 dump-editor; break ;; \
			13) $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 dump-env; break ;; \
				14) $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 dump-headers; break ;; \
				*) printf "$(C_YELLOW)  Nieprawidłowy wybór — wpisz 1-14 lub 0.$(C_RESET)\n" ;; \
			esac; \
		done; \
	fi

## dump-full: Pełny zrzut kodu src/ + alire.toml + *.gpr + *.adc (Opcja: COMPACT=1)
dump-full dump-all:
	$(call print_banner,make dump-full)
	@mkdir -p $(DUMP_CODE_DIR)
	@OUT="$(DUMP_CODE_DIR)/full.txt"; rm -f "$$OUT"; \
	printf "$(C_BLUE)==> Generowanie pełnego zrzutu kodu i konfiguracji "; \
	printf "(COMPACT=$(COMPACT))...$(C_RESET)\n"; \
	printf "    $(C_GRAY)Zawiera: alire.toml, *.gpr, data/configs/*.adc oraz wszystkie pliki "; \
	printf "src/$(C_RESET)\n"; \
	printf "=== WZORZEC NAGŁÓWKA PLIKU ADA (RAMKA 80 ZNAKÓW) ===\n" >> "$$OUT"; \
	printf -- "--  ============================================================================\n" >> "$$OUT"; \
	printf -- "--  PROJECT:          %s\n" "$(PROJECT_NAME)" >> "$$OUT"; \
	printf -- "--  AUTHOR:           %s\n" "$(AUTHOR)" >> "$$OUT"; \
	printf -- "--  LICENSE:          %s\n" "$(LICENSE)" >> "$$OUT"; \
	printf -- "--  ============================================================================\n\n" >> "$$OUT"; \
	for cfg in $(WORK_DIR)/alire.toml $(WORK_DIR)/$(ACTIVE_GPR) $$(find $(WORK_DIR)/data/configs -name "*.adc" 2>/dev/null | sort); do \
		if [ -f "$$cfg" ]; then \
			printf "================================================================================\n" >> "$$OUT"; \
			printf "FILE: %s\n" "$$cfg" >> "$$OUT"; \
			printf "================================================================================\n" >> "$$OUT"; \
			cat "$$cfg" >> "$$OUT"; printf "\n\n" >> "$$OUT"; \
		fi; \
	done; \
	find $(WORK_DIR)/src -type f \( -name "*.ads" -o -name "*.adb" \) 2>/dev/null | sort | while read -r f; do \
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

## dump-list: Zrzut precyzyjnej listy plików wklejonej z terminala (zakończ pustą linią)
dump-list:
	$(call print_banner,make dump-list)
	@mkdir -p $(DUMP_CODE_DIR)
	@OUT="$(DUMP_CODE_DIR)/custom_list.txt"; rm -f "$$OUT"; \
	printf "$(C_YELLOW)Wklej listę ścieżek plików (zakończ pustą linią [Enter]):$(C_RESET)\n"; \
	FILES_LIST=(); \
	while IFS= read -r line; do \
		line=$$(printf '%s' "$$line" | sed 's/^[ \t]*-[ \t]*//; s/^[ \t]*//; s/[ \t]*$$//; s/^\.\///'); \
		[ -z "$$line" ] && break; \
		FILES_LIST+=("$$line"); \
	done; \
	if [ $${#FILES_LIST[@]} -eq 0 ]; then printf "$(C_RED)Brak plików do zrzutu.$(C_RESET)\n"; exit 0; fi; \
	for f in "$${FILES_LIST[@]}"; do \
		if [ -f "$$f" ]; then \
			printf "================================================================================\n" >> "$$OUT"; \
			printf "FILE: %s\n" "$$f" >> "$$OUT"; \
			printf "================================================================================\n" >> "$$OUT"; \
			awk 'NR==1 && /^--  ={3,}/{h=1;next} h{if(/^--  ={3,}/){h=0;next}next} {print}' "$$f" >> "$$OUT"; \
			printf "\n\n" >> "$$OUT"; \
			printf "  $(C_GREEN)[OK]$(C_RESET) %s\n" "$$f"; \
		else \
			printf "  $(C_YELLOW)[Pominięto - brak pliku]$(C_RESET) %s\n" "$$f"; \
		fi; \
	done; \
	$(call print_dump_stats,$$OUT)

## dump-src: Zrzut kodu z katalogu src/ (KIND=all|ads|adb)
dump-src:
	$(call print_banner,make dump-src)
	@mkdir -p $(DUMP_CODE_DIR)
	@OUT="$(DUMP_CODE_DIR)/src.txt"; rm -f "$$OUT"; \
	KIND_FLAG="$(KIND)"; [ -z "$$KIND_FLAG" ] && KIND_FLAG="all"; \
	printf "$(C_BLUE)==> Generowanie zrzutu src/ [zakres: %s]...$(C_RESET)\n" "$$KIND_FLAG"; \
	case "$$KIND_FLAG" in \
		ads) PATTERN="-name *.ads" ;; \
		adb) PATTERN="-name *.adb" ;; \
		*)   PATTERN="\( -name *.ads -o -name *.adb \)" ;; \
	esac; \
	eval "find $(WORK_DIR)/src -type f $$PATTERN 2>/dev/null" | sort | while read -r f; do \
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
		printf "Dostępne podkatalogi w src/:\n"; \
		find $(WORK_DIR)/src -mindepth 1 -maxdepth 1 -type d | sed 's|^src/||' | sort | cat -n; \
		printf "$(C_CYAN)Wpisz nazwę podkatalogu: $(C_RESET)"; read -r D; \
	fi; \
	if [ ! -d "$(WORK_DIR)/src/$$D" ]; then printf "$(C_RED)Brak katalogu src/%s$(C_RESET)\n" "$$D"; exit 1; fi; \
	mkdir -p $(DUMP_CODE_DIR); OUT="$(DUMP_CODE_DIR)/$$D.txt"; rm -f "$$OUT"; \
	find "$(WORK_DIR)/src/$$D" -type f \( -name "*.ads" -o -name "*.adb" \) | sort | while read -r f; do \
		printf "================================================================================\n" >> "$$OUT"; \
		printf "FILE: %s\n" "$$f" >> "$$OUT"; \
		printf "================================================================================\n" >> "$$OUT"; \
		awk 'NR==1 && /^--  ={3,}/{h=1;next} h{if(/^--  ={3,}/){h=0;next}next} {print}' "$$f" >> "$$OUT"; \
		printf "\n\n" >> "$$OUT"; \
	done; \
	$(call print_dump_stats,$$OUT)

## dump-src-data: Łączony zrzut kodu src/ oraz zasobów/konfiguracji data/
dump-src-data:
	$(call print_banner,make dump-src-data)
	@mkdir -p $(DUMP_CODE_DIR); OUT="$(DUMP_CODE_DIR)/src-data.txt"; rm -f "$$OUT"; \
	find $(WORK_DIR)/src -type f \( -name "*.ads" -o -name "*.adb" \) 2>/dev/null | sort | while read -r f; do \
		printf "================================================================================\nFILE: %s\n================================================================================\n" "$$f" >> "$$OUT"; \
		awk 'NR==1 && /^--  ={3,}/{h=1;next} h{if(/^--  ={3,}/){h=0;next}next} {print}' "$$f" >> "$$OUT"; printf "\n\n" >> "$$OUT"; \
	done; \
	find $(WORK_DIR)/data -type f \( -name "*.adc" -o -name "*.toml" -o -name "*.json" -o -name "*.sql" -o -name "*.md" -o -name "*.txt" \) 2>/dev/null | sort | while read -r f; do \
		printf "================================================================================\nFILE: %s\n================================================================================\n" "$$f" >> "$$OUT"; \
		cat "$$f" >> "$$OUT"; printf "\n\n" >> "$$OUT"; \
	done; \
	$(call print_dump_stats,$$OUT)

## dump-tests: Zrzut uprzęży testowej i przypadków AUnit (tests/)
dump-tests:
	$(call print_banner,make dump-tests)
	@mkdir -p $(DUMP_TESTS_DIR); OUT="$(DUMP_TESTS_DIR)/tests.txt"; rm -f "$$OUT"; \
	printf "$(C_BLUE)==> Generowanie zrzutu testów jednostkowych (tests/)...$(C_RESET)\n"; \
	find $(WORK_DIR)/tests -type f \( -name "*.gpr" -o -name "*.ads" -o -name "*.adb" \) 2>/dev/null | sort | while read -r f; do \
		printf "================================================================================\n" >> "$$OUT"; \
		printf "FILE: %s\n" "$$f" >> "$$OUT"; \
		printf "================================================================================\n" >> "$$OUT"; \
		cat "$$f" >> "$$OUT"; printf "\n\n" >> "$$OUT"; \
	done; \
	$(call print_dump_stats,$$OUT)

## dump-data: Zrzut konfiguracji i tekstów z katalogu data/ (.adc, .toml, .json, .sql, .md)
dump-data:
	$(call print_banner,make dump-data)
	@mkdir -p $(DUMP_PROJ_DIR); OUT="$(DUMP_PROJ_DIR)/data.txt"; rm -f "$$OUT"; \
	printf "$(C_BLUE)==> Generowanie zrzutu konfiguracji i zasobów tekstowych "; \
	printf "(data/)...$(C_RESET)\n"; \
	find $(WORK_DIR)/data -type f \( -name "*.adc" -o -name "*.toml" -o -name "*.json" -o -name "*.sql" -o -name "*.md" -o -name "*.txt" \) 2>/dev/null | sort | while read -r f; do \
		printf "================================================================================\n" >> "$$OUT"; \
		printf "FILE: %s\n" "$$f" >> "$$OUT"; \
		printf "================================================================================\n" >> "$$OUT"; \
		cat "$$f" >> "$$OUT"; printf "\n\n" >> "$$OUT"; \
	done; \
	$(call print_dump_stats,$$OUT)

## dump-editor: Zrzut konfiguracji edytora i formatowania (.editorconfig, .clang-format, .cz.toml, .gitignore)
dump-editor:
	$(call print_banner,make dump-editor)
	@mkdir -p $(DUMP_PROJ_DIR); OUT="$(DUMP_PROJ_DIR)/editor.txt"; rm -f "$$OUT"; \
	printf "$(C_BLUE)==> Generowanie zrzutu konfiguracji edytora i Git...$(C_RESET)\n"; \
	for f in .editorconfig .clang-format .cz.toml .gitignore .gitmodules; do \
		if [ -f "$$f" ]; then \
			printf "================================================================================\n" >> "$$OUT"; \
			printf "FILE: %s\n" "$$f" >> "$$OUT"; \
			printf "================================================================================\n" >> "$$OUT"; \
			cat "$$f" >> "$$OUT"; printf "\n\n" >> "$$OUT"; \
		fi; \
	done; \
	$(call print_dump_stats,$$OUT)

## dump-tree: Zrzut drzewa istotnych plików projektu (bez artefaktów kompilacji)
dump-tree:
	$(call print_banner,make dump-tree)
	@mkdir -p $(DUMP_PROJ_DIR); OUT="$(DUMP_PROJ_DIR)/tree.txt"; rm -f "$$OUT"; \
	printf "$(C_BLUE)==> Generowanie drzewa plików projektu...$(C_RESET)\n"; \
	printf "=== DRZEWO PLIKÓW PROJEKTU %s (%s) ===\n\n" "$(PROJECT_NAME)" "$$(date)" > "$$OUT"; \
	if command -v tree >/dev/null 2>&1; then \
		tree -I '.git|obj|bin|lib|alire|gnatcov_rts|coverage_report|dump-txt|.idea' >> "$$OUT"; \
	else \
		find . -not -path '*/.*' -not -path './obj*' -not -path './bin*' -not -path './lib*' \
			-not -path './alire*' -not -path './$(DUMP_DIR)*' | sort >> "$$OUT"; \
	fi; \
	$(call print_dump_stats,$$OUT)

## dump-tree-dir: Zrzut wyłącznie samej struktury katalogów projektu
dump-tree-dir:
	$(call print_banner,make dump-tree-dir)
	@mkdir -p $(DUMP_PROJ_DIR); OUT="$(DUMP_PROJ_DIR)/tree_dirs.txt"; rm -f "$$OUT"; \
	printf "$(C_BLUE)==> Generowanie struktury katalogów projektu...$(C_RESET)\n"; \
	printf "=== STRUKTURA KATALOGÓW %s (%s) ===\n\n" "$(PROJECT_NAME)" "$$(date)" > "$$OUT"; \
	find . -type d -not -path '*/.*' -not -path './obj*' -not -path './bin*' -not -path './lib*' \
		-not -path './alire*' -not -path './$(DUMP_DIR)*' | sort >> "$$OUT"; \
	$(call print_dump_stats,$$OUT)

## dump-makefile: Zrzut pliku Makefile oraz modułów frameworka amu/tools/
dump-makefile dump-make:
	$(call print_banner,make dump-makefile)
	@mkdir -p $(DUMP_MAKE_DIR); OUT="$(DUMP_MAKE_DIR)/makefile.txt"; rm -f "$$OUT"; \
	printf "$(C_BLUE)==> Generowanie zrzutu systemu automatyzacji Makefile...$(C_RESET)\n"; \
	for f in Makefile $$(find amu/tools -name "*.mk" 2>/dev/null | sort) $$(find amu-engine/pl/engine/tools -name "*.mk" 2>/dev/null | sort); do \
		if [ -f "$$f" ]; then \
			printf "================================================================================\n" >> "$$OUT"; \
			printf "FILE: %s\n" "$$f" >> "$$OUT"; \
			printf "================================================================================\n" >> "$$OUT"; \
			cat "$$f" >> "$$OUT"; printf "\n\n" >> "$$OUT"; \
		fi; \
	done; \
	$(call print_dump_stats,$$OUT)

## dump-project: Zrzut dokumentacji i metadanych projektu (README, ROADMAP, VERSION, LICENSE, alire, gpr)
dump-project:
	$(call print_banner,make dump-project)
	@mkdir -p $(DUMP_PROJ_DIR); OUT="$(DUMP_PROJ_DIR)/project.txt"; rm -f "$$OUT"; \
	printf "$(C_BLUE)==> Generowanie zrzutu metadanych i dokumentacji projektu...$(C_RESET)\n"; \
	for f in README.md ROADMAP.md CONTRIBUTING.md VERSION LICENSE NOTICE alire.toml $(GPR_FILE); do \
		if [ -f "$$f" ]; then \
			printf "================================================================================\n" >> "$$OUT"; \
			printf "FILE: %s\n" "$$f" >> "$$OUT"; \
			printf "================================================================================\n" >> "$$OUT"; \
			cat "$$f" >> "$$OUT"; printf "\n\n" >> "$$OUT"; \
		fi; \
	done; \
	$(call print_dump_stats,$$OUT)

## dump-env: Zrzut informacji o sprzęcie, architekturze OS, wersjach narzędzi i powłoce
dump-env:
	$(call print_banner,make dump-env)
	@mkdir -p $(DUMP_ENV_DIR); OUT="$(DUMP_ENV_DIR)/environment.txt"; rm -f "$$OUT"; \
	printf "$(C_BLUE)==> Zbieranie diagnostyki środowiska systemowego...$(C_RESET)\n"; \
	printf "=== ŚRODOWISKO SYSTEMOWE I SPRZĘTOWE (%s) ===\n" "$$(date)" > "$$OUT"; \
	printf "System operacyjny : %s\n" "$$(uname -srm)" >> "$$OUT"; \
	if [ "$$(uname -s)" = "Darwin" ]; then \
		printf "Wersja macOS      : %s\n" "$$(sw_vers -productVersion 2>/dev/null)" >> "$$OUT"; \
	fi; \
	printf "Powłoka ($$SHELL)   : %s\n" "$$SHELL" >> "$$OUT"; \
	printf "Terminal ($$TERM)   : %s (%s)\n\n" "$$TERM" "$$TERM_PROGRAM" >> "$$OUT"; \
	printf "=== WERSJE NARZĘDZI TOOLCHAINU ===\n" >> "$$OUT"; \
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
	printf "$(C_BLUE)==> Audyt nagłówków plików Ada w src/ i tests/...$(C_RESET)\n"; \
	find $(WORK_DIR)/src tests -type f \( -name "*.ads" -o -name "*.adb" \) 2>/dev/null | sort | while read -r f; do \
		printf "================================================================================\n" >> "$$OUT"; \
		printf "FILE: %s\n" "$$f" >> "$$OUT"; \
		printf "================================================================================\n" >> "$$OUT"; \
		awk 'NR==1 && /^--  ={3,}/{h=1;print;next} h{print;if(/^--  ={3,}/){exit}}' "$$f" >> "$$OUT"; \
		printf "\n\n" >> "$$OUT"; \
	done; \
	$(call print_dump_stats,$$OUT)

## dump-clean: Usuwa wygenerowane pliki ze wszystkich podkatalogów dump-txt/
dump-clean clean-dump:
	$(call print_banner,make dump-clean)
	@printf "$(C_YELLOW)==> Czyszczenie katalogu zrzutów $(DUMP_DIR)...$(C_RESET)\n"
	@if [ "$(ALL)" = "1" ]; then \
		$(RM) $(DUMP_DIR) context.txt; \
	else \
		$(RM) $(DUMP_DIR)/snapshots $(DUMP_DIR)/build context.txt; \
	fi
	@printf "$(C_GREEN)==> Katalog $(DUMP_DIR) został usunięty.$(C_RESET)\n"

.PHONY: dump dump-full dump-all dump-list dump-src dump-ads dump-adb dump-dir \
        dump-tests dump-data dump-src-data dump-editor dump-tree dump-tree-dir \
        dump-makefile dump-make dump-project dump-env dump-headers dump-clean clean-dump
