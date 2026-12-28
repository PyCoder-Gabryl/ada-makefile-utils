#!/usr/bin/env bash
#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Guide to the 3 AMU lifecycle modes (COPY/CLONE, INSTALL, UPDATE).
#  -----------------------------------------------------------------------------
#  PATH:             amu-engine/en/engine/scripts/amu-workhelp.sh
#  CREATED:          2026-12-14
#  =============================================================================

set -euo pipefail

printf "\n\033[1;36m======================================================================\033[0m\n"
printf "\033[1;36m  HOW AMU FRAMEWORK WORKS — 3 MODES & LIFECYCLE                       \033[0m\n"
printf "\033[1;36m======================================================================\033[0m\n\n"

printf "\033[1;34m[BLOCK 1/3] THREE AMU OPERATION MODES:\033[0m\n"
printf "  1. \033[1;33mCOPY / CLONE\033[0m  (make amu-clone | amu new | amu clone)\n"
printf "     Creates a clean target directory with AMU sources ready to install.\n"
printf "  2. \033[1;32mINSTALL\033[0m       (make amu-install)\n"
printf "     Deploys AMU Engine into a directory and optionally scaffolds an Ada project.\n"
printf "  3. \033[1;36mUPDATE\033[0m        (make amu-update | make amu-upgrade)\n"
printf "     Refreshes tooling inside an existing project from GitHub without touching src/.\n\n"

printf "\033[1;34m[BLOCK 2/3] DETAILED FLOW AND EFFECT OF EACH MODE:\033[0m\n"
printf "\033[1;33m  ▸ COPY / CLONE MODE:\033[0m\n"
printf "    • Inside AMU repo checks GitHub (2s timeout) and offers pull if newer;\n"
printf "      outside repo clones latest AMU from GitHub into /tmp.\n"
printf "    • Validates target path, previews non-empty folders via 'tree', strips .git/.idea.\n"
printf "    • \033[32mResult:\033[0m fresh directory ready for 'make amu-install'.\n\n"

printf "\033[1;32m  ▸ INSTALL MODE:\033[0m\n"
printf "    • Updates ~/.amu/ cache, installs modules into amu/, writes .amu-meta,\n"
printf "      amu/config-amu/amu-config.toml (7-day auto-check), and SHA-256 checksums.\n"
printf "    • Removes AMU source repo files (CHANGELOG/, .amu-repo) and switches to (AMU Engine).\n"
printf "    • \033[1;37mAfter Ada scaffolding (Step [5/5]):\033[0m\n"
printf "      Once your project is generated (Program or Library: src/, data/configs/*.adc,\n"
printf "      tests/, ci.yml, Git + hooks), \033[36mAMU operates as an embedded automation engine\033[0m\n"
printf "      providing 111 'make' targets: builds, AUnit, SPARK L1-L3, GNATcov, AI dumps.\n\n"

printf "\033[1;36m  ▸ UPDATE MODE:\033[0m\n"
printf "    • Compares local vs GitHub version, shows CHANGELOG, blocks unconfirmed MAJOR jumps.\n"
printf "    • Detects version and uses global amu / amu-migrate.py for update or full migration.\n"
printf "    • Supports --dry-run, 2 listings, Git checkpoint, backup and dump-txt/reports/ report.\n"
printf "    • \033[32mResult:\033[0m latest AMU Engine & SHA-256 — src/, tests/, data/, *.gpr stay untouched.\n\n"

printf "\033[1;34m[BLOCK 3/3] USEFUL MAINTENANCE COMMANDS:\033[0m\n"
printf "  • \033[36mmake amu-status\033[0m        — verify SHA-256 checksums, settings, and GH version\n"
printf "  • \033[36mmake amu-config-update\033[0m — change check interval (7/14/30 days or disable)\n"
printf "  • \033[36mmake amu-reinstall\033[0m     — repair modules or switch language (pl/en)\n"
printf "\033[1;36m======================================================================\033[0m\n\n"
