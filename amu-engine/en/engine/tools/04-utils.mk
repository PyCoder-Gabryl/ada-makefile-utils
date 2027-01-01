#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Diagnostics, static analysis, formatting, and metrics module.
#  -----------------------------------------------------------------------------
#  PATH:             en/amu/tools/04-utils.mk
#  CREATED:          2026-12-14
#  =============================================================================

REPORTS_DIR := $(ACTIVE_REP)

## doctor: Full diagnostics of system tools, Alire, SDK, and project consistency
doctor:
	$(call print_banner,make doctor)
	@printf "$(C_BLUE)==> Diagnosing Ada / Alire development environment...$(C_RESET)\n"
	@printf "    $(C_GRAY)Checking system tools, GNAT toolchain, Git hooks, and platform "; \
	printf "SDK$(C_RESET)\n"
	@MISS=0; \
	for t in alr git gh python3 fzf zip; do \
		if command -v $$t >/dev/null 2>&1; then \
			_raw="$$($$t --version 2>&1 | head -n 2)"; \
			_v="$$(printf '%s' "$$_raw" | grep -m1 -oE '[0-9]+\.[0-9]+(\.[0-9]+)?' | head -n 1 || true)"; \
			[ -n "$$_v" ] && _v="v$$_v" || _v="-"; \
			printf "  $(C_GREEN)[OK]  $(C_RESET) %-11s %-10s $(C_GRAY)%s$(C_RESET)\n" "$$t" "$$_v" "$$(command -v $$t)"; \
		else \
			printf "  $(C_YELLOW)[MISS]$(C_RESET) %-11s %-10s $(C_GRAY)(optional)$(C_RESET)\n" "$$t" "-"; \
		fi; \
	done; \
	for t in gprbuild gnatprove gnatcov; do \
		_p="$$(command -v $$t 2>/dev/null || (cd "$(WORK_DIR)" && alr exec -- which $$t 2>/dev/null) || find "$$HOME/.local/share/alire" -name "$$t" -type f 2>/dev/null | head -n 1 || true)"; \
		if [ -n "$$_p" ]; then \
			_v="$$($$_p --version 2>&1 | head -n 2 | grep -m1 -oE '[0-9]+\.[0-9]+(\.[0-9]+)?' | head -n 1 || true)"; \
			[ -n "$$_v" ] && _v="v$$_v" || _v="alr"; \
			printf "  $(C_GREEN)[OK]  $(C_RESET) %-11s %-10s $(C_GRAY)%s$(C_RESET)\n" "$$t" "$$_v" "$$_p"; \
		else \
			printf "  $(C_RED)[MISS]$(C_RESET) %-11s %-10s $(C_GRAY)(required: alr toolchain)$(C_RESET)\n" "$$t" "-"; MISS=$$((MISS + 1)); \
		fi; \
	done; \
	printf "  %s\n" "------------------------------------------------------------------"; \
	printf "  Project file (.gpr)   : %s\n" "$(GPR_FILE)"; \
	printf "  Project name          : %s\n" "$(PROJECT_NAME)"; \
	if [ "$(IS_LIBRARY)" = "1" ]; then \
		printf "  Project type          : Library\n"; \
	else \
		printf "  Project type          : Program (Executable)\n"; \
	fi; \
	printf "  Project version       : %s\n" "$(VERSION)"; \
	printf "  AMU engine version    : %s\n" "$(AMU_VERSION)"; \
	if [ -f alire.toml ]; then \
		printf "  Alire manifest        : alire.toml [OK]\n"; \
	else \
		printf "  Alire manifest        : $(C_YELLOW)missing alire.toml$(C_RESET)\n"; \
	fi; \
	if [ -f .git/hooks/commit-msg ] && [ -f .git/hooks/pre-push ]; then \
		printf "  Git hooks             : commit-msg, pre-push [OK]\n"; \
	else \
		printf "  Git hooks             : $(C_YELLOW)not installed (run: make git-init)$(C_RESET)\n"; \
	fi; \
	if [ "$$(uname -s)" = "Darwin" ]; then \
		if [ -d "/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk" ]; then \
			printf "  macOS SDK             : CommandLineTools MacOSX.sdk [OK]\n"; \
		else \
			printf "  macOS SDK             : $(C_YELLOW)check xcode-select --install$(C_RESET)\n"; \
		fi; \
	fi; \
	if [ -d vendor ] && [ -f "$(AMU_SCRIPTS_DIR)/amu-vendor.py" ] && command -v python3 >/dev/null 2>&1; then \
		python3 -B "$(AMU_SCRIPTS_DIR)/amu-vendor.py" --project-dir "$(CURDIR)" doctor || true; \
	fi; \
	printf "  %s\n" "------------------------------------------------------------------"; \
	if [ $$MISS -gt 0 ]; then \
		printf "$(C_YELLOW)==> Missing core tools count: %s$(C_RESET)\n" "$$MISS"; \
	else \
		printf "$(C_GREEN)==> All required tools are configured.$(C_RESET)\n\n"; \
	fi

