#!/usr/bin/env bash
#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Audytor wersji, trybu pracy i integralności SHA-256 plików AMU.
#  -----------------------------------------------------------------------------
#  PATH:             amu-engine/pl/engine/scripts/amu-status.sh
#  CREATED:          2026-12-14
#  =============================================================================

set -euo pipefail

#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Audyt wersji i integralności plików frameworka AMU.
#  =============================================================================

TARGET_DIR="${1:-$(pwd -P)}"

AMU_ST_VER="$(cat "$TARGET_DIR/amu/VERSION" 2>/dev/null || cat "$TARGET_DIR/VERSION" 2>/dev/null || echo "3.0.0")"
printf "\033[36m======================================================================\n"
AMU_ROLE_ST="AMU Engine"
[[ -f "$TARGET_DIR/.amu-repo" ]] && AMU_ROLE_ST="AMU Builder"
printf "      Ada Makefile Utils Framework (%-11s) — STATUS v%s\n" "$AMU_ROLE_ST" "$AMU_ST_VER"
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
        if (cd "$TARGET_DIR/amu" && { command -v shasum >/dev/null 2>&1 && shasum -a 256 -c .amu-checksums >/dev/null 2>&1 || sha256sum -c .amu-checksums >/dev/null 2>&1; }); then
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
