#!/usr/bin/env bash
#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Inteligentny kloner szkieletu AMU (z repozytorium lub GitHub/cache).
#  -----------------------------------------------------------------------------
#  PATH:             amu-builder/amu-clone.sh
#  CREATED:          2026-12-14
#  =============================================================================

set -euo pipefail

#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Inteligentne klonowanie AMU:
#                    - wykrywa tryb repozytorium AMU vs wywołanie z zewnątrz (pobiera z GH)
#                    - sprawdza nowszą wersję na GitHubie (z timeoutem 2s) i proponuje update
#                    - waliduje ścieżki i zabezpiecza niepuste katalogi (tree + KASUJ)
#  =============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
CANDIDATE_ROOT="$(cd "$SCRIPT_DIR/.." && pwd -P)"
RAW_BASE_URL="https://raw.githubusercontent.com/PyCoder-Gabryl/ada-makefile-utils/main"
UPSTREAM_GIT="https://github.com/PyCoder-Gabryl/ada-makefile-utils.git"
CACHE_DIR="$HOME/.amu"

ask_yn() {
    local prompt="$1" def="$2" ans=""
    while true; do
        printf "%b" "$prompt"
        if ! read -r ans; then
            [[ -t 0 ]] && { printf "\nPrzerwano (Ctrl+D).\n"; exit 130; }
            [[ "$def" == "y" ]] && return 0 || return 1
        fi
        case "$ans" in
            "") [[ "$def" == "y" ]] && return 0 || return 1 ;;
            t|T|tak|Tak|y|Y|yes|Yes) return 0 ;;
            n|N|nie|Nie|no|No) return 1 ;;
            *) printf "\033[33m    Wpisz t/tak/y/yes lub n/nie/no.\033[0m\n" ;;
        esac
    done
}


clone_with_progress() {
    local url="$1" dest="$2"
    if [[ -t 1 ]] && command -v python3 >/dev/null 2>&1; then
        python3 - "$url" "$dest" <<'PYCL'
import os, re, subprocess, sys
url, dest = sys.argv[1], sys.argv[2]
env = {**os.environ, "GIT_TERMINAL_PROMPT": "0", "LC_ALL": "C"}
p = subprocess.Popen(["git", "clone", "--depth=1", "--progress", url, dest],
                     stdout=subprocess.DEVNULL, stderr=subprocess.PIPE, env=env)
buf, last_pct = b"", -1
pat = re.compile(rb"(?:Receiving objects|Counting objects|Resolving deltas):\s*(\d+)%")
while True:
    ch = p.stderr.read(1)
    if not ch:
        break
    if ch in (b"\r", b"\n"):
        m = pat.search(buf)
        if m:
            pct = int(m.group(1))
            if pct != last_pct:
                last_pct = pct
                fill = pct // 5
                bar = "█" * fill + "░" * (20 - fill)
                sys.stdout.write(f"\r    [{bar}] {pct:3d}%  ")
                sys.stdout.flush()
        buf = b""
    else:
        buf += ch
rc = p.wait()
if last_pct >= 0:
    sys.stdout.write("\r" + " " * 36 + "\r")
    sys.stdout.flush()
sys.exit(rc)
PYCL
    else
        GIT_TERMINAL_PROMPT=0 git clone --depth=1 "$url" "$dest" >/dev/null 2>&1
    fi
}

TEMP_CLONE_SRC=""
cleanup_src() {
    if [[ -n "$TEMP_CLONE_SRC" && -d "$TEMP_CLONE_SRC" ]]; then
        rm -rf "$TEMP_CLONE_SRC"
    fi
}
trap cleanup_src EXIT

# Pomocnicza funkcja porównująca SemVer w Pythonie (timeout 2s)
check_remote_version() {
    local local_ver="$1"
    python3 - "$local_ver" "$RAW_BASE_URL/VERSION" <<'PY'
import sys, urllib.request, ssl, re, subprocess
local_v = sys.argv[1].strip()
url = sys.argv[2]
def parse(v):
    p = v.split("+")[0].split("-")[0].split(".")
    return tuple(int(re.sub(r"[^0-9]", "", p[i])) if i < len(p) else 0 for i in range(3))
remote_v = ""
try:
    ctx = ssl.create_default_context()
    req = urllib.request.Request(url, headers={"User-Agent": "AMU-Cloner/2.2"})
    with urllib.request.urlopen(req, timeout=3.0, context=ctx) as r:
        remote_v = r.read().decode("utf-8", errors="replace").strip().splitlines()[0].strip()
except Exception:
    try:
        res = subprocess.run(["curl", "-fsSL", "--connect-timeout", "3", url], stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True)
        if res.returncode == 0 and res.stdout.strip():
            remote_v = res.stdout.strip().splitlines()[0].strip()
    except Exception:
        pass

if remote_v:
    if parse(remote_v) > parse(local_v):
        print(f"UPDATE|{local_v}|{remote_v}")
    else:
        print(f"CURRENT|{local_v}|{remote_v}")
else:
    print(f"OFFLINE|{local_v}|")
PY
}

