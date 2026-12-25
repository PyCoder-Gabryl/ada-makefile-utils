#!/usr/bin/env bash
#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Safe AMU module updater with MAJOR protection and CHANGELOG view.
#  -----------------------------------------------------------------------------
#  PATH:             amu-engine/en/engine/scripts/amu-update.sh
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
    printf "\033[31mERROR: Missing amu/ directory in %s.\033[0m\n" "$TARGET_DIR" >&2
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
        printf "\033[33mWARN: Could not reach GitHub (offline or timeout).\033[0m\n" >&2
        printf "Existing tooling files in amu/ remain untouched.\n" >&2
        exit 1
    elif [[ "$STATUS_TAG" == "UP_TO_DATE" && "$FORCE_UPDATE" != "1" ]]; then
        printf "\033[32m==> AMU is already up to date (v%s).\033[0m\n" "$LOC_VER"
        exit 0
    elif [[ "$STATUS_TAG" == "MAJOR_JUMP" && "$FORCE_UPDATE" != "1" ]]; then
        printf "\033[1;31mWARNING — MAJOR RELEASE: v%s -> v%s!\033[0m\n" "$LOC_VER" "$REM_VER"
        printf "Major version upgrade may introduce breaking changes (migration required).\n"
        python3 "$CHECK_SCRIPT" --project-dir "$TARGET_DIR" --mode show-changelog --version "$REM_VER" || true
        printf "\033[1;36mType MIGRATE to confirm (or run: make amu-update FORCE=1): \033[0m"
        read -r mig_ans || mig_ans=""
        if [[ "$mig_ans" != "MIGRATE" && "$mig_ans" != "MIGRUJ" ]]; then
            printf "Update canceled. Existing files left untouched.\n"
            exit 0
        fi
    elif [[ "$STATUS_TAG" == "UPDATE_OK" ]]; then
        printf "\033[36m==> New AMU version available: v%s -> v%s\033[0m\n" "$LOC_VER" "$REM_VER"
        python3 "$CHECK_SCRIPT" --project-dir "$TARGET_DIR" --mode show-changelog --version "$REM_VER" || true
    fi
fi

printf "\033[36m==> Downloading and installing AMU update (lang: %s)...\033[0m\n" "$CURRENT_LANG"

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
        printf "\033[31mERROR: Failed to fetch update from GitHub. Check network.\033[0m\n" >&2
        exit 1
    fi
    cp -Rf "$TEMP_WORK_DIR/repo"/* "$TEMP_WORK_DIR/"
fi

SRC_LANG_DIR="$TEMP_WORK_DIR/amu-engine/$CURRENT_LANG"
SRC_ENG_DIR="$SRC_LANG_DIR/engine"
[[ -d "$SRC_ENG_DIR" ]] || SRC_ENG_DIR="$SRC_LANG_DIR/amu"
if [[ ! -d "$SRC_ENG_DIR" ]]; then
    printf "\033[31mERROR: Missing %s/amu directory in downloaded archive.\033[0m\n" "$CURRENT_LANG" >&2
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
cat <<META >| "$TARGET_DIR/amu/.amu-meta"
LANG=$CURRENT_LANG
VERSION=$NEW_VER
UPSTREAM=https://github.com/PyCoder-Gabryl/ada-makefile-utils.git
UPDATED_DATE=$(date +%Y-%m-%d)
META

mkdir -p "$TARGET_DIR/amu/config-amu"
CFG_FILE="$TARGET_DIR/amu/config-amu/amu-config.toml"
if [[ ! -f "$CFG_FILE" ]]; then
    cat <<CFG >| "$CFG_FILE"
# =============================================================================
# AMU Framework automatic update configuration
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
lines = []
for l in p.read_text(encoding="utf-8").splitlines():
    if l.startswith("version = "):
        lines.append(f'version = "{ver}"')
    elif l.startswith("last_check_date = "):
        lines.append(f'last_check_date = "{today}"')
    else:
        lines.append(l)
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
            .replace("PATH:             amu-engine/pl/engine/", "PATH:             amu/")
            .replace("PATH:             amu-engine/en/engine/", "PATH:             amu/")
            .replace("PATH:             amu-engine/en/engine/scripts/", "PATH:             amu/scripts/")
        )
        if nt != txt:
            item.write_text(nt, encoding="utf-8")
PY

(
    cd "$TARGET_DIR/amu"
    if command -v shasum >/dev/null 2>&1; then
        find tools scripts hooks ide -type f | sort | xargs shasum -a 256 > .amu-checksums 2>/dev/null || true
    elif command -v sha256sum >/dev/null 2>&1; then
        find tools scripts hooks ide -type f | sort | xargs sha256sum > .amu-checksums 2>/dev/null || true
    fi
)


GLOB_BIN="${BIN_DIR:-$HOME/.local/bin}/amu"
if [[ -x "$GLOB_BIN" && -d "$TEMP_WORK_DIR/amu-builder" ]]; then
    mkdir -p "$HOME/.amu/amu-builder" "$HOME/.amu/amu-engine"
    cp -Rf "$TEMP_WORK_DIR/amu-engine/"* "$HOME/.amu/amu-engine/"
    cp -Rf "$TEMP_WORK_DIR/amu-builder/"* "$HOME/.amu/amu-builder/"
    cp -f "$TEMP_WORK_DIR/Makefile" "$TEMP_WORK_DIR/VERSION" "$HOME/.amu/" 2>/dev/null || true
    cp -f "$TEMP_WORK_DIR/amu-builder/amu.sh" "$GLOB_BIN"
    chmod +x "$GLOB_BIN" "$HOME/.amu/amu-builder/"*.sh "$HOME/.amu/amu-builder/"*.py 2>/dev/null || true
    printf "    • Global CLI 'amu' & ~/.amu/ -> v%s\n" "$NEW_VER"
elif [[ -t 0 && -t 1 && "${AMU_SKIP_GLOBAL_PROMPT:-0}" != "1" && -d "$TEMP_WORK_DIR/amu-builder" ]]; then
    while true; do
        printf "\033[1;35mInstall global 'amu' command in ~/.local/bin? \033[1;32m[y/N]: \033[0m"
        read -r ig || { ig="n"; break; }
        case "$ig" in
            t|T|tak|Tak|y|Y|yes) (cd "$TARGET_DIR" && AMU_BANNER_SHOWN=1 make --no-print-directory amu-global-install) || true; break ;;
            ""|n|N|nie|Nie|no|No) break ;;
            *) printf "\033[33m    Enter y/yes/t/tak or n/no/nie.\033[0m\n" ;;
        esac
    done
fi

printf "\033[32m==> Success: AMU tooling updated to v%s.\033[0m\n" "$NEW_VER"
printf "    • Updated: amu/tools/, amu/hooks/, amu/scripts/, amu/misc/, amu-config.toml, SHA-256\n"
printf "    • Preserved untouched: src/, tests/, data/, Makefile, *.gpr, alire.toml\n"
