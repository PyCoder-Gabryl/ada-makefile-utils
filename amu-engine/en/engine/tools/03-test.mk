#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Quality verification module: AUnit tests, SPARK L1-L3
#                    formal proofs, GNATcov code coverage, and verify gate.
#  -----------------------------------------------------------------------------
#  PATH:             en/amu/tools/03-test.mk
#  CREATED:          2026-12-14
#  =============================================================================

REPORTS_DIR := $(ACTIVE_REP)

## test-aunit: Compiles and runs standalone AUnit test environment (tests/tests.gpr)
test-aunit:
	$(call print_banner,make test-aunit)
	@if [ ! -f "$(WORK_DIR)/$(TEST_GPR)" ]; then \
		printf "$(C_RED)Error: Missing $(TEST_GPR) — create test environment first.$(C_RESET)\n"; exit 1; \
	fi
	@printf "$(C_BLUE)==> Compiling and running AUnit unit tests...$(C_RESET)\n"
	@printf "    $(C_GRAY)Test environment (AUnit) : $(TEST_GPR) -> report in $(REPORTS_DIR)/aunit.txt$(C_RESET)\n"
	@mkdir -p $(REPORTS_DIR)
	@(cd "$(WORK_DIR)" && alr exec gprbuild -- -p -P $(TEST_GPR) -j0)
	@bash -o pipefail -c '(cd "$(WORK_DIR)" && $(TEST_RUNNER)) | tee $(REPORTS_DIR)/aunit.txt' || { \
		_rc=$$?; \
		if grep -q "erroneous memory access" "$(REPORTS_DIR)/aunit.txt" 2>/dev/null && \
		   grep -q "27\.0\.0" "$(WORK_DIR)/alire/alire.lock" "$(WORK_DIR)/alire.lock" 2>/dev/null; then \
			printf "$(C_YELLOW)[AMU WARN] Known aunit 27.0.0 regression detected (Tested_Line=0 -> CONSTRAINT_ERROR).$(C_RESET)\n"; \
			printf "$(C_YELLOW)Set in alire.toml: aunit = \"<27.0.0\" (use 26.x) and run: alr -n update$(C_RESET)\n"; \
		fi; \
		exit $$_rc; \
	}
	@printf "$(C_GREEN)==> All AUnit unit tests passed successfully.$(C_RESET)\n"
	@printf "\n$(C_YELLOW)Next step: make prove-l1 (SPARK data flow analysis)$(C_RESET)\n"

## test: Runs AUnit unit tests (shortcut for make test-aunit)
test:
	$(call print_banner,make test)
	@printf "$(C_BLUE)==> Running AUnit unit tests (test-aunit)...$(C_RESET)\n"
	@$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 SCOPE=$(SCOPE) test-aunit

## test-sanitized: Builds and runs AUnit tests with ASan + UBSan (BUILD_MODE=sanitized)
test-sanitized:
	$(call print_banner,make test-sanitized)
	@if [ ! -f "$(WORK_DIR)/$(TEST_GPR)" ]; then \
		printf "$(C_RED)Error: Missing $(TEST_GPR).$(C_RESET)\n"; exit 1; \
	fi
	@if ! grep -q '"sanitized"' "$(WORK_DIR)/$(TEST_GPR)" 2>/dev/null; then \
		printf "$(C_YELLOW)NOTE: $(TEST_GPR) does not define 'sanitized' mode yet.$(C_RESET)\n"; exit 1; \
	fi
	@mkdir -p $(REPORTS_DIR)
	@printf "$(C_BLUE)==> Running AUnit tests with sanitizers (ASan + UBSan)...$(C_RESET)\n"
	@if ! (cd "$(WORK_DIR)" && alr exec gprbuild -- -p -P $(TEST_GPR) -j0 -XBUILD_MODE=sanitized); then \
		printf "$(C_YELLOW)Hint: on macOS ARM64 some FSF GNAT builds omit libasan/libubsan (works on Linux/CI).$(C_RESET)\n"; \
		exit 1; \
	fi
	@bash -o pipefail -c '(cd "$(WORK_DIR)" && $(TEST_RUNNER)) | tee $(REPORTS_DIR)/aunit_sanitized.txt'
	@printf "$(C_GREEN)==> Sanitized AUnit tests passed successfully.$(C_RESET)\n"