# Sprawdzenie, czy pracujemy w pełnym repozytorium źródłowym AMU
if [[ -f "$CANDIDATE_ROOT/.amu-repo" && -d "$CANDIDATE_ROOT/amu-engine/pl" && -d "$CANDIDATE_ROOT/amu-engine/en" ]]; then
    AMU_ROOT="$CANDIDATE_ROOT"
    PARENT_DIR="$(cd "$AMU_ROOT/.." && pwd -P)"
    WORKSPACE="${AMU_WORKSPACE:-$PARENT_DIR}"
    LOCAL_VER="$(cat "$AMU_ROOT/VERSION" 2>/dev/null || echo "3.8.0")"

    if [[ "${AMU_NONINTERACTIVE:-0}" != "1" ]] && command -v python3 >/dev/null 2>&1; then
        printf "\033[90m==> Sprawdzanie aktualności lokalnego repozytorium AMU (v%s) na GitHubie...\033[0m\n" "$LOCAL_VER"
        RES="$(check_remote_version "$LOCAL_VER" || echo "OFFLINE|$LOCAL_VER|")"
        ST="$(printf '%s' "$RES" | cut -d'|' -f1)"
        REM_V="$(printf '%s' "$RES" | cut -d'|' -f3)"

        if [[ "$ST" == "CURRENT" ]]; then
            printf "\033[32m    [OK] Lokalne źródła AMU są aktualne (v%s = GitHub v%s).\033[0m\n" "$LOCAL_VER" "$REM_V"
        elif [[ "$ST" == "UPDATE" ]]; then
            printf "\n\033[1;33mUWAGA: Na GitHubie jest nowsza wersja AMU!\033[0m (lokalna: v%s -> GitHub: v%s)\n" "$LOCAL_VER" "$REM_V"
            python3 - "$RAW_BASE_URL/CHANGELOG/changelog-$REM_V.txt" <<'PY' 2>/dev/null || true
import sys, urllib.request, ssl, subprocess
url = sys.argv[1]
txt = ''
try:
    ctx = ssl.create_default_context()
    with urllib.request.urlopen(urllib.request.Request(url, headers={'User-Agent': 'AMU-Cloner/2.2'}), timeout=2.0, context=ctx) as r:
        txt = r.read().decode('utf-8', errors='replace').strip()
except Exception:
    res = subprocess.run(['curl', '-fsSL', '--connect-timeout', '2', url], stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True)
    if res.returncode == 0:
        txt = res.stdout.strip()
if txt:
    print('\n\033[36m' + txt + '\033[0m\n')
PY
            if [[ -d "$AMU_ROOT/.git" ]] && [[ -z "$(git -C "$AMU_ROOT" status --porcelain 2>/dev/null)" ]]; then
                if ! ask_yn "\033[1;36mCzy zaktualizować lokalne repozytorium (git pull --rebase) przed klonowaniem? [T/n]: \033[0m" y; then
                    printf "    Pominięto aktualizację — klonowanie wersji v%s.\n" "$LOCAL_VER"
                else
                        if git -C "$AMU_ROOT" pull --rebase origin main; then
                            printf "\033[32m    [OK] Repozytorium zaktualizowane do v%s.\033[0m\n" "$(cat "$AMU_ROOT/VERSION" 2>/dev/null || echo "$REM_V")"
                        else
                            printf "\033[33m    [UWAGA] Aktualizacja nie powiodła się — klonowanie z lokalnej wersji v%s.\033[0m\n" "$LOCAL_VER"
                        fi
                fi
            else
                printf "\033[33m    Uwaga: repozytorium ma niezatwierdzone zmiany — automatyczny pull pominięty.\033[0m\n"
                if ! ask_yn "\033[1;36mCzy klonować mimo to z lokalnej wersji (v$LOCAL_VER)? [T/n]: \033[0m" y; then
                    printf "Przerwano.\n"; exit 0
                fi
            fi
        else
            printf "\033[33m    [UWAGA] Brak połączenia z GitHubem lub timeout — nie można sprawdzić nowszej wersji.\033[0m\n"
            if ! ask_yn "\033[1;36mCzy klonować z obecnej lokalnej wersji (v$LOCAL_VER)? [T/n]: \033[0m" y; then
                printf "Przerwano.\n"; exit 0
            fi
        fi
    fi