## syntax: Fast semantic and syntax validation (gnatc)
syntax:
	$(call print_banner,make syntax)
	$(call check_gpr)
	@printf "$(C_BLUE)==> Checking Ada syntax and semantics (gnatc)...$(C_RESET)\n"
	@printf "    $(C_GRAY)Verifying Ada 2022 rules without generating machine code$(C_RESET)\n"
	@if [ -d "$(WORK_DIR)/vendor" ] && command -v alr >/dev/null 2>&1; then \
		for _vd in "$(WORK_DIR)"/vendor/*/; do \
			if [ -f "$${_vd}alire.toml" ] && [ ! -d "$${_vd}config" ]; then \
				(cd "$(WORK_DIR)" && alr -n update >/dev/null 2>&1) || true; break; \
			fi; \
		done; \
	fi
	@(cd "$(WORK_DIR)" && alr exec gprbuild -- -c -gnatc -P $(ACTIVE_GPR))
	@printf "$(C_GREEN)==> Ada units syntax and semantics are valid.$(C_RESET)\n"

## format: Automatic code formatting in src/ (gnatpp: 3 spaces, UTF-8)
format:
	$(call print_banner,make format)
	$(call check_gpr)
	@printf "$(C_BLUE)==> Formatting Ada source code in src/ (gnatpp)...$(C_RESET)\n"
	@printf "    $(C_GRAY)Rules: 3-space indent, 120-col max, UTF-8 (-W8)$(C_RESET)\n"
	@(cd "$(WORK_DIR)" && find src -type f \( -name "*.ads" -o -name "*.adb" \) 2>/dev/null | \
		xargs -I{} alr exec gnatpp -- -P $(ACTIVE_GPR) -rf -W8 "{}") || true
	@if [ -f "$(TEST_GPR)" ]; then \
		find tests -type f \( -name "*.ads" -o -name "*.adb" \) 2>/dev/null | \
			xargs -I{} alr exec gnatpp -- -P $(TEST_GPR) -rf -W8 "{}" || true; \
	fi
	@find src tests -type f -name "*.npp" -delete 2>/dev/null || true
	@printf "$(C_GREEN)==> Source formatting completed successfully.$(C_RESET)\n"
	@printf "\n$(C_YELLOW)Next step: make format-check or make build$(C_RESET)\n"

## format-check: Read-Only style and formatting verification
format-check:
	$(call print_banner,make format-check)
	$(call check_gpr)
	@printf "$(C_BLUE)==> Verifying code style in Read-Only mode (-gnatyM120 + "; \
	printf -- "-gnatwe)...$(C_RESET)\n"
	@printf "    $(C_GRAY)Checking 3-space indent, comment spacing, and casing without editing "; \
	printf "files$(C_RESET)\n"
	@(cd "$(WORK_DIR)" && alr exec gprbuild -- -u -f -c -P $(ACTIVE_GPR) -cargs:Ada -gnatc -gnatwe)
	@printf "$(C_GREEN)==> Source code style matches project standards.$(C_RESET)\n"

## check: Fast project code check (syntax -> format-check, without doctor)
check:
	$(call print_banner,make check)
	@printf "$(C_BLUE)==> Fast project code check (syntax -> format-check)...$(C_RESET)\n"
	@printf "$(C_BLUE)[1/2] Semantics and syntax check (syntax)...$(C_RESET)\n"
	@$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 SCOPE=$(SCOPE) syntax
	@printf "\n$(C_BLUE)[2/2] Read-Only style check (format-check)...$(C_RESET)\n"
	@$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 SCOPE=$(SCOPE) format-check
	@printf "\n$(C_GREEN)==> Code check (make check) passed.$(C_RESET)\n"
	@printf "$(C_GRAY)Hint: system toolchain diagnostics run separately: make doctor$(C_RESET)\n"
	@printf "\n$(C_YELLOW)Next step: make build && make test$(C_RESET)\n"
	$(call check_amu_updates)

## metrics: Code metrics and McCabe complexity analysis (gnatmetric) (Alias: mt)
metrics mt:
	$(call print_banner,make metrics)
	$(call check_gpr)
	@printf "$(C_BLUE)==> Analyzing code metrics and McCabe complexity (gnatmetric)...$(C_RESET)\n"
	@printf "    $(C_GRAY)Measuring lines, comments, and SPARK contracts -> "; \
	printf "$(REPORTS_DIR)/$(ACTIVE_NAME)_metrics.txt$(C_RESET)\n"
	@mkdir -p $(REPORTS_DIR)
	@(cd "$(WORK_DIR)" && alr exec gnatmetric -- -P $(ACTIVE_GPR) --no-subprojects)
	@if [ -f "$(WORK_DIR)/obj/debug/$(ACTIVE_NAME)_metrics.txt" ]; then \
		cp -f "$(WORK_DIR)/obj/debug/$(ACTIVE_NAME)_metrics.txt" "$(REPORTS_DIR)/$(ACTIVE_NAME)_metrics.txt"; \
	elif [ -f "$(ACTIVE_NAME)_metrics.txt" ]; then \
		mv -f "$(ACTIVE_NAME)_metrics.txt" "$(REPORTS_DIR)/$(ACTIVE_NAME)_metrics.txt"; \
	fi
	@cp -f obj/debug/metrix.xml "$(REPORTS_DIR)/metrix.xml" 2>/dev/null || true
	@printf "$(C_GREEN)==> Metrics report saved to "; \
	printf "$(REPORTS_DIR)/$(ACTIVE_NAME)_metrics.txt$(C_RESET)\n"

## stats-ada: Ada source code statistics in src/ and tests/
stats-ada:
	$(call print_banner,make stats-ada)
	@SDIR="$(AMU_SCRIPTS_DIR)"; [ -d "$$SDIR" ] || SDIR="$(CURDIR)/amu-engine/en/engine/scripts"; \
	(cd "$(WORK_DIR)" && python3 "$$SDIR/project-stats.py")

## stats-data: Asset and resource statistics in data/
stats-data:
	$(call print_banner,make stats-data)
	@SDIR="$(AMU_SCRIPTS_DIR)"; [ -d "$$SDIR" ] || SDIR="$(CURDIR)/amu-engine/en/engine/scripts"; \
	(cd "$(WORK_DIR)" && python3 "$$SDIR/data-stats.py")

## stats: Combined Ada source and data/ statistics
stats:
	$(call print_banner,make stats)
	@printf "$(C_BLUE)==> Source code and resource statistics for $(PROJECT_NAME)...$(C_RESET)\n"
	@$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 stats-ada
	@$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 stats-data


stats-short:
	$(call print_banner,make stats)
	@SDIR="$(AMU_SCRIPTS_DIR)"; [ -d "$$SDIR" ] || SDIR="$(CURDIR)/amu-engine/en/engine/scripts"; \
	(cd "$(WORK_DIR)" && python3 "$$SDIR/project-stats.py" --short && python3 "$$SDIR/data-stats.py" --short)

## todos: Lists all TODO and FIXME markers in src/ and tests/
todos:
	$(call print_banner,make todos)
	@printf "$(C_BLUE)==> Scanning src/ and tests/ for TODO and FIXME markers...$(C_RESET)\n"
	@(cd "$(WORK_DIR)" && grep -rn -E "TODO|FIXME" src tests) 2>/dev/null || printf "$(C_GREEN)No TODO/FIXME markers found.$(C_RESET)\n"

## bump: Bumps project version (VERSION + alire.toml + .cz.toml) by LEVEL=patch|minor|major
bump:
	$(call print_banner,make bump)
	@case "$(LEVEL)" in patch|minor|major) : ;; *) \
		printf "$(C_RED)Error: Usage: make bump LEVEL=patch|minor|major$(C_RESET)\n"; exit 1 ;; esac; \
	V=$$(cut -d"+" -f1 < VERSION 2>/dev/null || echo "0.1.0"); \
	MAJ=$$(echo "$$V" | cut -d. -f1); MIN=$$(echo "$$V" | cut -d. -f2); PAT=$$(echo "$$V" | cut -d. -f3); \
	case "$(LEVEL)" in \
		patch) PAT=$$((PAT + 1)) ;; \
		minor) MIN=$$((MIN + 1)); PAT=0 ;; \
		major) MAJ=$$((MAJ + 1)); MIN=0; PAT=0 ;; \
	esac; \
	NV="$$MAJ.$$MIN.$$PAT"; echo "$$NV" > VERSION; \
	if [ -f alire.toml ]; then \
		sed -i.bak -e 's/^version = .*/version = "'$$NV'"/' alire.toml && rm -f alire.toml.bak; \
	fi; \
	if [ -f .cz.toml ]; then \
		sed -i.bak -e 's/^version = .*/version = "'$$NV'"/' .cz.toml && rm -f .cz.toml.bak; \
	fi; \
	printf "$(C_GREEN)==> Version bumped: %s -> %s$(C_RESET)\n" "$$V" "$$NV"; \
	printf "\n$(C_YELLOW)Next step: git commit -am 'release: Version %s' && git tag v%s$(C_RESET)\n" "$$NV" "$$NV"



