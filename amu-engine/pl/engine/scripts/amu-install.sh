#!/usr/bin/env bash
#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Uniwersalny, dwujęzyczny instalator frameworka AMU (PL/EN).
#  -----------------------------------------------------------------------------
#  PATH:             scripts/amu-install.sh
#  CREATED:          2026-12-14
#  =============================================================================

set -euo pipefail

#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Uniwersalny, dwujęzyczny instalator frameworka AMU (PL/EN).
#  =============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
AMU_ROOT="$(cd "$SCRIPT_DIR/.." && pwd -P)"
RAW_TARGET=""
AMU_QUIET="${AMU_QUIET:-}"
AMU_INSTALL_CONFIG="${AMU_INSTALL_CONFIG:-}"
AMU_CREATE_PROJECT="${AMU_CREATE_PROJECT:-}"
AMU_RUN_VERIFY="${AMU_RUN_VERIFY:-}"

while [[ $# -gt 0 ]]; do
    case "$1" in
        -q|--quiet) AMU_QUIET="1"; shift ;;
        --config) AMU_INSTALL_CONFIG="${2:-}"; shift 2 ;;
        --config=*) AMU_INSTALL_CONFIG="${1#*=}"; shift ;;
        -h|--help)
            printf "Użycie / Usage: %s [TARGET_DIR] [--quiet] [--config preset.toml]\n" "$0"
            exit 0
            ;;
        --) shift; [[ $# -gt 0 && -z "$RAW_TARGET" ]] && RAW_TARGET="$1"; shift || true ;;
        -*) printf "Nieznana opcja / Unknown option: %s\n" "$1" >&2; exit 2 ;;
        *) [[ -z "$RAW_TARGET" ]] && RAW_TARGET="$1"; shift ;;
    esac
done

if [[ -n "$AMU_INSTALL_CONFIG" ]]; then
    if [[ ! -f "$AMU_INSTALL_CONFIG" ]]; then
        printf "BŁĄD: Brak pliku konfiguracji TOML: %s\n" "$AMU_INSTALL_CONFIG" >&2
        exit 1
    fi
    eval "$(python3 - "$AMU_INSTALL_CONFIG" <<'PYTOML'
import shlex, sys
from pathlib import Path
p = Path(sys.argv[1])
data = {}
try:
    import tomllib
    data = tomllib.loads(p.read_text(encoding="utf-8"))
except Exception:
    sec = ""
    for raw in p.read_text(encoding="utf-8", errors="replace").splitlines():
        ln = raw.strip()
        if not ln or ln.startswith("#"): continue
        if ln.startswith("[") and ln.endswith("]"):
            sec = ln[1:-1].strip(); data.setdefault(sec, {}); continue
        if "=" in ln and sec:
            k, v = (x.strip() for x in ln.split("=", 1))
            if v.lower() == "true": val = True
            elif v.lower() == "false": val = False
            elif v.startswith('"') and v.endswith('"'): val = v[1:-1]
            else: val = v
            data[sec][k] = val

inst = data.get("installer", {})
proj = data.get("ada_project", {})
def emit(env_k, val, is_bool=False):
    if val is None or val == "": return
    if is_bool: val = "1" if bool(val) else "0"
    print(f"export {env_k}={shlex.quote(str(val))}")

emit("AMU_QUIET", inst.get("quiet"), True)
emit("PRESET_TARGET", inst.get("target_dir"))
emit("LANG_CHOICE", inst.get("lang"))
emit("AMU_IDE", inst.get("ide"))
emit("AMU_SKIP_IDE_PROMPT", inst.get("skip_ide_prompt"), True)
emit("AMU_SKIP_GLOBAL_PROMPT", inst.get("skip_global_prompt"), True)
emit("AMU_SKIP_GH_PROMPT", inst.get("skip_gh_prompt"), True)
emit("AMU_CREATE_PROJECT", inst.get("create_project"), True)
emit("AMU_RUN_VERIFY", inst.get("run_verify"), True)
emit("NAME", proj.get("name"))
emit("GPR_NAME", proj.get("gpr_name"))
emit("PROFILE", proj.get("profile"))
emit("TUI_ENGINE", proj.get("tui_engine"))
emit("GUI_ENGINE", proj.get("gui_engine"))
emit("TERMICAP", proj.get("termicap"))
emit("VENDOR_URL", proj.get("vendor_url"))
emit("VENDOR_MODE", proj.get("vendor_mode"))
emit("OFFLINE_VENDOR", proj.get("offline_vendor"), True)
emit("AUTO", proj.get("auto"), True)
emit("AUTHOR", proj.get("author"))
emit("EMAIL", proj.get("email"))
emit("GITHUB_USER", proj.get("github_user"))
emit("LICENSE", proj.get("license"))
PYTOML
)"
fi

[[ -n "$RAW_TARGET" ]] || RAW_TARGET="${PRESET_TARGET:-$(pwd)}"
mkdir -p "$RAW_TARGET"
TARGET_DIR="$(cd "$RAW_TARGET" && pwd -P)"

CACHE_DIR="$HOME/.amu"
if [[ "$TARGET_DIR" != "$AMU_ROOT" && ! -f "$TARGET_DIR/.amu-repo" && -d "$TARGET_DIR/amu" && "${AMU_ALLOW_ATTACH_DIRECT:-0}" != "1" && "${AMU_NONINTERACTIVE:-0}" != "1" && -t 0 && -t 1 ]]; then
    _mig_py="$AMU_ROOT/amu-builder/amu-migrate.py"
    [[ -f "$_mig_py" ]] || _mig_py="$CACHE_DIR/amu-builder/amu-migrate.py"
    printf "\n\033[1;33mWykryto istniejący projekt z katalogiem amu/ (%s).\033[0m\n" "$TARGET_DIR"
    printf "Twoje pliki src/, tests/, data/, *.gpr i alire.toml pozostaną NIETKNIĘTE.\n"
    if [[ -f "$_mig_py" ]]; then
        printf "  [1] Przejdź do bezpiecznej aktualizacji/migracji (zalecane)\n"
        printf "  [2] Kontynuuj w trybie integracji (amu-install)\n"
        printf "  [0] Anuluj\n"
        printf "\033[1;36mWybór [1]: \033[0m"
        if ! read -r _ea; then printf "\nPrzerwano (Ctrl+D).\n"; exit 130; fi
        case "${_ea:-1}" in
            1) exec python3 -B "$_mig_py" --project-dir "$TARGET_DIR" --src-root "$AMU_ROOT" ;;
            0|q|Q) printf "Anulowano.\n"; exit 0 ;;
            2) : ;;
            *) printf "Nieznany wybór — kontynuuję bezpiecznie.\n" ;;
        esac
    fi
fi

ask_yn() {
    local prompt="$1" def="$2" ans=""
    while true; do
        printf "%b" "$prompt"
        if ! read -r ans; then
            [[ -t 0 ]] && { printf "\nPrzerwano / Aborted (Ctrl+D).\n"; exit 130; }
            [[ "$def" == "y" ]] && return 0 || return 1
        fi
        case "$ans" in
            "") [[ "$def" == "y" ]] && return 0 || return 1 ;;
            t|T|tak|Tak|y|Y|yes|Yes) return 0 ;;
            n|N|nie|Nie|no|No) return 1 ;;
            *) printf "\033[33m  Wpisz t/tak/y/yes lub n/nie/no / Enter y or n.\033[0m\n" ;;
        esac
    done
}

