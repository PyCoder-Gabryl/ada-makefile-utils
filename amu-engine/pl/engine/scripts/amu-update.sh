#!/usr/bin/env bash
#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Aktualizator modułów AMU z ochroną MAJOR i obsługą CHANGELOG.
#  -----------------------------------------------------------------------------
#  PATH:             amu-engine/pl/engine/scripts/amu-update.sh
#  CREATED:          2026-12-14
#  =============================================================================

set -euo pipefail

#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Bezpieczny aktualizator AMU z weryfikacją wersji,
#                    obsługą CHANGELOG, ochroną MAJOR i konfiguracją TOML.
#  =============================================================================

TARGET_DIR="${1:-$(pwd -P)}"
SRC_OVERRIDE="${2:-}"
FORCE_UPDATE="${AMU_FORCE_UPDATE:-${FORCE:-0}}"

if [[ ! -d "$TARGET_DIR/amu" ]]; then
    printf "\033[31mBŁĄD: W katalogu %s nie znaleziono podkatalogu amu/.\033[0m\n" "$TARGET_DIR" >&2
    exit 1
fi

META_FILE="$TARGET_DIR/amu/.amu-meta"
CURRENT_LANG="pl"
if [[ -f "$META_FILE" ]]; then
    CURRENT_LANG="$(grep '^LANG=' "$META_FILE" | cut -d= -f2 || echo "pl")"
fi

CHECK_SCRIPT="$TARGET_DIR/amu/scripts/amu-check-update.py"
if [[ -z "$SRC_OVERRIDE" && -f "$CHECK_SCRIPT" ]] && command -v python3 >/dev/null 2>&1; then
    CMP_RES="$(python3 "$CHECK_SCRIPT" --project-dir "$TARGET_DIR" --mode compare-only || echo "OFFLINE|unknown")"
    STATUS_TAG="$(printf '%s' "$CMP_RES" | cut -d'|' -f1)"
    LOC_VER="$(printf '%s' "$CMP_RES" | cut -d'|' -f2)"
    REM_VER="$(printf '%s' "$CMP_RES" | cut -d'|' -f3)"

    if [[ "$STATUS_TAG" == "OFFLINE" ]]; then
        printf "\033[33mUWAGA: Nie udało się połączyć z GitHubem (brak sieci lub timeout).\033[0m\n" >&2
        printf "Istniejące pliki narzędziowe w amu/ pozostały nietknięte.\n" >&2
        exit 1
    elif [[ "$STATUS_TAG" == "UP_TO_DATE" && "$FORCE_UPDATE" != "1" ]]; then
        printf "\033[32m==> AMU jest już w najnowszej wersji (v%s). Brak aktualizacji do pobrania.\033[0m\n" "$LOC_VER"
        exit 0
    elif [[ "$STATUS_TAG" == "MAJOR_JUMP" && "$FORCE_UPDATE" != "1" ]]; then
        printf "\033[1;31mUWAGA — WYDANIE GŁÓWNE (MAJOR): v%s -> v%s!\033[0m\n" "$LOC_VER" "$REM_VER"
        printf "Aktualizacja głównej wersji może wprowadzać zmiany niekompatybilne (wymagana migracja).\n"
        python3 "$CHECK_SCRIPT" --project-dir "$TARGET_DIR" --mode show-changelog --version "$REM_VER" || true
        printf "\033[1;36mAby wymusić migrację, wpisz MIGRUJ (lub uruchom: make amu-update FORCE=1): \033[0m"
        if ! read -r mig_ans; then [[ -t 0 ]] && { printf "\nPrzerwano (Ctrl+D).\n"; exit 130; } || mig_ans=""; fi
        if [[ "$mig_ans" != "MIGRUJ" ]]; then
            printf "Aktualizacja anulowana. Obecne pliki pozostały bez zmian.\n"
            exit 0
        fi
    elif [[ "$STATUS_TAG" == "UPDATE_OK" ]]; then
        printf "\033[36m==> Wykryto nową wersję AMU: v%s -> v%s\033[0m\n" "$LOC_VER" "$REM_VER"
        python3 "$CHECK_SCRIPT" --project-dir "$TARGET_DIR" --mode show-changelog --version "$REM_VER" || true
    fi