## index-update: Updates local Alire indexes (alr index --update-all)
index-update:
	$(call print_banner,make index-update)
	@if ! command -v alr >/dev/null 2>&1; then printf "$(C_RED)Error: Missing alr.$(C_RESET)\n"; exit 1; fi
	@printf "$(C_BLUE)==> Updating Alire indexes...$(C_RESET)\n" && alr index --update-all
	@printf "$(C_GREEN)==> Alire indexes updated.$(C_RESET)\n"

## gpr-info: Lists Ada project units and dependencies via compiler (gprls)
gpr-info:
	$(call print_banner,make gpr-info)
	$(call check_gpr)
	@printf "$(C_BLUE)==> Listing units for $(ACTIVE_NAME) (gprls)...$(C_RESET)\n"
	@(cd "$(WORK_DIR)" && alr exec gprls -- -P $(ACTIVE_GPR))

## alr-check: Validates Alire manifest before publishing (alr publish --skip-submit)
alr-check:
	$(call print_banner,make alr-check)
	$(call check_gpr)
	@if ! command -v alr >/dev/null 2>&1; then \
		printf "$(C_YELLOW)alr not found — skipping alr-check.$(C_RESET)\n"; exit 0; \
	fi
	@if [ ! -f "$(WORK_DIR)/alire.toml" ]; then \
		printf "$(C_RED)Error: Missing alire.toml.$(C_RESET)\n"; exit 1; \
	fi
	@printf "$(C_BLUE)==> Validating Alire manifest ($(WORK_DIR)/alire.toml)...$(C_RESET)\n"
	@(cd "$(WORK_DIR)" && alr -n publish --skip-submit) && \
		printf "$(C_GREEN)==> Alire manifest looks good (alr-check OK).$(C_RESET)\n" || \
		printf "$(C_YELLOW)==> Note: alr publish --skip-submit reported issues (see above).$(C_RESET)\n"

