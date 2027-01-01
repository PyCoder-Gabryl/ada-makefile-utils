#!/usr/bin/env bash
set -euo pipefail

CACHE_DIR="$HOME/.amu"
UPSTREAM_GIT="https://github.com/PyCoder-Gabryl/ada-makefile-utils.git"
RAW_BASE="https://raw.githubusercontent.com/PyCoder-Gabryl/ada-makefile-utils/main"
SELF_PATH="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)/$(basename "${BASH_SOURCE[0]}")"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
REPO_DIR=""
if [[ -f "$PWD/.amu-repo" ]]; then
    REPO_DIR="$PWD"
elif [[ -f "$SCRIPT_DIR/../.amu-repo" ]]; then
    REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd -P)"
fi

CACHE_BLD="$CACHE_DIR/amu-builder"
[[ -d "$CACHE_BLD" ]] || CACHE_BLD="$CACHE_DIR/scripts"

read_or_abort() {
    local __var="$1" __ans=""
    if ! read -r __ans; then
        [[ -t 0 ]] && { printf "\n\033[33mPrzerwano (Ctrl+D).\033[0m\n"; exit 130; }
        __ans=""
    fi
    printf -v "$__var" '%s' "$__ans"
}

sync_global_cache() {
    local tmp_u
    tmp_u="$(mktemp -d /tmp/amu-selfupd-XXXXXX)"
    trap 'rm -rf "$tmp_u"' RETURN
    if ! GIT_TERMINAL_PROMPT=0 git clone --depth=1 "$UPSTREAM_GIT" "$tmp_u" >/dev/null 2>&1; then
        printf "\033[31mBŁĄD: Nie udało się pobrać aktualizacji z GitHuba.\033[0m\n" >&2
        return 1
    fi
    mkdir -p "$CACHE_DIR/amu-builder" "$CACHE_DIR/amu-engine"
    cp -Rf "$tmp_u/amu-engine/"* "$CACHE_DIR/amu-engine/"
    cp -Rf "$tmp_u/amu-builder/"* "$CACHE_DIR/amu-builder/"
    cp -f "$tmp_u/Makefile" "$tmp_u/VERSION" "$CACHE_DIR/"
    [[ -d "$tmp_u/docs" ]] && { rm -rf "$CACHE_DIR/docs"; cp -Rf "$tmp_u/docs" "$CACHE_DIR/docs"; }
    chmod +x "$CACHE_DIR/amu-builder/"*.sh "$CACHE_DIR/amu-builder/"*.py 2>/dev/null || true
    if [[ -w "$SELF_PATH" ]] && [[ "$SELF_PATH" != "$tmp_u"* ]]; then
        cp -f "$tmp_u/amu-builder/amu.sh" "$SELF_PATH"
        chmod +x "$SELF_PATH"
    fi
    printf "\033[32m==> Sukces: Globalne 'amu' zaktualizowane do v%s.\033[0m\n" "$(cat "$CACHE_DIR/VERSION")"
}

