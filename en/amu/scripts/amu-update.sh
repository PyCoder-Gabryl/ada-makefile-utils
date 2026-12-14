#!/usr/bin/env bash
set -euo pipefail

#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Bezpieczny aktualizator AMU z GitHuba / lokalnego cache.
#  =============================================================================

TARGET_DIR="${1:-$(pwd -P)}"
SRC_OVERRIDE="${2:-}"

if [[ ! -d "$TARGET_DIR/amu" ]]; then
    printf "\033[31mBŁĄD: W katalogu %s nie znaleziono podkatalogu amu/.\033[0m\n" "$TARGET_DIR" >&2
    exit 1
fi

META_FILE="$TARGET_DIR/amu/.amu-meta"
CURRENT_LANG="pl"
if [[ -f "$META_FILE" ]]; then
    CURRENT_LANG="$(grep '^LANG=' "$META_FILE" | cut -d= -f2 || echo "pl")"
fi

printf "\033[36m==> Aktualizacja Ada Makefile Utils Framework (język: %s)...\033[0m\n" "$CURRENT_LANG"

TEMP_WORK_DIR="$(mktemp -d /tmp/amu-update-XXXXXX)"
cleanup() {
    rm -rf "$TEMP_WORK_DIR"
}
trap cleanup EXIT

if [[ -n "$SRC_OVERRIDE" && -d "$SRC_OVERRIDE" ]]; then
    cp -Rf "$SRC_OVERRIDE"/* "$TEMP_WORK_DIR/"
else
    printf "    Pobieranie najnowszego wydania z GitHuba...\n"
    git clone --depth=1 https://github.com/PyCoder-Gabryl/ada-makefile-utils.git "$TEMP_WORK_DIR/repo" >/dev/null 2>&1 || {
        printf "\033[31mBŁĄD: Nie udało się pobrać aktualizacji z GitHuba. Sprawdź połączenie z siecią.\033[0m\n" >&2
        exit 1
    }
    cp -Rf "$TEMP_WORK_DIR/repo"/* "$TEMP_WORK_DIR/"
fi

SRC_LANG_DIR="$TEMP_WORK_DIR/$CURRENT_LANG"
if [[ ! -d "$SRC_LANG_DIR/amu" ]]; then
    printf "\033[31mBŁĄD: Brak katalogu %s/amu w pobranej wersji.\033[0m\n" "$CURRENT_LANG" >&2
    exit 1
fi

# Aktualizacja plików narzędziowych
cp -Rf "$SRC_LANG_DIR/amu/tools/"*.mk "$TARGET_DIR/amu/tools/"
cp -Rf "$SRC_LANG_DIR/amu/hooks/"* "$TARGET_DIR/amu/hooks/"
cp -Rf "$SRC_LANG_DIR/amu/scripts/"* "$TARGET_DIR/amu/scripts/" 2>/dev/null || true
cp -Rf "$SRC_LANG_DIR/amu/misc/"* "$TARGET_DIR/amu/misc/" 2>/dev/null || true
cp -f "$SRC_LANG_DIR/amu/VERSION" "$TARGET_DIR/amu/VERSION"

# Aktualizacja skryptów silnika
cp -f "$TEMP_WORK_DIR/scripts/amu-install.sh" "$TARGET_DIR/amu/scripts/" 2>/dev/null || true
cp -f "$TEMP_WORK_DIR/scripts/amu-update.sh" "$TARGET_DIR/amu/scripts/" 2>/dev/null || true
cp -f "$TEMP_WORK_DIR/scripts/amu-reinstall.sh" "$TARGET_DIR/amu/scripts/" 2>/dev/null || true
cp -f "$TEMP_WORK_DIR/scripts/amu-clone.sh" "$TARGET_DIR/amu/scripts/" 2>/dev/null || true
cp -f "$TEMP_WORK_DIR/scripts/amu-status.sh" "$TARGET_DIR/amu/scripts/" 2>/dev/null || true

chmod +x "$TARGET_DIR/amu/hooks/"* 2>/dev/null || true
chmod +x "$TARGET_DIR/amu/scripts/"* 2>/dev/null || true

NEW_VER="$(cat "$TARGET_DIR/amu/VERSION")"
cat <<META >| "$TARGET_DIR/amu/.amu-meta"
LANG=$CURRENT_LANG
VERSION=$NEW_VER
UPSTREAM=https://github.com/PyCoder-Gabryl/ada-makefile-utils.git
UPDATED_DATE=$(date +%Y-%m-%d)
META

(cd "$TARGET_DIR/amu" && find tools scripts hooks -type f -exec shasum -a 256 {} + > .amu-checksums 2>/dev/null || true)

printf "\033[32m==> Sukces: Narzędzia AMU zostały pomyślnie zaktualizowane do wersji %s.\033[0m\n" "$NEW_VER"
