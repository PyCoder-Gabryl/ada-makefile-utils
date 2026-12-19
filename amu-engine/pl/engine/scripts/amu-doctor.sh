#!/usr/bin/env bash
#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Kontekstowa diagnostyka środowiska: AMU Builder, AMU Engine, CLI,
#                    toolchain Ada/Alire, Python oraz wykryte IDE.
#  -----------------------------------------------------------------------------
#  PATH:             amu-builder/amu-doctor.sh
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
        printf "  ${C_RED}[BRAK]${C_RESET} %-14s (%s)\n" "$tool" "$note"
        MISS=$((MISS + 1))
    else
        printf "  ${C_YELLOW}[OPCJ]${C_RESET} %-14s (%s)\n" "$tool" "$note"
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
        printf "  ${C_YELLOW}[OPCJ]${C_RESET} %-14s (brak ada_language_server w PATH ani wtyczkach)\n" "ALS (LSP)"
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
            printf "  ${C_GREEN}[ALR] ${C_RESET} %-14s v%s (w alr toolchain)\n" "$tc" "$ver"
        else
            printf "  ${C_YELLOW}[ALR] ${C_RESET} %-14s brak w alr toolchain (alr toolchain --select)\n" "$tc"
            WARN=$((WARN + 1))
        fi
    done
}

