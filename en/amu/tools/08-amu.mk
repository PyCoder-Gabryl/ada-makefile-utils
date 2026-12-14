#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      AMU framework management module inside installed projects.
#  -----------------------------------------------------------------------------
#  PATH:             en/amu/tools/08-amu.mk
#  CREATED:          2026-12-14
#  =============================================================================

## amu-status: Shows AMU version, language, and verifies SHA-256 checksums
amu-status:
	$(call print_banner,make amu-status)
	@printf "$(C_BLUE)==> Checking AMU framework status and integrity...$(C_RESET)\n"
	@printf "  Installed AMU version : %s\n" "$(AMU_VERSION)"
	@if [ -f "$(AMU_DIR)/.amu-meta" ]; then \
		sed 's/^/  Metadata config       : /' "$(AMU_DIR)/.amu-meta"; \
	fi
	@printf "  Verifying tooling file integrity...\n"
	@if [ -f "$(AMU_DIR)/.amu-checksums" ]; then \
		if (cd "$(AMU_DIR)" && { command -v shasum >/dev/null 2>&1 && shasum -a 256 -c .amu-checksums >/dev/null 2>&1 || sha256sum -c .amu-checksums >/dev/null 2>&1; }); then \
			printf "  $(C_GREEN)[OK] All tooling files match SHA-256 checksums.$(C_RESET)\n"; \
		else \
			printf "  $(C_YELLOW)[WARN] Local modifications detected in tooling files.$(C_RESET)\n"; \
		fi; \
	else \
		printf "  $(C_GRAY)[No .amu-checksums file — skipping verification]$(C_RESET)\n"; \
	fi

## amu-update: Updates AMU tooling modules from GitHub (Alias: amu-upgrade)
amu-update amu-upgrade:
	$(call print_banner,make amu-update)
	@printf "$(C_BLUE)==> Updating AMU framework from GitHub...$(C_RESET)\n"
	@printf "    $(C_GRAY)Fetches latest release to /tmp and updates amu/ preserving language in .amu-meta$(C_RESET)\n"
	@SDIR="$(AMU_SCRIPTS_DIR)"; [ -d "$$SDIR" ] || SDIR="$(CURDIR)/scripts"; \
	if [ -f "$$SDIR/amu-update.sh" ]; then \
		bash "$$SDIR/amu-update.sh" "$(CURDIR)" "$(SRC)"; \
	else \
		printf "$(C_RED)Error: Missing amu-update.sh in %s$(C_RESET)\n" "$$SDIR"; exit 1; \
	fi

## amu-reinstall: Reinstalls AMU or switches language (pl <-> en) in project
amu-reinstall:
	$(call print_banner,make amu-reinstall)
	@printf "$(C_BLUE)==> Reinstalling / switching AMU language in current project...$(C_RESET)\n"
	@SDIR="$(AMU_SCRIPTS_DIR)"; [ -d "$$SDIR" ] || SDIR="$(CURDIR)/scripts"; \
	if [ -f "$$SDIR/amu-reinstall.sh" ]; then \
		bash "$$SDIR/amu-reinstall.sh" "$(CURDIR)"; \
	else \
		printf "$(C_RED)Error: Missing amu-reinstall.sh in %s$(C_RESET)\n" "$$SDIR"; exit 1; \
	fi

.PHONY: amu-status amu-update amu-upgrade amu-reinstall
