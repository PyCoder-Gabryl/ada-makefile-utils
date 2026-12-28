#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Module for managing external libraries in vendor/ and backups.
#  -----------------------------------------------------------------------------
#  PATH:             amu-engine/en/engine/tools/10-vendor.mk
#  CREATED:          2026-12-23
#  =============================================================================

VENDOR_PY := $(AMU_SCRIPTS_DIR)/amu-vendor.py

## vendor-list: List vendor/ + Alire libraries, size and backups (alias: vendor-status)
vendor-list vendor-status:
	$(call print_banner,make vendor-list)
	@if command -v python3 >/dev/null 2>&1 && [ -f "$(VENDOR_PY)" ]; then \
		python3 -B "$(VENDOR_PY)" --project-dir "$(CURDIR)" list; \
	else \
		printf "$(C_YELLOW)Requires python3 and amu/scripts/amu-vendor.py.$(C_RESET)\n"; \
	fi

## vendor-scan: Scan vendor/, alire.toml and *.gpr (adopt manually dropped directories)
vendor-scan:
	$(call print_banner,make vendor-scan)
	@if command -v python3 >/dev/null 2>&1 && [ -f "$(VENDOR_PY)" ]; then \
		python3 -B "$(VENDOR_PY)" --project-dir "$(CURDIR)" scan $(if $(filter 1,$(AUTO)),--yes,); \
	else \
		printf "$(C_YELLOW)Requires python3 and amu/scripts/amu-vendor.py.$(C_RESET)\n"; \
	fi

## vendor-add: Add a library from AMU catalog or GitHub URL (LIB=x | URL=x | MODE=vendor|alire|submodule)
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
		printf "$(C_YELLOW)Requires python3 and amu/scripts/amu-vendor.py.$(C_RESET)\n"; \
	fi

## vendor-check: Check upstream for newer vendor/ library versions (fail-safe)
vendor-check:
	$(call print_banner,make vendor-check)
	@if command -v python3 >/dev/null 2>&1 && [ -f "$(VENDOR_PY)" ]; then \
		python3 -B "$(VENDOR_PY)" --project-dir "$(CURDIR)" check $(if $(LIB),--lib "$(LIB)",); \
	else \
		printf "$(C_YELLOW)Requires python3 and amu/scripts/amu-vendor.py.$(C_RESET)\n"; \
	fi

## vendor-update: Update a library with diff and backup in dump-txt/backup/vendor/ (LIB=x)
vendor-update:
	$(call print_banner,make vendor-update)
	@if command -v python3 >/dev/null 2>&1 && [ -f "$(VENDOR_PY)" ]; then \
		python3 -B "$(VENDOR_PY)" --project-dir "$(CURDIR)" update \
			$(if $(LIB),--lib "$(LIB)",) \
			$(if $(OFFLINE_SRC),--offline-src "$(OFFLINE_SRC)",) \
			$(if $(filter 1,$(AUTO)),--yes,); \
	else \
		printf "$(C_YELLOW)Requires python3 and amu/scripts/amu-vendor.py.$(C_RESET)\n"; \
	fi

## vendor-remove: Detach and remove a vendor/ library (backup + clean alire.toml/*.gpr)
vendor-remove:
	$(call print_banner,make vendor-remove)
	@if command -v python3 >/dev/null 2>&1 && [ -f "$(VENDOR_PY)" ]; then \
		python3 -B "$(VENDOR_PY)" --project-dir "$(CURDIR)" remove \
			$(if $(LIB),--lib "$(LIB)",) \
			$(if $(filter 1,$(AUTO)),--yes,); \
	else \
		printf "$(C_YELLOW)Requires python3 / amu-vendor.py.$(C_RESET)\n"; \
	fi