VERSION_VAL="$(cat "$AMU_ROOT/VERSION" 2>/dev/null || echo "3.9.1")"

AMU_STAGE="init"
exec 3>&1
quiet_say() { if [[ "${AMU_QUIET:-0}" == "1" ]]; then printf "%b\n" "$1" >&3; fi; }
on_install_exit() {
    local rc=$?
    exec 1>&3 2>&3 || true
    if [[ -n "${LOG_FILE:-}" && -f "${LOG_FILE:-}" ]] && command -v python3 >/dev/null 2>&1; then
        python3 - "$LOG_FILE" <<'PYCLEAN' 2>/dev/null || true
import re, sys
from pathlib import Path
p = Path(sys.argv[1])
txt = p.read_text(encoding="utf-8", errors="replace")
p.write_text(re.sub(r"\x1b\[[0-9;]*m", "", txt), encoding="utf-8")
PYCLEAN
    fi
    if [[ -n "${TARGET_DIR:-}" && -d "${TARGET_DIR:-}" && "${AMU_STAGE:-}" != "done" && "${AMU_STAGE:-}" != "init" ]]; then
        local rep_dir="$TARGET_DIR/dump-txt/reports"
        mkdir -p "$rep_dir" 2>/dev/null || true
        printf '[%s] EXIT stage=%s rc=%s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$AMU_STAGE" "$rc" >> "$rep_dir/install.log" 2>/dev/null || true
        {
            echo ""
            echo "--- POZOSTAŁE KROKI / REMAINING STEPS ---"
            [[ "$AMU_STAGE" == "engine" ]] && echo "  [ ] make setup-project"
            [[ "$AMU_STAGE" == "engine" || "$AMU_STAGE" == "project" ]] && echo "  [ ] make ide-setup"
            [[ "$AMU_STAGE" == "engine" || "$AMU_STAGE" == "project" || "$AMU_STAGE" == "ide" ]] && echo "  [ ] make git-init"
            echo "  [ ] make gh-repo"
        } >> "$rep_dir/post-install.txt" 2>/dev/null || true
        if [[ "$AMU_STAGE" != "aborted_quiet" ]]; then
            printf "\n\033[33mRaporty zapisano w:\033[0m %s/dump-txt/reports/ (install.log, post-install.txt)\n" "$TARGET_DIR"
        fi
    fi
}
trap on_install_exit EXIT INT TERM

AMU_ROLE_LBL="AMU Engine"
[[ -f "$AMU_ROOT/.amu-repo" ]] && AMU_ROLE_LBL="AMU Builder"
if command -v python3 >/dev/null 2>&1; then
    python3 - "$AMU_ROLE_LBL" "$VERSION_VAL" <<'PYBOX'
import sys
role, ver = sys.argv[1], sys.argv[2]
def row(s: str) -> str:
    pad = max(0, 78 - len(s))
    l = pad // 2
    return f"║{' ' * l}{s}{' ' * (pad - l)}║"
print("\033[1;36m╔" + "═" * 78 + "╗")
print(row(f"Ada Makefile Utils Framework ({role})  v{ver}"))
print(row("Uniwersalny instalator / Universal Framework Installer"))
print("╚" + "═" * 78 + "╝\033[0m\n")
PYBOX
else
    printf "\033[1;36m================================================================================\n"
    printf "  Ada Makefile Utils Framework (%s)  v%s\n" "$AMU_ROLE_LBL" "$VERSION_VAL"
    printf "================================================================================\033[0m\n\n"
fi

if [[ -z "${AMU_QUIET:-}" && -z "${LANG_CHOICE:-}" && "${AMU_NONINTERACTIVE:-0}" != "1" && -t 0 && -t 1 ]]; then
    while true; do
        printf "\033[1;36mTryb instalacji / Install mode:\033[0m\n"
        printf "  \033[32m[1]\033[0m Pełny (interaktywny + testy)   \033[90m[domyślny / default]\033[0m\n"
        printf "  \033[32m[2]\033[0m Cichy (pytania na starcie -> raporty w dump-txt/reports/)\n"
        printf "\033[1;36mWybór / Choice [1]: \033[0m"
        if ! read -r _mode_ans; then [[ -t 0 ]] && { printf "\nPrzerwano / Aborted (Ctrl+D).\n"; exit 130; } || { _mode_ans="1"; break; }; fi
        case "$_mode_ans" in
            ""|1|full|pelny|pełny) AMU_QUIET=0; break ;;
            2|q|quiet|cichy) AMU_QUIET=1; break ;;
            *) printf "\033[33mNieprawidłowy wybór '%s'. Wybierz 1 lub 2.\033[0m\n\n" "$_mode_ans" ;;
        esac
    done
    printf "\n"
fi
AMU_QUIET="${AMU_QUIET:-0}"
SELECTED_LANG="${LANG_CHOICE:-}"
if [[ -z "$SELECTED_LANG" ]]; then
    while true; do
        printf "\033[1;36mWybierz wersję językową frameworka / Select framework language:\033[0m\n"
        printf "  \033[32m[1]\033[0m Polski (Polish)   \033[90m[domyślny / default]\033[0m\n"
        printf "  \033[32m[2]\033[0m English (Angielski)\n"
        printf "  \033[90m--------------------------------------------------\033[0m\n"
        printf "  \033[90m[0]\033[0m Przerwij instalację / Abort installation\n"
        printf "\033[1;36mTwój wybór / Your choice [1]: \033[0m"
        if ! read -r ans; then [[ -t 0 ]] && { printf "\nPrzerwano / Aborted (Ctrl+D).\n"; exit 130; } || ans=""; fi
        case "$ans" in
            0|q|Q|exit|abort|anuluj)
                printf "\nInstalacja została przerwana przez użytkownika / Installation aborted.\n"
                exit 0
                ;;
            2|en|EN)
                SELECTED_LANG="en"
                break
                ;;
            ""|1|pl|PL)
                SELECTED_LANG="pl"
                break
                ;;
            *)
                printf "\033[33mNieprawidłowy wybór '%s'. Wybierz 1, 2 lub 0.\033[0m\n\n" "$ans"
                ;;
        esac
    done
fi


if command -v python3 >/dev/null 2>&1; then
    PY_VER="$(python3 -c 'import sys; print(f"{sys.version_info.major}.{sys.version_info.minor}.{sys.version_info.micro}")')"
    PY_OK="$(python3 -c 'import sys; print(1 if sys.version_info >= (3, 10) else 0)')"
    if [[ "$PY_OK" != "1" ]]; then
        printf "\033[33mUWAGA: Wykryto starszego Pythona (%s). Zalecany Python >= 3.10.\033[0m\n" "$PY_VER"
    fi
fi

IDE_PY="$AMU_ROOT/amu-builder/amu-ide.py"
[[ -f "$IDE_PY" ]] || IDE_PY="$SCRIPT_DIR/amu-ide.py"
[[ -f "$IDE_PY" ]] || IDE_PY="$CACHE_DIR/amu-builder/amu-ide.py"
if [[ -f "$IDE_PY" ]] && command -v python3 >/dev/null 2>&1; then
    if [[ "${AMU_SKIP_IDE_PROMPT:-0}" != "1" ]]; then
        set +e
        python3 -B "$IDE_PY" --project-dir "$TARGET_DIR" --mode install --lang "$SELECTED_LANG" --quiet-report
        IDE_RC=$?
        set -e
        [[ "$IDE_RC" -eq 130 ]] && { AMU_STAGE="aborted_quiet"; exit 0; }
    elif [[ -n "${AMU_IDE:-}" ]]; then
        python3 -B "$IDE_PY" --project-dir "$TARGET_DIR" --mode install --lang "$SELECTED_LANG" --ide "$AMU_IDE" --non-interactive --quiet-report >/dev/null 2>&1 || true
    fi