## prove-l1: SPARK Level 1 — Data Flow analysis
prove-l1:
	$(call print_banner,make prove-l1)
	$(call check_gpr)
	@printf "$(C_BLUE)==> SPARK Level 1: Data Flow analysis...$(C_RESET)\n"
	@printf "    $(C_GRAY)Checking: uninitialized reads, Global/Depends contracts -> "; \
	printf "$(REPORTS_DIR)/spark_l1.txt$(C_RESET)\n"
	@mkdir -p $(REPORTS_DIR)
	@bash -o pipefail -c '(cd "$(WORK_DIR)" && alr exec gnatprove -- -P $(ACTIVE_GPR) \
		--no-subprojects --level=1 -j0 -XSPARK_MODE=On \
		--timeout=$(PROVE_TIMEOUT)) | tee $(REPORTS_DIR)/spark_l1.txt'; \
	_rc=$$?; \
	if command -v python3 >/dev/null 2>&1 && [ -f "$(AMU_SCRIPTS_DIR)/amu-spark-summary.py" ]; then \
		python3 -B "$(AMU_SCRIPTS_DIR)/amu-spark-summary.py" --work-dir "$(WORK_DIR)" --level L1 --report "$(REPORTS_DIR)/spark_l1.txt" || true; \
	fi; \
	exit $$_rc
	@printf "$(C_GREEN)==> SPARK L1: Data Flow analysis passed.$(C_RESET)\n"
	@printf "\n$(C_YELLOW)Next step: make prove-l2 (Absence of Run-Time Errors proof)$(C_RESET)\n"

## prove-l2: SPARK Level 2 — Absence of Run-Time Errors proof (AoRTE, Alias: prove)
prove-l2 prove:
	$(call print_banner,make prove-l2)
	$(call check_gpr)
	@printf "$(C_BLUE)==> SPARK Level 2: Absence of Run-Time Errors (AoRTE) proof...$(C_RESET)\n"
	@printf "    $(C_GRAY)Proving: no buffer overflows, division by zero, or range violations -> "; \
	printf "$(REPORTS_DIR)/spark_l2.txt$(C_RESET)\n"
	@mkdir -p $(REPORTS_DIR)
	@bash -o pipefail -c '(cd "$(WORK_DIR)" && alr exec gnatprove -- -P $(ACTIVE_GPR) \
		--no-subprojects --level=2 -j0 -XSPARK_MODE=On \
		--timeout=$(PROVE_TIMEOUT)) | tee $(REPORTS_DIR)/spark_l2.txt'; \
	_rc=$$?; \
	if command -v python3 >/dev/null 2>&1 && [ -f "$(AMU_SCRIPTS_DIR)/amu-spark-summary.py" ]; then \
		python3 -B "$(AMU_SCRIPTS_DIR)/amu-spark-summary.py" --work-dir "$(WORK_DIR)" --level L2 --report "$(REPORTS_DIR)/spark_l2.txt" || true; \
	fi; \
	exit $$_rc
	@printf "$(C_GREEN)==> SPARK L2: Absence of run-time errors formally proven.$(C_RESET)\n"
	@printf "\n$(C_YELLOW)Next step: make prove-l3 (Pre/Post contract proof) or make "; \
	printf "verify$(C_RESET)\n"

