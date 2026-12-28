#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Moduł zarządzania bibliotekami zewnętrznymi w vendor/ i kopiami.
#  -----------------------------------------------------------------------------
#  PATH:             amu-engine/pl/engine/tools/10-vendor.mk
#  CREATED:          2026-12-23
#  =============================================================================

VENDOR_PY := $(AMU_SCRIPTS_DIR)/amu-vendor.py

## vendor-list: Lista bibliotek vendor/ + Alire, rozmiar i kopie zapasowe (alias: vendor-status)
vendor-list vendor-status:
	$(call print_banner,make vendor-list)
	@if command -v python3 >/dev/null 2>&1 && [ -f "$(VENDOR_PY)" ]; then \
		python3 -B "$(VENDOR_PY)" --project-dir "$(CURDIR)" list; \
	else \
		printf "$(C_YELLOW)Wymagany python3 oraz skrypt amu/scripts/amu-vendor.py.$(C_RESET)\n"; \
	fi

## vendor-scan: Skanuje katalog vendor/, alire.toml i *.gpr (rejestruje ręcznie wrzucone)
vendor-scan:
	$(call print_banner,make vendor-scan)
	@if command -v python3 >/dev/null 2>&1 && [ -f "$(VENDOR_PY)" ]; then \
		python3 -B "$(VENDOR_PY)" --project-dir "$(CURDIR)" scan $(if $(filter 1,$(AUTO)),--yes,); \
	else \
		printf "$(C_YELLOW)Wymagany python3 oraz skrypt amu/scripts/amu-vendor.py.$(C_RESET)\n"; \
	fi

## vendor-add: Dodaje bibliotekę z katalogu AMU lub URL GitHub (LIB=x | URL=x | MODE=vendor|alire|submodule)
vendor-add:
	$(call print_banner,make vendor-add)
	@if command -v python3 >/dev/null 2>&1 && [ -f "$(VENDOR_PY)" ]; then \
		python3 -B "$(VENDOR_PY)" --project-dir "$(CURDIR)" add \
			$(if $(LIB),--lib "$(LIB)",) \
			$(if $(URL),--url "$(URL)",) \
			$(if $(BRANCH),--branch "$(BRANCH)",) \
			$(if $(MODE),--mode "$(MODE)",) \
			$(if $(OFFLINE_SRC),--offline-src "$(OFFLINE_SRC)",) \
			$(if $(filter 1,$(AUTO)),--yes,); \
	else \
		printf "$(C_YELLOW)Wymagany python3 oraz skrypt amu/scripts/amu-vendor.py.$(C_RESET)\n"; \
	fi

## vendor-check: Sprawdza w sieci, czy biblioteki vendor/ mają nowsze wersje (fail-safe)
vendor-check:
	$(call print_banner,make vendor-check)
	@if command -v python3 >/dev/null 2>&1 && [ -f "$(VENDOR_PY)" ]; then \
		python3 -B "$(VENDOR_PY)" --project-dir "$(CURDIR)" check $(if $(LIB),--lib "$(LIB)",); \
	else \
		printf "$(C_YELLOW)Wymagany python3 oraz skrypt amu/scripts/amu-vendor.py.$(C_RESET)\n"; \
	fi

## vendor-update: Aktualizuje bibliotekę z diffem i kopią w dump-txt/backup/vendor/ (LIB=x)
vendor-update:
	$(call print_banner,make vendor-update)
	@if command -v python3 >/dev/null 2>&1 && [ -f "$(VENDOR_PY)" ]; then \
		python3 -B "$(VENDOR_PY)" --project-dir "$(CURDIR)" update \
			$(if $(LIB),--lib "$(LIB)",) \
			$(if $(OFFLINE_SRC),--offline-src "$(OFFLINE_SRC)",) \
			$(if $(filter 1,$(AUTO)),--yes,); \
	else \
		printf "$(C_YELLOW)Wymagany python3 oraz skrypt amu/scripts/amu-vendor.py.$(C_RESET)\n"; \
	fi

## vendor-remove: Odpina i usuwa bibliotekę z vendor/ (backup + czyszczenie alire.toml/*.gpr)
vendor-remove:
	$(call print_banner,make vendor-remove)
	@if command -v python3 >/dev/null 2>&1 && [ -f "$(VENDOR_PY)" ]; then \
		python3 -B "$(VENDOR_PY)" --project-dir "$(CURDIR)" remove \
			$(if $(LIB),--lib "$(LIB)",) \
			$(if $(filter 1,$(AUTO)),--yes,); \
	else \
		printf "$(C_YELLOW)Wymagany python3 oraz skrypt amu/scripts/amu-vendor.py.$(C_RESET)\n"; \
	fi