fi

IDE_SUMMARY="uniwersalne / universal"
if [[ -f "$HOME/.amu/ide-config.toml" ]]; then
    RAW_IDE="$(grep '^profiles' "$HOME/.amu/ide-config.toml" | cut -d'"' -f2 || true)"
    [[ -n "$RAW_IDE" ]] && IDE_SUMMARY="$RAW_IDE"
fi
LOG_FILE="$TARGET_DIR/dump-txt/reports/install.log"
mkdir -p "$(dirname "$LOG_FILE")"
amu_log() { printf '[%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$1" >> "$LOG_FILE"; }
IS_IN_PLACE=0
if [[ "$TARGET_DIR" == "$AMU_ROOT" ]] || [[ -f "$TARGET_DIR/.amu-repo" ]]; then
    IS_IN_PLACE=1
fi
AMU_STAGE="engine"
amu_log "START install v$VERSION_VAL lang=$SELECTED_LANG ide=$IDE_SUMMARY quiet=$AMU_QUIET target=$TARGET_DIR"
QUIET_MAKE_PROJ=""
if [[ "$AMU_QUIET" == "1" ]]; then
    if [[ "$IS_IN_PLACE" -eq 1 ]]; then
        if [[ -n "$AMU_CREATE_PROJECT" ]]; then
            [[ "$AMU_CREATE_PROJECT" == "1" ]] && QUIET_MAKE_PROJ="t" || QUIET_MAKE_PROJ="n"
        elif [[ -t 0 && -t 1 && "${AMU_NONINTERACTIVE:-0}" != "1" ]]; then
            if ask_yn "\033[1;35mUtworzyć nowy szkielet projektu Ada w $TARGET_DIR? [T/n]: \033[0m" y; then QUIET_MAKE_PROJ="t"; else QUIET_MAKE_PROJ="n"; fi
            if [[ "$QUIET_MAKE_PROJ" == "t" && -z "${PROFILE:-}" ]]; then
                _def_n="$(basename "$TARGET_DIR" | tr "A-Z" "a-z" | sed "s/[^a-z0-9_]/_/g")"
                printf "  Nazwa projektu [%s]: " "$_def_n"; if ! read -r _qn; then [[ -t 0 ]] && { printf "\nPrzerwano (Ctrl+D).\n"; exit 130; } || { _qn=""; }; fi
                export NAME="${_qn:-$_def_n}"
                while true; do
                    printf "  Profil [1=cli, 2=tui, 3=gui, 4=spark, 5=library] [1]: "; if ! read -r _qprof; then [[ -t 0 ]] && { printf "\nPrzerwano (Ctrl+D).\n"; exit 130; } || { _qprof=""; }; fi
                    case "$_qprof" in ""|1|cli) export PROFILE="cli"; break;; 2|tui) export PROFILE="tui"; break;; 3|gui) export PROFILE="gui"; break;; 4|spark) export PROFILE="spark"; break;; 5|lib|library) export PROFILE="library"; break;; *) printf "\033[33m  Wybierz 1-5.\033[0m\n";; esac
                done
                if [[ "$PROFILE" == "tui" ]]; then
                    while true; do
                        printf "  Silnik TUI [flyology_tui/ncursesada/ansiada/none] [flyology_tui]: "; if ! read -r _qe; then [[ -t 0 ]] && { printf "\nPrzerwano (Ctrl+D).\n"; exit 130; } || { _qe=""; }; fi
                        case "${_qe:-flyology_tui}" in flyology_tui|ncursesada|ansiada|none) export TUI_ENGINE="${_qe:-flyology_tui}"; break;; *) printf "\033[33m  Nieznany silnik TUI.\033[0m\n";; esac
                    done
                    if [[ "$TUI_ENGINE" != "none" ]]; then
                        if ask_yn "  Dodać Termicap? [t/N]: " n; then export TERMICAP="1"; else export TERMICAP="0"; fi
                    fi
                elif [[ "$PROFILE" == "gui" ]]; then
                    while true; do
                        printf "  Silnik GUI [ada_gui/gnoga/sdlada/asfml/aicwl/gwindows/none] [ada_gui]: "; if ! read -r _qg; then [[ -t 0 ]] && { printf "\nPrzerwano (Ctrl+D).\n"; exit 130; } || { _qg=""; }; fi
                        case "${_qg:-ada_gui}" in ada_gui|gnoga|sdlada|asfml|aicwl|gwindows|none) export GUI_ENGINE="${_qg:-ada_gui}"; break;; *) printf "\033[33m  Nieznany silnik GUI.\033[0m\n";; esac
                    done
                fi
                export AUTO="1"
            fi
        else
            QUIET_MAKE_PROJ="t"
        fi
    fi
    export NO_COLOR=1
    quiet_say "\033[1;34m[1/3]\033[0m Instalacja AMU Engine -> $TARGET_DIR/amu/ ..."
    exec >> "$LOG_FILE" 2>&1
fi

SOURCE_LANG_DIR="$AMU_ROOT/amu-engine/$SELECTED_LANG"
[[ -d "$SOURCE_LANG_DIR" ]] || SOURCE_LANG_DIR="$AMU_ROOT/$SELECTED_LANG"
[[ -d "$SOURCE_LANG_DIR" ]] || SOURCE_LANG_DIR="$CACHE_DIR/amu-engine/$SELECTED_LANG"
[[ -d "$SOURCE_LANG_DIR" ]] || SOURCE_LANG_DIR="$CACHE_DIR/$SELECTED_LANG"

if [[ ! -d "$SOURCE_LANG_DIR" ]]; then
    printf "\033[1;31mBŁĄD: Brak źródeł dla języka '%s'.\033[0m\n" "$SELECTED_LANG" >&2
    exit 1
fi

IS_IN_PLACE=0
if [[ "$TARGET_DIR" == "$AMU_ROOT" ]] || [[ -f "$TARGET_DIR/.amu-repo" ]]; then
    IS_IN_PLACE=1
fi

if [[ "$IS_IN_PLACE" -eq 1 && -d "$TARGET_DIR/.git" && "${AMU_ALLOW_IN_PLACE_GIT:-0}" != "1" ]]; then
    printf "\n\033[1;31mBŁĄD BEZPIECZEŃSTWA: Uruchomiono instalator in-place w źródłowym repozytorium Git AMU!\033[0m\n" >&2
    printf "Najpierw sklonuj framework do nowego katalogu projektu: \033[1;33mmake amu-clone\033[0m\n\n" >&2
    exit 1
fi

