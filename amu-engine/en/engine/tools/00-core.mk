#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      AMU core module. Defines terminal colors, AMU Engine
#                    banner macros, build chain helpers, and update hooks.
#  -----------------------------------------------------------------------------
#  PATH:             en/amu/tools/00-core.mk
#  CREATED:          2026-12-14
#  =============================================================================

C_RESET  := \033[0m
C_BLUE   := \033[34;1m
C_GREEN  := \033[32;1m
C_YELLOW := \033[33;1m
C_RED    := \033[31;1m
C_CYAN   := \033[36;1m
C_GRAY   := \033[90m

define print_banner
	@if [ -z "$$AMU_BANNER_SHOWN" ] && [ -z "$$BANNER_SHOWN" ]; then \
		if command -v python3 >/dev/null 2>&1; then \
			python3 -c 'import re,sys; v=sys.argv[1]; txt="Ada Makefile Utils Framework (AMU Engine)  v"+v+"  - 2026"; p=max(0,78-len(txt)); l=p//2; r=p-l; c="\033[36;1m"; g="\033[32;1m"; z="\033[0m"; print(f"{c}╔"+("═"*78)+f"╗\n║{(chr(32)*l)}Ada Makefile Utils Framework {g}(AMU Engine){c}  v{v}  - 2026{(chr(32)*r)}║\n╚"+("═"*78)+f"╝{z}")' "$(AMU_VERSION)"; \
		else \
			printf "$(C_CYAN)================================================================================$(C_RESET)\n"; \
			printf "$(C_CYAN)  Ada Makefile Utils Framework $(C_GREEN)(AMU Engine)$(C_CYAN)  v%s  - 2026$(C_RESET)\n" "$(AMU_VERSION)"; \
			printf "$(C_CYAN)================================================================================$(C_RESET)\n"; \
		fi; \
		printf "$(C_GREEN)TARGET:$(C_RESET) $(C_BLUE)%s$(C_RESET)\n\n" "$(1)"; \
		export AMU_BANNER_SHOWN=1; \
	fi
endef

define check_gpr
	@if [ -z "$(GPR_FILE)" ] || [ ! -f "$(GPR_FILE)" ]; then \
		printf "$(C_RED)ERROR: No project file (*.gpr) detected in root directory.$(C_RESET)\n"; \
		printf "$(C_YELLOW)Hint: Initialize a project via 'make setup-project' or 'make "; \
		printf "amu-install'.$(C_RESET)\n"; \
		exit 1; \
	fi
endef


IS_LIBRARY := $(shell grep -qiE '^[[:space:]]*library[[:space:]]+project' \
	"$(GPR_FILE)" 2>/dev/null && echo 1 || echo 0)


HAS_EXAMPLE := $(if $(wildcard example/alire.toml),1,0)
SCOPE       ?=
ifeq ($(SCOPE),example)
   WORK_DIR    := example
   ACTIVE_GPR  := $(notdir $(firstword $(wildcard example/*.gpr)))
   ACTIVE_NAME := $(basename $(ACTIVE_GPR))
   ACTIVE_EXE  := $(ACTIVE_NAME)
   ACTIVE_LIB  := 0
   ACTIVE_SNAP := $(CURDIR)/$(DUMP_DIR)/snapshots/example
   ACTIVE_REP  := $(CURDIR)/$(DUMP_DIR)/reports/example
   ACTIVE_RTS  := $(CURDIR)/example/gnatcov_rts
else
   WORK_DIR    := .
   ACTIVE_GPR  := $(GPR_FILE)
   ACTIVE_NAME := $(PROJECT_NAME)
   ACTIVE_EXE  := $(EXE_NAME)
   ACTIVE_LIB  := $(IS_LIBRARY)
   ifeq ($(IS_LIBRARY),1)
      ACTIVE_SNAP := $(CURDIR)/$(DUMP_DIR)/snapshots/library
      ACTIVE_REP  := $(CURDIR)/$(DUMP_DIR)/reports/library
   else
      ACTIVE_SNAP := $(CURDIR)/$(DUMP_DIR)/snapshots
      ACTIVE_REP  := $(CURDIR)/$(DUMP_DIR)/reports
   endif
   ACTIVE_RTS  := $(CURDIR)/gnatcov_rts
endif

define check_amu_updates
	@if [ -z "$$AMU_BANNER_SHOWN" ] && [ -z "$$BANNER_SHOWN" ] && \
	   [ -t 0 ] && [ -t 1 ] && \
	   [ -f "$(AMU_SCRIPTS_DIR)/amu-check-update.py" ] && \
	   command -v python3 >/dev/null 2>&1; then \
		python3 "$(AMU_SCRIPTS_DIR)/amu-check-update.py" \
			--project-dir "$(CURDIR)" --mode passive || true; \
	fi
endef
