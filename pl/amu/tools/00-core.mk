#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Moduł rdzenia AMU. Definiuje kolory terminala, makra
#                    bannera AMU v2.2.1, kroki łańcucha oraz pomiary czasu.
#  -----------------------------------------------------------------------------
#  PATH:             pl/amu/tools/00-core.mk
#  CREATED:          2026-12-14
#  =============================================================================

#  -----------------------------------------------------------------------------
#  SEKCJA: Kolory ANSI i formatowanie terminala
#  -----------------------------------------------------------------------------
C_RESET  := \033[0m
C_BLUE   := \033[34;1m
C_GREEN  := \033[32;1m
C_YELLOW := \033[33;1m
C_RED    := \033[31;1m
C_CYAN   := \033[36;1m
C_GRAY   := \033[90m

#  -----------------------------------------------------------------------------
#  SEKCJA: Makra bannera, etapów wykonania i weryfikacji .gpr
#  -----------------------------------------------------------------------------
define print_banner
	@if [ -z "$$AMU_BANNER_SHOWN" ] && [ -z "$$BANNER_SHOWN" ]; then \
		printf "$(C_CYAN)╔══════════════════════════════════════════════════════════════════════════════╗\n"; \
		printf "║             Ada Makefile Utils Framework (AMU)  v. 2.2.1 – 2026              ║\n"; \
		printf "╚══════════════════════════════════════════════════════════════════════════════╝$(C_RESET)\n"; \
		printf "$(C_GREEN)CEL:$(C_RESET) $(C_BLUE)%s$(C_RESET)\n\n" "$1"; \
		export AMU_BANNER_SHOWN=1; \
	fi
endef

define check_gpr
	@if [ -z "$(GPR_FILE)" ] || [ ! -f "$(GPR_FILE)" ]; then \
		printf "$(C_RED)BŁĄD: Nie wykryto pliku projektu (*.gpr) w korzeniu.$(C_RESET)\n"; \
		printf "$(C_YELLOW)Wskazówka: Zainicjuj projekt przez 'make setup-project' lub 'make amu-install'.$(C_RESET)\n"; \
		exit 1; \
	fi
endef

IS_LIBRARY := $(shell grep -qi '^[[:space:]]*library[[:space:]]\+project' "$(GPR_FILE)" 2>/dev/null && echo 1 || echo 0)

define check_amu_updates
	@if [ -z "$$AMU_BANNER_SHOWN" ] && [ -z "$$BANNER_SHOWN" ] && [ -t 0 ] && [ -t 1 ] && [ -f "$(AMU_SCRIPTS_DIR)/amu-check-update.py" ] && command -v python3 >/dev/null 2>&1; then \
		python3 "$(AMU_SCRIPTS_DIR)/amu-check-update.py" --project-dir "$(CURDIR)" --mode passive || true; \
	fi
endef
