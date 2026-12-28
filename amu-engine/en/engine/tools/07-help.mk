#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Main, modular, alphabetical, and TUI help subsystem.
#  -----------------------------------------------------------------------------
#  PATH:             en/amu/tools/07-help.mk
#  CREATED:          2026-12-14
#  =============================================================================

## help: Grouped main cockpit of project commands across 8 sections
help:
	$(call print_banner,make help)
	@printf "$(C_CYAN)==============================================================================$(C_RESET)\n"
	@printf "$(C_BLUE)  $(PROJECT_NAME) — ADA PROJECT AUTOMATION HUB (AMU v$(AMU_VERSION))$(C_RESET)\n"
	@printf "$(C_GRAY)  Quick views: make help-tui (fzf) | make help-all-paged (less) | help-all$(C_RESET)\n"
	@printf "$(C_CYAN)==============================================================================$(C_RESET)\n\n"
	@printf "$(C_YELLOW)--- [1] PROJECT INITIALIZATION & MODULES ---$(C_RESET)\n"
	@printf "  $(C_GREEN)%-32s$(C_RESET) - Full initialization $(C_GRAY)(setup -> git)$(C_RESET)\n" "make init-all"
	@printf "    $(C_CYAN)%-30s$(C_RESET) - Scaffolds src/, data/, tests/, and config templates\n" "├─ setup-project"
	@printf "    $(C_CYAN)%-30s$(C_RESET) - Initializes Git $(C_GRAY)(main)$(C_RESET) + commit-msg & pre-push hooks\n" "├─ git-init"
	@printf "    $(C_CYAN)%-30s$(C_RESET) - Creates GitHub repo $(C_GRAY)(SSH)$(C_RESET) and pushes code\n" "└─ gh-repo"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Configures selected IDEs $(C_GRAY)(.idea/.vscode/.zed etc.)$(C_RESET)\n" "make ide-setup"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Prepends project header to file $(C_GRAY)(FILE=path)$(C_RESET)\n" "make header-ada"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Updates project author/license $(C_GRAY)(skips amu/)$(C_RESET)\n" "make update-headers"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Removes .git and resets VERSION to 0.1.0 $(C_GRAY)(CONFIRM=1)$(C_RESET)\n\n" "make git-reset"
	@printf "$(C_YELLOW)--- [2] BUILD, CLEANUP & EXECUTION ---$(C_RESET)\n"
	@printf "  $(C_GREEN)%-32s$(C_RESET) - Clean project rebuild $(C_GRAY)(clean -> build)$(C_RESET)\n" "make rebuild"
	@printf "    $(C_CYAN)%-30s$(C_RESET) - Removes obj/, bin/, lib/, tests/obj/, traces & .npp\n" "├─ clean"
	@printf "    $(C_CYAN)%-30s$(C_RESET) - Development build $(C_GRAY)(-O0, -g, assertions -gnata)$(C_RESET)\n" "└─ build"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Production build $(C_GRAY)(-O2, -gnatn, -gnatwe)$(C_RESET)\n" "make build-release"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Diagnostic build $(C_GRAY)(ASan + UBSan, -O1 -g)$(C_RESET)\n" "make build-sanitized"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Runs application via Alire / directly from bin/\n" "make run / run-bin"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Deep cleanup $(C_GRAY)(clean + logs + reports + dump)$(C_RESET)\n\n" "make clean-all"
	@printf "$(C_YELLOW)--- [3] TESTS, SPARK PROOFS & CODE COVERAGE ---$(C_RESET)\n"
	@printf "  $(C_GREEN)%-32s$(C_RESET) - Gate before main $(C_GRAY)(syntax -> rebuild -> release -> aunit -> l2)$(C_RESET)\n" "make verify"
	@printf "  $(C_GREEN)%-32s$(C_RESET) - Fast automated suite $(C_GRAY)(test-aunit -> prove-l1)$(C_RESET)\n" "make test-all"
	@printf "    $(C_CYAN)%-30s$(C_RESET) - Compiles and runs AUnit test suite $(C_GRAY)(tests/)$(C_RESET)\n" "├─ test-aunit"
	@printf "    $(C_CYAN)%-30s$(C_RESET) - SPARK L1: Data Flow analysis\n" "└─ prove-l1"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - SPARK L2 $(C_GRAY)(AoRTE)$(C_RESET) / L3 $(C_GRAY)(Pre/Post contracts)$(C_RESET)\n" "make prove-l2 / l3"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - AUnit tests with ASan + UBSan $(C_GRAY)(BUILD_MODE=sanitized)$(C_RESET)\n" "make test-sanitized"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Ada.Real_Time microbenchmarks $(C_GRAY)(-O2, bench/)$(C_RESET)\n" "make bench"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - AUnit code coverage analysis $(C_GRAY)(GNATcov)$(C_RESET)\n" "make coverage"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - TUI browser $(C_GRAY)(.xcov)$(C_RESET) / coverage percentage table\n\n" "make cov-view / cov-sum"
	@printf "$(C_YELLOW)--- [4] DIAGNOSTICS, STYLE, METRICS & VERSIONING ---$(C_RESET)\n"
	@printf "  $(C_GREEN)%-32s$(C_RESET) - Safe Read-Only check $(C_GRAY)(syntax -> format-check)$(C_RESET)\n" "make check"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Diagnostics for tools, Alire, SDK & vendor/\n" "make doctor"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Format code $(C_GRAY)(gnatpp)$(C_RESET) / verify style $(C_GRAY)(-gnaty)$(C_RESET)\n" "make format / format-check"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - McCabe complexity & SPARK contracts $(C_GRAY)(gnatmetric)$(C_RESET)\n" "make metrics (mt)"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Source/asset stats / scan for TODO & FIXME\n" "make stats / todos"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - GPR units $(C_GRAY)(gprls)$(C_RESET) / Alire index update\n" "make gpr-info / index-update"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Validate Alire manifest / gnatdoc API docs\n" "make alr-check / doc"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Creates release ZIP archive in dist/\n" "make package"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Bump version / full release $(C_GRAY)(LEVEL=patch|minor|major)$(C_RESET)\n\n" "make bump / release"
	@printf "$(C_YELLOW)--- [5] AI CONTEXT DUMPS (dump-txt/) ---$(C_RESET)\n"
	@printf "  $(C_GREEN)%-32s$(C_RESET) - Interactive context dump menu\n" "make dump"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - src/ + alire.toml + *.gpr + *.adc $(C_GRAY)(COMPACT=1)$(C_RESET)\n" "make dump-full"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Custom file list / selected src/ subdirectory\n" "make dump-list / dump-dir"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Full src/ / .ads specs only\n" "make dump-src / dump-ads"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Test harness tests/ / project file tree\n\n" "make dump-tests / dump-tree"
	@printf "$(C_YELLOW)--- [6] DAILY GIT WORKFLOW ---$(C_RESET)\n"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Safe preview of new GitHub commits\n" "make git-fetch"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Sync with remote branch $(C_GRAY)(pull --rebase)$(C_RESET)\n" "make git-getsync"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Create and switch to working branch $(C_GRAY)(NAME=x)$(C_RESET)\n" "make git-branch"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Push WIP $(C_GRAY)(--no-verify; blocked on main)$(C_RESET)\n" "make git-push-inprogress"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Compact Git status / graph of last 15 commits\n" "make gs / gl"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Git best-practices guide\n\n" "make git-workhelp"
	@printf "$(C_YELLOW)--- [7] AMU FRAMEWORK MANAGEMENT ---$(C_RESET)\n"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Project, AMU & OS report $(C_GRAY)(saved in dump-txt/)$(C_RESET)\n" "make amu-info [OUT=x]"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Diagnostics for AMU Engine itself\n" "make amu-doctor"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Version, language & SHA-256 checksum audit\n" "make amu-status"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Health self-test & local tweaks audit $(C_GRAY)(amu-test)$(C_RESET)\n" "make amu-self-test"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Creates/clones new project with AMU $(C_GRAY)(alias: amu-clone)$(C_RESET)\n" "make amu-new [DEST=x]"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Installs global 'amu' CLI and ~/.amu/ cache\n" "make amu-global-install"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Removes global 'amu' CLI and ~/.amu/ cache\n" "make amu-global-uninstall"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Update AMU from GitHub $(C_GRAY)(alias: amu-upgrade)$(C_RESET)\n" "make amu-update"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Reinstall or switch AMU language $(C_GRAY)(pl <-> en)$(C_RESET)\n" "make amu-reinstall"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Update check interval $(C_GRAY)(7/14/30 days or off)$(C_RESET)\n" "make amu-config-update"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - How copy, install & update modes work $(C_GRAY)(alias: amu-how)$(C_RESET)\n\n" "make amu-workhelp"
	@printf "$(C_YELLOW)--- [8] EXTERNAL LIBRARIES (vendor/) ---$(C_RESET)\n"
	@printf "  $(C_GREEN)%-32s$(C_RESET) - Add library $(C_GRAY)(AMU catalog or GitHub URL)$(C_RESET)\n" "make vendor-add"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Status + integrity / adopt manual dirs\n" "make vendor-list / scan"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Check upstream updates $(C_GRAY)(fail-safe)$(C_RESET)\n" "make vendor-check"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Release Notes + diff + backup + update\n" "make vendor-update"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Rollback / detach library with backup\n" "make vendor-rollback / remove"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Inspect and prune saved backups\n" "make vendor-backup-list / clean"
