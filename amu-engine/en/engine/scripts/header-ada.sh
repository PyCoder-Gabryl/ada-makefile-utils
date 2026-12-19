#!/usr/bin/env bash
#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Standard 80-column project header generator for .ads/.adb Ada files.
#  -----------------------------------------------------------------------------
#  PATH:             amu-engine/en/engine/scripts/header-ada.sh
#  CREATED:          2026-12-14
#  =============================================================================

set -euo pipefail

# =============================================================================
# Ada source file header generator (.adb / .ads)
# 3-space indentation style standard, metadata column 23 alignment (80 cols)
# =============================================================================

ROOT_DIR=""
FILE=""

if [[ $# -eq 1 ]]; then
    if [[ -f "$1" ]]; then
        FILE="$1"
        ROOT_DIR="$(pwd)"
    elif [[ -d "$1" ]]; then
        ROOT_DIR="$1"
    fi
elif [[ $# -ge 2 ]]; then
    ROOT_DIR="$1"
    FILE="$2"
else
    ROOT_DIR="$(pwd)"
fi

ROOT_DIR="${ROOT_DIR:-$(pwd)}"
ROOT_ABS="$(cd "$ROOT_DIR" && pwd -P)"

if [[ -f "$ROOT_ABS/alire.toml" ]]; then
    PROJECT="$(awk -F '["'"'"']' '/^[[:space:]]*name[[:space:]]*=/{print $2; exit}' "$ROOT_ABS/alire.toml")"
else
    PROJECT=""
fi

if [[ -z "$PROJECT" ]]; then
    PROJECT="$(basename "$ROOT_ABS")"
fi
PROJECT="$(printf '%s' "$PROJECT" | awk '{print toupper(substr($0,1,1)) substr($0,2)}')"

AUTHOR="${AUTHOR:-PyCoder Gabryl}"
EMAIL="${EMAIL:-pycoder.gabryl@gmail.com}"
GITHUB_URL="${GITHUB_URL:-https://github.com/PyCoder-Gabryl}"
LICENSE="${LICENSE:-Apache License 2.0}"

if [[ -z "$FILE" ]]; then
    printf 'Ada source file path (.adb / .ads): '
    IFS= read -r FILE || FILE=""
fi

if [[ -z "$FILE" ]]; then
    printf 'ABORTED: No file path provided.\n' >&2
    exit 1
fi

if [[ "$FILE" != /* ]]; then
    FILE="$ROOT_ABS/$FILE"
fi

if [[ ! -f "$FILE" ]]; then
    printf 'ERROR: File does not exist: %s\n' "$FILE" >&2
    exit 1
fi

case "$FILE" in
    *.adb|*.ads) ;;
    *)
        printf 'ERROR: Only .adb and .ads files are supported.\n' >&2
        exit 1
        ;;
esac

FILE_ABS="$(cd "$(dirname "$FILE")" && pwd -P)/$(basename "$FILE")"
case "$FILE_ABS" in
    "$ROOT_ABS"/*) FILE_PATH="${FILE_ABS#"$ROOT_ABS"/}" ;;
    *) printf 'ERROR: File must reside inside project root.\n' >&2; exit 1 ;;
esac

printf 'Paste DESCRIPTION (finish with empty line [Enter] or Ctrl+D; Enter alone = no description):\n'
DESC_LINES=()
while IFS= read -r line || [[ -n "$line" ]]; do
    [[ -z "$line" ]] && break
    DESC_LINES+=("$line")
done

DATE="$(date +%Y-%m-%d)"
TEMP_FILE="$(mktemp "${FILE_ABS}.tmp.XXXXXX")"
cleanup() { rm -f "$TEMP_FILE"; }
trap cleanup EXIT

{
    printf '%s\n' \
        '--  ============================================================================' \
        "--  PROJECT:          $PROJECT" \
        "--  AUTHOR:           $AUTHOR" \
        "--  EMAIL:            $EMAIL" \
        "--  GITHUB:           $GITHUB_URL" \
        "--  LICENSE:          $LICENSE" \
        '--  ----------------------------------------------------------------------------'

    if [[ ${#DESC_LINES[@]} -eq 0 ]]; then
        printf '%s\n' '--  DESCRIPTION:'
    elif [[ "${DESC_LINES[0]}" =~ ^--[[:space:]]+DESCRIPTION: ]] || [[ "${DESC_LINES[0]}" =~ ^-- ]]; then
        for l in "${DESC_LINES[@]}"; do
            printf '%s\n' "$l"
        done
    else
        printf -- '--  DESCRIPTION:      %s\n' "${DESC_LINES[0]}"
        for ((i = 1; i < ${#DESC_LINES[@]}; i++)); do
            printf -- '--                    %s\n' "${DESC_LINES[i]}"
        done
    fi

    printf '%s\n' \
        '--  ----------------------------------------------------------------------------' \
        "--  PATH:             $FILE_PATH" \
        "--  CREATED:          $DATE" \
        '--  ============================================================================' \
        ''

    awk '
        BEGIN { in_header = 0; delim_count = 0; }
        NR == 1 && /^--  ===+/ { in_header = 1; delim_count = 1; next; }
        in_header {
            if (/^--  ===+/) {
                delim_count++;
                if (delim_count >= 2) {
                    in_header = 0;
                    getline;
                    if ($0 !~ /^[[:space:]]*$/) { print $0; }
                }
            }
            next;
        }
        { print }
    ' "$FILE_ABS"
} > "$TEMP_FILE"

cat "$TEMP_FILE" > "$FILE_ABS"
printf '\nHeader prepended successfully to: %s\n' "$FILE_PATH"