#  -----------------------------------------------------------------------------
#  Prezentacja planu instalacji (Etap przedstartowy)
#  -----------------------------------------------------------------------------
printf "\n\033[1;36m======================================================================\033[0m\n"
if [[ "$SELECTED_LANG" == "pl" ]]; then
    printf "\033[1;36m  INSTALACJA FRAMEWORKA AMU (v%s)\033[0m\n" "$VERSION_VAL"
    printf "\033[1;36m======================================================================\033[0m\n"
    printf "  \033[90mKatalog docelowy :\033[0m \033[1;37m%s\033[0m\n" "$TARGET_DIR"
    printf "  \033[90mWersja językowa  :\033[0m \033[32mPolski (pl)\033[0m\n"
    if [[ "$IS_IN_PLACE" -eq 1 ]]; then
        printf "  \033[90mWybrane IDE      :\033[0m \033[36m%s\033[0m\n" "$IDE_SUMMARY"
        printf "  \033[90mTryb instalacji  :\033[0m Instalacja narzędzi AMU Engine w sklonowanym katalogu\n\n"
        else
        printf "  \033[90mTryb instalacji  :\033[0m Integracja AMU z istniejącym projektem\n"
        printf "  \033[90mZakres kroków    :\033[0m cache ~/.amu -> moduły amu/ -> SHA-256 -> Makefile -> weryfikacja\n"
    fi
    printf "\033[90m----------------------------------------------------------------------\033[0m\n"
else
    printf "\033[1;36m  AMU FRAMEWORK INSTALLATION (v%s)\033[0m\n" "$VERSION_VAL"
    printf "\033[1;36m======================================================================\033[0m\n"
    printf "  \033[90mTarget directory :\033[0m \033[1;37m%s\033[0m\n" "$TARGET_DIR"
    printf "  \033[90mLanguage version :\033[0m \033[32mEnglish (en)\033[0m\n"
    if [[ "$IS_IN_PLACE" -eq 1 ]]; then
        printf "  \033[90mMode             :\033[0m Installing AMU tooling in cloned directory\n"
        else
        printf "  \033[90mMode             :\033[0m Attaching AMU tooling to an existing directory\n"
        printf "  \033[90mPlanned steps    :\033[0m ~/.amu cache -> amu/ modules -> SHA-256 -> Makefile -> summary\n"
    fi
    printf "\033[90m----------------------------------------------------------------------\033[0m\n"
fi

if [[ "$IS_IN_PLACE" -eq 0 && "$AMU_QUIET" != "1" ]]; then
    _cp_q="\033[1;35mConfirm installation plan for existing project? \033[1;32m[Y/n]: \033[0m"
    [[ "$SELECTED_LANG" == "pl" ]] && _cp_q="\033[1;35mCzy zatwierdzasz plan instalacji w istniejącym projekcie? \033[1;32m[T/n]: \033[0m"
    if ! ask_yn "$_cp_q" y; then
        printf "\n\033[33mInstalacja przerwana / Installation aborted.\033[0m\n"
        exit 0
    fi
fi

#  -----------------------------------------------------------------------------
#  [1/4] Cache lokalny ~/.amu
#  -----------------------------------------------------------------------------
printf "\n\033[1;34m[1/4]\033[0m "
if [[ "$SELECTED_LANG" == "pl" ]]; then
    printf "\033[1;34mAktualizacja lokalnego cache szablonów (%s)...\033[0m\n" "$CACHE_DIR"
else
    printf "\033[1;34mUpdating local template cache (%s)...\033[0m\n" "$CACHE_DIR"
fi

if [[ -d "$CACHE_DIR/pl" && ! -d "$CACHE_DIR/amu-engine" ]]; then
    mkdir -p "$CACHE_DIR/backup-v2"
    for old_it in pl en scripts Makefile VERSION; do
        [[ -e "$CACHE_DIR/$old_it" ]] && mv "$CACHE_DIR/$old_it" "$CACHE_DIR/backup-v2/"
    done
    printf "      • Przeniesiono stary cache v2.x do %s/backup-v2 \033[33m[MIGRACJA]\033[0m\n" "$CACHE_DIR"
fi
mkdir -p "$CACHE_DIR/amu-engine" "$CACHE_DIR/amu-builder"
if [[ -d "$AMU_ROOT/amu-engine/pl" || -d "$AMU_ROOT/amu-engine/en" ]]; then
    cp -Rf "$AMU_ROOT/amu-engine/"* "$CACHE_DIR/amu-engine/" 2>/dev/null || true
    [[ -d "$AMU_ROOT/amu-builder" ]] && cp -Rf "$AMU_ROOT/amu-builder/"* "$CACHE_DIR/amu-builder/" 2>/dev/null || true
    cp -f "$AMU_ROOT/Makefile" "$CACHE_DIR/Makefile" 2>/dev/null || true
    cp -f "$AMU_ROOT/VERSION" "$CACHE_DIR/VERSION" 2>/dev/null || true
    CACHE_COUNT="$(find "$CACHE_DIR/amu-engine" -type f 2>/dev/null | wc -l | tr -d ' ')"
    if [[ "$SELECTED_LANG" == "pl" ]]; then
        printf "      • Zapisano kopię szablonów i narzędzi (pl/ + en/: %s plików) \033[1;32m[OK]\033[0m\n" "$CACHE_COUNT"
    else
        printf "      • Cached templates and tooling (pl/ + en/: %s files) \033[1;32m[OK]\033[0m\n" "$CACHE_COUNT"
    fi
else
    if [[ "$SELECTED_LANG" == "pl" ]]; then
        printf "      • Użyto istniejącego cache w %s \033[1;32m[OK]\033[0m\n" "$CACHE_DIR"
    else
        printf "      • Reusing existing cache in %s \033[1;32m[OK]\033[0m\n" "$CACHE_DIR"
    fi
fi

#  -----------------------------------------------------------------------------
#  [2/4] Kopiowanie modułów AMU do amu/
#  -----------------------------------------------------------------------------
printf "\n\033[1;34m[2/4]\033[0m "
if [[ "$SELECTED_LANG" == "pl" ]]; then
    printf "\033[1;34mInstalacja modułów narzędziowych AMU (%s) do %s/amu/...\033[0m\n" "$SELECTED_LANG" "$TARGET_DIR"
else
    printf "\033[1;34mInstalling AMU tooling modules (%s) into %s/amu/...\033[0m\n" "$SELECTED_LANG" "$TARGET_DIR"
fi

mkdir -p "$TARGET_DIR/amu/tools" "$TARGET_DIR/amu/hooks" "$TARGET_DIR/amu/scripts" "$TARGET_DIR/amu/misc"

SRC_ENG_DIR="$SOURCE_LANG_DIR/engine"
[[ -d "$SRC_ENG_DIR" ]] || SRC_ENG_DIR="$SOURCE_LANG_DIR/amu"
cp -f "$SRC_ENG_DIR/VERSION" "$TARGET_DIR/amu/VERSION"
cp -f "$SRC_ENG_DIR/tools/"*.mk "$TARGET_DIR/amu/tools/"
cp -f "$SRC_ENG_DIR/hooks/"* "$TARGET_DIR/amu/hooks/"
if [[ "$SRC_ENG_DIR/scripts" != "$TARGET_DIR/amu/scripts" ]]; then
    cp -f "$SRC_ENG_DIR/scripts/"* "$TARGET_DIR/amu/scripts/" 2>/dev/null || true
fi
cp -f "$SRC_ENG_DIR/misc/"* "$TARGET_DIR/amu/misc/" 2>/dev/null || true
if [[ -d "$AMU_ROOT/docs" ]]; then
    for _df in "$AMU_ROOT/docs/"*; do
        [[ -f "$_df" ]] && cp -f "$_df" "$TARGET_DIR/amu/misc/" 2>/dev/null || true
    done
    [[ -d "$AMU_ROOT/docs/$SELECTED_LANG" ]] && cp -f "$AMU_ROOT/docs/$SELECTED_LANG/"* "$TARGET_DIR/amu/misc/" 2>/dev/null || true