ifeq ($(IS_LIBRARY),1)
	@printf "\n$(C_YELLOW)--- [EXAMPLE] LIBRARY DEMO APPLICATION ---$(C_RESET)\n"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Creates/recreates demo app in example/\n" "make init-example"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Runs an Ada target inside example/ $(C_GRAY)(e.g. example-build)$(C_RESET)\n" "make example-<target>"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Lists targets supporting example- prefix\n" "make help-example"
endif
	@printf "\n$(C_CYAN)==============================================================================$(C_RESET)\n"
	@printf "$(C_YELLOW)--- [ALIASES] COMMAND SHORTCUTS ---$(C_RESET)\n"
	@printf "  $(C_CYAN)%-13s$(C_RESET) $(C_GRAY)->$(C_RESET) %-20s  $(C_CYAN)%-13s$(C_RESET) $(C_GRAY)->$(C_RESET) %s\n" "build-prod" "build-release" "wf" "workflow"
	@printf "  $(C_CYAN)%-13s$(C_RESET) $(C_GRAY)->$(C_RESET) %-20s  $(C_CYAN)%-13s$(C_RESET) $(C_GRAY)->$(C_RESET) %s\n" "prove" "prove-l2" "wft" "workflow-test"
	@printf "  $(C_CYAN)%-13s$(C_RESET) $(C_GRAY)->$(C_RESET) %-20s  $(C_CYAN)%-13s$(C_RESET) $(C_GRAY)->$(C_RESET) %s\n" "cov" "coverage" "wfl" "workflow-library"
	@printf "  $(C_CYAN)%-13s$(C_RESET) $(C_GRAY)->$(C_RESET) %-20s  $(C_CYAN)%-13s$(C_RESET) $(C_GRAY)->$(C_RESET) %s\n" "cov-sum" "coverage-summary" "wflt" "workflow-library-test"
	@printf "  $(C_CYAN)%-13s$(C_RESET) $(C_GRAY)->$(C_RESET) %-20s  $(C_CYAN)%-13s$(C_RESET) $(C_GRAY)->$(C_RESET) %s\n" "cov-view" "show-coverage" "amu-upgrade" "amu-update"
	@printf "  $(C_CYAN)%-13s$(C_RESET) $(C_GRAY)->$(C_RESET) %-20s  $(C_CYAN)%-13s$(C_RESET) $(C_GRAY)->$(C_RESET) %s\n" "mt" "metrics" "amu-how" "amu-workhelp"
	@printf "  $(C_CYAN)%-13s$(C_RESET) $(C_GRAY)->$(C_RESET) %-20s  $(C_CYAN)%-13s$(C_RESET) $(C_GRAY)->$(C_RESET) %s\n" "gs" "git-status" "amu-test" "amu-self-test"
	@printf "  $(C_CYAN)%-13s$(C_RESET) $(C_GRAY)->$(C_RESET) %-20s  $(C_CYAN)%-13s$(C_RESET) $(C_GRAY)->$(C_RESET) %s\n" "gl" "git-log" "amu-new" "amu-clone"
	@printf "  $(C_CYAN)%-13s$(C_RESET) $(C_GRAY)->$(C_RESET) %-20s  $(C_CYAN)%-13s$(C_RESET) $(C_GRAY)->$(C_RESET) %s\n" "dump-all" "dump-full" "vendor-status" "vendor-list"
	@printf "  $(C_CYAN)%-13s$(C_RESET) $(C_GRAY)->$(C_RESET) %-20s\n" "dump-make" "dump-makefile"
	@printf "  $(C_CYAN)%-13s$(C_RESET) $(C_GRAY)->$(C_RESET) %-20s\n\n" "clean-dump" "dump-clean"
	@printf "$(C_YELLOW)--- [dump-txt/] DUMPS & REPORTS LAYOUT ---$(C_RESET)\n"
	@printf "  $(C_CYAN)%-13s$(C_RESET) - AI context dumps $(C_GRAY)(make dump-*)$(C_RESET)\n" "snapshots/"
	@printf "  $(C_CYAN)%-13s$(C_RESET) - Reports: AUnit, SPARK, bench, metrics, GNATcov, AMU update\n" "reports/"
	@printf "  $(C_CYAN)%-13s$(C_RESET) - Backups $(C_GRAY)(AMU migrations, vendor/, IDE, Makefile/.gitignore)$(C_RESET)\n" "backup/"
	@printf "  $(C_CYAN)%-13s$(C_RESET) - Staging/temp build files $(C_GRAY)(e.g. vendor-stage)$(C_RESET)\n" "build/"
	@printf "  $(C_CYAN)%-13s$(C_RESET) - Test scratch files $(C_GRAY)(gitignored in .gitignore)$(C_RESET)\n" "tests/"
	@printf "  $(C_GRAY)(Clean temp dumps: make dump-clean; remove all: make dump-clean ALL=1)$(C_RESET)\n\n"
	@printf "$(C_CYAN)  DETAILED HELP & GUIDES:$(C_RESET)\n"
	@printf "  • %-36s : $(C_GREEN)make help-all$(C_RESET)\n" "Alphabetical list of ALL commands"
	@printf "  • %-36s : $(C_GREEN)make help-tui$(C_RESET) | $(C_GREEN)make help-all-paged$(C_RESET)\n" "TUI browser (fzf) / Pager (less)"
	@printf "  • %-36s : $(C_GREEN)make workflow (wf)$(C_RESET) | $(C_GREEN)make workflow-test (wft)$(C_RESET)\n" "Workflow & testing guides"
	@printf "  • Per-module detailed help:\n"
	@printf "      - $(C_CYAN)%-18s$(C_RESET) $(C_GRAY)(init, Git, IDE, headers)$(C_RESET)\n" "make help-init"
	@printf "      - $(C_CYAN)%-18s$(C_RESET) $(C_GRAY)(build, run, clean)$(C_RESET)\n" "make help-build"
	@printf "      - $(C_CYAN)%-18s$(C_RESET) $(C_GRAY)(AUnit, SPARK L1-L3, sanitizers, bench, GNATcov)$(C_RESET)\n" "make help-test"
	@printf "      - $(C_CYAN)%-18s$(C_RESET) $(C_GRAY)(diagnostics, style, metrics, versions, release)$(C_RESET)\n" "make help-utils"
	@printf "      - $(C_CYAN)%-18s$(C_RESET) $(C_GRAY)(AI context dumps)$(C_RESET)\n" "make help-dump"
	@printf "      - $(C_CYAN)%-18s$(C_RESET) $(C_GRAY)(daily Git & GitHub workflow)$(C_RESET)\n" "make help-git"
	@printf "      - $(C_CYAN)%-18s$(C_RESET) $(C_GRAY)(AMU status, updates & config)$(C_RESET)\n" "make help-amu"
	@printf "      - $(C_CYAN)%-18s$(C_RESET) $(C_GRAY)(external libs: vendor / alire / submodule)$(C_RESET)\n" "make help-vendor"
