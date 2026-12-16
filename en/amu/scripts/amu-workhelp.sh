#!/usr/bin/env bash
set -euo pipefail

#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Architectural guide to AMU installer & lifecycle modes
#                    (COPY/CLONE, INSTALL, UPDATE).
#  =============================================================================

printf "\n\033[1;36m======================================================================\033[0m\n"
printf "\033[1;36m  HOW AMU FRAMEWORK WORKS — 3 MODES & PROJECT LIFECYCLE               \033[0m\n"
printf "\033[1;36m======================================================================\033[0m\n\n"

# BLOCK 1: Overview of modes
printf "\033[1;34m[BLOCK 1/3] THREE AMU INSTALLER & MANAGEMENT MODES:\033[0m\n"
printf "  1. \033[1;33mCOPY / CLONE\033[0m  (make amu-clone | amu new | amu clone)\n"
printf "     Prepares a clean target directory with AMU sources ready to install.\n"
printf "  2. \033[1;32mINSTALL\033[0m       (make amu-install)\n"
printf "     Deploys AMU tooling into directory and optionally scaffolds Ada project.\n"
printf "  3. \033[1;36mUPDATE\033[0m        (make amu-update | make amu-upgrade)\n"
printf "     Refreshes tooling inside an existing project without touching source code.\n\n"

# BLOCK 2: Detailed behavior and effects
printf "\033[1;34m[BLOCK 2/3] HOW EACH MODE WORKS & WHAT IT PRODUCES:\033[0m\n"
printf "\033[1;33m  ▸ COPY / CLONE MODE (Skeleton cloning):\033[0m\n"
printf "    • Inside AMU repo: checks GitHub for updates (2s timeout) and offers pull;\n"
printf "      outside repo: fetches latest AMU from GitHub to /tmp (or ~/.amu offline).\n"
printf "    • Validates path, inspects non-empty dirs via 'tree', filters out artifacts\n"
printf "      (.git, .idea, dump/) and cleans /tmp temporary files.\n"
printf "    • \033[32mResult:\033[0m clean directory ready for 'make amu-install'.\n\n"

printf "\033[1;32m  ▸ INSTALL MODE (Installation & Ada scaffolding):\033[0m\n"
printf "    • Caches templates in ~/.amu/, copies modules into amu/, writes .amu-meta,\n"
printf "      amu/config-amu/amu-config.toml (7-day check), and SHA-256 checksums.\n"
printf "    • Removes AMU repo source files (CHANGELOG/, .amu-repo, etc.).\n"
printf "    • \033[1;37mWhat happens to AMU after Ada project initialization (Step [5/5]):\033[0m\n"
printf "      Once your Ada project is generated (CLI Program or Library: src/,\n"
printf "      data/configs/*.adc, tests/, ci.yml, Git + hooks), \033[36mAMU stops acting as an\033[0m\n"
printf "      \033[36minstaller and becomes an embedded build & quality automation engine\033[0m in\n"
printf "      amu/, providing 45 targets: builds, AUnit, SPARK L1-L3, GNATcov,\n"
printf "      AI context dumps, Git workflow, 'make release', and update checks.\n\n"

printf "\033[1;36m  ▸ UPDATE MODE (Safe in-project upgrade):\033[0m\n"
printf "    • Compares local vs GitHub version, displays CHANGELOG for new release,\n"
printf "      and blocks incompatible MAJOR bumps unless migration is confirmed.\n"
printf "    • Fetches update into /tmp and replaces only amu/ modules.\n"
printf "    • \033[32mResult:\033[0m newest AMU tooling and checksums — your src/, tests/,\n"
printf "      data/, and *.gpr remain 100%% untouched.\n\n"

# BLOCK 3: Quick maintenance cheat-sheet
printf "\033[1;34m[BLOCK 3/3] USEFUL MAINTENANCE COMMANDS:\033[0m\n"
printf "  • \033[36mmake amu-status\033[0m        — verify SHA-256, settings, and GitHub version\n"
printf "  • \033[36mmake amu-config-update\033[0m — change check interval (7/14/30 days or off)\n"
printf "  • \033[36mmake amu-reinstall\033[0m     — repair tooling or switch language (pl/en)\n"
printf "\033[1;36m======================================================================\033[0m\n\n"
