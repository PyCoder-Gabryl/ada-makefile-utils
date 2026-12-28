#!/usr/bin/env bash
#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      AMU tooling reinstaller and framework language switcher (pl <-> en).
#  -----------------------------------------------------------------------------
#  PATH:             amu-engine/en/engine/scripts/amu-reinstall.sh
#  CREATED:          2026-12-14
#  =============================================================================

set -euo pipefail

TARGET_DIR="${1:-$(pwd -P)}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"

printf "\033[36m==> Reinstalling / switching AMU configuration in: %s\033[0m\n\n" "$TARGET_DIR"
while true; do
    printf "Select target language / Wybierz język:\n"
    printf "  [1] English\n"
    printf "  [2] Polski\n"
    printf "  --------------------------------------------------\n"
    printf "  [0] Abort / Przerwij\n"
    printf "Choice [1]: "
    if ! read -r ans; then [[ -t 0 ]] && { printf "\nPrzerwano / Aborted (Ctrl+D).\n"; exit 130; } || ans=""; fi
    case "$ans" in
        0|q|Q|exit|abort|anuluj)
            printf "\nOperation aborted by user.\n"
            exit 0
            ;;
        2|pl|PL)
            TARGET_LANG="pl"
            break
            ;;
        ""|1|en|EN)
            TARGET_LANG="en"
            break
            ;;
        *)
            printf "\033[33mInvalid choice '%s'. Select 1, 2, or 0.\033[0m\n\n" "$ans"
            ;;
    esac
done

LANG_CHOICE="$TARGET_LANG" bash "$SCRIPT_DIR/amu-install.sh" "$TARGET_DIR"