printf "\n${C_CYAN}======================================================================${C_RESET}\n"
if [[ -f "$TARGET_DIR/.amu-repo" ]]; then
    printf "${C_CYAN}  DIAGNOSTYKA FRAMEWORKA — (AMU Builder)${C_RESET}\n"
    printf "${C_CYAN}======================================================================${C_RESET}\n"
    printf "${C_BLUE}[1/4] Narzędzia wymagane przez Buildera:${C_RESET}\n"
    chk_tool req bash "wymagany"
    chk_tool req python3 "wymagany"
    if command -v python3 >/dev/null 2>&1; then
        PY_V="$(python3 -c 'import sys; print(".".join(map(str, sys.version_info[:3])))')"
        printf "  ${C_GRAY}       Wersja Python: %s${C_RESET}\n" "$PY_V"
    fi
    chk_tool req make "wymagany"
    chk_tool req git "wymagany"
    if command -v shasum >/dev/null 2>&1 || command -v sha256sum >/dev/null 2>&1; then
        printf "  ${C_GREEN}[OK]  ${C_RESET} %-14s dostępne\n" "sha256"
    else
        printf "  ${C_RED}[BRAK]${C_RESET} %-14s (wymagany: shasum lub sha256sum)\n" "sha256"
        MISS=$((MISS + 1))
    fi

    printf "\n${C_BLUE}[2/4] Toolchain Ada, LSP i narzędzia opcjonalne:${C_RESET}\n"
    chk_tool opt alr "Alire"
    chk_alire_toolchain
    chk_tool opt gnatprove "SPARK (lub skrzynka Alire)"
    chk_tool opt gnatcov "GNATcov (lub skrzynka Alire)"
    chk_als
    chk_tool opt gh "GitHub CLI"
    chk_tool opt tree "podgląd katalogów"
    chk_tool opt fzf "menu TUI"

    printf "\n${C_BLUE}[3/4] Spójność repozytorium i globalnego cache:${C_RESET}\n"
    V_ROOT="$(cat "$TARGET_DIR/VERSION" 2>/dev/null || echo "-")"
    V_PL="$(cat "$TARGET_DIR/amu-engine/pl/engine/VERSION" 2>/dev/null || cat "$TARGET_DIR/amu-engine/pl/amu/VERSION" 2>/dev/null || echo "-")"
    V_EN="$(cat "$TARGET_DIR/amu-engine/en/engine/VERSION" 2>/dev/null || cat "$TARGET_DIR/amu-engine/en/amu/VERSION" 2>/dev/null || echo "-")"
    V_REPO="$(grep '^AMU_VERSION=' "$TARGET_DIR/.amu-repo" 2>/dev/null | cut -d= -f2 || echo "-")"
    printf "  Wersje (root/repo/pl/en): %s / %s / %s / %s\n" "$V_ROOT" "$V_REPO" "$V_PL" "$V_EN"
    if [[ "$V_ROOT" != "$V_PL" || "$V_ROOT" != "$V_EN" || "$V_ROOT" != "$V_REPO" ]]; then
        printf "  ${C_YELLOW}[UWAG]${C_RESET} Rozbieżność numerów wersji (wyrównamy w Paczce 2)!\n"
        WARN=$((WARN + 1))
    else
        printf "  ${C_GREEN}[OK]  ${C_RESET} Wersje spójne (v%s)\n" "$V_ROOT"
    fi

    CACHE_V="$(cat "$HOME/.amu/VERSION" 2>/dev/null || echo "brak")"
    printf "  Cache ~/.amu/           : v%s\n" "$CACHE_V"
    if command -v amu >/dev/null 2>&1; then
        printf "  ${C_GREEN}[OK]  ${C_RESET} Globalne CLI  : %s\n" "$(command -v amu)"
    else
        printf "  ${C_YELLOW}[OPCJ]${C_RESET} Globalne CLI  : niezainstalowane (make amu-global-install)\n"
    fi

    printf "\n${C_BLUE}[4/4] Wykryte IDE w systemie:${C_RESET}\n"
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
    printf "${C_CYAN}  DIAGNOSTYKA SILNIKA — (AMU Engine)${C_RESET}\n"
    printf "${C_CYAN}======================================================================${C_RESET}\n"
    printf "${C_BLUE}[1/3] Narzędzia systemowe silnika AMU:${C_RESET}\n"
    chk_tool req bash "wymagany"
    chk_tool req python3 "wymagany"
    chk_tool req make "wymagany"
    chk_tool req git "wymagany"
    chk_tool opt alr "Alire"
    chk_alire_toolchain
    chk_als
    chk_tool opt fzf "menu TUI"

    printf "\n${C_BLUE}[2/3] Moduły amu/tools/ i skrypty amu/scripts/:${C_RESET}\n"
    for m in 00-core 01-init 02-build 03-test 04-utils 05-git 06-dump 07-help 08-amu; do
        if [[ ! -f "$TARGET_DIR/amu/tools/${m}.mk" ]]; then
            printf "  ${C_RED}[BRAK]${C_RESET} amu/tools/%s.mk\n" "$m"
            MISS=$((MISS + 1))
        fi
    done
    printf "  ${C_GREEN}[OK]  ${C_RESET} Komplet modułów 00..08 zweryfikowany\n"

    printf "\n${C_BLUE}[3/3] Metadane, konfiguracja i hooki:${C_RESET}\n"
    for mf in "$TARGET_DIR/amu/.amu-meta" "$TARGET_DIR/amu/config-amu/amu-config.toml"; do
        if [[ -f "$mf" ]]; then
            printf "  ${C_GREEN}[OK]  ${C_RESET} %s\n" "${mf#"$TARGET_DIR"/}"
        else
            printf "  ${C_YELLOW}[UWAG]${C_RESET} Brak %s\n" "${mf#"$TARGET_DIR"/}"
            WARN=$((WARN + 1))
        fi
    done
    printf "  ${C_GRAY}Wskazówka: do diagnostyki kompilatora i kodu Ada użyj 'make doctor'.${C_RESET}\n"
else
    printf "${C_CYAN}  DIAGNOSTYKA GLOBALNEGO CLI — AMU${C_RESET}\n"
    printf "${C_CYAN}======================================================================${C_RESET}\n"
    chk_tool req bash "wymagany"
    chk_tool req python3 "wymagany"
    chk_tool req git "wymagany"
    chk_tool opt alr "Alire"
    chk_alire_toolchain
    chk_als
    chk_tool opt amu "globalne CLI (make amu-global-install)"
fi

printf -- "${C_GRAY}----------------------------------------------------------------------${C_RESET}\n"
if [[ $MISS -eq 0 && $WARN -eq 0 ]]; then
    printf "${C_GREEN}==> SUKCES: Środowisko AMU jest w 100%% sprawne.${C_RESET}\n\n"
elif [[ $MISS -eq 0 ]]; then
    printf "${C_YELLOW}==> OK (z uwagami: %d) — brak krytycznych braków.${C_RESET}\n\n" "$WARN"
else
    printf "${C_RED}==> BŁĄD: Wykryto %d braków krytycznych (uwag: %d).${C_RESET}\n\n" "$MISS" "$WARN"
    exit 1
fi
