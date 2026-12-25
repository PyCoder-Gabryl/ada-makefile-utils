#!/usr/bin/env bash
#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Context-aware environment diagnostics: AMU Builder, AMU Engine, CLI,
#                    Ada/Alire toolchain, Python, and detected IDEs.
#  -----------------------------------------------------------------------------
#  PATH:             amu-engine/en/engine/scripts/amu-doctor.sh
#  CREATED:          2026-12-18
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
if [[ -n "${NO_COLOR:-}" || ! -t 1 ]]; then
    C_RESET="" C_BLUE="" C_GREEN="" C_YELLOW="" C_RED="" C_CYAN="" C_GRAY=""
fi

MISS=0
WARN=0

chk_tool() {
    local kind="$1" tool="$2" note="$3"
    if command -v "$tool" >/dev/null 2>&1; then
        printf "  ${C_GREEN}[OK]  ${C_RESET} %-14s %s\n" "$tool" "$(command -v "$tool")"
    elif [[ "$kind" == "req" ]]; then
        printf "  ${C_RED}[MISS]${C_RESET} %-14s (%s)\n" "$tool" "$note"
        MISS=$((MISS + 1))
    else
        printf "  ${C_YELLOW}[OPT] ${C_RESET} %-14s (%s)\n" "$tool" "$note"
    fi
}

chk_als() {
    local als_path=""
    als_path="$(command -v ada_language_server 2>/dev/null || true)"
    if [[ -z "$als_path" ]]; then
        als_path="$(find "$HOME/.vscode/extensions" "$HOME/.cursor/extensions"             "$HOME/.antigravity/extensions" "$HOME/Library/Application Support/Zed/extensions"             "$HOME/.local/share/zed/extensions" -name "ada_language_server" -type f 2>/dev/null | head -n 1 || true)"
    fi
    if [[ -n "$als_path" ]]; then
        printf "  ${C_GREEN}[OK]  ${C_RESET} %-14s %s\n" "ALS (LSP)" "$als_path"
    else
        printf "  ${C_YELLOW}[OPT] ${C_RESET} %-14s (ada_language_server missing in PATH or extensions)\n" "ALS (LSP)"
    fi
}

chk_alire_toolchain() {
    if ! command -v alr >/dev/null 2>&1; then
        return 0
    fi
    local tc_out
    tc_out="$(alr toolchain 2>/dev/null || true)"
    for tc in gprbuild gnat_native; do
        if printf '%s' "$tc_out" | grep -q "$tc"; then
            local ver
            ver="$(printf '%s' "$tc_out" | awk -v k="$tc" '$1==k && $3=="Default" {print $2; f=1; exit} $1==k && !v {v=$2} END {if(!f && v) print v}')"
            printf "  ${C_GREEN}[ALR] ${C_RESET} %-14s v%s (in alr toolchain)\n" "$tc" "$ver"
        else
            printf "  ${C_YELLOW}[ALR] ${C_RESET} %-14s missing in alr toolchain (alr toolchain --select)\n" "$tc"
            WARN=$((WARN + 1))
        fi
    done
}

printf "\n${C_CYAN}======================================================================${C_RESET}\n"
if [[ -f "$TARGET_DIR/.amu-repo" ]]; then
    printf "${C_CYAN}  FRAMEWORK DIAGNOSTICS — (AMU Builder)${C_RESET}\n"
    printf "${C_CYAN}======================================================================${C_RESET}\n"
    printf "${C_BLUE}[1/4] Tools required by Builder:${C_RESET}\n"
    chk_tool req bash "required"
    chk_tool req python3 "required"
    if command -v python3 >/dev/null 2>&1; then
        PY_V="$(python3 -c 'import sys; print(".".join(map(str, sys.version_info[:3])))')"
        printf "  ${C_GRAY}       Python version: %s${C_RESET}\n" "$PY_V"
    fi
    chk_tool req make "required"
    chk_tool req git "required"
    if command -v shasum >/dev/null 2>&1 || command -v sha256sum >/dev/null 2>&1; then
        printf "  ${C_GREEN}[OK]  ${C_RESET} %-14s available\n" "sha256"
    else
        printf "  ${C_RED}[MISS]${C_RESET} %-14s (required: shasum or sha256sum)\n" "sha256"
        MISS=$((MISS + 1))
    fi

    printf "\n${C_BLUE}[2/4] Ada toolchain, LSP, and optional tools:${C_RESET}\n"
    chk_tool opt alr "Alire"
    chk_alire_toolchain
    chk_tool opt gnatprove "SPARK (or Alire crate)"
    chk_tool opt gnatcov "GNATcov (or Alire crate)"
    chk_als
    chk_tool opt gh "GitHub CLI"
    chk_tool opt tree "directory tree"
    chk_tool opt fzf "TUI menu"

    printf "\n${C_BLUE}[3/4] Repository consistency and global cache:${C_RESET}\n"
    V_ROOT="$(cat "$TARGET_DIR/VERSION" 2>/dev/null || echo "-")"
    V_PL="$(cat "$TARGET_DIR/amu-engine/pl/engine/VERSION" 2>/dev/null || cat "$TARGET_DIR/amu-engine/pl/amu/VERSION" 2>/dev/null || echo "-")"
    V_EN="$(cat "$TARGET_DIR/amu-engine/en/engine/VERSION" 2>/dev/null || cat "$TARGET_DIR/amu-engine/en/amu/VERSION" 2>/dev/null || echo "-")"
    V_REPO="$(grep '^AMU_VERSION=' "$TARGET_DIR/.amu-repo" 2>/dev/null | cut -d= -f2 || echo "-")"
    printf "  Versions (root/repo/pl/en): %s / %s / %s / %s\n" "$V_ROOT" "$V_REPO" "$V_PL" "$V_EN"
    if [[ "$V_ROOT" != "$V_PL" || "$V_ROOT" != "$V_EN" || "$V_ROOT" != "$V_REPO" ]]; then
        printf "  ${C_YELLOW}[WARN]${C_RESET} Version mismatch detected!\n"
        WARN=$((WARN + 1))
    else
        printf "  ${C_GREEN}[OK]  ${C_RESET} Versions consistent (v%s)\n" "$V_ROOT"
    fi

    CACHE_V="$(cat "$HOME/.amu/VERSION" 2>/dev/null || echo "none")"
    printf "  Cache ~/.amu/           : v%s\n" "$CACHE_V"
    if command -v amu >/dev/null 2>&1; then
        printf "  ${C_GREEN}[OK]  ${C_RESET} Global CLI  : %s\n" "$(command -v amu)"
    else
        printf "  ${C_YELLOW}[OPT] ${C_RESET} Global CLI  : not installed (make amu-global-install)\n"
    fi

    printf "\n${C_BLUE}[4/4] Detected IDEs on system:${C_RESET}\n"
    for cli in idea clion zed code cursor agy windsurf codium; do
        command -v "$cli" >/dev/null 2>&1 && printf "  ${C_GREEN}[CLI] ${C_RESET} %-14s %s\n" "$cli" "$(command -v "$cli")"
    done
    if [[ "$(uname -s)" == "Darwin" ]]; then
        for app in "IntelliJ IDEA" "CLion" "Zed" "Visual Studio Code" "Cursor" "Antigravity" "VSCodium"; do
            for base in "/Applications" "$HOME/Applications"; do
                [[ -d "$base/$app.app" ]] && printf "  ${C_GREEN}[APP] ${C_RESET} %s/%s.app\n" "$base" "$app"
            done
        done
    fi
