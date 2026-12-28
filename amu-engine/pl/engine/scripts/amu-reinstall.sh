#!/usr/bin/env bash
#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Reinstalator i przełącznik wersji językowej AMU w projekcie.
#  -----------------------------------------------------------------------------
#  PATH:             amu-engine/pl/engine/scripts/amu-reinstall.sh
#  CREATED:          2026-12-14
#  =============================================================================

set -euo pipefail

#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Reinstalacja lub zmiana języka frameworka AMU w projekcie.
#  =============================================================================

TARGET_DIR="${1:-$(pwd -P)}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"

printf "\033[36m==> Reinstalacja / zmiana konfiguracji AMU w: %s\033[0m\n\n" "$TARGET_DIR"
while true; do
    printf "Wybierz docelowy język / Target language:\n"
    printf "  [1] Polski\n"
    printf "  [2] English\n"
    printf "  --------------------------------------------------\n"
    printf "  [0] Przerwij / Abort\n"
    printf "Wybór [1]: "
    if ! read -r ans; then [[ -t 0 ]] && { printf "\nPrzerwano / Aborted (Ctrl+D).\n"; exit 130; } || ans=""; fi
    case "$ans" in
        0|q|Q|exit|abort|anuluj)
            printf "\nOperacja przerwana przez użytkownika / Operation aborted.\n"
            exit 0
            ;;
        2|en|EN)
            TARGET_LANG="en"
            break
            ;;
        ""|1|pl|PL)
            TARGET_LANG="pl"
            break
            ;;
        *)
            printf "\033[33mNieprawidłowy wybór '%s'. Wybierz 1, 2 lub 0.\033[0m\n\n" "$ans"
            ;;
    esac
done

LANG_CHOICE="$TARGET_LANG" bash "$SCRIPT_DIR/amu-install.sh" "$TARGET_DIR"