ifeq ($(IS_LIBRARY),1)
	@printf "      - $(C_CYAN)%-18s$(C_RESET) $(C_GRAY)(demo application in example/)$(C_RESET)\n" "make help-example"
endif
	@printf "$(C_CYAN)==============================================================================$(C_RESET)\n"

	$(call check_amu_updates)

## help-all: Full alphabetical list of every available make target in project
help-all:
	$(call print_banner,make help-all)
	@printf "$(C_BLUE)======================================================================$(C_RESET)\n"
	@printf "$(C_BLUE)         COMPLETE ALPHABETICAL LIST OF ALL MAKE TARGETS               "; \
	printf "$(C_RESET)\n"
	@printf "$(C_BLUE)======================================================================$(C_RESET)\n"
	@grep -h '^## ' $(MAKEFILE_LIST) 2>/dev/null | sed 's/^## //' | sort -u | while IFS= read -r line; do \
		target=$$(printf '%s' "$$line" | cut -d: -f1); \
		desc=$$(printf '%s' "$$line" | cut -d: -f2-); \
		printf "  $(C_CYAN)%-22s$(C_RESET)%s\n" "$$target" "$$desc"; \
	done
	@printf "$(C_GRAY)%s$(C_RESET)\n" "----------------------------------------------------------------------"
	@printf "  $(C_GRAY)Aliases: build-prod | mt | gs | gl | wf | wft | prove | cov | cov-sum | "; \
	printf "cov-view | amu-upgrade | amu-how | amu-test | amu-new | dump-make | dump-all | clean-dump | vendor-status | wfl | wflt$(C_RESET)\n"
	@printf "  $(C_YELLOW)Detailed module help: make help-init | help-build | help-test | "; \
	printf "help-utils | help-dump | help-git | help-amu$(C_RESET)\n"