else
    # Tryb globalny CLI (amu new): cache-first (~/.amu) + lekki check VERSION na GitHubie
    RUN_INSIDE_AMU_REPO=0
    if [[ -z "${AMU_WORKSPACE:-}" && -f "$PWD/.amu-repo" ]]; then
        WORKSPACE="$(cd "$PWD/.." && pwd -P)"
        RUN_INSIDE_AMU_REPO=1
    else
        WORKSPACE="${AMU_WORKSPACE:-$PWD}"
    fi

    TEMP_CLONE_SRC="$(mktemp -d /tmp/amu-src-XXXXXX)"
    UPSTREAM_SSH="git@github.com:PyCoder-Gabryl/ada-makefile-utils.git"

    populate_from_cache() {
        local cv="$1"
        mkdir -p "$TEMP_CLONE_SRC/amu-engine" "$TEMP_CLONE_SRC/amu-builder"
        cp -Rf "$CACHE_DIR/amu-engine/pl" "$TEMP_CLONE_SRC/amu-engine/"
        cp -Rf "$CACHE_DIR/amu-engine/en" "$TEMP_CLONE_SRC/amu-engine/"
        cp -Rf "$CACHE_DIR/amu-builder/"* "$TEMP_CLONE_SRC/amu-builder/" 2>/dev/null || true
        [[ -f "$CACHE_DIR/Makefile" ]] && cp -f "$CACHE_DIR/Makefile" "$TEMP_CLONE_SRC/Makefile"
        [[ -f "$CACHE_DIR/VERSION" ]] && cp -f "$CACHE_DIR/VERSION" "$TEMP_CLONE_SRC/VERSION" || echo "$cv" > "$TEMP_CLONE_SRC/VERSION"
        [[ -d "$CACHE_DIR/docs" ]] && cp -Rf "$CACHE_DIR/docs" "$TEMP_CLONE_SRC/docs"
        printf 'AMU_REPO=1
AMU_VERSION=%s
' "$cv" > "$TEMP_CLONE_SRC/.amu-repo"
        AMU_ROOT="$TEMP_CLONE_SRC"
    }

    sync_cache_from_github() {
        local _dl
        _dl="$(mktemp -d /tmp/amu-upd-XXXXXX)"
        if GIT_TERMINAL_PROMPT=0 git clone --depth=1 "$UPSTREAM_SSH" "$_dl" >/dev/null 2>&1 ||            GIT_TERMINAL_PROMPT=0 git clone --depth=1 "$UPSTREAM_GIT" "$_dl" >/dev/null 2>&1; then
            mkdir -p "$CACHE_DIR/amu-engine" "$CACHE_DIR/amu-builder"
            cp -Rf "$_dl/amu-engine/"* "$CACHE_DIR/amu-engine/"
            cp -Rf "$_dl/amu-builder/"* "$CACHE_DIR/amu-builder/"
            cp -f "$_dl/Makefile" "$_dl/VERSION" "$CACHE_DIR/"
            [[ -d "$_dl/docs" ]] && { rm -rf "$CACHE_DIR/docs"; cp -Rf "$_dl/docs" "$CACHE_DIR/docs"; }
            chmod +x "$CACHE_DIR/amu-builder/"*.sh "$CACHE_DIR/amu-builder/"*.py 2>/dev/null || true
            rm -rf "$_dl"
            return 0
        fi
        rm -rf "$_dl"
        return 1
    }

    if [[ -d "$CACHE_DIR/amu-engine/pl" && -d "$CACHE_DIR/amu-engine/en" ]]; then
        CACHE_VER="$(cat "$CACHE_DIR/VERSION" 2>/dev/null || echo "3.8.0")"
        printf "\n\033[1;36m==> Sprawdzanie lokalnego AMU (~/.amu, v%s)...\033[0m\n" "$CACHE_VER"
        RES="$(check_remote_version "$CACHE_VER" || echo "OFFLINE|$CACHE_VER|")"
        ST="$(printf '%s' "$RES" | cut -d'|' -f1)"
        REM_V="$(printf '%s' "$RES" | cut -d'|' -f3)"
        if [[ "$ST" == "CURRENT" ]]; then
            printf "\033[32m    [OK] Wersja aktualna (v%s = GitHub v%s)\033[0m\n" "$CACHE_VER" "$REM_V"
        elif [[ "$ST" == "UPDATE" ]]; then
            printf "\033[33m    [!] Dostępna aktualizacja AMU: v%s -> v%s\033[0m\n\n" "$CACHE_VER" "$REM_V"
            if ! ask_yn "\033[1;36mCzy zaktualizować lokalne ~/.amu przed utworzeniem projektu? [T/n]: \033[0m" y; then
                printf "    Pominięto — kontynuuję z lokalnego ~/.amu (v%s).\n" "$CACHE_VER"
            else
                    printf "    \033[36m==> Aktualizacja ~/.amu (v%s -> v%s)...\033[0m\n" "$CACHE_VER" "$REM_V"
                    if sync_cache_from_github; then
                        CACHE_VER="$(cat "$CACHE_DIR/VERSION" 2>/dev/null || echo "$REM_V")"
                        printf "    \033[32m[OK] ~/.amu zaktualizowane do v%s.\033[0m\n" "$CACHE_VER"
                    else
                        printf "    \033[33m[!] Nie udało się zaktualizować — kontynuuję z lokalnego ~/.amu (v%s).\033[0m\n" "$CACHE_VER"
                    fi
            fi
        else
            printf "\033[33m    [!] Brak połączenia z GitHubem (offline) — kontynuuję z lokalnego ~/.amu (v%s).\033[0m\n" "$CACHE_VER"
        fi
        populate_from_cache "$CACHE_VER"
    else
        printf "\n\033[36m==> Brak lokalnego cache ~/.amu — pobieranie AMU z GitHuba...\033[0m\n"
        if sync_cache_from_github; then
            CACHE_VER="$(cat "$CACHE_DIR/VERSION" 2>/dev/null || echo "3.8.0")"
            printf "    \033[32m[OK] Pobrano i zapisano AMU v%s w ~/.amu.\033[0m\n" "$CACHE_VER"
            populate_from_cache "$CACHE_VER"
        else
            printf "\033[31mBŁĄD: Brak sieci oraz brak lokalnego cache w ~/.amu.\033[0m\n" >&2
            exit 1
        fi
    fi
