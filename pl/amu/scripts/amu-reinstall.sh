#!/usr/bin/env bash
set -euo pipefail

#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Reinstalacja lub zmiana języka frameworka AMU w projekcie.
#  =============================================================================

TARGET_DIR="${1:-$(pwd -P)}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"

printf "\033[36m==> Reinstalacja / zmiana konfiguracji AMU w: %s\033[0m\n\n" "$TARGET_DIR"
printf "Wybierz docelowy język / Target language:\n"
printf "  [1] Polski\n"
printf "  [2] English\n"
printf "Wybór [1]: "
read -r ans || ans=""
case "$ans" in
    2|en|EN) TARGET_LANG="en" ;;
    *)       TARGET_LANG="pl" ;;
esac

LANG_CHOICE="$TARGET_LANG" bash "$SCRIPT_DIR/amu-install.sh" "$TARGET_DIR"