fi
[[ -d "$SOURCE_LANG_DIR/ide" ]] && { mkdir -p "$TARGET_DIR/amu/ide"; cp -Rf "$SOURCE_LANG_DIR/ide/"* "$TARGET_DIR/amu/ide/"; }

if [[ "$SCRIPT_DIR" != "$TARGET_DIR/amu/scripts" ]]; then
    for f in amu-install.sh amu-update.sh amu-reinstall.sh amu-clone.sh \
             amu-status.sh amu-check-update.py amu-config-update.py \
             amu-workhelp.sh amu-engine-test.py amu-info.py amu-doctor.sh amu-ide.py amu-attach.py; do
        if [[ ! -f "$TARGET_DIR/amu/scripts/$f" && -f "$SCRIPT_DIR/$f" ]]; then
            cp -f "$SCRIPT_DIR/$f" "$TARGET_DIR/amu/scripts/" 2>/dev/null || true
        fi
    done
fi

chmod +x "$TARGET_DIR/amu/hooks/"* 2>/dev/null || true
chmod +x "$TARGET_DIR/amu/scripts/"*.sh 2>/dev/null || true

CNT_TOOLS="$(find "$TARGET_DIR/amu/tools" -type f 2>/dev/null | wc -l | tr -d ' ')"
CNT_HOOKS="$(find "$TARGET_DIR/amu/hooks" -type f 2>/dev/null | wc -l | tr -d ' ')"
CNT_SCRIPTS="$(find "$TARGET_DIR/amu/scripts" -type f 2>/dev/null | wc -l | tr -d ' ')"
CNT_MISC="$(find "$TARGET_DIR/amu/misc" -type f 2>/dev/null | wc -l | tr -d ' ')"

if [[ "$SELECTED_LANG" == "pl" ]]; then
    printf "      • \033[36m[tools/]\033[0m   moduły Makefile 00..10 (%s plików) \033[1;32m[OK]\033[0m\n" "$CNT_TOOLS"
    printf "      • \033[36m[hooks/]\033[0m   hooki Git commit-msg, pre-push (%s pliki) \033[1;32m[OK]\033[0m\n" "$CNT_HOOKS"
    printf "      • \033[36m[scripts/]\033[0m skrypty silnika i statystyk (%s plików) \033[1;32m[OK]\033[0m\n" "$CNT_SCRIPTS"
    printf "      • \033[36m[misc/]\033[0m    instrukcje i konwencje (%s pliki) \033[1;32m[OK]\033[0m\n" "$CNT_MISC"
else
    printf "      • \033[36m[tools/]\033[0m   Makefile modules 00..10 (%s files) \033[1;32m[OK]\033[0m\n" "$CNT_TOOLS"
    printf "      • \033[36m[hooks/]\033[0m   Git hooks commit-msg, pre-push (%s files) \033[1;32m[OK]\033[0m\n" "$CNT_HOOKS"
    printf "      • \033[36m[scripts/]\033[0m engine and stats scripts (%s files) \033[1;32m[OK]\033[0m\n" "$CNT_SCRIPTS"
    printf "      • \033[36m[misc/]\033[0m    guides and commit conventions (%s files) \033[1;32m[OK]\033[0m\n" "$CNT_MISC"
fi

#  -----------------------------------------------------------------------------
#  [3/4] Metadane i sumy kontrolne SHA-256
#  -----------------------------------------------------------------------------
printf "\n\033[1;34m[3/4]\033[0m "
if [[ "$SELECTED_LANG" == "pl" ]]; then
    printf "\033[1;34mZapis metadanych (.amu-meta) i generowanie sum SHA-256...\033[0m\n"
else
    printf "\033[1;34mWriting metadata (.amu-meta) and generating SHA-256 checksums...\033[0m\n"
fi

VERSION_VAL="$(cat "$TARGET_DIR/amu/VERSION" 2>/dev/null || echo "3.9.1")"
cat <<META >| "$TARGET_DIR/amu/.amu-meta"
LANG=$SELECTED_LANG
VERSION=$VERSION_VAL
UPSTREAM=https://github.com/PyCoder-Gabryl/ada-makefile-utils.git
INSTALLED_DATE=$(date +%Y-%m-%d)
META

mkdir -p "$TARGET_DIR/amu/config-amu"
if [[ ! -f "$TARGET_DIR/amu/config-amu/amu-config.toml" ]]; then
    cat <<CFG >| "$TARGET_DIR/amu/config-amu/amu-config.toml"
# =============================================================================
# Konfiguracja automatycznych aktualizacji frameworka AMU
# =============================================================================
version = "$VERSION_VAL"
auto_check = true
check_system_updates = false
check_vendor_updates = true
check_interval_days = 7
last_check_date = "$(date +%Y-%m-%d)"
clock_warned_date = ""
upstream_url = "https://github.com/PyCoder-Gabryl/ada-makefile-utils.git"
raw_base_url = "https://raw.githubusercontent.com/PyCoder-Gabryl/ada-makefile-utils/main"
CFG
else
    python3 - "$TARGET_DIR/amu/config-amu/amu-config.toml" "$VERSION_VAL" <<'PY' || true
import sys
from pathlib import Path
p = Path(sys.argv[1])
ver = sys.argv[2]
lines = [
    (f'version = "{ver}"' if l.startswith("version = ") else l)
    for l in p.read_text(encoding="utf-8").splitlines()
]
p.write_text("\n".join(lines) + "\n", encoding="utf-8")
PY
fi

python3 - "$TARGET_DIR/amu" "$TARGET_DIR/Makefile" <<'PY' || true
import sys
from pathlib import Path
amu_dir = Path(sys.argv[1])
mk_file = Path(sys.argv[2])
src_tag = "(AMU " + "Builder)"
dst_tag = "(AMU " + "Engine)"
def conv(fp: Path, is_root: bool = False) -> None:
    if not fp.is_file():
        return
    try:
        txt = fp.read_text(encoding="utf-8")
    except Exception:
        return
    nt = txt.replace(src_tag, dst_tag)
    if not is_root:
        nt = nt.replace("PATH:             amu-engine/pl/engine/", "PATH:             amu/")
        nt = nt.replace("PATH:             amu-engine/en/engine/", "PATH:             amu/")
        nt = nt.replace("PATH:             amu-builder/", "PATH:             amu/scripts/")
    if nt != txt:
        fp.write_text(nt, encoding="utf-8")
for item in amu_dir.rglob("*"):
    if item.is_file() and item.suffix in (".mk", ".sh", ".py", ".githook", ".md", ""):
        conv(item)
if mk_file.is_file() and not (mk_file.parent / '.amu-repo').is_file():
    conv(mk_file, is_root=True)
PY

(
    cd "$TARGET_DIR/amu"
    if command -v shasum >/dev/null 2>&1; then
        find tools scripts hooks ide misc -type f | sort | xargs shasum -a 256 > .amu-checksums 2>/dev/null || true
    elif command -v sha256sum >/dev/null 2>&1; then
        find tools scripts hooks ide misc -type f | sort | xargs sha256sum > .amu-checksums 2>/dev/null || true
    fi
)
CHK_COUNT="$(wc -l < "$TARGET_DIR/amu/.amu-checksums" 2>/dev/null | tr -d ' ' || echo "0")"

if [[ "$SELECTED_LANG" == "pl" ]]; then
    printf "      • Zapisano amu/.amu-meta (LANG=%s, VERSION=%s) \033[1;32m[OK]\033[0m\n" "$SELECTED_LANG" "$VERSION_VAL"
    printf "      • Zapisano amu/config-amu/amu-config.toml (auto_check=true, co 7 dni) \033[1;32m[OK]\033[0m\n"
    printf "      • Wygenerowano sumy SHA-256 dla %s plików (.amu-checksums) \033[1;32m[OK]\033[0m\n" "$CHK_COUNT"