fi

printf "\033[36m==> Pobieranie i instalacja aktualizacji AMU (język: %s)...\033[0m\n" "$CURRENT_LANG"

TEMP_WORK_DIR="$(mktemp -d /tmp/amu-update-XXXXXX)"
cleanup() {
    rm -rf "$TEMP_WORK_DIR"
}
trap cleanup EXIT

if [[ -n "$SRC_OVERRIDE" && -d "$SRC_OVERRIDE" ]]; then
    cp -Rf "$SRC_OVERRIDE"/* "$TEMP_WORK_DIR/"
else
    if ! (GIT_TERMINAL_PROMPT=0 git clone --depth=1 git@github.com:PyCoder-Gabryl/ada-makefile-utils.git "$TEMP_WORK_DIR/repo" >/dev/null 2>&1 || \
       GIT_TERMINAL_PROMPT=0 git clone --depth=1 https://github.com/PyCoder-Gabryl/ada-makefile-utils.git "$TEMP_WORK_DIR/repo" >/dev/null 2>&1); then
        printf "\033[31mBŁĄD: Nie udało się pobrać aktualizacji z GitHuba. Sprawdź sieć.\033[0m\n" >&2
        exit 1
    fi
    cp -Rf "$TEMP_WORK_DIR/repo"/* "$TEMP_WORK_DIR/"
fi

SRC_LANG_DIR="$TEMP_WORK_DIR/amu-engine/$CURRENT_LANG"
SRC_ENG_DIR="$SRC_LANG_DIR/engine"
[[ -d "$SRC_ENG_DIR" ]] || SRC_ENG_DIR="$SRC_LANG_DIR/amu"
if [[ ! -d "$SRC_ENG_DIR" ]]; then
    printf "\033[31mBŁĄD: Brak katalogu amu-engine/%s/engine w pobranej wersji.\033[0m\n" "$CURRENT_LANG" >&2
    exit 1
fi

cp -Rf "$SRC_ENG_DIR/tools/"*.mk "$TARGET_DIR/amu/tools/"
cp -Rf "$SRC_ENG_DIR/hooks/"* "$TARGET_DIR/amu/hooks/"
cp -Rf "$SRC_ENG_DIR/scripts/"* "$TARGET_DIR/amu/scripts/" 2>/dev/null || true
cp -Rf "$SRC_ENG_DIR/misc/"* "$TARGET_DIR/amu/misc/" 2>/dev/null || true
if [[ -d "$TEMP_WORK_DIR/docs" ]]; then
    for _df in "$TEMP_WORK_DIR/docs/"*; do
        [[ -f "$_df" ]] && cp -f "$_df" "$TARGET_DIR/amu/misc/" 2>/dev/null || true
    done
    [[ -d "$TEMP_WORK_DIR/docs/$CURRENT_LANG" ]] && cp -f "$TEMP_WORK_DIR/docs/$CURRENT_LANG/"* "$TARGET_DIR/amu/misc/" 2>/dev/null || true
fi
cp -f "$SRC_ENG_DIR/VERSION" "$TARGET_DIR/amu/VERSION"
[[ -d "$SRC_LANG_DIR/ide" ]] && { mkdir -p "$TARGET_DIR/amu/ide"; cp -Rf "$SRC_LANG_DIR/ide/"* "$TARGET_DIR/amu/ide/"; }

for eng in amu-install.sh amu-update.sh amu-reinstall.sh amu-clone.sh \
           amu-status.sh amu-check-update.py amu-config-update.py \
           amu-workhelp.sh amu-engine-test.py amu-info.py amu-doctor.sh amu-ide.py amu-attach.py amu-setup.py amu-spark-summary.py amu-vendor.py amu-vendor-catalog.py amu-vendor-preflight.py amu-vendor-git.py amu-vendor-lock.py amu-vendor-backup.py; do
    B_SCRIPTS="$TEMP_WORK_DIR/amu-builder"
    [[ -d "$B_SCRIPTS" ]] || B_SCRIPTS="$TEMP_WORK_DIR/scripts"
    if [[ ! -f "$SRC_ENG_DIR/scripts/$eng" && -f "$B_SCRIPTS/$eng" ]]; then
        cp -f "$B_SCRIPTS/$eng" "$TARGET_DIR/amu/scripts/" 2>/dev/null || true
    fi
done

chmod +x "$TARGET_DIR/amu/hooks/"* 2>/dev/null || true
chmod +x "$TARGET_DIR/amu/scripts/"* 2>/dev/null || true

NEW_VER="$(cat "$TARGET_DIR/amu/VERSION")"
OLD_PROFILE="$(grep '^PROFILE=' "$META_FILE" 2>/dev/null | cut -d= -f2 || true)"
OLD_INSTALLED="$(grep '^INSTALLED_DATE=' "$META_FILE" 2>/dev/null | cut -d= -f2 || true)"
{
    printf 'LANG=%s\n' "$CURRENT_LANG"
    printf 'VERSION=%s\n' "$NEW_VER"
    [[ -n "$OLD_PROFILE" ]] && printf 'PROFILE=%s\n' "$OLD_PROFILE"
    [[ -n "$OLD_INSTALLED" ]] && printf 'INSTALLED_DATE=%s\n' "$OLD_INSTALLED"
    printf 'UPSTREAM=https://github.com/PyCoder-Gabryl/ada-makefile-utils.git\n'
    printf 'UPDATED_DATE=%s\n' "$(date +%Y-%m-%d)"
} >| "$TARGET_DIR/amu/.amu-meta"

mkdir -p "$TARGET_DIR/amu/config-amu"
CFG_FILE="$TARGET_DIR/amu/config-amu/amu-config.toml"
if [[ ! -f "$CFG_FILE" ]]; then
    cat <<CFG >| "$CFG_FILE"
# =============================================================================
# Konfiguracja automatycznych aktualizacji frameworka AMU
# =============================================================================
version = "$NEW_VER"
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
    python3 - "$CFG_FILE" "$NEW_VER" "$(date +%Y-%m-%d)" <<'PY' || true
import sys
from pathlib import Path
p = Path(sys.argv[1])
ver, today = sys.argv[2], sys.argv[3]
raw = p.read_text(encoding="utf-8").splitlines()
lines = []
for l in raw:
    if l.startswith("version = "):
        lines.append(f'version = "{ver}"')
    elif l.startswith("last_check_date = "):
        lines.append(f'last_check_date = "{today}"')
    else:
        lines.append(l)
joined = "\n".join(lines)
if "check_system_updates" not in joined:
    lines.append("check_system_updates = false")
if "check_vendor_updates" not in joined:
    lines.append("check_vendor_updates = true")
p.write_text("\n".join(lines) + "\n", encoding="utf-8")
PY
fi

python3 - "$TARGET_DIR/amu" <<'PY' || true
import sys
from pathlib import Path
amu_dir = Path(sys.argv[1])
src_tag = "(AMU " + "Builder)"
dst_tag = "(AMU " + "Engine)"
for item in amu_dir.rglob("*"):
    if item.is_file() and item.suffix in (".mk", ".sh", ".py", ".githook", ".md", ""):
        try:
            txt = item.read_text(encoding="utf-8")
        except Exception:
            continue
        nt = (
            txt.replace(src_tag, dst_tag)
            .replace("PATH:             amu-engine/pl/engine/scripts/", "PATH:             amu/scripts/")
            .replace("PATH:             amu-engine/en/engine/scripts/", "PATH:             amu/scripts/")
            .replace("PATH:             amu-builder/", "PATH:             amu/scripts/")
            .replace("PATH:             amu-engine/pl/engine/", "PATH:             amu/")
            .replace("PATH:             amu-engine/en/engine/", "PATH:             amu/")
        )
        if nt != txt:
            item.write_text(nt, encoding="utf-8")
PY

(
    cd "$TARGET_DIR/amu"
    if command -v shasum >/dev/null 2>&1; then
        find tools scripts hooks ide misc -type f | sort | xargs shasum -a 256 > .amu-checksums 2>/dev/null || true
    elif command -v sha256sum >/dev/null 2>&1; then
        find tools scripts hooks ide misc -type f | sort | xargs sha256sum > .amu-checksums 2>/dev/null || true
    fi
)


GLOB_BIN="${BIN_DIR:-$HOME/.local/bin}/amu"
DO_GLOB_UPD=0
if [[ -z "$SRC_OVERRIDE" && -x "$GLOB_BIN" && -d "$TEMP_WORK_DIR/amu-builder" && -t 0 && -t 1 && "${AMU_SKIP_GLOBAL_PROMPT:-0}" != "1" ]]; then
    printf "\n\033[1;36mWykryto globalne CLI amu (%s).\033[0m\n" "$GLOB_BIN"
    printf "Zaktualizować globalne ~/.local/bin/amu i cache ~/.amu/ do v%s?\n" "$NEW_VER"
    printf "Dlaczego: zapewnia, że globalne amu ma najnowszą wersję silnika i migratora.\n"
    while true; do
        printf "\033[1;35mZaktualizować globalne amu teraz? \033[1;32m[t/N]: \033[0m"
        if ! read -r _ug; then printf "\nPrzerwano (Ctrl+D).\n"; exit 130; fi
        case "$_ug" in
            t|T|tak|Tak|y|Y|yes|Yes) DO_GLOB_UPD=1; break ;;
            ""|n|N|nie|Nie|no|No) break ;;
            *) printf "\033[33m    Wpisz t/tak/y/yes lub n/nie/no.\033[0m\n" ;;
        esac
    done
fi
if [[ "$DO_GLOB_UPD" -eq 1 ]]; then
    mkdir -p "$HOME/.amu/amu-builder" "$HOME/.amu/amu-engine"
    cp -Rf "$TEMP_WORK_DIR/amu-engine/"* "$HOME/.amu/amu-engine/"
    cp -Rf "$TEMP_WORK_DIR/amu-builder/"* "$HOME/.amu/amu-builder/"
    cp -f "$TEMP_WORK_DIR/Makefile" "$TEMP_WORK_DIR/VERSION" "$HOME/.amu/" 2>/dev/null || true
    cp -f "$TEMP_WORK_DIR/amu-builder/amu.sh" "$GLOB_BIN"
    chmod +x "$GLOB_BIN" "$HOME/.amu/amu-builder/"*.sh "$HOME/.amu/amu-builder/"*.py 2>/dev/null || true
    printf "    • Global CLI 'amu' & ~/.amu/ -> v%s\n" "$NEW_VER"
elif [[ -t 0 && -t 1 && "${AMU_SKIP_GLOBAL_PROMPT:-0}" != "1" && -d "$TEMP_WORK_DIR/amu-builder" ]]; then
    while true; do
        printf "\033[1;35mZainstalować globalne polecenie 'amu' w ~/.local/bin? \033[1;32m[t/N]: \033[0m"
        if ! read -r ig; then printf "\nPrzerwano (Ctrl+D).\n"; exit 130; fi
        case "$ig" in
            t|T|tak|Tak|y|Y|yes) (cd "$TARGET_DIR" && AMU_BANNER_SHOWN=1 make --no-print-directory amu-global-install) || true; break ;;
            ""|n|N|nie|Nie|no|No) break ;;
            *) printf "\033[33m    Wpisz t/tak/y/yes lub n/nie/no.\033[0m\n" ;;
        esac
    done
fi

printf "\033[32m==> Sukces: Narzędzia AMU zostały pomyślnie zaktualizowane do wersji %s.\033[0m\n" "$NEW_VER"
printf "    • Zaktualizowano: amu/tools/, amu/hooks/, amu/scripts/, amu/misc/, amu-config.toml, SHA-256\n"
printf "    • Zachowano nietknięte: src/, tests/, data/, Makefile, *.gpr, alire.toml\n"
