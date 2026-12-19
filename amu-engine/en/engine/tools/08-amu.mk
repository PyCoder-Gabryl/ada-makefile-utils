#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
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

## amu-status: Shows version, settings, SHA-256 checksums, and checks GitHub updates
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
	@if [ -f "$(AMU_SCRIPTS_DIR)/amu-check-update.py" ] && command -v python3 >/dev/null 2>&1; then \
		python3 "$(AMU_SCRIPTS_DIR)/amu-check-update.py" --project-dir "$(CURDIR)" --mode status; \
	fi

## amu-update: Updates AMU tooling modules from GitHub (Alias: amu-upgrade, FORCE=1)
amu-update amu-upgrade:
	$(call print_banner,make amu-update)
	@printf "$(C_BLUE)==> Updating AMU framework from GitHub...$(C_RESET)\n"
	@printf "    $(C_GRAY)Compares versions, fetches update to /tmp, never touches src/$(C_RESET)\n"
	@SDIR="$(AMU_SCRIPTS_DIR)"; [ -d "$$SDIR" ] || SDIR="$(CURDIR)/amu-builder"; \
	if [ -f "$$SDIR/amu-update.sh" ]; then \
		AMU_FORCE_UPDATE="$(FORCE)" bash "$$SDIR/amu-update.sh" "$(CURDIR)" "$(SRC)"; \
	else \
		printf "$(C_RED)Error: Missing amu-update.sh in %s$(C_RESET)\n" "$$SDIR"; exit 1; \
	fi

## amu-reinstall: Reinstalls AMU or switches language (pl <-> en) in project
amu-reinstall:
	$(call print_banner,make amu-reinstall)
	@printf "$(C_BLUE)==> Reinstalling / switching AMU language in current project...$(C_RESET)\n"
	@SDIR="$(AMU_SCRIPTS_DIR)"; [ -d "$$SDIR" ] || SDIR="$(CURDIR)/amu-builder"; \
	if [ -f "$$SDIR/amu-reinstall.sh" ]; then \
		bash "$$SDIR/amu-reinstall.sh" "$(CURDIR)"; \
	else \
		printf "$(C_RED)Error: Missing amu-reinstall.sh in %s$(C_RESET)\n" "$$SDIR"; exit 1; \
	fi

## amu-config-update: Configures AMU update check interval (7/14/30 days or disabled)
amu-config-update:
	$(call print_banner,make amu-config-update)
	@SDIR="$(AMU_SCRIPTS_DIR)"; [ -d "$$SDIR" ] || SDIR="$(CURDIR)/amu-builder"; \
	if [ -f "$$SDIR/amu-config-update.py" ] && command -v python3 >/dev/null 2>&1; then \
		python3 "$$SDIR/amu-config-update.py" --project-dir "$(CURDIR)"; \
	else \
		printf "$(C_RED)Error: Missing amu-config-update.py in %s$(C_RESET)\n" "$$SDIR"; exit 1; \
	fi

## amu-workhelp: Explains the 3 AMU modes (copy/clone, install, update) (Alias: amu-how)
amu-workhelp amu-how:
	$(call print_banner,make amu-workhelp)
	@SDIR="$(AMU_SCRIPTS_DIR)"; [ -d "$$SDIR" ] || SDIR="$(CURDIR)/amu-engine/en/engine/scripts"; \
	bash "$$SDIR/amu-workhelp.sh"

## amu-self-test: Health self-test & customization audit (Alias: amu-test)
amu-self-test amu-test:
	$(call print_banner,make amu-self-test)
	@SDIR="$(AMU_SCRIPTS_DIR)"; [ -d "$$SDIR" ] || SDIR="$(CURDIR)/amu-engine/en/engine/scripts"; \
	if [ -f "$$SDIR/amu-engine-test.py" ] && command -v python3 >/dev/null 2>&1; then \
		python3 "$$SDIR/amu-engine-test.py" --project-dir "$(CURDIR)"; \
	else \
		printf "$(C_RED)Error: Missing amu-engine-test.py in %s$(C_RESET)\n" "$$SDIR"; exit 1; \
	fi

## amu-info: Environment, project, and engine report (saves to dump-txt/reports/)
amu-info:
	$(call print_banner,make amu-info)
	@SDIR="$(AMU_SCRIPTS_DIR)"; [ -d "$$SDIR" ] || SDIR="$(CURDIR)/amu-engine/en/engine/scripts"; \
	if [ -f "$$SDIR/amu-info.py" ] && command -v python3 >/dev/null 2>&1; then \
		python3 -B "$$SDIR/amu-info.py" --target-dir "$(CURDIR)" \
			$(if $(OUT),--out "$(OUT)"); \
	else \
		printf "$(C_RED)Error: Missing amu-info.py in %s$(C_RESET)\n" "$$SDIR"; exit 1; \
	fi

## amu-doctor: Diagnostics for AMU Engine modules, scripts, and integrity
amu-doctor:
	$(call print_banner,make amu-doctor)
	@SDIR="$(AMU_SCRIPTS_DIR)"; [ -d "$$SDIR" ] || SDIR="$(CURDIR)/amu-engine/en/engine/scripts"; \
	if [ -f "$$SDIR/amu-doctor.sh" ]; then \
		bash "$$SDIR/amu-doctor.sh" "$(CURDIR)"; \
	else \
		printf "$(C_RED)Error: Missing amu-doctor.sh in %s$(C_RESET)\n" "$$SDIR"; exit 1; \
	fi

## amu-clone: Clones AMU framework to a new project from within the Engine (DEST=path)
amu-clone:
	$(call print_banner,make amu-clone)
	@SDIR="$(AMU_SCRIPTS_DIR)"; [ -d "$$SDIR" ] || SDIR="$(CURDIR)/amu-engine/en/engine/scripts"; \
	bash "$$SDIR/amu-clone.sh" "$(DEST)"

.PHONY: amu-status amu-update amu-upgrade amu-reinstall amu-config-update amu-workhelp amu-how amu-self-test amu-test amu-info amu-doctor amu-clone
