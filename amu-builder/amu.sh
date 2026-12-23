#!/usr/bin/env bash
#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Globalne narzędzie CLI 'amu' (instalacja: make amu-global-install).
#  -----------------------------------------------------------------------------
#  PATH:             amu-builder/amu.sh
#  CREATED:          2026-12-18
#  =============================================================================
set -euo pipefail

CACHE_DIR="$HOME/.amu"
UPSTREAM_GIT="https://github.com/PyCoder-Gabryl/ada-makefile-utils.git"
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

CMD="${1:-help}"
shift || true

case "$CMD" in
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
            printf "\033[36m==> Pobieranie frameworka AMU z GitHuba...\033[0m\n"
            GIT_TERMINAL_PROMPT=0 git clone --depth=1 "$UPSTREAM_GIT" "$TMP_SRC" >/dev/null 2>&1 || {
                printf "\033[31mBŁĄD: Nie udało się pobrać AMU z GitHuba.\033[0m\n" >&2
                exit 1
            }
            B_DIR="$TMP_SRC/amu-builder"; [[ -d "$B_DIR" ]] || B_DIR="$TMP_SRC/scripts"
            bash "$B_DIR/amu-clone.sh" "$DEST"
        fi
        ;;
    info)
        OUT_ARG="${1:-${OUT:-}}"
        if [[ ( -d "$PWD/amu" && -f "$PWD/Makefile" ) || -f "$PWD/.amu-repo" ]]; then
            exec make amu-info ${OUT_ARG:+OUT="$OUT_ARG"}
        elif [[ -f "$CACHE_BLD/amu-info.py" ]]; then
            exec python3 -B "$CACHE_BLD/amu-info.py" --target-dir "$PWD" ${OUT_ARG:+--out "$OUT_ARG"}
        else
            printf "\033[31mBłąd: Brak amu-info.py. Uruchom: amu self-update\033[0m\n" >&2
            exit 1
        fi
        ;;
    doctor)
        if [[ ( -d "$PWD/amu" && -f "$PWD/Makefile" ) || -f "$PWD/.amu-repo" ]]; then
            exec make amu-doctor
        elif [[ -f "$CACHE_BLD/amu-doctor.sh" ]]; then
            exec bash "$CACHE_BLD/amu-doctor.sh" "$PWD"
        else
            printf "\033[31mBłąd: Brak amu-doctor.sh. Uruchom: amu self-update\033[0m\n" >&2
            exit 1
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
    update|upgrade)
        if [[ -d "$PWD/amu" && -f "$PWD/Makefile" ]]; then
            exec make amu-update
        else
            printf "\033[33mUwaga: nie znajdujesz się w projekcie Ady z AMU.\033[0m\n"
            printf "Aby zaktualizować globalne CLI: \033[36mamu self-update\033[0m\n"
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
            printf "\033[31mBłąd: Brak amu-config-update.py. Uruchom: amu self-update\033[0m\n" >&2
            exit 1
        fi
        ;;
    self-update|upgrade-global)
        printf "\033[36m==> Aktualizacja globalnego narzędzia 'amu' oraz cache ~/.amu z GitHuba...\033[0m\n"
        TMP_UPD="$(mktemp -d /tmp/amu-selfupd-XXXXXX)"
        trap 'rm -rf "$TMP_UPD"' EXIT
        GIT_TERMINAL_PROMPT=0 git clone --depth=1 "$UPSTREAM_GIT" "$TMP_UPD" >/dev/null 2>&1 || {
            printf "\033[31mBŁĄD: Nie udało się pobrać aktualizacji z GitHuba.\033[0m\n" >&2
            exit 1
        }
        if [[ -d "$CACHE_DIR/pl" && ! -d "$CACHE_DIR/amu-engine" ]]; then
            mkdir -p "$CACHE_DIR/backup-v2"
            for old in pl en scripts Makefile VERSION; do
                [[ -e "$CACHE_DIR/$old" ]] && mv "$CACHE_DIR/$old" "$CACHE_DIR/backup-v2/"
            done
            printf "\033[33m==> Przeniesiono stary cache v2.x do %s/backup-v2\033[0m\n" "$CACHE_DIR"
        fi
        mkdir -p "$CACHE_DIR/amu-builder" "$CACHE_DIR/amu-engine"
        E_SRC="$TMP_UPD/amu-engine"
        B_SRC="$TMP_UPD/amu-builder"
        cp -Rf "$E_SRC/"* "$CACHE_DIR/amu-engine/"
        cp -Rf "$B_SRC/"* "$CACHE_DIR/amu-builder/"
        cp -f "$TMP_UPD/Makefile" "$CACHE_DIR/Makefile"
        cp -f "$TMP_UPD/VERSION" "$CACHE_DIR/VERSION"
        chmod +x "$CACHE_DIR/amu-builder/"*.sh "$CACHE_DIR/amu-builder/"*.py 2>/dev/null || true
        if [[ -w "$SELF_PATH" ]] && [[ "$SELF_PATH" != "$TMP_UPD"* ]]; then
            cp -f "$B_SRC/amu.sh" "$SELF_PATH"
            chmod +x "$SELF_PATH"
        fi
        printf "\033[32m==> Sukces: Globalne 'amu' zaktualizowane do v%s.\033[0m\n" "$(cat "$CACHE_DIR/VERSION")"
        ;;
    uninstall)
        printf "\033[33mUWAGA: Usunie globalne CLI (%s) oraz cache (%s).\033[0m\n" "$SELF_PATH" "$CACHE_DIR"
        printf "\033[1;35mAby potwierdzić usunięcie, wpisz KASUJ lub DELETE: \033[0m"
        read -r _c || _c=""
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
        printf "\033[1;36mAda Makefile Utils (AMU) — Globalne CLI\033[0m\n\n"
        printf "Użycie:\n"
        printf "  \033[32mamu new [katalog]\033[0m      Pobiera AMU z GitHuba i tworzy nowy projekt Ady\n"
        printf "  \033[32mamu clone [katalog]\033[0m    Klonuje AMU (lokalnie z repo lub z GitHuba)\n"
        printf "  \033[32mamu info [plik]\033[0m        Raport środowiska (Builder / Engine / CLI)\n"
        printf "  \033[32mamu doctor\033[0m             Diagnostyka samego frameworka AMU\n"
        printf "  \033[32mamu status\033[0m             Status AMU w projekcie lub globalnego CLI\n"
        printf "  \033[32mamu update\033[0m             Aktualizuje AMU w bieżącym projekcie\n"
        printf "  \033[32mamu config\033[0m             Konfiguruje interwał aktualizacji (lub profil ~/.amu)\n"
        printf "  \033[32mamu workhelp\033[0m           Wyjaśnia 3 tryby pracy (copy, install, update)\n"
        printf "  \033[32mamu self-update\033[0m        Aktualizuje globalne CLI 'amu' i cache ~/.amu\n"
        printf "  \033[32mamu uninstall\033[0m          Usuwa globalne CLI 'amu' i cache ~/.amu\n"
        ;;
    *)
        printf "\033[31mNieznane polecenie: '%s'. Użyj: amu help\033[0m\n" "$CMD" >&2
        exit 1
        ;;
esac