elif [[ -d "$TARGET_DIR/amu" ]]; then
    printf "${C_CYAN}  ENGINE DIAGNOSTICS — (AMU Engine)${C_RESET}\n"
    printf "${C_CYAN}======================================================================${C_RESET}\n"
    printf "${C_BLUE}[1/3] System tools for AMU Engine:${C_RESET}\n"
    chk_tool req bash "required"
    chk_tool req python3 "required"
    chk_tool req make "required"
    chk_tool req git "required"
    chk_tool opt alr "Alire"
    chk_alire_toolchain
    chk_als
    chk_tool opt fzf "TUI menu"

    printf "\n${C_BLUE}[2/3] Modules amu/tools/ and scripts amu/scripts/:${C_RESET}\n"
    for m in 00-core 01-init 02-build 03-test 04-utils 05-git 06-dump 07-help 08-amu 09-example 10-vendor; do
        if [[ ! -f "$TARGET_DIR/amu/tools/${m}.mk" ]]; then
            printf "  ${C_RED}[MISS]${C_RESET} amu/tools/%s.mk\n" "$m"
            MISS=$((MISS + 1))
        fi
    done
    printf "  ${C_GREEN}[OK]  ${C_RESET} All 00..10 modules verified\n"

    printf "\n${C_BLUE}[3/3] Metadata, config, and hooks:${C_RESET}\n"
    for mf in "$TARGET_DIR/amu/.amu-meta" "$TARGET_DIR/amu/config-amu/amu-config.toml"; do
        if [[ -f "$mf" ]]; then
            printf "  ${C_GREEN}[OK]  ${C_RESET} %s\n" "${mf#"$TARGET_DIR"/}"
        else
            printf "  ${C_YELLOW}[WARN]${C_RESET} Missing %s\n" "${mf#"$TARGET_DIR"/}"
            WARN=$((WARN + 1))
        fi
    done
    printf "  ${C_GRAY}Hint: use 'make doctor' to diagnose Ada compiler and project code.${C_RESET}\n"
else
    printf "${C_CYAN}  GLOBAL CLI DIAGNOSTICS — AMU${C_RESET}\n"
    printf "${C_CYAN}======================================================================${C_RESET}\n"
    chk_tool req bash "required"
    chk_tool req python3 "required"
    chk_tool req git "required"
    chk_tool opt alr "Alire"
    chk_alire_toolchain
    chk_als
    chk_tool opt amu "global CLI (make amu-global-install)"
fi

printf -- "${C_GRAY}----------------------------------------------------------------------${C_RESET}\n"
if [[ $MISS -eq 0 && $WARN -eq 0 ]]; then
    printf "${C_GREEN}==> SUCCESS: AMU environment is 100%% healthy.${C_RESET}\n\n"
elif [[ $MISS -eq 0 ]]; then
    printf "${C_YELLOW}==> OK (warnings: %d) — no critical issues.${C_RESET}\n\n" "$WARN"
else
    printf "${C_RED}==> ERROR: Found %d critical issue(s) (warnings: %d).${C_RESET}\n\n" "$MISS" "$WARN"
    exit 1
fi
