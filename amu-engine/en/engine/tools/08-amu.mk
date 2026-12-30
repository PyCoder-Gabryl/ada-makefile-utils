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
	@if [ -z "$$AMU_DELEGATED" ] && [ -z "$(SRC)" ] && command -v amu >/dev/null 2>&1 && [ -f "$$HOME/.amu/amu-builder/amu-migrate.py" ]; then \
		AMU_DELEGATED=1 exec amu update "$(CURDIR)" $(if $(filter 1,$(DRY)),--dry-run,) $(if $(filter 1,$(FORCE)),--force,); \
	fi
	@printf "$(C_BLUE)==> Updating AMU framework from GitHub...$(C_RESET)\n"
	@printf "    $(C_GRAY)Compares versions, fetches update to /tmp, never touches src/$(C_RESET)\n"
	@SDIR="$(AMU_SCRIPTS_DIR)"; [ -d "$$SDIR" ] || SDIR="$(CURDIR)/amu-builder"; \
	if [ -f "$$SDIR/amu-update.sh" ]; then \
		AMU_FORCE_UPDATE="$${AMU_FORCE_UPDATE:-$(FORCE)}" bash "$$SDIR/amu-update.sh" "$(CURDIR)" "$(SRC)"; \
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

## amu-clone amu-new: Clones AMU framework to a new project from within the Engine (DEST=path)
amu-clone amu-new:
	$(call print_banner,make amu-clone)
	@SDIR="$(AMU_SCRIPTS_DIR)"; [ -d "$$SDIR" ] || SDIR="$(CURDIR)/amu-engine/en/engine/scripts"; \
	bash "$$SDIR/amu-clone.sh" "$(DEST)"


## amu-global-install: Installs or updates global 'amu' CLI and ~/.amu/ cache
amu-global-install:
	$(call print_banner,make amu-global-install)
	@BIN_DIR="$${BIN_DIR:-$$HOME/.local/bin}"; CACHE="$$HOME/.amu"; \
	mkdir -p "$$BIN_DIR" "$$CACHE/amu-builder" "$$CACHE/amu-engine"; \
	TMP_G="$$(mktemp -d /tmp/amu-glob-XXXXXX)"; \
	trap 'rm -rf "$$TMP_G"' EXIT; \
	if GIT_TERMINAL_PROMPT=0 git clone --depth=1 https://github.com/PyCoder-Gabryl/ada-makefile-utils.git "$$TMP_G/repo" >/dev/null 2>&1; then \
		cp -Rf "$$TMP_G/repo/amu-engine/"* "$$CACHE/amu-engine/"; \
		cp -Rf "$$TMP_G/repo/amu-builder/"* "$$CACHE/amu-builder/"; \
		cp -f "$$TMP_G/repo/Makefile" "$$TMP_G/repo/VERSION" "$$CACHE/"; \
		[ -d "$$TMP_G/repo/docs" ] && { rm -rf "$$CACHE/docs"; cp -Rf "$$TMP_G/repo/docs" "$$CACHE/docs"; }; \
		cp -f "$$TMP_G/repo/amu-builder/amu.sh" "$$BIN_DIR/amu"; \
	elif [ -f "$$CACHE/amu-builder/amu.sh" ]; then \
		cp -f "$$CACHE/amu-builder/amu.sh" "$$BIN_DIR/amu"; \
	else \
		printf "$(C_RED)Error: Offline and no ~/.amu/amu-builder/amu.sh cache.$(C_RESET)\n"; exit 1; \
	fi; \
	chmod +x "$$BIN_DIR/amu" "$$CACHE/amu-builder/"*.sh "$$CACHE/amu-builder/"*.py 2>/dev/null || true; \
	printf "$(C_GREEN)==> Installed global CLI: %s/amu (v%s)$(C_RESET)\n" "$$BIN_DIR" "$$(cat "$$CACHE/VERSION" 2>/dev/null || echo "3.9.1")"

## amu-global-uninstall: Removes global 'amu' CLI and ~/.amu/ cache from system
amu-global-uninstall:
	$(call print_banner,make amu-global-uninstall)
	@BIN_P="$${BIN_DIR:-$$HOME/.local/bin}/amu"; CACHE="$$HOME/.amu"; \
	printf "$(C_YELLOW)WARNING: This removes global CLI (%s) and cache (%s).$(C_RESET)\n" "$$BIN_P" "$$CACHE"; \
	if [ "$(CONFIRM)" != "1" ]; then \
		printf "\033[1;35mType DELETE to confirm: \033[0m"; if ! read -r _c; then printf "\nPrzerwano / Aborted (Ctrl+D).\n"; exit 130; fi; \
		if [ "$$_c" != "DELETE" ] && [ "$$_c" != "KASUJ" ]; then printf "Aborted.\n"; exit 0; fi; \
	fi; \
	rm -f "$$BIN_P"; rm -rf "$$CACHE"; \
	printf "$(C_GREEN)==> Removed global 'amu' CLI and ~/.amu/.$(C_RESET)\n"

## amu-docs: Browses and displays offline guides from amu/misc/ (FILE=name, alias: amu-guides)
amu-docs amu-guides:
	$(call print_banner,make amu-docs)
	@MDIR="$(AMU_MISC_DIR)"; \
	if [ ! -d "$$MDIR" ]; then printf "$(C_RED)Missing amu/misc/ directory.$(C_RESET)\n"; exit 1; fi; \
	PAGER_CMD="cat"; [ -t 1 ] && command -v less >/dev/null 2>&1 && PAGER_CMD="less -RFX"; \
	if [ -n "$(FILE)" ]; then \
		F="$$MDIR/$(FILE)"; [ -f "$$F" ] || { printf "$(C_RED)Missing file: %s$(C_RESET)\n" "$$F"; exit 1; }; \
		if command -v bat >/dev/null 2>&1; then bat --paging=always "$$F"; else $$PAGER_CMD "$$F"; fi; \
		exit 0; \
	fi; \
	if [ -t 0 ] && [ -t 1 ] && command -v fzf >/dev/null 2>&1; then \
		ch=$$(find "$$MDIR" -maxdepth 1 -type f -name "*.md" | sort | xargs -n1 basename | \
			fzf --prompt="AMU docs (amu/misc/) > " --height=70% --reverse \
			--preview-window=right:70%:wrap --preview "cat '$$MDIR/'{}"); \
		[ -n "$$ch" ] && { if command -v bat >/dev/null 2>&1; then bat --paging=always "$$MDIR/$$ch"; else $$PAGER_CMD "$$MDIR/$$ch"; fi; }; \
	else \
		printf "$(C_BLUE)=== AMU GUIDES IN amu/misc/ ===$(C_RESET)\n"; \
		ls -1 "$$MDIR"/*.md 2>/dev/null | xargs -n1 basename | nl -w2 -s". "; \
		printf "\n$(C_GRAY)Usage: make amu-docs FILE=<file.md> (e.g. FILE=GUIDE_GNATDOC.md)$(C_RESET)\n"; \
	fi

.PHONY: amu-status amu-update amu-upgrade amu-reinstall amu-config-update amu-workhelp amu-how amu-self-test amu-test amu-info amu-doctor amu-clone amu-new amu-global-install amu-global-uninstall amu-docs amu-guides