## prove-l3: SPARK Level 3 — Functional Pre/Post contract verification
prove-l3:
	$(call print_banner,make prove-l3)
	$(call check_gpr)
	@printf "$(C_BLUE)==> SPARK Level 3: Functional Pre/Post contract verification...$(C_RESET)\n"
	@printf "    $(C_GRAY)Proving: full implementation compliance with Pre/Post contracts -> "; \
	printf "$(REPORTS_DIR)/spark_l3.txt$(C_RESET)\n"
	@mkdir -p $(REPORTS_DIR)
	@bash -o pipefail -c '(cd "$(WORK_DIR)" && alr exec gnatprove -- -P $(ACTIVE_GPR) \
		--no-subprojects --level=3 -j0 -XSPARK_MODE=On \
		--timeout=$(PROVE_TIMEOUT)) | tee $(REPORTS_DIR)/spark_l3.txt'; \
	_rc=$$?; \
	if command -v python3 >/dev/null 2>&1 && [ -f "$(AMU_SCRIPTS_DIR)/amu-spark-summary.py" ]; then \
		python3 -B "$(AMU_SCRIPTS_DIR)/amu-spark-summary.py" --work-dir "$(WORK_DIR)" --level L3 --report "$(REPORTS_DIR)/spark_l3.txt" || true; \
	fi; \
	exit $$_rc
	@printf "$(C_GREEN)==> SPARK L3: Functional contracts proven successfully.$(C_RESET)\n"

## test-all: Compound fast verification (test-aunit -> prove-l1)
test-all:
	$(call print_banner,make test-all)
	@printf "$(C_BLUE)==> Compound fast verification (test-aunit -> prove-l1)...$(C_RESET)\n"
	@printf "$(C_BLUE)[1/2] AUnit unit tests...$(C_RESET)\n"
	@$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 test-aunit
	@printf "$(C_BLUE)[2/2] SPARK L1 data flow analysis...$(C_RESET)\n"
	@$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 prove-l1
	@printf "$(C_GREEN)==> Compound test-all suite passed.$(C_RESET)\n"

## bench: Builds (-O2) and runs Ada.Real_Time microbenchmarks (bench/)
bench:
	$(call print_banner,make bench)
	$(call check_gpr)
	@if [ ! -f "$(WORK_DIR)/bench/bench.gpr" ]; then \
		LANG_V="$$(grep '^LANG=' "$(AMU_DIR)/.amu-meta" 2>/dev/null | cut -d= -f2 || echo "en")"; \
		TROOT="$(HOME)/.amu/amu-engine/$$LANG_V/ada-init/bench"; \
		[ -d "$$TROOT" ] || TROOT="$(CURDIR)/amu-engine/$$LANG_V/ada-init/bench"; \
		if [ "$(INIT)" != "1" ]; then \
			if [ ! -t 0 ]; then \
				printf "$(C_YELLOW)Missing bench/bench.gpr — run: make bench INIT=1$(C_RESET)\n"; exit 0; \
			fi; \
			printf "$(C_CYAN)Missing bench/ — create Ada.Real_Time microbenchmark starter? [Y/n]: $(C_RESET)"; \
			if ! read -r _ba; then printf "\nAborted (Ctrl+D).\n"; exit 130; fi; \
			case "$$_ba" in ""|t|T|tak|Tak|y|Y|yes) : ;; *) exit 0 ;; esac; \
		fi; \
		[ -d "$$TROOT" ] || { printf "$(C_RED)Missing ada-init/bench templates.$(C_RESET)\n"; exit 1; }; \
		mkdir -p "$(WORK_DIR)/bench/src"; \
		GPR_ID="$$(grep -iE '^[[:space:]]*(library[[:space:]]+)?project[[:space:]]+' "$(WORK_DIR)/$(ACTIVE_GPR)" 2>/dev/null | awk '{for(i=1;i<=NF;i++) if(tolower($$i)=="project"){print $$(i+1); exit}}')"; \
		[ -n "$$GPR_ID" ] || GPR_ID="$(ACTIVE_NAME)"; \
		sed -e "s|@PROJECT@|$$GPR_ID|g" -e "s|@PROJECT_LOWER@|$(ACTIVE_NAME)|g" "$$TROOT/bench.gpr.tpl" > "$(WORK_DIR)/bench/bench.gpr"; \
		sed -e "s|@PROJECT@|$$GPR_ID|g" -e "s|@PROJECT_LOWER@|$(ACTIVE_NAME)|g" "$$TROOT/bench_runner.adb.tpl" > "$(WORK_DIR)/bench/src/bench_runner.adb"; \
		printf "$(C_GREEN)==> Created microbenchmark starter in $(WORK_DIR)/bench/.$(C_RESET)\n"; \
	fi
	@mkdir -p $(REPORTS_DIR)
	@printf "$(C_BLUE)==> Building (-O2) and running benchmarks (bench/)...$(C_RESET)\n"
	@(cd "$(WORK_DIR)" && alr exec gprbuild -- -p -P bench/bench.gpr -j0)
	@bash -o pipefail -c '(cd "$(WORK_DIR)" && ./bench/bin/bench_runner) | tee $(REPORTS_DIR)/bench.txt'
	@printf "$(C_GREEN)==> Report saved to $(REPORTS_DIR)/bench.txt$(C_RESET)\n"

