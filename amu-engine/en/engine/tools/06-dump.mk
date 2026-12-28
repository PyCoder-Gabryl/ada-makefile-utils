#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Modular context and source code dump subsystem (dump-txt/).
#  -----------------------------------------------------------------------------
#  PATH:             en/amu/tools/06-dump.mk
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
		printf "  $(C_GREEN)Output file   : $(C_RESET)%s\n" "$1"; \
		if [ "$(CLIP)" = "1" ]; then \
			if command -v pbcopy >/dev/null 2>&1; then pbcopy < "$1"; \
			elif command -v wl-copy >/dev/null 2>&1; then wl-copy < "$1"; \
			elif command -v xclip >/dev/null 2>&1; then xclip -selection clipboard < "$1"; fi; \
		fi; \
		printf "  $(C_GRAY)Line count    : %s | Size: %s KB | Est. AI tokens: ~%s$(C_RESET)\n\n" "$$_lines" "$$_kb" "$$_tokens"; \
	fi
endef

## dump: Interactive menu for selecting project context dump
dump:
	$(call print_banner,make dump)
	@printf "%s\n" \
		"1.  Full source & config dump (dump-full)" \
		"2.  Application source only (dump-src)" \
		"3.  Package specs .ads only (dump-ads)" \
		"4.  Package bodies .adb only (dump-adb)" \
		"5.  Selected subdirectory in src/ (dump-dir)" \
		"6.  Custom file list pasted from AI (dump-list)" \
		"7.  Test harness and cases (dump-tests)" \
		"8.  Configs and text data in data/ (dump-data)" \
		"9.  Project file tree (dump-tree)" \
		"10. Makefile automation system (dump-makefile)" \
		"11. Project metadata & docs (dump-project)" \
		"12. Editor & formatter configs (dump-editor)" \
		"13. Environment, hardware & tools (dump-env)" \
		"14. Ada file headers audit (dump-headers)" \
	| if command -v fzf >/dev/null 2>&1; then \
		choice=$$(fzf --prompt="Select dump type > " --height=55% --reverse); \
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
			printf "\nSelect option (1-14, 0=cancel): "; if ! read -r ans; then [ -t 0 ] && { printf "\nPrzerwano / Aborted (Ctrl+D).\n"; exit 130; } || ans="0"; fi; \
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
				*) printf "$(C_YELLOW)  Invalid choice — enter 1-14 or 0.$(C_RESET)\n" ;; \
			esac; \
		done; \
	fi

## dump-full: Full dump of src/ + alire.toml + *.gpr + *.adc (Option: COMPACT=1)
dump-full dump-all:
	$(call print_banner,make dump-full)
	@mkdir -p $(DUMP_CODE_DIR)
	@OUT="$(DUMP_CODE_DIR)/full.txt"; rm -f "$$OUT"; \
	printf "$(C_BLUE)==> Generating full source and config dump "; \
	printf "(COMPACT=$(COMPACT))...$(C_RESET)\n"; \
	printf "    $(C_GRAY)Includes: alire.toml, *.gpr, data/configs/*.adc, and all src/ "; \
	printf "units$(C_RESET)\n"; \
	printf "=== ADA FILE HEADER TEMPLATE (80 CHARS) ===\n" >> "$$OUT"; \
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