fi

normalize_path() {
    local path="$1"
    local -a parts=()
    local -a stack=()
    local IFS='/'
    read -ra parts <<< "$path"
    for p in ${parts[@]+"${parts[@]}"}; do
        case "$p" in
            ""|".") continue ;;
            "..")
                if (( ${#stack[@]} > 0 )); then
                    unset "stack[$(( ${#stack[@]} - 1 ))]"
                fi
                ;;
            *) stack+=("$p") ;;
        esac
    done
    if (( ${#stack[@]} > 0 )); then
        printf '/%s' "${stack[@]}"
        printf '\n'
    else
        printf '/\n'
    fi
}

NEXT_NUM=1
if [[ -d "$WORKSPACE" ]]; then
    for d in "$WORKSPACE"/ada-app-[0-9][0-9][0-9]; do
        if [[ -d "$d" ]]; then
            num_str="$(basename "$d" | sed 's/ada-app-//' | sed 's/^0*//')"
            num=$((10#${num_str:-0}))
            if [[ "$num" -ge "$NEXT_NUM" ]]; then
                NEXT_NUM=$((num + 1))
            fi
        fi
    done
fi

SUGGESTED_NAME="$(printf "ada-app-%03d" "$NEXT_NUM")"
DEFAULT_DEST="$WORKSPACE/$SUGGESTED_NAME"

DEST_ARG="${1:-}"
DEST_ABS=""
PROJ_DIR_NAME=""
BASE_REPO_DIR="$WORKSPACE"

if [[ -n "$DEST_ARG" ]]; then
    _raw="$(printf '%s' "$DEST_ARG" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')"
    if [[ "$_raw" == "~" ]]; then
        _raw="$HOME"
    elif [[ "$_raw" == "~/"* ]]; then
        _raw="$HOME/${_raw#~/}"
    fi
    if [[ "$_raw" == /* || "$_raw" == */* ]]; then
        _norm="$(normalize_path "$([[ "$_raw" == /* ]] && echo "$_raw" || echo "$PWD/$_raw")")"
        BASE_REPO_DIR="$(dirname "$_norm")"
        PROJ_DIR_NAME="$(basename "$_norm")"
    else
        PROJ_DIR_NAME="$_raw"
        BASE_REPO_DIR="$WORKSPACE"
    fi
else
    PROJ_DIR_NAME="$SUGGESTED_NAME"
    BASE_REPO_DIR="$WORKSPACE"
fi

expand_base_dir() {
    local d="$1"
    d="$(printf '%s' "$d" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')"
    if [[ "$d" == "~" ]]; then
        d="$HOME"
    elif [[ "$d" == "~/"* ]]; then
        d="$HOME/${d#~/}"
    elif [[ "$d" != /* ]]; then
        d="$PWD/$d"
    fi
    normalize_path "$d"
}

AMU_CUR_VER="$(cat "$AMU_ROOT/VERSION" 2>/dev/null || echo "3.8.0")"
SRC_DISPLAY="$AMU_ROOT"
[[ -n "$TEMP_CLONE_SRC" && -d "$CACHE_DIR/amu-engine" ]] && SRC_DISPLAY="~/.amu (v$AMU_CUR_VER)"

while true; do
    BASE_REPO_DIR="$(expand_base_dir "$BASE_REPO_DIR")"
    DEST_NORM="$(normalize_path "$BASE_REPO_DIR/$PROJ_DIR_NAME")"

    ANC="$DEST_NORM"
    SUFFIX=""
    while [[ ! -e "$ANC" && "$ANC" != "/" ]]; do
        BASE_PART="$(basename "$ANC")"
        ANC="$(dirname "$ANC")"
        if [[ -z "$SUFFIX" ]]; then SUFFIX="$BASE_PART"; else SUFFIX="$BASE_PART/$SUFFIX"; fi
    done
    if [[ ! -d "$ANC" ]]; then
        printf "\n\033[31mBŁĄD: Ścieżka nadrzędna '%s' nie jest katalogiem.\033[0m\n" "$ANC" >&2
        printf "\033[1;36mPodaj katalog repozytorium projektów [%s]: \033[0m" "$WORKSPACE"
        if ! read -r _nb; then [[ -t 0 ]] && { printf "\nPrzerwano (Ctrl+D).\n"; exit 130; } || _nb=""; fi
        BASE_REPO_DIR="${_nb:-$WORKSPACE}"
        continue
    fi
    ANC_REAL="$(cd "$ANC" && pwd -P)"
    if [[ -n "$SUFFIX" ]]; then
        [[ "$ANC_REAL" == "/" ]] && DEST_ABS="/$SUFFIX" || DEST_ABS="$ANC_REAL/$SUFFIX"
    else
        DEST_ABS="$ANC_REAL"
    fi

    if [[ -t 0 && -t 1 ]]; then
        printf "\n\033[1;36m==> Nowy projekt Ada (AMU v%s)\033[0m\n" "$AMU_CUR_VER"
        printf "    \033[90mŹródło  :\033[0m %s\n" "$SRC_DISPLAY"
        printf "    \033[90mKatalog :\033[0m %s\n" "$BASE_REPO_DIR"
        printf "    \033[90mNazwa   :\033[0m \033[32m%s\033[0m\n" "$PROJ_DIR_NAME"
        printf "    \033[90mŚcieżka :\033[0m \033[1;37m%s\033[0m\n" "$DEST_ABS"
        if [[ "${RUN_INSIDE_AMU_REPO:-0}" -eq 1 ]]; then
            printf "    \033[33m(Uruchomiono wewnątrz repozytorium AMU — domyślny katalog ustawiony obok.)\033[0m\n"
        fi
        printf "\033[90m----------------------------------------------------------------------\033[0m\n"
        printf "  \033[32m[1]\033[0m Utwórz katalog projektu i zainstaluj AMU Engine ver. %s  \033[90m[domyślny]\033[0m\n" "$AMU_CUR_VER"
        printf "  \033[32m[2]\033[0m Zmień katalog projektu (%s)\n" "$PROJ_DIR_NAME"
        printf "  \033[32m[3]\033[0m Zmień katalog repozytorium projektów (%s)\n" "$BASE_REPO_DIR"
        printf "  \033[32m[4]\033[0m Zmień oba katalogi\n"
        printf "  \033[31m[0]\033[0m Anuluj\n"
        printf "\033[1;36mWybór [1]: \033[0m"
        if ! read -r _mc; then [[ -t 0 ]] && { printf "\nPrzerwano (Ctrl+D).\n"; exit 130; } || _mc=""; fi
        _mc="${_mc:-1}"
        case "$_mc" in
            1) : ;;
            2)
                printf "\033[1;36mNowa nazwa katalogu projektu [%s]: \033[0m" "$PROJ_DIR_NAME"
                if ! read -r _nn; then [[ -t 0 ]] && { printf "\nPrzerwano (Ctrl+D).\n"; exit 130; } || _nn=""; fi
                PROJ_DIR_NAME="${_nn:-$PROJ_DIR_NAME}"
                continue
                ;;
            3)
                printf "\033[1;36mNowy katalog repozytorium projektów [%s]: \033[0m" "$BASE_REPO_DIR"
                if ! read -r _nb; then [[ -t 0 ]] && { printf "\nPrzerwano (Ctrl+D).\n"; exit 130; } || _nb=""; fi
                BASE_REPO_DIR="${_nb:-$BASE_REPO_DIR}"
                continue
                ;;
            4)
                printf "\033[1;36m  1. Nowa nazwa katalogu projektu [%s]: \033[0m" "$PROJ_DIR_NAME"
                if ! read -r _nn; then [[ -t 0 ]] && { printf "\nPrzerwano (Ctrl+D).\n"; exit 130; } || _nn=""; fi
                PROJ_DIR_NAME="${_nn:-$PROJ_DIR_NAME}"
                printf "\033[1;36m  2. Nowy katalog repozytorium projektów [%s]: \033[0m" "$BASE_REPO_DIR"
                if ! read -r _nb; then [[ -t 0 ]] && { printf "\nPrzerwano (Ctrl+D).\n"; exit 130; } || _nb=""; fi
                BASE_REPO_DIR="${_nb:-$BASE_REPO_DIR}"
                continue
                ;;
            0|q|Q|exit|abort|anuluj)
                printf "\nAnulowano.\n"
                exit 0
                ;;
            *)
                printf "\033[33mNieprawidłowy wybór '%s'. Wybierz 1, 2, 3, 4 lub 0.\033[0m\n" "$_mc"
                continue
                ;;
        esac
    fi

    if [[ -z "$PROJ_DIR_NAME" ]]; then
        printf "\n\033[31mBŁĄD: Nazwa projektu nie może być pusta.\033[0m\n" >&2
        continue
    fi
    if [[ -e "$DEST_ABS" && ! -d "$DEST_ABS" ]]; then
        printf "\n\033[31mBŁĄD: '%s' istnieje i nie jest katalogiem.\033[0m\n" "$DEST_ABS" >&2
        continue
    fi
    if [[ ! -d "$DEST_ABS" && ! -w "$ANC_REAL" ]]; then
        printf "\n\033[31mBŁĄD: Brak uprawnień zapisu w katalogu '%s'.\033[0m\n" "$ANC_REAL" >&2
        continue
    fi

    INSIDE_AMU_REPO=0
    AMU_REPO_HIT=""
    _chk="$(dirname "$DEST_ABS")"
    while [[ "$_chk" != "/" && "$_chk" != "." ]]; do
        if [[ -f "$_chk/.amu-repo" ]]; then INSIDE_AMU_REPO=1; AMU_REPO_HIT="$_chk/.amu-repo"; break; fi
        _chk="$(dirname "$_chk")"
    done
    if [[ "$INSIDE_AMU_REPO" -eq 1 || "$DEST_ABS" == "/" || "$DEST_ABS" == "$HOME" || "$DEST_ABS" == "$HOME/Documents" || "$DEST_ABS" == "$HOME/Desktop" || "$DEST_ABS" == "$BASE_REPO_DIR" || "$DEST_ABS" == "$AMU_ROOT" || "$DEST_ABS" == "$AMU_ROOT"/* ]]; then
        if [[ -n "$AMU_REPO_HIT" ]]; then
            printf "\n\033[31mBŁĄD KRYTYCZNY: Ścieżka '%s' leży wewnątrz repozytorium AMU Builder (wykryto: %s)!\033[0m\n" "$DEST_ABS" "$AMU_REPO_HIT" >&2
        else
            printf "\n\033[31mBŁĄD KRYTYCZNY: Ścieżka '%s' jest chroniona!\033[0m\n" "$DEST_ABS" >&2
        fi
        continue
    fi

    NEED_NEW_PATH=0
    WAS_CLEANED=0
    REMOVED_COUNT=0
    REMOVED_PREVIEW=""
    if [[ -d "$DEST_ABS" ]] && [[ -n "$(ls -A "$DEST_ABS" 2>/dev/null)" ]]; then
        printf "\n\033[33m⚠️  UWAGA: Katalog nie jest pusty:\033[0m %s\n" "$DEST_ABS"
        if ask_yn "\033[1;36mCzy wyświetlić jego zawartość? [t/N]: \033[0m" n; then
            expand_flag=0; ask_yn "\033[1;36mCzy rozwinąć zawartość podkatalogów? [t/N]: \033[0m" n && expand_flag=1
            printf "\n\033[90m--- Zawartość: %s ---\033[0m\n" "$DEST_ABS"
            if command -v tree >/dev/null 2>&1; then
                [[ "$expand_flag" -eq 1 ]] && tree -a --dirsfirst "$DEST_ABS" || tree -a -L 1 --dirsfirst "$DEST_ABS" || true
            else
                [[ "$expand_flag" -eq 1 ]] && find "$DEST_ABS" -mindepth 1 | sort || find "$DEST_ABS" -mindepth 1 -maxdepth 1 | sort || true
            fi
            printf "\033[90m%s\033[0m\n\n" "--------------------------------------------------------"
        fi

        while true; do
            printf "\033[1;36mWybierz działanie:\033[0m\n"
            printf "  \033[31m[1]\033[0m Wyczyść katalog CAŁKOWICIE i nadpisz (skopiuj tu AMU)\n"
            printf "  \033[32m[2]\033[0m Zmień nazwę lub ścieżkę katalogu\n"
            printf "  \033[90m--------------------------------------------------------\033[0m\n"
            printf "  \033[90m[0]\033[0m Przerwij działanie\n"
            printf "\033[1;36mWybór [2]: \033[0m"
            if ! read -r act; then [[ -t 0 ]] && { printf "\nPrzerwano (Ctrl+D).\n"; exit 130; } || act=""; fi
            act="${act:-2}"
            case "$act" in
                1)
                    printf "\n\033[1;31mAby potwierdzić CAŁKOWITE USUNIĘCIE, wpisz KASUJ lub DELETE:\033[0m "
                    if ! read -r confirm; then [[ -t 0 ]] && { printf "\nPrzerwano (Ctrl+D).\n"; exit 130; } || confirm=""; fi
                    if [[ "$confirm" == "KASUJ" || "$confirm" == "DELETE" ]]; then
                        WAS_CLEANED=1
                        REMOVED_ITEMS="$(find "$DEST_ABS" -mindepth 1 -maxdepth 1 -exec basename {} \; | sort)"
                        REMOVED_COUNT="$(printf '%s\n' "$REMOVED_ITEMS" | grep -c . || true)"
                        if [[ "$REMOVED_COUNT" -gt 4 ]]; then
                            REMOVED_PREVIEW="$(printf '%s\n' "$REMOVED_ITEMS" | head -n 4 | tr '\n' ',' | sed 's/,$//; s/,/, /g'), ..."
                        else
                            REMOVED_PREVIEW="$(printf '%s\n' "$REMOVED_ITEMS" | tr '\n' ',' | sed 's/,$//; s/,/, /g')"
                        fi
                        find "$DEST_ABS" -mindepth 1 -maxdepth 1 -exec rm -rf {} +
                        break
                    else
                        printf "\033[33mNie wpisano KASUJ — anulowano czyszczenie.\033[0m\n\n"
                        continue
                    fi
                    ;;
                2) NEED_NEW_PATH=1; break ;;
                0|q|Q|exit|abort|przerwij) printf "\nPrzerwano działanie.\n"; exit 0 ;;
                *) printf "\033[33mNieprawidłowy wybór '%s'. Wybierz 1, 2 lub 0.\033[0m\n\n" "$act"; continue ;;
            esac
        done
    fi
    [[ "$NEED_NEW_PATH" -eq 1 ]] && continue
    break
done

AMU_VER="$(cat "$AMU_ROOT/VERSION" 2>/dev/null || echo "3.8.0")"
if [[ "$WAS_CLEANED" -eq 1 ]]; then
    CLONE_MODE="Nadpisanie po wyczyszczeniu ($REMOVED_COUNT poz.: $REMOVED_PREVIEW)"
elif [[ -d "$DEST_ABS" ]]; then
    CLONE_MODE="Zapis do pustego katalogu"
else
    CLONE_MODE="Utworzenie nowego katalogu"
fi

printf "\n\033[1;36m======================================================================\033[0m\n"
printf "\033[1;36m  KLONOWANIE FRAMEWORKA AMU [Ada Makefile Utils] (v%s — 2026)\033[0m\n" "$AMU_VER"
printf "\033[1;36m======================================================================\033[0m\n"
printf "  \033[90mŹródło :\033[0m %s\n" "$AMU_ROOT"
printf "  \033[90mCel    :\033[0m \033[1;37m%s\033[0m\n" "$DEST_ABS"
printf "  \033[90mTryb   :\033[0m %s\n" "$CLONE_MODE"
printf "\033[90m----------------------------------------------------------------------\033[0m\n\n"

printf "\033[1;34m[1/3] Przygotowanie katalogu docelowego...\033[0m\n"
if [[ "$WAS_CLEANED" -eq 1 ]]; then
    printf "      • Usunięto starą zawartość (%s poz.: %s) \033[1;32m[OK]\033[0m\n" "$REMOVED_COUNT" "$REMOVED_PREVIEW"
fi
mkdir -p "$DEST_ABS"
printf "      • Katalog docelowy jest pusty i gotowy do zapisu \033[1;32m[OK]\033[0m\n\n"

printf "\033[1;34m[2/3] Kopiowanie komponentów frameworka AMU...\033[0m\n"
SKIPPED_LIST=()
ROOT_FILES=()
for item in "$AMU_ROOT"/*; do
    [[ -e "$item" ]] || continue
    base="$(basename "$item")"
    case "$base" in
        dumt|dump|dump-txt|tmp|logs|obj|bin|out|dist|CHANGELOG|ROADMAP*|road*|tests-amu)
            if [[ -d "$item" ]]; then SKIPPED_LIST+=("$base/"); else SKIPPED_LIST+=("$base"); fi
            continue
            ;;
        amu-engine|amu-builder)
            cp -Rf "$item" "$DEST_ABS/"
            ;;
        *)
            cp -Rf "$item" "$DEST_ABS/"
            ROOT_FILES+=("$base")
            ;;
    esac
done

DOTFILES_COPIED=()
for df in .amu-repo .gitignore .cz.toml; do
    if [[ -f "$AMU_ROOT/$df" ]]; then
        cp -f "$AMU_ROOT/$df" "$DEST_ABS/"
        DOTFILES_COPIED+=("$df")
    fi
done
find "$DEST_ABS" -name ".DS_Store" -delete 2>/dev/null || true

PL_COUNT="$(find "$DEST_ABS/amu-engine/pl" -type f 2>/dev/null | wc -l | tr -d ' ')"
EN_COUNT="$(find "$DEST_ABS/amu-engine/en" -type f 2>/dev/null | wc -l | tr -d ' ')"
SCR_COUNT="$(find "$DEST_ABS/amu-builder" -type f 2>/dev/null | wc -l | tr -d ' ')"
ROOT_STR="${ROOT_FILES[*]:-brak}"
DOT_STR="${DOTFILES_COPIED[*]:-brak}"

printf "      • \033[36m[amu-engine/pl/]\033[0m  moduły narzędziowe, hooki, skrypty i szablony (%s plików) \033[1;32m[OK]\033[0m\n" "$PL_COUNT"
printf "      • \033[36m[amu-engine/en/]\033[0m  moduły narzędziowe, hooki, skrypty i szablony (%s plików) \033[1;32m[OK]\033[0m\n" "$EN_COUNT"
printf "      • \033[36m[amu-builder/]\033[0m    silnik instalatora, aktualizatora i autotesty (%s plików) \033[1;32m[OK]\033[0m\n" "$SCR_COUNT"
printf "      • \033[36m[root]\033[0m            %s \033[1;32m[OK]\033[0m\n" "$ROOT_STR"
printf "      • \033[36m[dotfiles]\033[0m        %s \033[1;32m[OK]\033[0m\n" "$DOT_STR"
if (( ${#SKIPPED_LIST[@]} > 0 )); then
    printf "      • \033[33m[pominięto]\033[0m       .git, .idea, .DS_Store oraz robocze: %s\n\n" "${SKIPPED_LIST[*]}"
else
    printf "      • \033[33m[pominięto]\033[0m       historia .git repozytorium AMU, .idea i .DS_Store\n\n"
fi

printf "\033[1;34m[3/3] Weryfikacja spójności skopiowanej kopii...\033[0m\n"
MISSING_KEY=0
for kf in Makefile .amu-repo amu-builder/amu-install.sh amu-engine/pl/engine/VERSION amu-engine/en/engine/VERSION; do
    if [[ ! -f "$DEST_ABS/$kf" ]]; then
        printf "      \033[1;31m• Brak wymaganego pliku: %s\033[0m\n" "$kf"
        MISSING_KEY=1
    fi
done
if [[ "$MISSING_KEY" -eq 1 ]]; then
    printf "\n\033[1;31mBŁĄD: Skopiowana struktura AMU jest niekompletna!\033[0m\n" >&2
    exit 1
fi

TOTAL_DIRS="$(find "$DEST_ABS" -mindepth 1 -type d 2>/dev/null | wc -l | tr -d ' ')"
TOTAL_FILES="$(find "$DEST_ABS" -type f 2>/dev/null | wc -l | tr -d ' ')"
TOTAL_KB="$(du -sk "$DEST_ABS" | awk '{print $1}')"
TOTAL_SIZE="$(awk -v kb="$TOTAL_KB" 'BEGIN { if (kb >= 1024) printf "%.1f MB", kb/1024; else printf "%d KB", kb }')"

printf "      • Kluczowe pliki startowe (Makefile, .amu-repo, amu-builder/amu-install.sh) \033[1;32m[OK]\033[0m\n"
printf "      • Skopiowano łącznie: \033[1;37m%s\033[0m katalogów, \033[1;37m%s\033[0m plików (%s)\n\n" "$TOTAL_DIRS" "$TOTAL_FILES" "$TOTAL_SIZE"

printf "\033[1;32m======================================================================\033[0m\n"
mkdir -p "$DEST_ABS/dump-txt/reports"
cat <<CLONEREP >| "$DEST_ABS/dump-txt/reports/clone-report.txt"
=== RAPORT KLONOWANIA AMU FRAMEWORK ===
Data operacji    : $(date '+%Y-%m-%d %H:%M:%S')
Katalog źródłowy : $AMU_ROOT
Katalog docelowy : $DEST_ABS
Wersja AMU       : $AMU_VER
Tryb klonowania  : $CLONE_MODE
Skopiowano       : $TOTAL_DIRS katalogów, $TOTAL_FILES plików ($TOTAL_SIZE)
CLONEREP
printf "\033[1;32m  SUKCES: Framework AMU został poprawnie sklonowany!\033[0m\n"
printf "\033[1;32m======================================================================\033[0m\n\n"

if [[ "${AMU_NONINTERACTIVE:-0}" == "1" ]] || ! ask_yn "\033[1;35mCzy chcesz teraz uruchomić instalator \033[90m(make amu-install)\033[1;35m w nowym katalogu? \033[1;32m[T/n]: \033[0m" y; then
        printf "\n\033[1;33mNastępny krok (skopiuj i uruchom w terminalu):\033[0m\n"
        if [[ "$DEST_ABS" == *" "* ]]; then CD_Q="cd \"$DEST_ABS\""; else CD_Q="cd $DEST_ABS"; fi
        printf "  \033[1;32m%s && make amu-install\033[0m\n\n" "$CD_Q"
else
        printf "\n\033[36m==> Uruchamianie instalatora w katalogu docelowym...\033[0m\n\n"
        (cd "$DEST_ABS" && make --no-print-directory amu-install)
        printf "\n\033[90m----------------------------------------------------------------------\033[0m\n"
        printf "\033[33mUwaga terminala:\033[0m okno terminala pozostało w katalogu: %s\n" "$PWD"
        printf "\033[1;36mAby przejść do nowego projektu, wklej polecenie w terminalu:\033[0m\n"
        if [[ "$DEST_ABS" == *" "* ]]; then CD_Q="cd \"$DEST_ABS\""; else CD_Q="cd $DEST_ABS"; fi
        printf "  \033[1;32m%s\033[0m\n\n" "$CD_Q"
fi