## verify: Quality gate before main (syntax -> rebuild -> release -> aunit -> l2)
verify:
	$(call print_banner,make verify)
	@printf "$(C_BLUE)==> Strict quality gate (5 stages before merging to main)...$(C_RESET)\n"
	@printf "$(C_BLUE)[1/5] Semantics and style rules check (syntax)...$(C_RESET)\n"
	@$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 syntax
	@printf "$(C_BLUE)[2/5] Clean development rebuild (rebuild)...$(C_RESET)\n"
	@$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 rebuild
	@printf "$(C_BLUE)[3/5] Release build with -gnatwe (build-release)...$(C_RESET)\n"
	@$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 build-release
	@printf "$(C_BLUE)[4/5] Running AUnit test suite (test-aunit)...$(C_RESET)\n"
	@$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 test-aunit
	@printf "$(C_BLUE)[5/5] SPARK AoRTE mathematical proof L2 (prove-l2)...$(C_RESET)\n"
	@$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 prove-l2
	@printf "\n$(C_GREEN)======================================================================$(C_RESET)\n"
	@printf "$(C_GREEN)==> QUALITY GATE PASSED: Code meets main branch requirements.$(C_RESET)\n"
	@printf "$(C_GREEN)======================================================================$(C_RESET)\n"

	$(call check_amu_updates)

## coverage: Code coverage analysis using AUnit test environment (GNATcov)
coverage cov:
	$(call print_banner,make coverage)
	$(call check_gpr)
	@printf "$(C_BLUE)==> GNATcov code coverage analysis ($(COV_LEVEL))...$(C_RESET)\n"
	@printf "    $(C_GRAY)[1/5] Cleaning previous artifacts...$(C_RESET)\n"
	@$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 SCOPE=$(SCOPE) clean
	@mkdir -p $(REPORTS_DIR)/coverage $(ACTIVE_RTS)
	@printf "    $(C_GRAY)[2/5] Setting up GNATcov runtime library...$(C_RESET)\n"
	@(cd "$(WORK_DIR)" && alr exec -- gnatcov setup --prefix=$(ACTIVE_RTS))
	@printf "    $(C_GRAY)[3/5] Instrumenting sources of $(ACTIVE_NAME)...$(C_RESET)\n"
	@(cd "$(WORK_DIR)" && alr exec -- sh -c 'GPR_PROJECT_PATH="$(ACTIVE_RTS)/share/gpr:$$GPR_PROJECT_PATH" gnatcov instrument -P $(ACTIVE_GPR) --no-subprojects --level=$(COV_LEVEL) --dump-trigger=atexit --projects=$(ACTIVE_NAME)')
	@printf "    $(C_GRAY)[4/5] Building test environment and collecting trace...$(C_RESET)\n"
	@(cd "$(WORK_DIR)" && alr exec -- sh -c 'GPR_PROJECT_PATH="$(ACTIVE_RTS)/share/gpr:$$GPR_PROJECT_PATH" gprbuild -P $(TEST_GPR) -j0 --src-subdirs=gnatcov-instr --implicit-with=gnatcov_rts.gpr -cargs:Ada -gnatwn -gnatyN')
	@(cd "$(WORK_DIR)" && alr exec -- sh -c 'GNATCOV_TRACE_FILE="$(CURDIR)/$(ACTIVE_NAME).srctrace" $(TEST_RUNNER)')
	@printf "    $(C_GRAY)[5/5] Generating .xcov reports in $(REPORTS_DIR)/coverage/...$(C_RESET)\n"
	@(cd "$(WORK_DIR)" && alr exec -- sh -c 'GPR_PROJECT_PATH="$(ACTIVE_RTS)/share/gpr:$$GPR_PROJECT_PATH" gnatcov coverage -P $(ACTIVE_GPR) --no-subprojects --level=$(COV_LEVEL) --annotate=xcov --output-dir=$(REPORTS_DIR)/coverage "$(CURDIR)/$(ACTIVE_NAME).srctrace"')
	@printf "$(C_GREEN)==> Coverage report generated in $(REPORTS_DIR)/coverage/$(C_RESET)\n"
	@$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 SCOPE=$(SCOPE) coverage-summary