## help-init: Detailed help for initialization and module creation (01-init.mk)
help-init:
	$(call print_banner,make help-init)
	@printf "$(C_BLUE)=== MODULE 01-init.mk: PROJECT INITIALIZATION & MODULES ===$(C_RESET)\n\n"
	@printf "  $(C_GREEN)make init-all$(C_RESET)\n"
	@printf "    $(C_GRAY)Compound target: runs setup-project -> git-init in sequence.$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make setup-project$(C_RESET) [PROFILE=cli|tui|gui|spark|library] [NAME=x] [GPR_NAME=X]\n"
	@printf "    $(C_GRAY)Creates src/, data/, tests/, doc/, configures alire.toml, .gpr "; \
	printf "file$(C_RESET)\n"
	@printf "    $(C_GRAY)(Program or Library), 4 .adc pragma files, and AUnit test "; \
	printf "harness.$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make git-init$(C_RESET)\n"
	@printf "    $(C_GRAY)Initializes Git repo (main branch), installs commit-msg and pre-push "; \
	printf "hooks,$(C_RESET)\n"
	@printf "    $(C_GRAY)creates initial commit, and optionally prompts for GitHub "; \
	printf "creation.$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make gh-repo$(C_RESET) [REPO_NAME=x] [REPO_VISIBILITY=private|public]\n"
	@printf "    $(C_GRAY)Creates remote repository on GitHub via 'gh' CLI (SSH) and pushes "; \
	printf "code.$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make ide-setup$(C_RESET) [IDE=jetbrains,vscode,zed] [AUTO=1]\n"
	@printf "    $(C_GRAY)Generates/merges IDE configs (.idea/, .vscode/, .zed/, package Ide), checks plugins,\n"
	@printf "    $(C_GRAY)creates diff + backup in dump-txt/backup/, and writes post-install.txt.$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make header-ada FILE=src/path/file.ads$(C_RESET)\n"
	@printf "    $(C_GRAY)Prepends standard 80-col project header to the target Ada "; \
	printf "file.$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make git-reset CONFIRM=1$(C_RESET)\n"
	@printf "    $(C_GRAY)Removes .git and resets VERSION=0.1.0 (requires CONFIRM=1).$(C_RESET)\n"