else
    printf "      • Saved amu/.amu-meta (LANG=%s, VERSION=%s) \033[1;32m[OK]\033[0m\n" "$SELECTED_LANG" "$VERSION_VAL"
    printf "      • Saved amu/config-amu/amu-config.toml (auto_check=true, every 7 days) \033[1;32m[OK]\033[0m\n"
    printf "      • Generated SHA-256 checksums for %s files (.amu-checksums) \033[1;32m[OK]\033[0m\n" "$CHK_COUNT"
fi

#  -----------------------------------------------------------------------------
#  [4/4] Makefile i porządkowanie plików źródłowych repo AMU
#  -----------------------------------------------------------------------------
printf "\n\033[1;34m[4/4]\033[0m "
if [[ "$SELECTED_LANG" == "pl" ]]; then
    printf "\033[1;34mKonfiguracja Makefile i przygotowanie katalogu roboczego...\033[0m\n"
else
    printf "\033[1;34mConfiguring Makefile and preparing workspace...\033[0m\n"
fi

MK_SRC="$AMU_ROOT/Makefile"; [[ -f "$MK_SRC" ]] || MK_SRC="$CACHE_DIR/Makefile"
if [[ ! -f "$TARGET_DIR/Makefile" && -f "$MK_SRC" ]]; then
    cp -f "$MK_SRC" "$TARGET_DIR/Makefile"
    if [[ "$SELECTED_LANG" == "pl" ]]; then
        printf "      • Skopiowano cienki plik Makefile \033[1;32m[OK]\033[0m\n"
    else
        printf "      • Copied thin Makefile \033[1;32m[OK]\033[0m\n"
    fi
else
    if [[ "$SELECTED_LANG" == "pl" ]]; then
        printf "      • Główny Makefile już istnieje — zachowano bez nadpisywania \033[33m[pominięto]\033[0m\n"
    else
        printf "      • Root Makefile already exists — kept intact \033[33m[skipped]\033[0m\n"
    fi
fi