## coverage-app: Code coverage via manual application run
coverage-app:
	$(call print_banner,make coverage-app)
	$(call check_gpr)
	@if [ "$(ACTIVE_LIB)" = "1" ] && [ "$(HAS_EXAMPLE)" = "1" ]; then \
		$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 SCOPE=example coverage-app; \
	elif [ "$(ACTIVE_LIB)" = "1" ]; then \
		printf "$(C_YELLOW)==> Project $(ACTIVE_NAME) is a LIBRARY / PACKAGE (no standalone binary).$(C_RESET)\n"; \
		printf "    The 'make coverage-app' target does not apply — run: $(C_CYAN)make coverage$(C_RESET)\n"; \
	else \
		set -e; \
		printf "$(C_BLUE)==> Coverage analysis via manual application execution...$(C_RESET)\n"; \
		$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 SCOPE=$(SCOPE) clean; \
		mkdir -p $(REPORTS_DIR)/coverage $(ACTIVE_RTS); \
		(cd "$(WORK_DIR)" && alr exec -- gnatcov setup --prefix=$(ACTIVE_RTS) && \
			alr exec -- sh -c 'GPR_PROJECT_PATH="$(ACTIVE_RTS)/share/gpr:$$GPR_PROJECT_PATH" gnatcov instrument -P $(ACTIVE_GPR) --no-subprojects --level=$(COV_LEVEL) --dump-trigger=atexit --projects=$(ACTIVE_NAME)' && \
			alr exec -- sh -c 'GPR_PROJECT_PATH="$(ACTIVE_RTS)/share/gpr:$$GPR_PROJECT_PATH" gprbuild -P $(ACTIVE_GPR) -j0 --src-subdirs=gnatcov-instr --implicit-with=gnatcov_rts.gpr -cargs:Ada -gnatwn -gnatyN'); \
		printf "$(C_YELLOW)Instruction: Exercise the application in terminal and exit cleanly.$(C_RESET)\n"; \
		(cd "$(WORK_DIR)" && alr exec -- sh -c 'GNATCOV_TRACE_FILE="$(CURDIR)/$(WORK_DIR)/$(ACTIVE_NAME).srctrace" ./bin/$(ACTIVE_EXE)' && \
			alr exec -- sh -c 'GPR_PROJECT_PATH="$(ACTIVE_RTS)/share/gpr:$$GPR_PROJECT_PATH" gnatcov coverage -P $(ACTIVE_GPR) --no-subprojects --level=$(COV_LEVEL) --annotate=xcov --output-dir=$(REPORTS_DIR)/coverage "$(CURDIR)/$(WORK_DIR)/$(ACTIVE_NAME).srctrace"'); \
		$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 SCOPE=$(SCOPE) coverage-summary; \
	fi

