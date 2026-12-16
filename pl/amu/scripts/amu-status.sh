#!/usr/bin/env bash
set -euo pipefail

#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Audyt wersji i integralności plików frameworka AMU.
#  =============================================================================

TARGET_DIR="${1:-$(pwd -P)}"

printf "\033[36m======================================================================\n"
printf "                STATUS FRAMEWORKA AMU (v2.1.0)                        \n"
printf "======================================================================\033[0m\n"

if [[ -f "$TARGET_DIR/.amu-repo" ]]; then
    printf "  Tryb środowiska      : \033[33mRepozytorium źródłowe frameworka AMU\033[0m\n"
    printf "  Wersja w repozytorium: %s\n" "$(cat "$TARGET_DIR/VERSION" 2>/dev/null || echo "nieznana")"
elif [[ -d "$TARGET_DIR/amu" ]]; then
    printf "  Tryb środowiska      : \033[32mZainstalowany projekt Ady\033[0m\n"
    printf "  Wersja zainstalowana : %s\n" "$(cat "$TARGET_DIR/amu/VERSION" 2>/dev/null || echo "nieznana")"
    if [[ -f "$TARGET_DIR/amu/.amu-meta" ]]; then
        sed 's/^/  Konfiguracja         : /' "$TARGET_DIR/amu/.amu-meta"
    fi
    printf "  Integralność plików  : "
    if [[ -f "$TARGET_DIR/amu/.amu-checksums" ]]; then
        if (cd "$TARGET_DIR/amu" && shasum -a 256 -c .amu-checksums >/dev/null 2>&1); then
            printf "\033[32m[ZGODNA — brak modyfikacji lokalnych]\033[0m\n"
        else
            printf "\033[33m[UWAGA: Wykryto zmodyfikowane pliki narzędziowe]\033[0m\n"
        fi
    else
        printf "\033[90m[brak pliku sum kontrolnych]\033[0m\n"
    fi
else
    printf "  Stan                 : \033[31mBrak zainstalowanego AMU w tym katalogu.\033[0m\n"
fi
printf "\033[36m======================================================================\033[0m\n"