## vendor-rollback: Przywraca poprzednią wersję biblioteki z kopii zapasowej (LIB=x)
vendor-rollback:
	$(call print_banner,make vendor-rollback)
	@if command -v python3 >/dev/null 2>&1 && [ -f "$(VENDOR_PY)" ]; then \
		python3 -B "$(VENDOR_PY)" --project-dir "$(CURDIR)" rollback \
			$(if $(LIB),--lib "$(LIB)",) \
			$(if $(filter 1,$(AUTO)),--yes,); \
	else \
		printf "$(C_YELLOW)Wymagany python3 oraz skrypt amu/scripts/amu-vendor.py.$(C_RESET)\n"; \
	fi

## vendor-backup-list: Lista zapisanych kopii zapasowych bibliotek vendor/ i ich rozmiar
vendor-backup-list:
	$(call print_banner,make vendor-backup-list)
	@if command -v python3 >/dev/null 2>&1 && [ -f "$(VENDOR_PY)" ]; then \
		python3 -B "$(VENDOR_PY)" --project-dir "$(CURDIR)" backup-list $(if $(LIB),--lib "$(LIB)",); \
	else \
		printf "$(C_YELLOW)Wymagany python3 oraz skrypt amu/scripts/amu-vendor.py.$(C_RESET)\n"; \
	fi

## vendor-backup-clean: Usuwa stare kopie zapasowe vendor/ (LIB=x | KEEP=1 | ALL=1 | CONFIRM=1)
vendor-backup-clean:
	$(call print_banner,make vendor-backup-clean)
	@if command -v python3 >/dev/null 2>&1 && [ -f "$(VENDOR_PY)" ]; then \
		python3 -B "$(VENDOR_PY)" --project-dir "$(CURDIR)" backup-clean \
			$(if $(LIB),--lib "$(LIB)",) \
			$(if $(KEEP),--keep "$(KEEP)",) \
			$(if $(filter 1,$(ALL)),--all,) \
			$(if $(filter 1,$(CONFIRM)),--yes,); \
	else \
		printf "$(C_YELLOW)Wymagany python3 oraz skrypt amu/scripts/amu-vendor.py.$(C_RESET)\n"; \
	fi

## help-vendor: Pomoc dla poleceń zarządzania bibliotekami zewnętrznymi vendor/
help-vendor:
	$(call print_banner,make help-vendor)
	@printf "$(C_BLUE)=== ZARZĄDZANIE BIBLIOTEKAMI ZEWNĘTRZNYMI (vendor/) ===$(C_RESET)\n\n"
	@printf "  $(C_GREEN)make vendor-list$(C_RESET)          - Lista bibliotek vendor/ + Alire, rozmiar i kopie zapasowe (alias: vendor-status)\n"
	@printf "  $(C_GREEN)make vendor-scan$(C_RESET)          - Skanuje katalog vendor/, alire.toml i *.gpr (rejestruje ręcznie wrzucone)\n"
	@printf "  $(C_GREEN)make vendor-add$(C_RESET)           - Dodaje bibliotekę z katalogu AMU lub URL GitHub (LIB=x | URL=x | MODE=vendor|alire|submodule)\n"
	@printf "  $(C_GREEN)make vendor-check$(C_RESET)         - Sprawdza w sieci, czy biblioteki vendor/ mają nowsze wersje (fail-safe)\n"
	@printf "  $(C_GREEN)make vendor-update$(C_RESET)        - Aktualizuje bibliotekę z diffem i kopią w dump-txt/backup/vendor/ (LIB=x)\n"
	@printf "  $(C_GREEN)make vendor-remove$(C_RESET)        - Odpina i usuwa bibliotekę z vendor/ (LIB=x | AUTO=1)\n"
	@printf "  $(C_GREEN)make vendor-rollback$(C_RESET)      - Przywraca poprzednią wersję biblioteki z kopii zapasowej (LIB=x)\n"
	@printf "  $(C_CYAN)make vendor-backup-list$(C_RESET)   - Lista zapisanych kopii zapasowych bibliotek vendor/ i ich rozmiar\n"
	@printf "  $(C_CYAN)make vendor-backup-clean$(C_RESET)  - Usuwa stare kopie zapasowe vendor/ (LIB=x | KEEP=1 | ALL=1 | CONFIRM=1)\n\n"
	@printf "$(C_GRAY)  Przykłady: make vendor-add LIB=flyology_tui | make vendor-add URL=https://github.com/owner/repo | make vendor-backup-clean KEEP=1$(C_RESET)\n"

.PHONY: vendor-list vendor-status vendor-scan vendor-add vendor-check vendor-update \
        vendor-remove vendor-rollback vendor-backup-list vendor-backup-clean help-vendor
