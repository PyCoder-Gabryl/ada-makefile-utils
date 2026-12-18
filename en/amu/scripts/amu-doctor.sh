#!/usr/bin/env bash
#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Context-aware diagnostics for AMU framework (Builder / Engine / CLI).
#  -----------------------------------------------------------------------------
#  PATH:             en/amu/scripts/amu-doctor.sh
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
        printf "  ${C_RED}[MISS]${C_RESET} %-13s (%s)\n" "$tool" "$note"
        MISS=$((MISS + 1))
    else
        printf "  ${C_YELLOW}[OPT] ${C_RESET} %-13s (%s)\n" "$tool" "$note"
    fi
}

printf "\n${C_CYAN}======================================================================${C_RESET}\n"
if [[ -f "$TARGET_DIR/.amu-repo" ]]; then
    printf "${C_CYAN}  FRAMEWORK DIAGNOSTICS — (AMU Builder)${C_RESET}\n"
    printf "${C_CYAN}======================================================================${C_RESET}\n"
    printf "${C_BLUE}[1/3] Tools required by Builder:${C_RESET}\n"
    chk_tool req bash "required"
    chk_tool req python3 "required"
    chk_tool req make "required"
    chk_tool req git "required"
    if command -v shasum >/dev/null 2>&1 || command -v sha256sum >/dev/null 2>&1; then
        printf "  ${C_GREEN}[OK]  ${C_RESET} %-13s available\n" "sha256"
    else
        printf "  ${C_RED}[MISS]${C_RESET} %-13s (required: shasum or sha256sum)\n" "sha256"
        MISS=$((MISS + 1))
    fi

    printf "\n${C_BLUE}[2/3] Ada self-test & optional tools:${C_RESET}\n"
    chk_tool opt alr "Ada tests"
    chk_tool opt gprbuild "Ada tests"
    chk_tool opt gnatprove "SPARK"
    chk_tool opt gh "GitHub CLI"
    chk_tool opt tree "directory preview"

    printf "\n${C_BLUE}[3/3] Repository consistency and global cache:${C_RESET}\n"
    V_ROOT="$(cat "$TARGET_DIR/VERSION" 2>/dev/null || echo "-")"
    V_PL="$(cat "$TARGET_DIR/pl/amu/VERSION" 2>/dev/null || echo "-")"
    V_EN="$(cat "$TARGET_DIR/en/amu/VERSION" 2>/dev/null || echo "-")"
    V_REPO="$(grep '^AMU_VERSION=' "$TARGET_DIR/.amu-repo" 2>/dev/null | cut -d= -f2 || echo "-")"
    printf "  Versions (root/repo/pl/en): %s / %s / %s / %s\n" "$V_ROOT" "$V_REPO" "$V_PL" "$V_EN"
    if [[ "$V_ROOT" != "$V_PL" || "$V_ROOT" != "$V_EN" || "$V_ROOT" != "$V_REPO" ]]; then
        printf "  ${C_RED}[ERR] ${C_RESET} Version mismatch across repository files!\n"
        MISS=$((MISS + 1))
    else
        printf "  ${C_GREEN}[OK]  ${C_RESET} Versions consistent (v%s)\n" "$V_ROOT"
    fi

    if [[ -f "$TARGET_DIR/CHANGELOG/changelog-${V_ROOT}.txt" ]]; then
        printf "  ${C_GREEN}[OK]  ${C_RESET} CHANGELOG/changelog-%s.txt\n" "$V_ROOT"
    else
        printf "  ${C_YELLOW}[WARN]${C_RESET} Missing CHANGELOG/changelog-%s.txt\n" "$V_ROOT"
        WARN=$((WARN + 1))
    fi

    CACHE_V="$(cat "$HOME/.amu/VERSION" 2>/dev/null || echo "missing")"
    printf "  Cache ~/.amu/             : v%s\n" "$CACHE_V"
    if command -v amu >/dev/null 2>&1; then
        printf "  ${C_GREEN}[OK]  ${C_RESET} Global CLI    : %s\n" "$(command -v amu)"
    else
        printf "  ${C_YELLOW}[OPT] ${C_RESET} Global CLI    : not installed (make amu-global-install)\n"
    fi