ensure_global_fresh() {
    [[ -n "$REPO_DIR" && -f "$REPO_DIR/.amu-repo" ]] && return 0
    [[ "${AMU_NO_GLOBAL_CHECK:-0}" == "1" ]] && return 0
    [[ ! -t 0 || ! -t 1 ]] && return 0
    local loc_v rem_v cmp
    loc_v="$(cat "$CACHE_DIR/VERSION" 2>/dev/null || echo "0.0.0")"
    cmp="$(python3 - "$loc_v" "$RAW_BASE/VERSION" <<'PYV' 2>/dev/null || echo "OFFLINE"
import re, ssl, sys, urllib.request
loc = sys.argv[1]
def p(v):
    a = v.split("+")[0].split("-")[0].split(".")
    return tuple(int(re.sub(r"[^0-9]", "", a[i])) if i < len(a) else 0 for i in range(3))
try:
    with urllib.request.urlopen(urllib.request.Request(sys.argv[2], headers={"User-Agent": "AMU-CLI/3.9"}), timeout=2.0, context=ssl.create_default_context()) as r:
        rem = r.read().decode("utf-8", errors="replace").strip().splitlines()[0].strip()
    print(f"UPDATE|{rem}" if p(rem) > p(loc) else f"OK|{rem}")
except Exception:
    print("OFFLINE")
PYV
)"
    if [[ "$cmp" == UPDATE\|* ]]; then
        rem_v="${cmp#UPDATE|}"
        printf "\n\033[1;33mGlobalne amu (%s) jest starsze niż repozytorium GitHub (v%s).\033[0m\n" "$loc_v" "$rem_v"
        printf "Dlaczego warto: aktualizacja/migracja projektu użyje najnowszych narzędzi i poprawek.\n"
        while true; do
            printf "\033[1;36mZaktualizować globalne ~/.local/bin/amu i ~/.amu/ przed kontynuacją? [T/n]: \033[0m"
            read_or_abort _ga
            case "$_ga" in
                ""|t|T|tak|Tak|y|Y|yes|Yes) sync_global_cache || true; break ;;
                n|N|nie|Nie|no|No) printf "Kontynuuję z lokalnym ~/.amu (v%s).\n" "$loc_v"; break ;;
                *) printf "\033[33m  Wpisz t/tak/y/yes lub n/nie/no.\033[0m\n" ;;
            esac
        done
    fi
}