## vendor-rollback: Restore previous library version from backup (LIB=x)
vendor-rollback:
	$(call print_banner,make vendor-rollback)
	@if command -v python3 >/dev/null 2>&1 && [ -f "$(VENDOR_PY)" ]; then \
		python3 -B "$(VENDOR_PY)" --project-dir "$(CURDIR)" rollback \
			$(if $(LIB),--lib "$(LIB)",) \
			$(if $(filter 1,$(AUTO)),--yes,); \
	else \
		printf "$(C_YELLOW)Requires python3 and amu/scripts/amu-vendor.py.$(C_RESET)\n"; \
	fi

## vendor-backup-list: List saved vendor/ library backups and their disk usage
vendor-backup-list:
	$(call print_banner,make vendor-backup-list)
	@if command -v python3 >/dev/null 2>&1 && [ -f "$(VENDOR_PY)" ]; then \
		python3 -B "$(VENDOR_PY)" --project-dir "$(CURDIR)" backup-list $(if $(LIB),--lib "$(LIB)",); \
	else \
		printf "$(C_YELLOW)Requires python3 and amu/scripts/amu-vendor.py.$(C_RESET)\n"; \
	fi

## vendor-backup-clean: Delete old vendor/ backups (LIB=x | KEEP=1 | ALL=1 | CONFIRM=1)
vendor-backup-clean:
	$(call print_banner,make vendor-backup-clean)
	@if command -v python3 >/dev/null 2>&1 && [ -f "$(VENDOR_PY)" ]; then \
		python3 -B "$(VENDOR_PY)" --project-dir "$(CURDIR)" backup-clean \
			$(if $(LIB),--lib "$(LIB)",) \
			$(if $(KEEP),--keep "$(KEEP)",) \
			$(if $(filter 1,$(ALL)),--all,) \
			$(if $(filter 1,$(CONFIRM)),--yes,); \
	else \
		printf "$(C_YELLOW)Requires python3 and amu/scripts/amu-vendor.py.$(C_RESET)\n"; \
	fi

## help-vendor: Help for external vendor/ library management commands
help-vendor:
	$(call print_banner,make help-vendor)
	@printf "$(C_BLUE)=== EXTERNAL LIBRARY MANAGEMENT (vendor/) ===$(C_RESET)\n\n"
	@printf "  $(C_GREEN)make vendor-list$(C_RESET)          - List vendor/ + Alire libraries, size and backups (alias: vendor-status)\n"
	@printf "  $(C_GREEN)make vendor-scan$(C_RESET)          - Scan vendor/, alire.toml and *.gpr (adopt manually dropped directories)\n"
	@printf "  $(C_GREEN)make vendor-add$(C_RESET)           - Add a library from AMU catalog or GitHub URL (LIB=x | URL=x | MODE=vendor|alire|submodule)\n"
	@printf "  $(C_GREEN)make vendor-check$(C_RESET)         - Check upstream for newer vendor/ library versions (fail-safe)\n"
	@printf "  $(C_GREEN)make vendor-update$(C_RESET)        - Update a library with diff and backup in dump-txt/backup/vendor/ (LIB=x)\n"
	@printf "  $(C_GREEN)make vendor-remove$(C_RESET)        - Detach and remove a vendor/ library (LIB=x | AUTO=1)\n"
	@printf "  $(C_GREEN)make vendor-rollback$(C_RESET)      - Restore previous library version from backup (LIB=x)\n"
	@printf "  $(C_CYAN)make vendor-backup-list$(C_RESET)   - List saved vendor/ library backups and their disk usage\n"
	@printf "  $(C_CYAN)make vendor-backup-clean$(C_RESET)  - Delete old vendor/ backups (LIB=x | KEEP=1 | ALL=1 | CONFIRM=1)\n\n"
	@printf "$(C_GRAY)  Examples: make vendor-add LIB=flyology_tui | make vendor-add URL=https://github.com/owner/repo | make vendor-backup-clean KEEP=1$(C_RESET)\n"

.PHONY: vendor-list vendor-status vendor-scan vendor-add vendor-check vendor-update \
        vendor-remove vendor-rollback vendor-backup-list vendor-backup-clean help-vendor