elif [[ -d "$TARGET_DIR/amu" ]]; then
    printf "${C_CYAN}  ENGINE DIAGNOSTICS — (AMU Engine)${C_RESET}\n"
    printf "${C_CYAN}======================================================================${C_RESET}\n"
    printf "${C_BLUE}[1/3] System tools for AMU Engine:${C_RESET}\n"
    chk_tool req bash "required"
    chk_tool req python3 "required"
    chk_tool req make "required"
    chk_tool req git "required"
    if command -v shasum >/dev/null 2>&1 || command -v sha256sum >/dev/null 2>&1; then
        printf "  ${C_GREEN}[OK]  ${C_RESET} %-13s available\n" "sha256"
    else
        printf "  ${C_RED}[MISS]${C_RESET} %-13s (required: shasum or sha256sum)\n" "sha256"
        MISS=$((MISS + 1))
    fi
    chk_tool opt fzf "TUI browser"
    chk_tool opt less "pager"
    chk_tool opt tree "file tree"

    printf "\n${C_BLUE}[2/3] Modules amu/tools/ and scripts amu/scripts/:${C_RESET}\n"
    for m in 00-core 01-init 02-build 03-test 04-utils 05-git 06-dump 07-help 08-amu; do
        if [[ ! -f "$TARGET_DIR/amu/tools/${m}.mk" ]]; then
            printf "  ${C_RED}[MISS]${C_RESET} amu/tools/%s.mk\n" "$m"
            MISS=$((MISS + 1))
        fi
    done
    printf "  ${C_GREEN}[OK]  ${C_RESET} All 00..08 modules verified\n"
    for sc in amu-update.sh amu-status.sh amu-check-update.py amu-engine-test.py amu-info.py; do
        if [[ -f "$TARGET_DIR/amu/scripts/$sc" ]]; then
            printf "  ${C_GREEN}[OK]  ${C_RESET} amu/scripts/%s\n" "$sc"
        else
            printf "  ${C_YELLOW}[WARN]${C_RESET} Missing amu/scripts/%s\n" "$sc"
            WARN=$((WARN + 1))
        fi
    done

    printf "\n${C_BLUE}[3/3] Metadata, config, and hooks:${C_RESET}\n"
    for mf in "$TARGET_DIR/amu/.amu-meta" "$TARGET_DIR/amu/config-amu/amu-config.toml"; do
        if [[ -f "$mf" ]]; then
            printf "  ${C_GREEN}[OK]  ${C_RESET} %s\n" "${mf#"$TARGET_DIR"/}"
        else
            printf "  ${C_YELLOW}[WARN]${C_RESET} Missing %s\n" "${mf#"$TARGET_DIR"/}"
            WARN=$((WARN + 1))
        fi
    done
    if [[ -d "$TARGET_DIR/.git" ]]; then
        for hk in commit-msg pre-push; do
            if [[ -x "$TARGET_DIR/.git/hooks/$hk" ]]; then
                printf "  ${C_GREEN}[OK]  ${C_RESET} .git/hooks/%s\n" "$hk"
            else
                printf "  ${C_YELLOW}[WARN]${C_RESET} Missing/inactive .git/hooks/%s\n" "$hk"
                WARN=$((WARN + 1))
            fi
        done
    fi
    printf "  ${C_GRAY}Hint: use 'make doctor' to diagnose Ada compiler and project code.${C_RESET}\n"
else
    printf "${C_CYAN}  GLOBAL CLI DIAGNOSTICS — AMU${C_RESET}\n"
    printf "${C_CYAN}======================================================================${C_RESET}\n"
    printf "${C_BLUE}[1/2] System tools:${C_RESET}\n"
    chk_tool req bash "required"
    chk_tool req python3 "required"
    chk_tool req git "required"
    chk_tool opt alr "Alire"
    chk_tool opt gprbuild "GNAT"
    chk_tool opt gh "GitHub CLI"

    printf "\n${C_BLUE}[2/2] Global CLI and ~/.amu/ cache:${C_RESET}\n"
    chk_tool opt amu "global CLI (make amu-global-install)"
    if [[ -d "$HOME/.amu/pl/templates" && -d "$HOME/.amu/en/templates" ]]; then
        printf "  ${C_GREEN}[OK]  ${C_RESET} Cache ~/.amu/ (v%s)\n" "$(cat "$HOME/.amu/VERSION" 2>/dev/null || echo "?")"
    else
        printf "  ${C_YELLOW}[WARN]${C_RESET} Incomplete cache in ~/.amu/ (run: amu self-update)\n"
        WARN=$((WARN + 1))
    fi
    if [[ -f "$HOME/.amu/user-config.toml" ]]; then
        printf "  ${C_GREEN}[OK]  ${C_RESET} Author profile ~/.amu/user-config.toml\n"
    else
        printf "  ${C_GRAY}[INFO]${C_RESET} No author profile yet (optional: amu config)\n"
    fi
fi

printf "${C_GRAY}----------------------------------------------------------------------${C_RESET}\n"
if [[ $MISS -eq 0 && $WARN -eq 0 ]]; then
    printf "${C_GREEN}==> SUCCESS: AMU environment is 100%% healthy.${C_RESET}\n\n"
elif [[ $MISS -eq 0 ]]; then
    printf "${C_YELLOW}==> OK (warnings: %d) — no critical issues.${C_RESET}\n\n" "$WARN"
else
    printf "${C_RED}==> ERROR: Found %d critical issue(s) (warnings: %d).${C_RESET}\n\n" "$MISS" "$WARN"
    exit 1
fi
