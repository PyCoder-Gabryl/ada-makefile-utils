#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="${1:-$(pwd -P)}"
FILE_ARG="${2:-}"

if [[ -z "$FILE_ARG" ]]; then
    printf "Użycie: make header-ada FILE=src/sciezka/plik.ads\n" >&2
    exit 1
fi

TARGET="$ROOT_DIR/$FILE_ARG"
[[ -f "$FILE_ARG" ]] && TARGET="$FILE_ARG"

if [[ ! -f "$TARGET" ]]; then
    printf "Błąd: Nie znaleziono pliku: %s\n" "$FILE_ARG" >&2
    exit 1
fi

if head -n 1 "$TARGET" | grep -q '^--  ===='; then
    printf "Plik %s ma już nagłówek projektu.\n" "$FILE_ARG"
    exit 0
fi

PROJ="$(grep -m1 '^name = ' "$ROOT_DIR/alire.toml" 2>/dev/null | cut -d'"' -f2 || basename "$ROOT_DIR")"
DATE_NOW="$(date +%Y-%m-%d)"

TMP_FILE="$(mktemp)"
cat <<HDR >| "$TMP_FILE"
--  ============================================================================
--  PROJECT:          $PROJ
--  LICENSE:          Apache License 2.0
--  ----------------------------------------------------------------------------
--  DESCRIPTION:      Moduł projektu $PROJ.
--  ----------------------------------------------------------------------------
--  PATH:             $FILE_ARG
--  CREATED:          $DATE_NOW
--  ============================================================================

HDR
cat "$TARGET" >> "$TMP_FILE"
mv -f "$TMP_FILE" "$TARGET"
printf "==> Dodano nagłówek projektu do: %s\n" "$FILE_ARG"
