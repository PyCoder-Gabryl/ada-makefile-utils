#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Build, execution, and multi-level cleanup module.
#  -----------------------------------------------------------------------------
#  PATH:             en/amu/tools/02-build.mk
#  CREATED:          2026-12-14
#  =============================================================================

## build: Builds the project in development mode (debug: -O0, assertions, symbols)
build:
	$(call print_banner,make build)
	$(call check_gpr)
	@printf "$(C_BLUE)==> Building development target for $(PROJECT_NAME) (debug)...$(C_RESET)\n"
	@printf "    $(C_GRAY)Configuration : debug symbols (-g), assertions (-gnata), no "; \
	printf "optimization (-O0)$(C_RESET)\n"
	@if [ "$(ACTIVE_LIB)" = "1" ]; then \
		printf "    $(C_GRAY)Output target : library in lib/$(C_RESET)\n"; \
	else \
		printf "    $(C_GRAY)Output target : bin/%s$(C_RESET)\n" "$(EXE_NAME)"; \
	fi
	@(cd "$(WORK_DIR)" && alr build -- -j0 -XBUILD_MODE=debug)
	@printf "$(C_GREEN)==> Development build completed successfully.$(C_RESET)\n"
	@if [ "$(ACTIVE_LIB)" = "1" ]; then \
		printf "\n$(C_YELLOW)Next step: make test-aunit or make prove-l1$(C_RESET)\n"; \
	else \
		printf "\n$(C_YELLOW)Next step: make run or make test-aunit$(C_RESET)\n"; \
	fi

	$(call check_amu_updates)

## build-release: Builds optimized release target (-O2, -gnatwe, -gnatn)
build-release build-prod:
	$(call print_banner,make build-release)
	$(call check_gpr)
	@printf "$(C_BLUE)==> Building release target for $(PROJECT_NAME) (release)...$(C_RESET)\n"
	@printf "    $(C_GRAY)Configuration : optimization (-O2), inlining (-gnatn), warnings as "; \
	printf "errors (-gnatwe)$(C_RESET)\n"
	@(cd "$(WORK_DIR)" && alr build --release -- -j0 -XBUILD_MODE=release)
	@printf "$(C_GREEN)==> Release build completed successfully.$(C_RESET)\n"
	@if [ "$(ACTIVE_LIB)" != "1" ]; then \
		printf "\n$(C_YELLOW)Next step: make run-bin (run ./bin/$(EXE_NAME) directly)$(C_RESET)\n"; \
	fi

## build-sanitized: Builds project with memory sanitizers (ASan + UBSan, -O1 -g)
build-sanitized:
	$(call print_banner,make build-sanitized)
	$(call check_gpr)
	@if ! grep -q '"sanitized"' "$(WORK_DIR)/$(ACTIVE_GPR)" 2>/dev/null; then \
		printf "$(C_YELLOW)NOTE: This .gpr file does not yet define "sanitized" in Build_Mode_Type.$(C_RESET)\n"; exit 1; \
	fi
	@printf "$(C_BLUE)==> Building $(PROJECT_NAME) with sanitizers (ASan + UBSan)...$(C_RESET)\n"
	@(cd "$(WORK_DIR)" && alr build -- -j0 -XBUILD_MODE=sanitized)
	@printf "$(C_GREEN)==> Sanitized build completed successfully.$(C_RESET)\n"

## rebuild: Clean project rebuild (clean -> build)
rebuild:
	$(call print_banner,make rebuild)
	@printf "$(C_BLUE)==> Compound rebuild (clean -> build)...$(C_RESET)\n"
	@printf "$(C_BLUE)[1/2] Cleaning previous build artifacts...$(C_RESET)\n"
	@$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 clean
	@printf "$(C_BLUE)[2/2] Fresh development build...$(C_RESET)\n"
	@$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 build

## run: Runs the application via Alire
run:
	$(call print_banner,make run)
	$(call check_gpr)
	@if [ "$(ACTIVE_LIB)" = "1" ] && [ "$(HAS_EXAMPLE)" = "1" ]; then \
		$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 SCOPE=example run; \
	elif [ "$(ACTIVE_LIB)" = "1" ]; then \
		printf "$(C_YELLOW)==> Project $(PROJECT_NAME) is a LIBRARY / PACKAGE (no "; \
		printf "binary).$(C_RESET)\n"; \
		printf "    The 'make run' target does not apply here.\n"; \
		printf "    Use: $(C_CYAN)make test-aunit$(C_RESET) | $(C_CYAN)make prove-l1$(C_RESET) | "; \
		printf "$(C_CYAN)make coverage$(C_RESET)\n"; \
	else \
		printf "$(C_BLUE)==> Running $(PROJECT_NAME) via Alire (alr run)...$(C_RESET)\n"; \
		(cd "$(WORK_DIR)" && alr run); \
	fi