if [[ "$IS_IN_PLACE" -eq 1 ]]; then
    rm -f "$TARGET_DIR/.amu-repo" "$TARGET_DIR/feat:" 2>/dev/null || true
    rm -rf "$TARGET_DIR/.git" "$TARGET_DIR/CHANGELOG" "$TARGET_DIR/tests-amu"
    rm -f "$TARGET_DIR/VERSION" "$TARGET_DIR/README.md" "$TARGET_DIR/ROADMAP.md" "$TARGET_DIR/ROADMAP_EN.md" "$TARGET_DIR/road.md" "$TARGET_DIR/README_EN.md" \
          "$TARGET_DIR/NOTICE" "$TARGET_DIR/LICENSE" "$TARGET_DIR/LICENSE_PL.md" "$TARGET_DIR/.editorconfig" "$TARGET_DIR/.gitignore" \
          "$TARGET_DIR/CONTRIBUTING.md" "$TARGET_DIR/.cz.toml" 2>/dev/null || true

    if [[ "$SELECTED_LANG" == "pl" ]]; then
        printf "      • Usunięto pliki źródłowego repozytorium AMU (.amu-repo, .git, CHANGELOG/, README*, LICENSE, VERSION) \033[1;32m[OK]\033[0m\n"
        printf "\n\033[1;32m======================================================================\033[0m\n"
        printf "\033[1;32m  Narzędzia AMU Engine (v%s, %s) zostały poprawnie zainstalowane!\033[0m\n" "$VERSION_VAL" "$SELECTED_LANG"
        printf "\033[1;32m======================================================================\033[0m\n"
    else
        printf "      • Removed AMU source repo files (.amu-repo, .git, CHANGELOG/, README*, LICENSE, VERSION) \033[1;32m[OK]\033[0m\n"
        printf "\n\033[1;32m======================================================================\033[0m\n"
        printf "\033[1;32m  AMU Engine tooling (v%s, %s) installed successfully!\033[0m\n" "$VERSION_VAL" "$SELECTED_LANG"
        printf "\033[1;32m======================================================================\033[0m\n"
    fi

    #  -------------------------------------------------------------------------
    #  [5/5] Inicjalizacja nowego projektu Ada (może zostać przerwana lub zrealizowana)
    #  -------------------------------------------------------------------------
    printf "\n\033[1;36m======================================================================\033[0m\n"
    if [[ -t 0 && -t 1 && "${AMU_SKIP_GLOBAL_PROMPT:-0}" != "1" && ! -x "$HOME/.local/bin/amu" ]]; then
        if ask_yn "\n\033[1;35mBrak globalnego polecenia 'amu' w ~/.local/bin — zainstalować teraz? \033[1;32m[t/N]: \033[0m" n; then
            (cd "$TARGET_DIR" && AMU_BANNER_SHOWN=1 make --no-print-directory amu-global-install) || true
        fi
    fi

    if [[ "$SELECTED_LANG" == "pl" ]]; then
        printf "\033[1;36m  OPCJONALNE UTWORZENIE SZKIELETU PROJEKTU ADA (alr init)\033[0m\n"
        printf "\033[1;36m======================================================================\033[0m\n"
        _mp_q="\033[1;35mCzy chcesz utworzyć szkielet nowego projektu Ada w tym katalogu? \033[1;32m[T/n]: \033[0m"
    else
        printf "\033[1;36m  OPTIONAL ADA PROJECT SCAFFOLDING (alr init)\033[0m\n"
        printf "\033[1;36m======================================================================\033[0m\n"
        _mp_q="\033[1;35mDo you want to scaffold a brand new Ada project in this directory? \033[1;32m[Y/n]: \033[0m"
    fi

    if [[ "$AMU_QUIET" == "1" ]]; then
        make_proj="${QUIET_MAKE_PROJ:-t}"
        quiet_say "      -> AMU Engine \033[32m[OK]\033[0m"
    else
        if ask_yn "$_mp_q" y; then make_proj="t"; else make_proj="n"; fi
    fi
    case "$make_proj" in
        n|N|nie|no)
            rm -rf "$TARGET_DIR/amu-engine" "$TARGET_DIR/amu-builder" "$TARGET_DIR/docs" "$TARGET_DIR/pl" "$TARGET_DIR/en" "$TARGET_DIR/scripts" 2>/dev/null || true
            if [[ "$SELECTED_LANG" == "pl" ]]; then
                printf "      • Etap [5/5] przerwany przez użytkownika — projekt Ada nie został utworzony \033[33m[pominięto]\033[0m\n"
                printf "      • Usunięto tymczasowe katalogi instalatora (amu-engine/, amu-builder/) \033[1;32m[OK]\033[0m\n"
                printf "      • Szablony projektowe zachowano w: %s/%s/ada-init\n\n" "$CACHE_DIR/amu-engine" "$SELECTED_LANG"
                printf "\033[1;33mGotowe:\033[0m Gdy zechcesz utworzyć projekt Ady później, uruchom: \033[1;32mmake --no-print-directory setup-project\033[0m\n"
                printf "Lista poleceń: \033[36mmake help\033[0m | Diagnostyka: \033[36mmake doctor\033[0m\n\n"
            else
                printf "      • Step [5/5] skipped by user — Ada project was not created \033[33m[skipped]\033[0m\n"
                printf "      • Removed temporary installer folders (amu-engine/, amu-builder/) \033[1;32m[OK]\033[0m\n"
                printf "      • Project templates remain cached in: %s/%s/ada-init\n\n" "$CACHE_DIR/amu-engine" "$SELECTED_LANG"
                printf "\033[1;33mReady:\033[0m To scaffold an Ada project later, run: \033[1;32mmake --no-print-directory setup-project\033[0m\n"
                printf "Commands: \033[36mmake help\033[0m | Diagnostics: \033[36mmake doctor\033[0m\n\n"
            fi
            if [[ "$AMU_QUIET" == "1" ]]; then
                quiet_say "\033[1;34m[2/3]\033[0m Projekt Ada: pominięty (utwórz później: make setup-project)"
                quiet_say "\033[1;32m[OK]\033[0m Log instalacji: $TARGET_DIR/dump-txt/reports/install.log"
            fi
            exit 0
            ;;
    esac

    quiet_say "\033[1;34m[2/3]\033[0m Generowanie projektu Ada (${PROFILE:-cli}) + IDE + Git ..."
    printf "\n"
    (cd "$TARGET_DIR" && AMU_STAGE="project"
    AMU_BANNER_SHOWN=1 make --no-print-directory setup-project && printf "\n\033[1;34m==> Konfiguracja środowiska IDE...\033[0m\n" && AMU_BANNER_SHOWN=1 make ide-setup AUTO=1 && AMU_STAGE="git"
    AMU_BANNER_SHOWN=1 make --no-print-directory git-init)

    rm -rf "$TARGET_DIR/amu-engine" "$TARGET_DIR/amu-builder" "$TARGET_DIR/docs" "$TARGET_DIR/pl" "$TARGET_DIR/en" "$TARGET_DIR/scripts" 2>/dev/null || true
    if [[ "$SELECTED_LANG" == "pl" ]]; then
        printf "      • Usunięto tymczasowe katalogi instalatora (amu-engine/, amu-builder/) \033[1;32m[OK]\033[0m\n"
    else
        printf "      • Removed temporary installer folders (amu-engine/, amu-builder/) \033[1;32m[OK]\033[0m\n"
    fi

    printf "\n\033[1;36m======================================================================\033[0m\n"
    if [[ "$SELECTED_LANG" == "pl" ]]; then
        printf "\033[1;36m  STATYSTYKI KODU I ZASOBÓW WYGENEROWANEGO PROJEKTU\033[0m\n"
    else
        printf "\033[1;36m  GENERATED PROJECT CODE & ASSETS STATISTICS\033[0m\n"
    fi
    printf "\033[1;36m======================================================================\033[0m\n"
    (cd "$TARGET_DIR" && AMU_BANNER_SHOWN=1 make --no-print-directory stats-short 2>/dev/null) || true

    printf "\n\033[90m----------------------------------------------------------------------\033[0m\n"
    if [[ "$SELECTED_LANG" == "pl" ]]; then
        printf "\033[1;36m  AUTOMATYCZNA WERYFIKACJA STARTOWA PROJEKTU\033[0m\n"
        printf "\033[90m----------------------------------------------------------------------\033[0m\n"
        _rv_q="\033[1;35mCzy chcesz przeprowadzić automatyczną weryfikację startową \033[90m(check + build + test-aunit + prove-l1)\033[1;35m? \033[1;32m[T/n]: \033[0m"
    else
        _rv_q="\033[1;35mDo you want to run initial verification \033[90m(check + build + test-aunit + prove-l1)\033[1;35m? \033[1;32m[Y/n]: \033[0m"
    fi
    if [[ "$AMU_QUIET" == "1" ]]; then
        [[ "${AMU_RUN_VERIFY:-0}" == "1" ]] && run_verify="t" || run_verify="n"
        quiet_say "\033[1;34m[3/3]\033[0m Testy post-inicjacyjne: pominięte (tryb cichy)"
    else
        if ask_yn "$_rv_q" y; then run_verify="t"; else run_verify="n"; fi
    fi
    case "$run_verify" in
        n|N|nie|no)
            if [[ "$SELECTED_LANG" == "pl" ]]; then
                printf "      • Weryfikacja startowa pominięta przez użytkownika \033[33m[pominięto]\033[0m\n"
            else
                printf "      • Initial verification skipped by user \033[33m[skipped]\033[0m\n"
            fi
            ;;
        *)
            printf "\n\033[1;34m==> Uruchamianie weryfikacji startowej projektu...\033[0m\n"
            VERIFY_RC=0
            set +e
            (cd "$TARGET_DIR" && make --no-print-directory check && make --no-print-directory build && make --no-print-directory test-aunit && (make --no-print-directory prove-l1 2>/dev/null || echo "SPARK prove-l1 pominięte.") && if grep -qE "^PROFILE=(tui|gui)$" "$TARGET_DIR/amu/.amu-meta" 2>/dev/null; then echo "[INFO] TUI/GUI: pominięto automatyczne make run (uruchom ręcznie)."; else make --no-print-directory run; fi) 2>&1 | python3 -c 'import re,sys; p=open(sys.argv[1],"a",encoding="utf-8"); r=re.compile(r"\x1b\[[0-9;]*m"); [ (sys.stdout.write(l), sys.stdout.flush(), p.write(r.sub("",l))) for l in sys.stdin ]; p.close()' "$LOG_FILE"
            VERIFY_RC=${PIPESTATUS[0]}
            set -e
            ;;
    esac

    mkdir -p "$TARGET_DIR/dump-txt/reports"
    cat <<INSTREP >| "$TARGET_DIR/dump-txt/reports/install-report.txt"
