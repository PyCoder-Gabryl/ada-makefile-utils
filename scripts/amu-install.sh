#!/usr/bin/env bash
set -euo pipefail

#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Uniwersalny instalator frameworka AMU (dwujęzyczny PL/EN).
#  =============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
AMU_ROOT="$(cd "$SCRIPT_DIR/.." && pwd -P)"
RAW_TARGET="${1:-$(pwd)}"
mkdir -p "$RAW_TARGET"
TARGET_DIR="$(cd "$RAW_TARGET" && pwd -P)"

# Inicjalizacja bazy podręcznej ~/.amu
CACHE_DIR="$HOME/.amu"
mkdir -p "$CACHE_DIR/pl/templates" "$CACHE_DIR/en/templates"
cp -Rf "$AMU_ROOT/pl" "$CACHE_DIR/" 2>/dev/null || true
cp -Rf "$AMU_ROOT/en" "$CACHE_DIR/" 2>/dev/null || true
cp -f "$AMU_ROOT/VERSION" "$CACHE_DIR/VERSION" 2>/dev/null || true

printf "\033[36m╔══════════════════════════════════════════════════════════════════════════════╗\n"
printf "║               INSTALATOR: Ada Makefile Utils Framework (AMU)                 ║\n"
printf "╚══════════════════════════════════════════════════════════════════════════════╝\033[0m\n\n"

# Wybór języka
SELECTED_LANG="${LANG_CHOICE:-}"
if [[ -z "$SELECTED_LANG" ]]; then
    printf "Wybierz wersję językową / Choose language:\n"
    printf "  [1] Polski (domyślny)\n"
    printf "  [2] English\n"
    printf "Wybór [1]: "
    read -r ans || ans=""
    case "$ans" in
        2|en|EN) SELECTED_LANG="en" ;;
        *)       SELECTED_LANG="pl" ;;
    esac
fi

SOURCE_LANG_DIR="$AMU_ROOT/$SELECTED_LANG"
if [[ ! -d "$SOURCE_LANG_DIR" ]]; then
    SOURCE_LANG_DIR="$CACHE_DIR/$SELECTED_LANG"
fi

if [[ ! -d "$SOURCE_LANG_DIR" ]]; then
    printf "\033[31mBŁĄD: Brak źródeł dla języka '%s'.\033[0m\n" "$SELECTED_LANG" >&2
    exit 1
fi

IS_IN_PLACE=0
if [[ "$TARGET_DIR" == "$AMU_ROOT" ]] || [[ -f "$TARGET_DIR/.amu-repo" ]]; then
    IS_IN_PLACE=1
fi

printf "\n\033[32m==> Instalacja AMU w: %s (język: %s)...\033[0m\n" "$TARGET_DIR" "$SELECTED_LANG"

mkdir -p "$TARGET_DIR/amu/tools" "$TARGET_DIR/amu/hooks" "$TARGET_DIR/amu/scripts" "$TARGET_DIR/amu/misc"

cp -f "$SOURCE_LANG_DIR/amu/VERSION" "$TARGET_DIR/amu/VERSION"
cp -f "$SOURCE_LANG_DIR/amu/tools/"*.mk "$TARGET_DIR/amu/tools/"
cp -f "$SOURCE_LANG_DIR/amu/hooks/"* "$TARGET_DIR/amu/hooks/"
cp -f "$SOURCE_LANG_DIR/amu/scripts/"* "$TARGET_DIR/amu/scripts/" 2>/dev/null || true
cp -f "$SOURCE_LANG_DIR/amu/misc/"* "$TARGET_DIR/amu/misc/" 2>/dev/null || true

chmod +x "$TARGET_DIR/amu/hooks/"* 2>/dev/null || true
chmod +x "$TARGET_DIR/amu/scripts/"* 2>/dev/null || true

# Kopiowanie skryptów silnika do amu/scripts
cp -f "$SCRIPT_DIR/amu-update.sh" "$TARGET_DIR/amu/scripts/" 2>/dev/null || true
cp -f "$SCRIPT_DIR/amu-reinstall.sh" "$TARGET_DIR/amu/scripts/" 2>/dev/null || true
cp -f "$SCRIPT_DIR/amu-clone.sh" "$TARGET_DIR/amu/scripts/" 2>/dev/null || true
cp -f "$SCRIPT_DIR/amu-status.sh" "$TARGET_DIR/amu/scripts/" 2>/dev/null || true
chmod +x "$TARGET_DIR/amu/scripts/"*.sh 2>/dev/null || true

# Zapis metadanych i sum kontrolnych
VERSION_VAL="$(cat "$TARGET_DIR/amu/VERSION" 2>/dev/null || echo "2.0.0")"
cat <<META >| "$TARGET_DIR/amu/.amu-meta"
LANG=$SELECTED_LANG
VERSION=$VERSION_VAL
UPSTREAM=https://github.com/PyCoder-Gabryl/ada-makefile-utils.git
INSTALLED_DATE=$(date +%Y-%m-%d)
META

(cd "$TARGET_DIR/amu" && find tools scripts hooks -type f -exec shasum -a 256 {} + > .amu-checksums 2>/dev/null || true)

# Kopiowanie Makefile jeśli brak w projekcie docelowym
if [[ ! -f "$TARGET_DIR/Makefile" ]]; then
    cp -f "$AMU_ROOT/Makefile" "$TARGET_DIR/Makefile"
fi

# Obsługa trybu przekształcenia świeżo sklonowanego repo w nowy projekt
if [[ "$IS_IN_PLACE" -eq 1 ]]; then
    printf "\n\033[33m==> Przekształcanie katalogu w nowy projekt Ady...\033[0m\n"
    rm -f "$TARGET_DIR/.amu-repo"
    rm -rf "$TARGET_DIR/.git"
    
    (cd "$TARGET_DIR" && make setup-project && make git-init)
    
    rm -rf "$TARGET_DIR/pl" "$TARGET_DIR/en" "$TARGET_DIR/scripts" "$TARGET_DIR/README_EN.md"
    printf "\033[32m==> Gotowe: AMU zostało zainstalowane, a projekt zainicjalizowany.\033[0m\n"
else
    printf "\033[32m==> Gotowe: AMU zostało zainstalowane w projekcie docelowym.\033[0m\n"
    printf "\033[33mWskazówka: Wejdź do projektu i wykonaj 'make help' lub 'make doctor'.\033[0m\n"
fi