## run-bin: Runs the compiled binary directly from bin/
run-bin:
	$(call print_banner,make run-bin)
	$(call check_gpr)
	@if [ "$(ACTIVE_LIB)" = "1" ] && [ "$(HAS_EXAMPLE)" = "1" ]; then \
		$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 SCOPE=example run; \
	elif [ "$(ACTIVE_LIB)" = "1" ]; then \
		printf "$(C_YELLOW)==> Project $(PROJECT_NAME) is a LIBRARY / PACKAGE (no binary in "; \
		printf "bin/).$(C_RESET)\n"; \
		printf "    The 'make run-bin' target does not apply here.\n"; \
		printf "    Use: $(C_CYAN)make test-aunit$(C_RESET) | $(C_CYAN)make coverage$(C_RESET)\n"; \
	else \
		BIN="$(WORK_DIR)/bin/$(ACTIVE_EXE)"; [ -f "$$BIN.exe" ] && BIN="$$BIN.exe"; \
		if [ -f "$$BIN" ]; then \
			printf "$(C_BLUE)==> Launching binary directly: ./%s...$(C_RESET)\n" "$$BIN"; \
			"./$$BIN"; \
		else \
			printf "$(C_RED)Error: Missing bin/$(EXE_NAME) — run: make build$(C_RESET)\n"; exit 1; \
		fi; \
	fi

## clean: Removes object files, binaries, traces, and temporary files
clean:
	$(call print_banner,make clean)
	@printf "$(C_YELLOW)==> Cleaning build artifacts and test traces...$(C_RESET)\n"
	@printf "    $(C_GRAY)Removing: obj/, bin/, lib/, tests/obj/, tests/bin/, *.trace, *.map, "; \
	printf "*.npp$(C_RESET)\n"
	@find . ~/.local/share/alire/builds -type f \
		\( -name "*.stdout" -o -name "*.stderr" -o -name "*.cswi" -o -name "*.lexch" \) \
		-delete 2>/dev/null || true
	@find src tests -type f -name "*.npp" -delete 2>/dev/null || true
	@(cd "$(WORK_DIR)" && $(RM) obj bin lib tests/obj tests/bin bench/obj bench/bin gnatcov_rts gnatcov_rts.gpr) && $(RM) "$(ACTIVE_REP)/coverage"
	@$(RM) *.trace *.srctrace *.map *_metrics.txt context.txt
	@(cd "$(WORK_DIR)" && alr clean) 2>&1 | grep -v "could not be removed" || true
	@printf "$(C_GREEN)==> Object directories and traces removed.$(C_RESET)\n"

## clean-logs: Removes log files (logs/, *.log)
clean-logs:
	$(call print_banner,make clean-logs)
	@printf "$(C_YELLOW)==> Removing log files (logs/, *.log)...$(C_RESET)\n"
	@$(RM) logs *.log
	@printf "$(C_GREEN)==> Log files removed.$(C_RESET)\n"

## clean-reports: Removes test, metric, and coverage reports from dump-txt/reports/
clean-reports:
	$(call print_banner,make clean-reports)
	@printf "$(C_YELLOW)==> Cleaning reports (dump-txt/reports/)...$(C_RESET)\n"
	@$(RM) $(ACTIVE_REP)/aunit.txt $(ACTIVE_REP)/spark_*.txt \
		$(ACTIVE_REP)/*_metrics.txt $(ACTIVE_REP)/metrix.xml \
		$(ACTIVE_REP)/coverage 2>/dev/null || true
	@printf "$(C_GREEN)==> Reports cleaned.$(C_RESET)\n"

## clean-all: Deep cleanup (clean -> clean-logs -> clean-reports -> dumps/config)
clean-all:
	$(call print_banner,make clean-all)
	@printf "$(C_YELLOW)==> Deep cleanup of development workspace...$(C_RESET)\n"
	@$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 clean
	@$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 clean-logs
	@$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 clean-reports
	@$(RM) dump-txt/snapshots dump-txt/build dump-txt/tests \
		dist share config *_install_manifest.xml
	@printf "$(C_GREEN)==> Deep project cleanup completed.$(C_RESET)\n"

.PHONY: build build-release build-prod build-sanitized rebuild run run-bin clean clean-logs clean-reports clean-all