## doc: Generates API documentation from .ads specs (gnatdoc, fail-safe)
doc:
	$(call print_banner,make doc)
	$(call check_gpr)
	@_gd="$$(command -v gnatdoc 2>/dev/null || (cd "$(WORK_DIR)" && alr exec -- which gnatdoc 2>/dev/null) || find "$$HOME/.local/share/alire" -name gnatdoc -type f 2>/dev/null | head -n 1 || true)"; \
	if [ -z "$$_gd" ]; then \
		printf "$(C_YELLOW)gnatdoc not found (optional). Install globally: alr install gnatdoc_bin$(C_RESET)\n"; exit 0; \
	fi; \
	if grep -q "doc/gnatdoc_html" "$(WORK_DIR)/$(ACTIVE_GPR)" 2>/dev/null && [ ! -d "$(WORK_DIR)/doc/gnatdoc_html" ]; then \
		_l="$$(grep '^LANG=' "$(AMU_DIR)/.amu-meta" 2>/dev/null | cut -d= -f2 || echo "en")"; \
		_css="$(CURDIR)/amu-engine/$$_l/ada-init/doc/gnatdoc_html"; \
		[ -d "$$_css" ] || _css="$(HOME)/.amu/amu-engine/$$_l/ada-init/doc/gnatdoc_html"; \
		[ -d "$$_css" ] && mkdir -p "$(WORK_DIR)/doc" && cp -Rf "$$_css" "$(WORK_DIR)/doc/gnatdoc_html" || true; \
	fi; \
	rm -rf "$(WORK_DIR)/doc/api" "$(WORK_DIR)/obj/debug/gnatdoc" "$(WORK_DIR)/obj/release/gnatdoc" && mkdir -p "$(WORK_DIR)/doc/api"; \
	printf "$(C_BLUE)==> Generating API docs (gnatdoc) into %s/doc/api...$(C_RESET)\n" "$(WORK_DIR)"; \
	if command -v alr >/dev/null 2>&1 && [ -f "$(WORK_DIR)/alire.toml" ]; then \
		(cd "$(WORK_DIR)" && alr exec -- "$$_gd" -gnatW8 -P "$(ACTIVE_GPR)" --output-dir=doc/api $(DOC_FLAGS)); \
	else \
		(cd "$(WORK_DIR)" && "$$_gd" -gnatW8 -P "$(ACTIVE_GPR)" --output-dir=doc/api $(DOC_FLAGS)); \
	fi && \
	if [ -f "$(AMU_SCRIPTS_DIR)/ada-doc-highlight.py" ]; then \
		python3 -B "$(AMU_SCRIPTS_DIR)/ada-doc-highlight.py" "$(WORK_DIR)/doc/api"; \
	fi && \
		printf "$(C_GREEN)==> Documentation generated: %s/doc/api/index.html$(C_RESET)\n" "$(WORK_DIR)"