## coverage-summary: Percentage coverage table from .xcov files
coverage-summary cov-sum:
	$(call print_banner,make coverage-summary)
	@COV_PATH="$(REPORTS_DIR)/coverage"; \
	if [ ! -d "$$COV_PATH" ]; then \
		printf "$(C_RED)No reports in $$COV_PATH. Run: make coverage$(C_RESET)\n"; exit 1; \
	fi; \
	printf "\n$(C_BLUE)======================================================================$(C_RESET)\n"; \
	printf "$(C_BLUE)              CODE COVERAGE SUMMARY (GNATcov)                         "; \
	printf "$(C_RESET)\n"; \
	printf "$(C_BLUE)======================================================================$(C_RESET)\n"; \
	printf "  %-36s %8s %8s %10s\n" "SOURCE FILE" "COVERED" "MISS" "COVERAGE"; \
	printf "  %s\n" "------------------------------------------------------------------"; \
	for f in $$COV_PATH/*.xcov; do \
		[ -f "$$f" ] || continue; \
		base=$$(basename "$$f" .xcov); \
		cov=$$(awk '$$2 ~ /^\+:/ {c++} END {print c+0}' "$$f"); \
		uncov=$$(awk '$$2 ~ /^[-!]:/ {c++} END {print c+0}' "$$f"); \
		total=$$((cov + uncov)); \
		if [ $$total -gt 0 ]; then \
			pct=$$((cov * 100 / total)); \
			if [ $$pct -eq 100 ]; then col="$(C_GREEN)"; \
			elif [ $$pct -ge 50 ]; then col="$(C_YELLOW)"; \
			else col="$(C_RED)"; fi; \
			printf "  %-36s %8d %8d $${col}%9d%%$(C_RESET)\n" "$$base" "$$cov" "$$uncov" "$$pct"; \
		else \
			printf "  %-36s %8s %8s %10s\n" "$$base" "-" "-" "no code"; \
		fi; \
	done; \
	printf "  %s\n" "------------------------------------------------------------------"; \
	printf "  $(C_GRAY)Legend: (+) covered | (-/!) missed | .ads without executable "; \
	printf "code$(C_RESET)\n"; \
	printf "$(C_YELLOW)TUI preview line by line: make show-coverage (alias: make "; \
	printf "cov-view)$(C_RESET)\n\n"

## show-coverage: Interactive fzf TUI browser for .xcov coverage reports
show-coverage cov-view:
	$(call print_banner,make show-coverage)
	@COV_PATH="$(REPORTS_DIR)/coverage"; \
	if [ ! -d "$$COV_PATH" ]; then \
		printf "$(C_RED)Missing directory $$COV_PATH. Run first: make coverage$(C_RESET)\n"; exit 1; \
	fi; \
	if command -v fzf >/dev/null 2>&1; then \
		(cd "$$COV_PATH" && fzf --prompt="Report file > " \
			--height=100% --reverse \
			--header="Arrows: up/down | ESC: exit | (+) green, (-) red" \
			--preview-window=right:70%:wrap \
			--preview 'awk '\'$$2 ~ /^\+:/ {print "\033[32m" $$0 "\033[0m"} \
				$$2 ~ /^[-!]:/ {print "\033[31;1m" $$0 "\033[0m"} \
				$$2 ~ /^\.:/ {print "\033[90m" $$0 "\033[0m"} \
				$$2 !~ /^[\+\-\!\.]/ {print $$0}'\' {}' \
		) || true; \
		$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 coverage-summary; \
	else \
		if [ "$$(uname -s)" = "Darwin" ]; then open "$$COV_PATH"; else xdg-open "$$COV_PATH"; fi; \
	fi

.PHONY: test-aunit test test-sanitized prove-l1 prove-l2 prove prove-l3 test-all verify \
        bench coverage cov coverage-app coverage-summary cov-sum show-coverage cov-view
