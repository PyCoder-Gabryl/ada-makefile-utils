#!/usr/bin/env bash
set -euo pipefail

#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Klonowanie czystego środowiska AMU do nowego katalogu.
#  =============================================================================

DEST_DIR="${1:-}"
if [[ -z "$DEST_DIR" ]]; then
    printf "Podaj ścieżkę docelową dla nowego projektu: "
    read -r DEST_DIR || DEST_DIR=""
fi

if [[ -z "$DEST_DIR" ]]; then
    printf "\033[31mBŁĄD: Nie podano katalogu docelowego.\033[0m\n" >&2
    exit 1
fi

mkdir -p "$DEST_DIR"
DEST_ABS="$(cd "$DEST_DIR" && pwd -P)"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
AMU_ROOT="$(cd "$SCRIPT_DIR/.." && pwd -P)"

printf "\033[36m==> Klonowanie frameworka AMU do: %s\033[0m\n" "$DEST_ABS"
cp -Rf "$AMU_ROOT"/* "$DEST_ABS/"
cp -f "$AMU_ROOT/.amu-repo" "$DEST_ABS/" 2>/dev/null || true
cp -f "$AMU_ROOT/.gitignore" "$DEST_ABS/" 2>/dev/null || true

printf "\033[32m==> Klonowanie zakończone.\033[0m\n"
printf "\033[33mAby zainstalować projekt, przejdź do: cd %s && make amu-install\033[0m\n" "$DEST_ABS"
