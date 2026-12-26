#!/usr/bin/env bash
#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Version, environment mode, and SHA-256 integrity auditor for AMU.
#  -----------------------------------------------------------------------------
#  PATH:             amu-engine/en/engine/scripts/amu-status.sh
#  CREATED:          2026-12-14
#  =============================================================================

set -euo pipefail

TARGET_DIR="${1:-$(pwd -P)}"
AMU_ST_VER="$(cat "$TARGET_DIR/amu/VERSION" 2>/dev/null || cat "$TARGET_DIR/VERSION" 2>/dev/null || echo "3.8.0")"
AMU_ROLE_ST="AMU Engine"
[[ -f "$TARGET_DIR/.amu-repo" ]] && AMU_ROLE_ST="AMU Builder"

printf "\033[36m======================================================================\n"
printf "      Ada Makefile Utils Framework (%-11s) — STATUS v%s\n" "$AMU_ROLE_ST" "$AMU_ST_VER"
printf "======================================================================\033[0m\n"

if [[ -f "$TARGET_DIR/.amu-repo" ]]; then
    printf "  Environment mode     : \033[33mAMU Builder Source Repository\033[0m\n"
    printf "  Repository version   : %s\n" "$(cat "$TARGET_DIR/VERSION" 2>/dev/null || echo "unknown")"
elif [[ -d "$TARGET_DIR/amu" ]]; then
    printf "  Environment mode     : \033[32mInstalled Ada Project (AMU Engine)\033[0m\n"
    printf "  Installed version    : %s\n" "$(cat "$TARGET_DIR/amu/VERSION" 2>/dev/null || echo "unknown")"
    if [[ -f "$TARGET_DIR/amu/.amu-meta" ]]; then
        sed 's/^/  Metadata             : /' "$TARGET_DIR/amu/.amu-meta"
    fi
    printf "  File integrity       : "
    if [[ -f "$TARGET_DIR/amu/.amu-checksums" ]]; then
        if (cd "$TARGET_DIR/amu" && { command -v shasum >/dev/null 2>&1 && shasum -a 256 -c .amu-checksums >/dev/null 2>&1 || sha256sum -c .amu-checksums >/dev/null 2>&1; }); then
            printf "\033[32m[VALID — no local modifications]\033[0m\n"
        else
            printf "\033[33m[WARN: Local modifications detected in tooling]\033[0m\n"
        fi
    else
        printf "\033[90m[missing checksums file]\033[0m\n"
    fi
else
    printf "  State                : \033[31mAMU is not installed in this directory.\033[0m\n"
fi
printf "\033[36m======================================================================\033[0m\n"
