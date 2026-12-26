#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Główny, cienki plik Makefile (wspólny punkt wejścia PL/EN).
#                    Wykrywa tryb repozytorium AMU Builder lub zainstalowany projekt Ady.
#  -----------------------------------------------------------------------------
#  PATH:             Makefile
#  CREATED:          2026-12-14
#  =============================================================================

#  -----------------------------------------------------------------------------
#  SEKCJA: Konfiguracja projektu / Project configuration
#  -----------------------------------------------------------------------------
GPR_FILE        ?= $(firstword $(filter-out gnatcov_rts.gpr,$(wildcard *.gpr)))
PROJECT_NAME    ?= $(basename $(notdir $(GPR_FILE)))
EXE_NAME        ?= $(PROJECT_NAME)

NAME            ?=
GPR_NAME        ?=
REPO_NAME       ?=
SRC_SUBDIRS     ?= app configs core dbase driver example i18n

AUTHOR          ?= PyCoder Gabryl
EMAIL           ?= pycoder.gabryl@gmail.com
GITHUB_USER     ?= PyCoder-Gabryl
GITHUB_URL      ?= https://github.com/$(GITHUB_USER)
LICENSE         ?= Apache License 2.0

#  -----------------------------------------------------------------------------
#  SEKCJA: Ścieżki i narzędzia / Paths & tooling
#  -----------------------------------------------------------------------------
AMU_DIR         := $(CURDIR)/amu
AMU_TOOLS_DIR   := $(AMU_DIR)/tools
AMU_SCRIPTS_DIR := $(AMU_DIR)/scripts
AMU_HOOKS_DIR   := $(AMU_DIR)/hooks
AMU_MISC_DIR    := $(AMU_DIR)/misc

TEST_GPR        := tests/tests.gpr
TEST_RUNNER     := tests/bin/test_runner
DUMP_DIR        := dump-txt
COV_REPORT      := $(DUMP_DIR)/reports/coverage
COV_RTS_DIR     := $(CURDIR)/gnatcov_rts
COV_LEVEL       := stmt+decision

VERSION         := $(shell cat VERSION 2>/dev/null || echo "0.1.0")
AMU_VERSION     := $(shell cat $(AMU_DIR)/VERSION 2>/dev/null || cat VERSION 2>/dev/null || echo "3.8.0")

PROVE_TIMEOUT   ?= 30
REPO_VISIBILITY ?= private
LEVEL           ?= patch
DIR             ?= core
RM              := rm -rf

#  -----------------------------------------------------------------------------
#  SEKCJA: Środowisko systemowe / System environment
#  -----------------------------------------------------------------------------
ifeq (,$(findstring UTF-8,$(LANG))$(findstring utf8,$(LANG)))
   UTF8_LOCALE := $(shell locale -a 2>/dev/null | \
      grep -iE '^(C|en_US|pl_PL)\.utf-?8$$' | head -n 1)
   ifneq ($(UTF8_LOCALE),)
      export LANG   := $(UTF8_LOCALE)
      export LC_ALL := $(UTF8_LOCALE)
   else
      export LANG   := C.UTF-8
      export LC_ALL := C.UTF-8
   endif
endif
export PATH     := $(HOME)/.alire/bin:$(PATH)

.DEFAULT_GOAL   := help

#  -----------------------------------------------------------------------------
#  SEKCJA: Ładowanie modułów / Module loading (AMU repo vs installed project)
#  -----------------------------------------------------------------------------
ifneq (,$(wildcard .amu-repo))
   -include $(CURDIR)/amu-builder/amu-dev.mk
else
   -include $(AMU_TOOLS_DIR)/00-core.mk
   -include $(AMU_TOOLS_DIR)/01-init.mk
   -include $(AMU_TOOLS_DIR)/02-build.mk
   -include $(AMU_TOOLS_DIR)/03-test.mk
   -include $(AMU_TOOLS_DIR)/04-utils.mk
   -include $(AMU_TOOLS_DIR)/05-git.mk
   -include $(AMU_TOOLS_DIR)/06-dump.mk
   -include $(AMU_TOOLS_DIR)/07-help.mk
   -include $(AMU_TOOLS_DIR)/08-amu.mk
   ifneq (,$(shell grep -qiE '^[[:space:]]*library[[:space:]]+project' \
      "$(GPR_FILE)" 2>/dev/null && echo 1))
      -include $(AMU_TOOLS_DIR)/09-example.mk
   endif
   -include $(AMU_TOOLS_DIR)/10-vendor.mk
   -include $(CURDIR)/project.mk
endif