## help-build: Detailed help for build, run, and cleanup module (02-build.mk)
help-build:
	$(call print_banner,make help-build)
	@printf "$(C_BLUE)=== MODULE 02-build.mk: BUILD, EXECUTION & CLEANUP ===$(C_RESET)\n\n"
	@printf "  $(C_GREEN)make rebuild$(C_RESET)\n"
	@printf "    $(C_GRAY)Compound target: clean -> build (guarantees clean compilation from "; \
	printf "scratch).$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make build$(C_RESET)\n"
	@printf "    $(C_GRAY)Development build: debug symbols (-g), assertions (-gnata), overflow "; \
	printf "(-gnato), -O0.$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make build-release$(C_RESET) (Alias: build-prod)\n"
	@printf "    $(C_GRAY)Release build: optimization (-O2), inlining (-gnatn), warnings as "; \
	printf "errors (-gnatwe).$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make build-sanitized$(C_RESET)\n"
	@printf "    $(C_GRAY)Diagnostic build with ASan + UBSan (-O1, -g, -fno-omit-frame-pointer).$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make run$(C_RESET) / $(C_CYAN)make run-bin$(C_RESET)\n"
	@printf "    $(C_GRAY)Runs application via 'alr run' or directly from "; \
	printf "bin/$(EXE_NAME).$(C_RESET)\n"
	@printf "    $(C_GRAY)(For Library projects, displays unit test instructions "; \
	printf "instead).$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make clean$(C_RESET) / $(C_CYAN)clean-logs$(C_RESET) / "; \
	printf "$(C_CYAN)clean-reports$(C_RESET)\n"
	@printf "    $(C_GRAY)Removes obj/bin/lib artifacts, logs/*.log, or dump-txt/reports/ "; \
	printf "respectively.$(C_RESET)\n\n"
	@printf "  $(C_GREEN)make clean-all$(C_RESET)\n"
	@printf "    $(C_GRAY)Deep cleanup: clean + clean-logs + clean-reports + "; \
	printf "dump-txt/config/share.$(C_RESET)\n"

## help-test: Detailed help for AUnit tests, SPARK proofs, and GNATcov (03-test.mk)
help-test:
	$(call print_banner,make help-test)
	@printf "$(C_BLUE)=== MODULE 03-test.mk: AUNIT TESTS, SPARK PROOFS & GNATcov COVERAGE "; \
	printf "===$(C_RESET)\n\n"
	@printf "  $(C_GREEN)make verify$(C_RESET)\n"
	@printf "    $(C_GRAY)Main quality gate before merging to main (5 stages):$(C_RESET)\n"
	@printf "    $(C_GRAY)syntax -> rebuild -> build-release (-gnatwe) -> test-aunit -> "; \
	printf "prove-l2.$(C_RESET)\n\n"
	@printf "  $(C_GREEN)make test-all$(C_RESET)\n"
	@printf "    $(C_GRAY)Fast automated suite: test-aunit -> prove-l1.$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make test-aunit$(C_RESET) / $(C_CYAN)make test$(C_RESET)\n"
	@printf "    $(C_GRAY)Runs standalone tests/tests.gpr harness (report in "; \
	printf "dump-txt/reports/aunit.txt) or alr test.$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make prove-l1$(C_RESET)\n"
	@printf "    $(C_GRAY)SPARK Level 1: Data Flow analysis (uninitialized reads, Global "; \
	printf "contracts).$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make prove-l2$(C_RESET) (Alias: prove)\n"
	@printf "    $(C_GRAY)SPARK Level 2: Mathematical proof of Absence of Run-Time Errors "; \
	printf "(AoRTE).$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make prove-l3$(C_RESET)\n"
	@printf "    $(C_GRAY)SPARK Level 3: Formal verification of functional Pre/Post "; \
	printf "contracts.$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make coverage$(C_RESET) (cov) / $(C_CYAN)coverage-app$(C_RESET) / "; \
	printf "$(C_CYAN)coverage-summary$(C_RESET) (cov-sum) / $(C_CYAN)show-coverage$(C_RESET) "; \
	printf "(cov-view)\n"
	@printf "    $(C_GRAY)Instruments code with GNATcov (stmt+decision), prints summary table, "; \
	printf "and opens fzf TUI.$(C_RESET)\n"