=== RAPORT INSTALACJI PROJEKTU ADA / AMU ===
Data operacji   : $(date '+%Y-%m-%d %H:%M:%S')
Katalog projektu: $TARGET_DIR
Wersja AMU      : v$VERSION_VAL ($SELECTED_LANG)
Typ projektu    : $(grep -qiE '^[[:space:]]*library[[:space:]]+project' "$TARGET_DIR"/*.gpr 2>/dev/null && echo "library" || echo "program")
INSTREP
    printf "\n\033[1;32m╔══════════════════════════════════════════════════════════════════════╗\n"
    if [[ "$SELECTED_LANG" == "pl" ]]; then
        if [[ "${VERIFY_RC:-0}" -ne 0 ]]; then
            printf "║  UWAGA: Projekt utworzony, ale weryfikacja zgłosiła błąd (zobacz log)║\n"
        else
            printf "║  SUKCES: Projekt Ada został pomyślnie utworzony i zainicjalizowany!  ║\n"
        fi
        printf "╚══════════════════════════════════════════════════════════════════════╝\033[0m\n"
        printf "  \033[90mLokalizacja     :\033[0m %s\n" "$TARGET_DIR"
        printf "  \033[90mWersja AMU      :\033[0m v%s (%s)\n" "$VERSION_VAL" "$SELECTED_LANG"
        printf "  \033[90mCodzienna praca :\033[0m \033[36mmake check -> make build -> make test-aunit -> make run\033[0m\n"
        printf "  \033[90mAktualizacje    :\033[0m \033[36mmake amu-status\033[0m | \033[36mmake amu-config-update\033[0m | \033[36mmake amu-workhelp\033[0m\n"
        printf "  \033[90mWybrane IDE     :\033[0m %s\n" "$IDE_SUMMARY"
        printf "  \033[90mRaport i log    :\033[0m \033[36mdump-txt/reports/post-install.txt\033[0m | \033[36mdump-txt/reports/install.log\033[0m\n"
        printf "  \033[90mRekonfiguracja  :\033[0m \033[36mamu config\033[0m | \033[36mmake ide-setup\033[0m | \033[36mmake amu-config-update\033[0m\n"
        printf "  \033[90mPrzewodnik      :\033[0m \033[36mmake wf\033[0m | \033[36mmake help\033[0m\n\n"
    else
        printf "║  SUCCESS: Ada project has been created and initialized!              ║\n"
        printf "╚══════════════════════════════════════════════════════════════════════╝\033[0m\n"
        printf "  \033[90mLocation        :\033[0m %s\n" "$TARGET_DIR"
        printf "  \033[90mAMU version     :\033[0m v%s (%s)\n" "$VERSION_VAL" "$SELECTED_LANG"
        printf "  \033[90mDaily workflow  :\033[0m \033[36mmake check -> make build -> make test-aunit -> make run\033[0m\n"
        printf "  \033[90mAMU updates     :\033[0m \033[36mmake amu-status\033[0m | \033[36mmake amu-config-update\033[0m | \033[36mmake amu-workhelp\033[0m\n"
        printf "  \033[90mIDE / Report    :\033[0m \033[36mmake ide-setup\033[0m | \033[36mdump-txt/reports/post-install.txt\033[0m\n"
        printf "  \033[90mGuide           :\033[0m \033[36mmake wf\033[0m | \033[36mmake help\033[0m\n\n"
    fi
    AMU_STAGE="done"
    amu_log "DONE Ada project created successfully"
    if command -v python3 >/dev/null 2>&1; then
        python3 - "$TARGET_DIR/dump-txt/reports/post-install.txt" "$SELECTED_LANG" <<'PYHW' || true
import platform, subprocess, sys
from pathlib import Path
rep_p, lang = Path(sys.argv[1]), sys.argv[2]
os_s, arch = platform.system(), platform.machine()
cpu = ram = gpu = "-"
try:
    if os_s == "Darwin":
        ver = subprocess.check_output(["sw_vers", "-productVersion"], text=True).strip()
        os_s = f"macOS {ver}"
        cpu = subprocess.check_output(["sysctl", "-n", "machdep.cpu.brand_string"], text=True).strip()
        mem_b = int(subprocess.check_output(["sysctl", "-n", "hw.memsize"], text=True).strip())
        ram = f"{mem_b // (1024**3)} GB"
        gpu = cpu if "Apple" in cpu else "macOS GPU"
    elif os_s == "Linux":
        for l in Path("/proc/meminfo").read_text().splitlines():
            if l.startswith("MemTotal:"):
                ram = f"{int(l.split()[1]) // (1024**2)} GB"; break
except Exception:
    pass
lbl = "Środowisko" if lang == "pl" else "Environment"
print(f"  \033[90m{lbl:<16}:\033[0m {os_s} ({arch}) | {cpu} | RAM: {ram} | GPU: {gpu}")
if rep_p.is_file():
    todos = [l.strip() for l in rep_p.read_text(encoding="utf-8", errors="replace").splitlines() if l.strip().startswith("[ ]")]
    if todos:
        hdr = "Wskazówki z post-install.txt:" if lang == "pl" else "Notes from post-install.txt:"
        print(f"\n  \033[33m{hdr}\033[0m")
        for td in todos[:5]:
            print(f"    {td}")
PYHW
    fi

    (cd "$TARGET_DIR" && AMU_BANNER_SHOWN=1 make --no-print-directory workflow 2>/dev/null) || true
    printf "\n"; (cd "$TARGET_DIR" && AMU_BANNER_SHOWN=1 make --no-print-directory workflow-test 2>/dev/null) || true
    if [[ "$AMU_QUIET" == "1" ]]; then
        {
            printf "\n\033[1;32m======================================================================\033[0m\n"
            printf "\033[1;32m  INSTALACJA ZAKOŃCZONA (tryb cichy)\033[0m\n"
            printf "\033[1;32m======================================================================\033[0m\n"
            printf "  Projekt : %s (%s)\n" "$TARGET_DIR" "${PROFILE:-cli}"
            printf "  Raporty : %s/dump-txt/reports/install.log\n" "$TARGET_DIR"
            printf "            %s/dump-txt/reports/post-install.txt\n" "$TARGET_DIR"
            printf "            %s/dump-txt/reports/install-report.txt\n" "$TARGET_DIR"
            printf "  Start   : cd %s && make check && make build\n\n" "$TARGET_DIR"
        } >&3
    fi
else
    #  -------------------------------------------------------------------------
    #  [5/5] Finalizacja wpięcia do istniejącego projektu
    #  -------------------------------------------------------------------------
    ATT_PY="$AMU_ROOT/amu-builder/amu-attach.py"
    [[ -f "$ATT_PY" ]] || ATT_PY="$SCRIPT_DIR/amu-attach.py"
    [[ -f "$ATT_PY" ]] || ATT_PY="$CACHE_DIR/amu-builder/amu-attach.py"
    if [[ -f "$ATT_PY" ]] && command -v python3 >/dev/null 2>&1; then
        ATT_ARGS=(--project-dir "$TARGET_DIR" --amu-root "$AMU_ROOT" --lang "$SELECTED_LANG")
        [[ "${AMU_NONINTERACTIVE:-0}" == "1" || "${AMU_QUIET:-0}" == "1" ]] && ATT_ARGS+=(--non-interactive)
        [[ -n "${AMU_ARCHIVE_MODE:-}" ]] && ATT_ARGS+=(--archive-mode "$AMU_ARCHIVE_MODE")
        [[ -n "${AMU_GITIGNORE_MODE:-}" ]] && ATT_ARGS+=(--gitignore-mode "$AMU_GITIGNORE_MODE")
        python3 -B "$ATT_PY" "${ATT_ARGS[@]}" || true
    fi
    printf "\n\033[1;34m[5/5]\033[0m "
    if [[ "$SELECTED_LANG" == "pl" ]]; then
        printf "\033[1;34mFinalizacja integracji AMU z istniejącym projektem...\033[0m\n"
        printf "      • Narzędzia AMU gotowe w %s/amu/ \033[1;32m[OK]\033[0m\n\n" "$TARGET_DIR"
        printf "\033[1;32m======================================================================\033[0m\n"
        printf "\033[1;32m  SUKCES: Moduły AMU (v%s, %s) zostały zintegrowane z projektem!\033[0m\n" "$VERSION_VAL" "$SELECTED_LANG"
        printf "\033[1;32m======================================================================\033[0m\n"
        printf "  Wskazówka: Wejdź do projektu i wykonaj \033[36mmake help\033[0m lub \033[36mmake doctor\033[0m.\n\n"
    else
        printf "\033[1;34mFinalizing AMU tooling integration in existing directory...\033[0m\n"
        printf "      • AMU tooling ready in %s/amu/ \033[1;32m[OK]\033[0m\n\n" "$TARGET_DIR"
        printf "\033[1;32m======================================================================\033[0m\n"
        printf "\033[1;32m  SUCCESS: AMU modules (v%s, %s) attached to project!\033[0m\n" "$VERSION_VAL" "$SELECTED_LANG"
        printf "\033[1;32m======================================================================\033[0m\n"
        printf "  Hint: Enter your project and run \033[36mmake help\033[0m or \033[36mmake doctor\033[0m.\n\n"
    fi
    AMU_STAGE="done"
    amu_log "DONE AMU attached to existing project"
fi