confirm_target_dir() {
    local action="$1" cand="${2:-$PWD}"
    [[ -t 0 && -t 1 ]] || { TARGET_RESOLVED="$cand"; return 0; }
    while true; do
        [[ -d "$cand" ]] && cand="$(cd "$cand" && pwd -P)"
        local hint="pusty / inny katalog"
        if [[ -f "$cand/.amu-repo" ]]; then
            hint="UWAGA: repozytorium AMU Builder (chronione!)"
        elif [[ -d "$cand/amu" ]]; then
            hint="zainstalowane AMU v$(cat "$cand/amu/VERSION" 2>/dev/null || echo "?")"
        elif ls "$cand"/*.gpr >/dev/null 2>&1 || [[ -f "$cand/alire.toml" ]]; then
            hint="projekt Ada bez katalogu amu/"
        fi
        local tip=""
        case "$action" in
            install) tip="Zainstaluje AMU (pusty katalog) albo zintegruje z projektem Ada bez ruszania src/." ;;
            update|upgrade) tip="Sprawdzi wersję: dla kompatybilnej zaktualizuje amu/, dla starszej/legacy wykona migrację z backupem i Git." ;;
            migrate) tip="Alias dla update: wykona pełną migrację (dla wersji kompatybilnych zrobi zwykłą aktualizację)." ;;
        esac
        printf "\n\033[1;36m==> Polecenie: amu %s\033[0m\n" "$action"
        printf "    \033[90mCo zrobi         :\033[0m %s\n" "$tip"
        printf "    \033[90mKatalog docelowy :\033[0m \033[1;37m%s\033[0m (%s)\n\n" "$cand" "$hint"
        printf "  \033[32m[1]\033[0m Kontynuuj w tym katalogu\n"
        printf "  \033[36m[2]\033[0m Zmień ścieżkę katalogu\n"
        printf "  \033[31m[0]\033[0m Anuluj\n\n"
        printf "\033[1;36mWybór [1]: \033[0m"
        read_or_abort _dc
        _dc="${_dc:-1}"
        case "$_dc" in
            1)
                if [[ -f "$cand/.amu-repo" ]]; then
                    printf "\033[31mBŁĄD: Nie wolno uruchamiać '%s' wewnątrz repozytorium AMU Builder.\033[0m\n" "$action"
                    continue
                fi
                TARGET_RESOLVED="$cand"
                return 0
                ;;
            2)
                printf "\033[1;36mPodaj ścieżkę katalogu projektu: \033[0m"
                read_or_abort _np
                [[ -n "$_np" ]] && cand="${_np/#\~/$HOME}"
                ;;
            0|q|Q|exit|anuluj) printf "Anulowano.\n"; exit 0 ;;
            *) printf "\033[33mWybierz 1, 2 lub 0.\033[0m\n" ;;
        esac
    done
}

resolve_src_root() {
    if [[ -n "${SRC_ARG:-}" && -d "$SRC_ARG" ]]; then
        printf '%s\n' "$(cd "$SRC_ARG" && pwd -P)"
    elif [[ -n "$REPO_DIR" && -d "$REPO_DIR/amu-engine" ]]; then
        printf '%s\n' "$REPO_DIR"
    elif [[ -d "$CACHE_DIR/amu-engine" ]]; then
        printf '%s\n' "$CACHE_DIR"
    else
        printf '\n'
    fi
}

CMD="${1:-help}"
shift || true

case "$CMD" in
    version|-v|--version|v)
        CLI_VER="$(cat "$CACHE_DIR/VERSION" 2>/dev/null || cat "$SCRIPT_DIR/../VERSION" 2>/dev/null || echo "3.9.1")"
        if command -v python3 >/dev/null 2>&1; then
            python3 - "$CLI_VER" <<'PYBOX'
import sys
v = sys.argv[1]
txt = f"Ada Makefile Utils Framework (AMU CLI)  v{v}"
pad = max(0, 78 - len(txt))
l = pad // 2; r = pad - l
c = "\033[1;36m"; g = "\033[1;32m"; z = "\033[0m"
print(f"{c}╔" + ("═" * 78) + f"╗")
print(f"║{' ' * l}Ada Makefile Utils Framework {g}(AMU CLI){c}  v{v}{' ' * r}║")
print(f"╚" + ("═" * 78) + f"╝{z}\n")
PYBOX
        else
            printf "Ada Makefile Utils (AMU CLI) v%s\n" "$CLI_VER"
        fi
        exit 0
        ;;


    new|clone)
        DEST="${1:-}"
        if [[ "$CMD" == "clone" && -n "$REPO_DIR" && -f "$REPO_DIR/amu-builder/amu-clone.sh" ]]; then
            exec bash "$REPO_DIR/amu-builder/amu-clone.sh" "$DEST"
        fi
        if [[ -f "$CACHE_BLD/amu-clone.sh" ]]; then
            exec bash "$CACHE_BLD/amu-clone.sh" "$DEST"
        elif [[ -f "$SCRIPT_DIR/amu-clone.sh" ]]; then
            exec bash "$SCRIPT_DIR/amu-clone.sh" "$DEST"
        else
            TMP_SRC="$(mktemp -d /tmp/amu-cli-XXXXXX)"
            trap 'rm -rf "$TMP_SRC"' EXIT
            GIT_TERMINAL_PROMPT=0 git clone --depth=1 "$UPSTREAM_GIT" "$TMP_SRC" >/dev/null 2>&1 || {
                printf "\033[31mBŁĄD: Nie udało się pobrać AMU z GitHuba.\033[0m\n" >&2; exit 1;
            }
            exec bash "$TMP_SRC/amu-builder/amu-clone.sh" "$DEST"
        fi
        ;;
    install)
        TARGET_ARG="${1:-$PWD}"
        SRC_ARG=""
        ensure_global_fresh
        confirm_target_dir "install" "$TARGET_ARG"
        SRC_R="$(resolve_src_root)"
        [[ -n "$SRC_R" && -f "$SRC_R/amu-builder/amu-install.sh" ]] || {
            printf "\033[31mBŁĄD: Brak źródeł AMU. Uruchom: amu self-update\033[0m\n" >&2; exit 1;
        }
        AMU_DELEGATED=1 exec bash "$SRC_R/amu-builder/amu-install.sh" "$TARGET_RESOLVED"
        ;;
    update|upgrade|migrate)
        TARGET_ARG=""
        SRC_ARG=""
        EXTRA_FLAGS=()
        while [[ $# -gt 0 ]]; do
            case "$1" in
                --dry-run) EXTRA_FLAGS+=("--dry-run"); shift ;;
                --force) EXTRA_FLAGS+=("--force"); shift ;;
                --src) SRC_ARG="${2:-}"; shift 2 ;;
                --src=*) SRC_ARG="${1#*=}"; shift ;;
                -*) EXTRA_FLAGS+=("$1"); shift ;;
                *) [[ -z "$TARGET_ARG" ]] && TARGET_ARG="$1"; shift ;;
            esac
        done
        [[ -z "$SRC_ARG" ]] && ensure_global_fresh
        confirm_target_dir "$CMD" "${TARGET_ARG:-$PWD}"
        SRC_R="$(resolve_src_root)"
        [[ -n "$SRC_R" && -f "$SRC_R/amu-builder/amu-migrate.py" ]] || {
            printf "\033[31mBŁĄD: Brak amu-migrate.py. Uruchom: amu self-update\033[0m\n" >&2; exit 1;
        }
        if [[ "$CMD" == "migrate" ]]; then
            printf "\033[90m(amu migrate jest aliasem dla amu update — dla wersji kompatybilnych wykona zwykłą aktualizację.)\033[0m\n"
        fi
        AMU_DELEGATED=1 exec python3 -B "$SRC_R/amu-builder/amu-migrate.py" --project-dir "$TARGET_RESOLVED" --src-root "$SRC_R" "${EXTRA_FLAGS[@]}"
        ;;
    info)
        OUT_ARG="${1:-${OUT:-}}"
        if [[ ( -d "$PWD/amu" && -f "$PWD/Makefile" ) || -f "$PWD/.amu-repo" ]]; then
            exec make amu-info ${OUT_ARG:+OUT="$OUT_ARG"}
        elif [[ -f "$CACHE_BLD/amu-info.py" ]]; then
            exec python3 -B "$CACHE_BLD/amu-info.py" --target-dir "$PWD" ${OUT_ARG:+--out "$OUT_ARG"}
        else
            printf "\033[31mBłąd: Brak amu-info.py. Uruchom: amu self-update\033[0m\n" >&2; exit 1;
        fi
        ;;
    doctor)
        if [[ ( -d "$PWD/amu" && -f "$PWD/Makefile" ) || -f "$PWD/.amu-repo" ]]; then
            exec make amu-doctor
        elif [[ -f "$CACHE_BLD/amu-doctor.sh" ]]; then
            exec bash "$CACHE_BLD/amu-doctor.sh" "$PWD"
        else
            printf "\033[31mBłąd: Brak amu-doctor.sh. Uruchom: amu self-update\033[0m\n" >&2; exit 1;
        fi
        ;;
    status)
        if [[ ( -d "$PWD/amu" && -f "$PWD/Makefile" ) || -f "$PWD/.amu-repo" ]]; then
            exec make amu-status
        else
            GLOBAL_VER="$(cat "$CACHE_DIR/VERSION" 2>/dev/null || echo "nieznana")"
            printf "\033[1;36m=== STATUS GLOBALNEGO NARZĘDZIA AMU ===\033[0m\n"
            printf "  Ścieżka CLI        : %s\n" "$SELF_PATH"
            printf "  Cache szablonów    : %s (wersja: v%s)\n" "$CACHE_DIR" "$GLOBAL_VER"
            if [[ -f "$CACHE_DIR/user-config.toml" ]]; then
                printf "  Profil użytkownika :\n"
                sed 's/^/    /' "$CACHE_DIR/user-config.toml"
            else
                printf "  Profil użytkownika : brak (skonfiguruj: amu config)\n"
            fi
        fi
        ;;
    config)
        if [[ -d "$PWD/amu" && -f "$PWD/Makefile" ]]; then
            exec make amu-config-update
        elif [[ -f "$CACHE_DIR/amu-engine/pl/engine/scripts/amu-config-update.py" ]]; then
            exec python3 "$CACHE_DIR/amu-engine/pl/engine/scripts/amu-config-update.py" --user-profile
        elif [[ -f "$CACHE_BLD/amu-config-update.py" ]]; then
            exec python3 "$CACHE_BLD/amu-config-update.py" --user-profile
        else
            printf "\033[31mBłąd: Brak amu-config-update.py. Uruchom: amu self-update\033[0m\n" >&2; exit 1;
        fi
        ;;
    self-update|upgrade-global)
        printf "\033[36m==> Aktualizacja globalnego narzędzia 'amu' oraz cache ~/.amu z GitHuba...\033[0m\n"
        sync_global_cache
        ;;
    uninstall)
        printf "\033[33mUWAGA: Usunie globalne CLI (%s) oraz cache (%s).\033[0m\n" "$SELF_PATH" "$CACHE_DIR"
        printf "\033[1;35mAby potwierdzić usunięcie, wpisz KASUJ lub DELETE: \033[0m"
        read_or_abort _c
        if [[ "$_c" == "KASUJ" || "$_c" == "DELETE" ]]; then
            rm -f "$SELF_PATH" && rm -rf "$CACHE_DIR"
            printf "\033[32m==> Usunięto globalne CLI 'amu' oraz ~/.amu/.\033[0m\n"
        else
            printf "Anulowano.\n"
        fi
        ;;
    workhelp|how)
        if [[ -f "$PWD/amu/scripts/amu-workhelp.sh" ]]; then
            exec bash "$PWD/amu/scripts/amu-workhelp.sh"
        elif [[ -f "$CACHE_BLD/amu-workhelp.sh" ]]; then
            exec bash "$CACHE_BLD/amu-workhelp.sh"
        else
            exec bash "$SCRIPT_DIR/amu-workhelp.sh"
        fi
        ;;
    help|-h|--help)
        CLI_VER="$(cat "$CACHE_DIR/VERSION" 2>/dev/null || cat "$SCRIPT_DIR/../VERSION" 2>/dev/null || echo "3.9.1")"
        if command -v python3 >/dev/null 2>&1; then
            python3 - "$CLI_VER" <<'PYBOX'
import sys
v = sys.argv[1]
txt = f"Ada Makefile Utils Framework (AMU CLI)  v{v}"
pad = max(0, 78 - len(txt))
l = pad // 2; r = pad - l
c = "\033[1;36m"; g = "\033[1;32m"; z = "\033[0m"
print(f"{c}╔" + ("═" * 78) + f"╗")
print(f"║{' ' * l}Ada Makefile Utils Framework {g}(AMU CLI){c}  v{v}{' ' * r}║")
print(f"╚" + ("═" * 78) + f"╝{z}\n")
PYBOX
        else
            printf "\033[1;36m╔══════════════════════════════════════════════════════════════════════════════╗\n"
            printf "║                Ada Makefile Utils Framework (AMU CLI)  v%s                ║\n" "$CLI_VER"
            printf "╚══════════════════════════════════════════════════════════════════════════════╝\n\n"
        fi
        printf "Użycie:\n"
        printf "Użycie:\n"
        printf "  \033[32mamu new [katalog]\033[0m      Pobiera AMU i tworzy nowy projekt Ady\n"
        printf "  \033[32mamu clone [katalog]\033[0m    Klonuje AMU (lokalnie z repo lub z GitHuba)\n"
        printf "  \033[32mamu install [katalog]\033[0m  Instaluje lub integruje AMU z istniejącym projektem\n"
        printf "  \033[32mamu update [katalog]\033[0m   Aktualizuje/migruje AMU (opcje: --dry-run, --src X)\n"
        printf "  \033[32mamu info [plik]\033[0m        Raport środowiska (Builder / Engine / CLI)\n"
        printf "  \033[32mamu doctor\033[0m             Diagnostyka samego frameworka AMU\n"
        printf "  \033[32mamu status\033[0m             Status AMU w projekcie lub globalnego CLI\n"
        printf "  \033[32mamu config\033[0m             Konfiguruje interwał aktualizacji (lub profil ~/.amu)\n"
        printf "  \033[32mamu workhelp\033[0m           Wyjaśnia 3 tryby pracy (copy, install, update)\n"
        printf "  \033[32mamu self-update\033[0m        Aktualizuje globalne CLI 'amu' i cache ~/.amu\n"
        printf "  \033[32mamu uninstall\033[0m          Usuwa globalne CLI 'amu' i cache ~/.amu\n\n"
        printf "\033[33mAliasy:\033[0m\n"
        printf "  migrate / upgrade -> update   (migrate = aktualizacja lub migracja niekompatybilna)\n"
        printf "  upgrade-global    -> self-update\n"
        printf "  how               -> workhelp\n"
        printf "  -h / --help       -> help\n"
        ;;
    *)
        printf "\033[31mNieznane polecenie: '%s'. Użyj: amu help\033[0m\n" "$CMD" >&2
        exit 1
        ;;
esac