## help-utils: Detailed help for diagnostics, style, metrics, and versioning (04-utils.mk)
help-utils:
	$(call print_banner,make help-utils)
	@printf "$(C_BLUE)=== MODULE 04-utils.mk: DIAGNOSTICS, STYLE, METRICS & VERSION "; \
	printf "===$(C_RESET)\n\n"
	@printf "  $(C_GREEN)make check$(C_RESET)\n"
	@printf "    $(C_GRAY)Safe Read-Only review: syntax -> format-check.$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make doctor$(C_RESET)\n"
	@printf "    $(C_GRAY)Verifies system tools, GNAT/Alire toolchain, Git hooks, and macOS "; \
	printf "SDK.$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make syntax$(C_RESET)\n"
	@printf "    $(C_GRAY)Fast Ada 2022 semantic and type check (gnatc) without full "; \
	printf "codegen.$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make format$(C_RESET) / $(C_CYAN)make format-check$(C_RESET)\n"
	@printf "    $(C_GRAY)Formats src/ via gnatpp (3 spaces, 120 cols) or checks style in "; \
	printf "Read-Only mode (-gnaty).$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make metrics$(C_RESET) (mt) / $(C_CYAN)make stats$(C_RESET) / "; \
	printf "$(C_CYAN)make todos$(C_RESET)\n"
	@printf "    $(C_GRAY)McCabe cyclomatic complexity (gnatmetric), src/ & data/ stats, and "; \
	printf "TODO/FIXME scan.$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make bump LEVEL=patch|minor|major$(C_RESET) / $(C_CYAN)make release "; \
	printf "LEVEL=...$(C_RESET)\n"
	@printf "    $(C_GRAY)Bumps SemVer version or runs full release (verify -> bump -> commit -> "; \
	printf "tag).$(C_RESET)\n"

## help-dump: Detailed help for context dump subsystem (06-dump.mk)
help-dump:
	$(call print_banner,make help-dump)
	@printf "$(C_BLUE)=== MODULE 06-dump.mk: AI CONTEXT DUMP SUBSYSTEM (dump-txt/) ===$(C_RESET)\n\n"
	@printf "  $(C_GREEN)make dump$(C_RESET)\n"
	@printf "    $(C_GRAY)Interactive dump selection menu (fzf or numbered menu 1-14).$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make dump-full$(C_RESET) [COMPACT=1]  - src/ + alire.toml + *.gpr + "; \
	printf "*.adc into dump-txt/snapshots/full.txt\n"
	@printf "  $(C_CYAN)make dump-list$(C_RESET)              - Dump custom list of paths pasted "; \
	printf "in terminal\n"
	@printf "  $(C_CYAN)make dump-src$(C_RESET) [KIND=ads|adb] - Dump all src/ (shortcuts: "; \
	printf "dump-ads, dump-adb)\n"
	@printf "  $(C_CYAN)make dump-dir$(C_RESET) [DIR=core]    - Dump selected subdirectory in src/\n"
	@printf "  $(C_CYAN)make dump-tests$(C_RESET)             - AUnit test environment (tests/)\n"
	@printf "  $(C_CYAN)make dump-data$(C_RESET)              - Configs and text files from "; \
	printf "data/ (.adc, .toml, .json, .md)\n"
	@printf "  $(C_CYAN)make dump-tree$(C_RESET) / $(C_CYAN)tree-dir$(C_RESET)   - Project file "; \
	printf "tree / directory layout\n"
	@printf "  $(C_CYAN)make dump-makefile$(C_RESET)          - Makefile + all amu/tools/*.mk "; \
	printf "modules\n"
	@printf "  $(C_CYAN)make dump-project$(C_RESET) / $(C_CYAN)editor$(C_RESET)  - Docs and "; \
	printf "metadata / .editorconfig & .gitignore\n"
	@printf "  $(C_CYAN)make dump-env$(C_RESET) / $(C_CYAN)headers$(C_RESET)     - "; \
	printf "OS/hardware/toolchain diagnostics / Ada headers audit\n"
	@printf "  $(C_CYAN)make dump-clean$(C_RESET)             - Removes dump-txt/\n"

## help-git: Detailed help for Git workflow module (05-git.mk)
help-git:
	$(call print_banner,make help-git)
	@printf "$(C_BLUE)=== MODULE 05-git.mk: DAILY GIT WORKFLOW ===$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make git-fetch$(C_RESET)              - Preview new remote commits (before syncing on another machine; read-only)\n"
	@printf "  $(C_CYAN)make git-getsync$(C_RESET)            - Pull remote updates for current "; \
	printf "branch (pull --rebase)\n"
	@printf "  $(C_CYAN)make git-branch$(C_RESET) [NAME=x]    - Create and switch to a safe "; \
	printf "working branch\n"
	@printf "  $(C_CYAN)make git-push-inprogress$(C_RESET)    - Push WIP with --no-verify "; \
	printf "(blocked on main!)\n"
	@printf "  $(C_CYAN)make git-status$(C_RESET) (gs)        - Compact repository status with "; \
	printf "color legend\n"
	@printf "  $(C_CYAN)make git-log$(C_RESET) (gl)           - Last 15 commits graph in terminal\n"
	@printf "  $(C_CYAN)make git-clean-submodules$(C_RESET)   - Reset and clean all Git submodules\n"
	@printf "  $(C_CYAN)make git-workhelp$(C_RESET)           - Educational multi-machine Git "; \
	printf "workflow guide\n"