## dump-list: Dumps a custom file list pasted in terminal (finish with empty line)
dump-list:
	$(call print_banner,make dump-list)
	@mkdir -p $(DUMP_CODE_DIR)
	@OUT="$(DUMP_CODE_DIR)/custom_list.txt"; rm -f "$$OUT"; \
	printf "$(C_YELLOW)Paste file paths (finish with an empty line [Enter]):$(C_RESET)\n"; \
	FILES_LIST=(); \
	while IFS= read -r line; do \
		line=$$(printf '%s' "$$line" | sed 's/^[ \t]*-[ \t]*//; s/^[ \t]*//; s/[ \t]*$$//; s/^\.\///'); \
		[ -z "$$line" ] && break; \
		FILES_LIST+=("$$line"); \
	done; \
	if [ $${#FILES_LIST[@]} -eq 0 ]; then printf "$(C_RED)No files to dump.$(C_RESET)\n"; exit 0; fi; \
	for f in "$${FILES_LIST[@]}"; do \
		if [ -f "$$f" ]; then \
			printf "================================================================================\n" >> "$$OUT"; \
			printf "FILE: %s\n" "$$f" >> "$$OUT"; \
			printf "================================================================================\n" >> "$$OUT"; \
			awk 'NR==1 && /^--  ={3,}/{h=1;next} h{if(/^--  ={3,}/){h=0;next}next} {print}' "$$f" >> "$$OUT"; \
			printf "\n\n" >> "$$OUT"; \
			printf "  $(C_GREEN)[OK]$(C_RESET) %s\n" "$$f"; \
		else \
			printf "  $(C_YELLOW)[Skipped - missing]$(C_RESET) %s\n" "$$f"; \
		fi; \
	done; \
	$(call print_dump_stats,$$OUT)

## dump-src: Dumps source code from src/ (KIND=all|ads|adb)
dump-src:
	$(call print_banner,make dump-src)
	@mkdir -p $(DUMP_CODE_DIR)
	@OUT="$(DUMP_CODE_DIR)/src.txt"; rm -f "$$OUT"; \
	KIND_FLAG="$(KIND)"; [ -z "$$KIND_FLAG" ] && KIND_FLAG="all"; \
	printf "$(C_BLUE)==> Generating src/ dump [scope: %s]...$(C_RESET)\n" "$$KIND_FLAG"; \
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

## dump-ads: Quick dump of package specifications (.ads) only
dump-ads:
	@$(MAKE) --no-print-directory dump-src KIND=ads

## dump-adb: Quick dump of package bodies (.adb) only
dump-adb:
	@$(MAKE) --no-print-directory dump-src KIND=adb

## dump-dir: Dumps a selected subdirectory in src/ (e.g. DIR=core)
dump-dir:
	$(call print_banner,make dump-dir)
	@D="$(DIR)"; \
	if [ -z "$$D" ]; then \
		printf "Available subdirectories in src/:\n"; \
		find $(WORK_DIR)/src -mindepth 1 -maxdepth 1 -type d | sed 's|^src/||' | sort | cat -n; \
		printf "$(C_CYAN)Enter subdirectory name: $(C_RESET)"; read -r D; \
	fi; \
	if [ ! -d "$(WORK_DIR)/src/$$D" ]; then printf "$(C_RED)Missing directory src/%s$(C_RESET)\n" "$$D"; exit 1; fi; \
	mkdir -p $(DUMP_CODE_DIR); OUT="$(DUMP_CODE_DIR)/$$D.txt"; rm -f "$$OUT"; \
	find "$(WORK_DIR)/src/$$D" -type f \( -name "*.ads" -o -name "*.adb" \) | sort | while read -r f; do \
		printf "================================================================================\n" >> "$$OUT"; \
		printf "FILE: %s\n" "$$f" >> "$$OUT"; \
		printf "================================================================================\n" >> "$$OUT"; \
		awk 'NR==1 && /^--  ={3,}/{h=1;next} h{if(/^--  ={3,}/){h=0;next}next} {print}' "$$f" >> "$$OUT"; \
		printf "\n\n" >> "$$OUT"; \
	done; \
	$(call print_dump_stats,$$OUT)

## dump-src-data: Combined dump of src/ code and data/ configs/assets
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

## dump-tests: Dumps AUnit test environment and test cases (tests/)
dump-tests:
	$(call print_banner,make dump-tests)
	@mkdir -p $(DUMP_TESTS_DIR); OUT="$(DUMP_TESTS_DIR)/tests.txt"; rm -f "$$OUT"; \
	printf "$(C_BLUE)==> Generating unit tests dump (tests/)...$(C_RESET)\n"; \
	find $(WORK_DIR)/tests -type f \( -name "*.gpr" -o -name "*.ads" -o -name "*.adb" \) 2>/dev/null | sort | while read -r f; do \
		printf "================================================================================\n" >> "$$OUT"; \
		printf "FILE: %s\n" "$$f" >> "$$OUT"; \
		printf "================================================================================\n" >> "$$OUT"; \
		cat "$$f" >> "$$OUT"; printf "\n\n" >> "$$OUT"; \
	done; \
	$(call print_dump_stats,$$OUT)

## dump-data: Dumps configs and text files from data/ (.adc, .toml, .json, .sql, .md)
dump-data:
	$(call print_banner,make dump-data)
	@mkdir -p $(DUMP_PROJ_DIR); OUT="$(DUMP_PROJ_DIR)/data.txt"; rm -f "$$OUT"; \
	printf "$(C_BLUE)==> Generating data/ configuration and text resources dump...$(C_RESET)\n"; \
	find $(WORK_DIR)/data -type f \( -name "*.adc" -o -name "*.toml" -o -name "*.json" -o -name "*.sql" -o -name "*.md" -o -name "*.txt" \) 2>/dev/null | sort | while read -r f; do \
		printf "================================================================================\n" >> "$$OUT"; \
		printf "FILE: %s\n" "$$f" >> "$$OUT"; \
		printf "================================================================================\n" >> "$$OUT"; \
		cat "$$f" >> "$$OUT"; printf "\n\n" >> "$$OUT"; \
	done; \
	$(call print_dump_stats,$$OUT)

## dump-editor: Dumps editor and formatter configs (.editorconfig, .clang-format, .cz.toml, .gitignore)
dump-editor:
	$(call print_banner,make dump-editor)
	@mkdir -p $(DUMP_PROJ_DIR); OUT="$(DUMP_PROJ_DIR)/editor.txt"; rm -f "$$OUT"; \
	printf "$(C_BLUE)==> Generating editor and Git config dump...$(C_RESET)\n"; \
	for f in .editorconfig .clang-format .cz.toml .gitignore .gitmodules; do \
		if [ -f "$$f" ]; then \
			printf "================================================================================\n" >> "$$OUT"; \
			printf "FILE: %s\n" "$$f" >> "$$OUT"; \
			printf "================================================================================\n" >> "$$OUT"; \
			cat "$$f" >> "$$OUT"; printf "\n\n" >> "$$OUT"; \
		fi; \
	done; \
	$(call print_dump_stats,$$OUT)

## dump-tree: Dumps project file tree (excluding build artifacts)
dump-tree:
	$(call print_banner,make dump-tree)
	@mkdir -p $(DUMP_PROJ_DIR); OUT="$(DUMP_PROJ_DIR)/tree.txt"; rm -f "$$OUT"; \
	printf "$(C_BLUE)==> Generating project file tree...$(C_RESET)\n"; \
	printf "=== PROJECT FILE TREE %s (%s) ===\n\n" "$(PROJECT_NAME)" "$$(date)" > "$$OUT"; \
	if command -v tree >/dev/null 2>&1; then \
		tree -I '.git|obj|bin|lib|alire|gnatcov_rts|coverage_report|dump-txt|.idea' >> "$$OUT"; \
	else \
		find . -not -path '*/.*' -not -path './obj*' -not -path './bin*' -not -path './lib*' \
			-not -path './alire*' -not -path './$(DUMP_DIR)*' | sort >> "$$OUT"; \
	fi; \
	$(call print_dump_stats,$$OUT)

## dump-tree-dir: Dumps project directory layout only
dump-tree-dir:
	$(call print_banner,make dump-tree-dir)
	@mkdir -p $(DUMP_PROJ_DIR); OUT="$(DUMP_PROJ_DIR)/tree_dirs.txt"; rm -f "$$OUT"; \
	printf "$(C_BLUE)==> Generating project directory layout...$(C_RESET)\n"; \
	printf "=== DIRECTORY LAYOUT %s (%s) ===\n\n" "$(PROJECT_NAME)" "$$(date)" > "$$OUT"; \
	find . -type d -not -path '*/.*' -not -path './obj*' -not -path './bin*' -not -path './lib*' \
		-not -path './alire*' -not -path './$(DUMP_DIR)*' | sort >> "$$OUT"; \
	$(call print_dump_stats,$$OUT)

## dump-makefile: Dumps Makefile and amu/tools/ modules
dump-makefile dump-make:
	$(call print_banner,make dump-makefile)
	@mkdir -p $(DUMP_MAKE_DIR); OUT="$(DUMP_MAKE_DIR)/makefile.txt"; rm -f "$$OUT"; \
	printf "$(C_BLUE)==> Generating Makefile automation dump...$(C_RESET)\n"; \
	for f in Makefile $$(find amu/tools -name "*.mk" 2>/dev/null | sort) $$(find amu-engine/en/engine/tools -name "*.mk" 2>/dev/null | sort); do \
		if [ -f "$$f" ]; then \
			printf "================================================================================\n" >> "$$OUT"; \
			printf "FILE: %s\n" "$$f" >> "$$OUT"; \
			printf "================================================================================\n" >> "$$OUT"; \
			cat "$$f" >> "$$OUT"; printf "\n\n" >> "$$OUT"; \
		fi; \
	done; \
	$(call print_dump_stats,$$OUT)

## dump-project: Dumps project docs and metadata (README, ROADMAP, VERSION, LICENSE, alire, gpr)
dump-project:
	$(call print_banner,make dump-project)
	@mkdir -p $(DUMP_PROJ_DIR); OUT="$(DUMP_PROJ_DIR)/project.txt"; rm -f "$$OUT"; \
	printf "$(C_BLUE)==> Generating project metadata and docs dump...$(C_RESET)\n"; \
	for f in README.md ROADMAP.md CONTRIBUTING.md VERSION LICENSE NOTICE alire.toml $(GPR_FILE); do \
		if [ -f "$$f" ]; then \
			printf "================================================================================\n" >> "$$OUT"; \
			printf "FILE: %s\n" "$$f" >> "$$OUT"; \
			printf "================================================================================\n" >> "$$OUT"; \
			cat "$$f" >> "$$OUT"; printf "\n\n" >> "$$OUT"; \
		fi; \
	done; \
	$(call print_dump_stats,$$OUT)

## dump-env: Dumps OS, hardware, toolchain versions, and shell environment
dump-env:
	$(call print_banner,make dump-env)
	@mkdir -p $(DUMP_ENV_DIR); OUT="$(DUMP_ENV_DIR)/environment.txt"; rm -f "$$OUT"; \
	printf "$(C_BLUE)==> Collecting system and toolchain diagnostics...$(C_RESET)\n"; \
	printf "=== SYSTEM AND HARDWARE ENVIRONMENT (%s) ===\n" "$$(date)" > "$$OUT"; \
	printf "Operating System  : %s\n" "$$(uname -srm)" >> "$$OUT"; \
	if [ "$$(uname -s)" = "Darwin" ]; then \
		printf "macOS Version     : %s\n" "$$(sw_vers -productVersion 2>/dev/null)" >> "$$OUT"; \
	fi; \
	printf "Shell ($$SHELL)    : %s\n" "$$SHELL" >> "$$OUT"; \
	printf "Terminal ($$TERM)  : %s (%s)\n\n" "$$TERM" "$$TERM_PROGRAM" >> "$$OUT"; \
	printf "=== TOOLCHAIN VERSIONS ===\n" >> "$$OUT"; \
	for t in alr gprbuild gnatprove gnatcov git gh python3 make; do \
		if command -v $$t >/dev/null 2>&1; then \
			printf "%-12s: %s\n" "$$t" "$$($$t --version 2>&1 | head -n 1)" >> "$$OUT"; \
		fi; \
	done; \
	$(call print_dump_stats,$$OUT)

## dump-headers: Dumps Ada file headers only for consistency audit
dump-headers:
	$(call print_banner,make dump-headers)
	@mkdir -p $(DUMP_CODE_DIR); OUT="$(DUMP_CODE_DIR)/headers.txt"; rm -f "$$OUT"; \
	printf "$(C_BLUE)==> Auditing Ada file headers in src/ and tests/...$(C_RESET)\n"; \
	find $(WORK_DIR)/src tests -type f \( -name "*.ads" -o -name "*.adb" \) 2>/dev/null | sort | while read -r f; do \
		printf "================================================================================\n" >> "$$OUT"; \
		printf "FILE: %s\n" "$$f" >> "$$OUT"; \
		printf "================================================================================\n" >> "$$OUT"; \
		awk 'NR==1 && /^--  ={3,}/{h=1;print;next} h{print;if(/^--  ={3,}/){exit}}' "$$f" >> "$$OUT"; \
		printf "\n\n" >> "$$OUT"; \
	done; \
	$(call print_dump_stats,$$OUT)

## dump-clean: Removes all generated files in dump-txt/
dump-clean clean-dump:
	$(call print_banner,make dump-clean)
	@printf "$(C_YELLOW)==> Cleaning dump directory $(DUMP_DIR)...$(C_RESET)\n"
	@if [ "$(ALL)" = "1" ]; then \
		$(RM) $(DUMP_DIR) context.txt; \
	else \
		$(RM) $(DUMP_DIR)/snapshots $(DUMP_DIR)/build context.txt; \
	fi
	@printf "$(C_GREEN)==> Directory $(DUMP_DIR) removed.$(C_RESET)\n"

.PHONY: dump dump-full dump-all dump-list dump-src dump-ads dump-adb dump-dir \
        dump-tests dump-data dump-src-data dump-editor dump-tree dump-tree-dir \
        dump-makefile dump-make dump-project dump-env dump-headers dump-clean clean-dump