## package: Archives clean project sources, tests, and docs into dist/*.zip
package:
	$(call print_banner,make package)
	$(call check_gpr)
	@if ! command -v zip >/dev/null 2>&1; then printf "$(C_RED)Error: Missing zip utility.$(C_RESET)\n"; exit 1; fi
	@mkdir -p dist; OUT="dist/$(PROJECT_NAME)_v$(VERSION).zip"; rm -f "$$OUT"; \
	printf "$(C_BLUE)==> Creating release archive $$OUT...$(C_RESET)\n"; \
	zip -rq "$$OUT" $(wildcard src tests data doc example vendor amu Makefile alire.toml $(GPR_FILE) README.md ROADMAP.md CONTRIBUTING.md VERSION LICENSE NOTICE .editorconfig .clang-format .cz.toml .gitignore .gitmodules) -x "*/obj/*" "*/bin/*" "*/lib/*" "*/alire/*" "*/config/*" "dump-txt/*" "*.DS_Store" "*.trace" "*.srctrace"; \
	printf "$(C_GREEN)==> Ready: $$OUT ($$(du -h "$$OUT" | awk '{print $$1}'))$(C_RESET)\n"

## release: Full release chain (verify -> bump -> commit -> tag) by LEVEL=patch|minor|major
release:
	$(call print_banner,make release)
	@case "$(LEVEL)" in patch|minor|major) : ;; *) \
		printf "$(C_RED)Error: Usage: make release LEVEL=patch|minor|major$(C_RESET)\n"; exit 1 ;; esac; \
	if [ ! -d .git ]; then printf "$(C_RED)Error: Missing Git repository.$(C_RESET)\n"; exit 1; fi; \
	if [ -n "$$(git status --porcelain)" ]; then \
		printf "$(C_RED)Error: Working tree has uncommitted changes. Commit first.$(C_RESET)\n"; exit 1; \
	fi; \
	printf "$(C_BLUE)==> Starting release workflow (LEVEL=$(LEVEL))...$(C_RESET)\n"; \
	$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 verify; \
	$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 bump LEVEL=$(LEVEL); \
	NV=$$(cat VERSION); \
	git add VERSION alire.toml .cz.toml 2>/dev/null || git add VERSION; \
	git commit -m "release: Version v$$NV"; \
	git tag -a "v$$NV" -m "Release v$$NV"; \
	printf "$(C_GREEN)==> Release v%s ready!$(C_RESET)\n" "$$NV"; \
	printf "\n$(C_YELLOW)Next step: git push --follow-tags origin main$(C_RESET)\n"

.PHONY: doctor syntax format format-check check metrics mt stats-ada stats-data stats stats-short todos index-update gpr-info alr-check doc package bump release