## help-amu: Detailed help for AMU framework management inside project (08-amu.mk)
help-amu:
	$(call print_banner,make help-amu)
	@printf "$(C_BLUE)=== MODULE 08-amu.mk: AMU FRAMEWORK MANAGEMENT ===$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make amu-info$(C_RESET) [OUT=path]\n"
	@printf "    $(C_GRAY)Prints AMU, project, and OS summary "; \
	printf "(saved to dump-txt/reports/amu-info.txt).$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make amu-doctor$(C_RESET)\n"
	@printf "    $(C_GRAY)Diagnoses AMU Engine itself "; \
	printf "(distinct from Ada 'make doctor').$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make amu-status$(C_RESET)\n"
	@printf "    $(C_GRAY)Shows AMU version, language (.amu-meta), and verifies SHA-256 "; \
	printf "checksums.$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make amu-self-test$(C_RESET) (Alias: amu-test)\n"
	@printf "    $(C_GRAY)Self-test of modules, scripts, permissions, and audit of your local "; \
	printf "tweaks.$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make amu-update$(C_RESET) (Alias: amu-upgrade) [SRC=/local/path]\n"
	@printf "    $(C_GRAY)Updates amu/ modules from GitHub (preserving language, never touches "; \
	printf "src/; prefers global amu CLI when installed).$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make amu-reinstall$(C_RESET)\n"
	@printf "    $(C_GRAY)Reinstalls AMU tooling or switches language (pl <-> en).$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make amu-config-update$(C_RESET)\n"
	@printf "    $(C_GRAY)Configures auto-check frequency in "; \
	printf "amu/config-amu/amu-config.toml.$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make amu-workhelp$(C_RESET) (Alias: amu-how)\n"
	@printf "    $(C_GRAY)Guide to the 3 AMU modes: copy/clone, install, and update.$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make amu-clone / amu-global-install / amu-global-uninstall$(C_RESET)\n"
	@printf "    $(C_GRAY)Clone to a new project and install/remove global amu CLI.$(C_RESET)\n"

## help-tui: Interactive fzf browser for all help sections
help-tui:
	$(call print_banner,make help-tui)
	@if command -v fzf >/dev/null 2>&1; then \
		printf "%s\n" \
			"1.  Main command cockpit   (make help)" \
			"2.  Alphabetical list      (make help-all)" \
			"3.  Project initialization (make help-init)" \
			"4.  Build & cleanup        (make help-build)" \
			"5.  Tests & SPARK          (make help-test)" \
			"6.  Tools & quality        (make help-utils)" \
			"7.  Context dumps          (make help-dump)" \
			"8.  Git workflow           (make help-git)" \
			"9.  AMU management         (make help-amu)" \
			"10. Project lifecycle      (make workflow)" \
			"11. Testing procedures     (make workflow-test)" \
			"12. Git workflow guide     (make git-workhelp)" \
			"13. External vendor/ libs  (make help-vendor)" \
		| fzf --ansi --prompt="Select help section > " \
			--height=100% --reverse --preview-window=right:70%:wrap \
			--preview 'case {} in \
				*1.*)  $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help ;; \
				*2.*)  $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help-all ;; \
				*3.*)  $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help-init ;; \
				*4.*)  $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help-build ;; \
				*5.*)  $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help-test ;; \
				*6.*)  $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help-utils ;; \
				*7.*)  $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help-dump ;; \
				*8.*)  $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help-git ;; \
				*9.*)  $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help-amu ;; \
				*10.*) $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 workflow ;; \
				*11.*) $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 workflow-test ;; \
				*12.*) $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 git-workhelp ;; \
				*13.*) $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help-vendor ;; \
			esac' || true; \
	else \
		$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help-all-paged; \
	fi

## help-all-paged: Continuous paged printout of all help sections via less -RFX
help-all-paged:
	@PAGER_CMD="cat"; \
	if [ -t 1 ] && command -v less >/dev/null 2>&1; then PAGER_CMD="less -RFX"; fi; \
	( \
		$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help; printf "\n"; \
		$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help-init; printf "\n"; \
		$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help-build; printf "\n"; \
		$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help-test; printf "\n"; \
		$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help-utils; printf "\n"; \
		$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help-dump; printf "\n"; \
		$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help-git; printf "\n"; \
		$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help-amu; printf "\n"; \
		$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help-vendor; printf "\n"; \
		$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 workflow; printf "\n"; \
		$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 workflow-test; printf "\n"; \
		$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help-all; \
	) | $$PAGER_CMD

