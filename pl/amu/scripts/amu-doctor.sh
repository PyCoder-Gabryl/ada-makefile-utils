#!/usr/bin/env bash
#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Kontekstowa diagnostyka samego frameworka AMU (Builder / Engine / CLI).
#  -----------------------------------------------------------------------------
#  PATH:             pl/amu/scripts/amu-doctor.sh
#  CREATED:          2026-12-17
#  =============================================================================

set -euo pipefail

TARGET_DIR="${1:-$(pwd -P)}"
TARGET_DIR="$(cd "$TARGET_DIR" 2>/dev/null && pwd -P || printf '%s' "$TARGET_DIR")"

C_RESET="\033[0m"
C_BLUE="\033[34;1m"
C_GREEN="\033[32;1m"
C_YELLOW="\033[33;1m"
C_RED="\033[31;1m"
C_CYAN="\033[36;1m"
C_GRAY="\033[90m"

MISS=0
WARN=0

chk_tool() {
    local kind="$1" tool="$2" note="$3"
    if command -v "$tool" >/dev/null 2>&1; then
        printf "  ${C_GREEN}[OK]  ${C_RESET} %-13s %s\n" "$tool" "$(command -v "$tool")"
    elif [[ "$kind" == "req" ]]; then
        printf "  ${C_RED}[BRAK]${C_RESET} %-13s (%s)\n" "$tool" "$note"
        MISS=$((MISS + 1))
    else
        printf "  ${C_YELLOW}[OPCJ]${C_RESET} %-13s (%s)\n" "$tool" "$note"
    fi
}

printf "\n${C_CYAN}======================================================================${C_RESET}\n"
if [[ -f "$TARGET_DIR/.amu-repo" ]]; then
    printf "${C_CYAN}  DIAGNOSTYKA FRAMEWORKA — (AMU Builder)${C_RESET}\n"
    printf "${C_CYAN}======================================================================${C_RESET}\n"
    printf "${C_BLUE}[1/3] Narzędzia wymagane przez Buildera:${C_RESET}\n"
    chk_tool req bash "wymagany"
    chk_tool req python3 "wymagany"
    chk_tool req make "wymagany"
    chk_tool req git "wymagany"
    if command -v shasum >/dev/null 2>&1 || command -v sha256sum >/dev/null 2>&1; then
        printf "  ${C_GREEN}[OK]  ${C_RESET} %-13s dostępne\n" "sha256"
    else
        printf "  ${C_RED}[BRAK]${C_RESET} %-13s (wymagany: shasum lub sha256sum)\n" "sha256"
        MISS=$((MISS + 1))
    fi

    printf "\n${C_BLUE}[2/3] Narzędzia do autotestów Ada oraz opcjonalne:${C_RESET}\n"
    chk_tool opt alr "testy Ada"
    chk_tool opt gprbuild "testy Ada"
    chk_tool opt gnatprove "SPARK"
    chk_tool opt gh "GitHub CLI"
    chk_tool opt tree "podgląd katalogów"

    printf "\n${C_BLUE}[3/3] Spójność repozytorium i globalnego cache:${C_RESET}\n"
    V_ROOT="$(cat "$TARGET_DIR/VERSION" 2>/dev/null || echo "-")"
    V_PL="$(cat "$TARGET_DIR/pl/amu/VERSION" 2>/dev/null || echo "-")"
    V_EN="$(cat "$TARGET_DIR/en/amu/VERSION" 2>/dev/null || echo "-")"
    V_REPO="$(grep '^AMU_VERSION=' "$TARGET_DIR/.amu-repo" 2>/dev/null | cut -d= -f2 || echo "-")"
    printf "  Wersje (root/repo/pl/en): %s / %s / %s / %s\n" "$V_ROOT" "$V_REPO" "$V_PL" "$V_EN"
    if [[ "$V_ROOT" != "$V_PL" || "$V_ROOT" != "$V_EN" || "$V_ROOT" != "$V_REPO" ]]; then
        printf "  ${C_RED}[BŁĄD]${C_RESET} Rozbieżność numerów wersji w repozytorium!\n"
        MISS=$((MISS + 1))
    else
        printf "  ${C_GREEN}[OK]  ${C_RESET} Wersje spójne (v%s)\n" "$V_ROOT"
    fi

    if [[ -f "$TARGET_DIR/CHANGELOG/changelog-${V_ROOT}.txt" ]]; then
        printf "  ${C_GREEN}[OK]  ${C_RESET} CHANGELOG/changelog-%s.txt\n" "$V_ROOT"
    else
        printf "  ${C_YELLOW}[UWAG]${C_RESET} Brak CHANGELOG/changelog-%s.txt\n" "$V_ROOT"
        WARN=$((WARN + 1))
    fi

    CACHE_V="$(cat "$HOME/.amu/VERSION" 2>/dev/null || echo "brak")"
    printf "  Cache ~/.amu/           : v%s\n" "$CACHE_V"
    if command -v amu >/dev/null 2>&1; then
        printf "  ${C_GREEN}[OK]  ${C_RESET} Globalne CLI  : %s\n" "$(command -v amu)"
    else
        printf "  ${C_YELLOW}[OPCJ]${C_RESET} Globalne CLI  : niezainstalowane (make amu-global-install)\n"
    fi