## workflow: Guide to the 4 main project lifecycle stages (Alias: wf)
workflow wf:
	$(call print_banner,make workflow)
	@printf "$(C_BLUE)======================================================================$(C_RESET)\n"
	@printf "$(C_BLUE)         PROJECT LIFECYCLE WORKFLOW GUIDE (4 MAIN STAGES)             "; \
	printf "$(C_RESET)\n"
	@printf "$(C_BLUE)======================================================================$(C_RESET)\n"
	@printf "$(C_GREEN)[1/4] START & SYNC:$(C_RESET)\n"
	@printf "  make git-getsync             - fetch remote changes cleanly (pull --rebase)\n"
	@printf "  make git-branch NAME=x       - create a safe working branch\n"
	@printf "  make doctor                  - verify GNAT, Alire, and platform SDK\n\n"
	@printf "$(C_GREEN)[2/4] DAILY DEVELOPMENT:$(C_RESET)\n"
	@printf "  make build / rebuild         - incremental or clean build (-O0, assertions)\n"
	@printf "  make run / run-bin           - run executable (for CLI applications)\n"
	@printf "  make format / format-check   - gnatpp formatting / Read-Only style check\n"
	@printf "  make git-push-inprogress     - save WIP across machines (working branches only)\n\n"
	@printf "$(C_GREEN)[3/4] QUALITY VERIFICATION & MERGE TO MAIN:$(C_RESET)\n"
	@printf "  make test-aunit              - run AUnit unit test suite\n"
	@printf "  make prove-l1 / prove-l2     - SPARK formal proofs (Data Flow / AoRTE)\n"
	@printf "  make verify                  - full 5-stage quality gate before main merge\n"
	@printf "  make coverage / cov-view     - GNATcov coverage measurement and TUI viewer\n\n"
	@printf "$(C_GREEN)[4/4] DIAGNOSTICS, AI DUMPS & RELEASE:$(C_RESET)\n"
	@printf "  make dump / dump-full        - generate clean context dumps for AI\n"
	@printf "  make metrics / stats         - McCabe complexity and source/asset stats\n"
	@printf "  make bump LEVEL=patch|minor  - bump version before vX.Y.Z tag\n"
	@printf "$(C_GRAY)%s$(C_RESET)\n" "======================================================================"

## workflow-test: Guide to the 4 testing & verification scenarios (Alias: wft)
workflow-test wft:
	$(call print_banner,make workflow-test)
	@printf "$(C_BLUE)======================================================================$(C_RESET)\n"
	@printf "$(C_BLUE)         FOUR-LEVEL TESTING & VERIFICATION PROCEDURE                  "; \
	printf "$(C_RESET)\n"
	@printf "$(C_BLUE)======================================================================$(C_RESET)\n"
	@printf "$(C_CYAN)LEVEL 1 — Fast dev loop (every few minutes):$(C_RESET)\n"
	@printf "  $(C_GREEN)make syntax && make build && make test-aunit$(C_RESET)\n"
	@printf "  $(C_GRAY)Fast semantic, assertion, and unit test verification without "; \
	printf "clean.$(C_RESET)\n\n"
	@printf "$(C_CYAN)LEVEL 2 — Before committing on working branch:$(C_RESET)\n"
	@printf "  $(C_GREEN)make format-check && make build && make test-all$(C_RESET)  "; \
	printf "$(C_GRAY)(test-aunit -> prove-l1)$(C_RESET)\n"
	@printf "  $(C_GRAY)Read-Only style check + AUnit tests + SPARK L1 Data Flow "; \
	printf "analysis.$(C_RESET)\n\n"
	@printf "$(C_CYAN)LEVEL 3 — Quality gate before merging into main:$(C_RESET)\n"
	@printf "  $(C_GREEN)make verify$(C_RESET)\n"
	@printf "  $(C_GRAY)Automated chain: syntax -> rebuild -> build-release -> aunit -> "; \
	printf "prove-l2.$(C_RESET)\n\n"
	@printf "$(C_CYAN)LEVEL 4 — Full milestone or release audit:$(C_RESET)\n"
	@printf "  $(C_GREEN)make verify && make prove-l3 && make coverage && make metrics && make "; \
	printf "stats$(C_RESET)\n"
	@printf "  $(C_GRAY)Pre/Post proofs (L3), GNATcov coverage, McCabe metrics, and project "; \
	printf "stats.$(C_RESET)\n"
	@printf "$(C_GRAY)%s$(C_RESET)\n" "======================================================================"

.PHONY: help help-all help-tui help-all-paged help-init help-build help-test \
        help-utils help-dump help-git help-amu workflow wf workflow-test wft

ifeq ($(IS_LIBRARY),0)
workflow-library wfl workflow-library-test wflt:
	@printf "$(C_YELLOW)Info: this project is a Program — library workflow applies to Libraries only.$(C_RESET)\n"
	@printf "$(C_CYAN)Use: make workflow (wf) or make workflow-test (wft).$(C_RESET)\n"
endif