elif [[ -d "$TARGET_DIR/amu" ]]; then
    printf "${C_CYAN}  DIAGNOSTYKA SILNIKA — (AMU Engine)${C_RESET}\n"
    printf "${C_CYAN}======================================================================${C_RESET}\n"
    printf "${C_BLUE}[1/3] Narzędzia systemowe silnika AMU:${C_RESET}\n"
    chk_tool req bash "wymagany"
    chk_tool req python3 "wymagany"
    chk_tool req make "wymagany"
    chk_tool req git "wymagany"
    if command -v shasum >/dev/null 2>&1 || command -v sha256sum >/dev/null 2>&1; then
        printf "  ${C_GREEN}[OK]  ${C_RESET} %-13s dostępne\n" "sha256"
    else
        printf "  ${C_RED}[BRAK]${C_RESET} %-13s (wymagany: shasum lub sha256sum)\n" "sha256"
        MISS=$((MISS + 1))
    fi
    chk_tool opt fzf "menu TUI"
    chk_tool opt less "stronicowanie"
    chk_tool opt tree "drzewo plików"

    printf "\n${C_BLUE}[2/3] Moduły amu/tools/ i skrypty amu/scripts/:${C_RESET}\n"
    for m in 00-core 01-init 02-build 03-test 04-utils 05-git 06-dump 07-help 08-amu; do
        if [[ ! -f "$TARGET_DIR/amu/tools/${m}.mk" ]]; then
            printf "  ${C_RED}[BRAK]${C_RESET} amu/tools/%s.mk\n" "$m"
            MISS=$((MISS + 1))
        fi
    done
    printf "  ${C_GREEN}[OK]  ${C_RESET} Komplet modułów 00..08 zweryfikowany\n"
    for sc in amu-update.sh amu-status.sh amu-check-update.py amu-engine-test.py amu-info.py; do
        if [[ -f "$TARGET_DIR/amu/scripts/$sc" ]]; then
            printf "  ${C_GREEN}[OK]  ${C_RESET} amu/scripts/%s\n" "$sc"
        else
            printf "  ${C_YELLOW}[UWAG]${C_RESET} Brak amu/scripts/%s\n" "$sc"
            WARN=$((WARN + 1))
        fi
    done

    printf "\n${C_BLUE}[3/3] Metadane, konfiguracja i hooki:${C_RESET}\n"
    for mf in "$TARGET_DIR/amu/.amu-meta" "$TARGET_DIR/amu/config-amu/amu-config.toml"; do
        if [[ -f "$mf" ]]; then
            printf "  ${C_GREEN}[OK]  ${C_RESET} %s\n" "${mf#"$TARGET_DIR"/}"
        else
            printf "  ${C_YELLOW}[UWAG]${C_RESET} Brak %s\n" "${mf#"$TARGET_DIR"/}"
            WARN=$((WARN + 1))
        fi
    done
    if [[ -d "$TARGET_DIR/.git" ]]; then
        for hk in commit-msg pre-push; do
            if [[ -x "$TARGET_DIR/.git/hooks/$hk" ]]; then
                printf "  ${C_GREEN}[OK]  ${C_RESET} .git/hooks/%s\n" "$hk"
            else
                printf "  ${C_YELLOW}[UWAG]${C_RESET} Brak/nieaktywny .git/hooks/%s\n" "$hk"
                WARN=$((WARN + 1))
            fi
        done
    fi
    printf "  ${C_GRAY}Wskazówka: do diagnostyki kompilatora i kodu Ada użyj 'make doctor'.${C_RESET}\n"
else
    printf "${C_CYAN}  DIAGNOSTYKA GLOBALNEGO CLI — AMU${C_RESET}\n"
    printf "${C_CYAN}======================================================================${C_RESET}\n"
    printf "${C_BLUE}[1/2] Narzędzia w systemie:${C_RESET}\n"
    chk_tool req bash "wymagany"
    chk_tool req python3 "wymagany"
    chk_tool req git "wymagany"
    chk_tool opt alr "Alire"
    chk_tool opt gprbuild "GNAT"
    chk_tool opt gh "GitHub CLI"

    printf "\n${C_BLUE}[2/2] Globalne CLI i cache ~/.amu/:${C_RESET}\n"
    chk_tool opt amu "globalne CLI (make amu-global-install)"
    if [[ -d "$HOME/.amu/pl/templates" && -d "$HOME/.amu/en/templates" ]]; then
        printf "  ${C_GREEN}[OK]  ${C_RESET} Cache ~/.amu/ (v%s)\n" "$(cat "$HOME/.amu/VERSION" 2>/dev/null || echo "?")"
    else
        printf "  ${C_YELLOW}[UWAG]${C_RESET} Brak pełnego cache w ~/.amu/ (uruchom: amu self-update)\n"
        WARN=$((WARN + 1))
    fi
    if [[ -f "$HOME/.amu/user-config.toml" ]]; then
        printf "  ${C_GREEN}[OK]  ${C_RESET} Profil ~/.amu/user-config.toml\n"
    else
        printf "  ${C_GRAY}[INFO]${C_RESET} Brak profilu autora (opcjonalnie: amu config)\n"
    fi
fi

printf "${C_GRAY}----------------------------------------------------------------------${C_RESET}\n"
if [[ $MISS -eq 0 && $WARN -eq 0 ]]; then
    printf "${C_GREEN}==> SUKCES: Środowisko AMU jest w 100%% sprawne.${C_RESET}\n\n"
elif [[ $MISS -eq 0 ]]; then
    printf "${C_YELLOW}==> OK (z uwagami: %d) — brak krytycznych braków.${C_RESET}\n\n" "$WARN"
else
    printf "${C_RED}==> BŁĄD: Wykryto %d braków krytycznych (uwag: %d).${C_RESET}\n\n" "$MISS" "$WARN"
    exit 1
fi
