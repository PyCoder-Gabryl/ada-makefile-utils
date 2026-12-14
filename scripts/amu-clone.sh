#!/usr/bin/env bash
set -euo pipefail

#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Inteligentne klonowanie AMU z autoinkrementacją ada-app-XXX
#                    oraz walidacją ścieżki i bezpiecznikiem niepustego katalogu.
#  =============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
AMU_ROOT="$(cd "$SCRIPT_DIR/.." && pwd -P)"
PARENT_DIR="$(cd "$AMU_ROOT/.." && pwd -P)"

# Domyślnie poziom wyżej od repozytorium AMU (można nadpisać zmienną AMU_WORKSPACE)
WORKSPACE="${AMU_WORKSPACE:-$PARENT_DIR}"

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

while true; do
    if [[ -n "$DEST_ARG" ]]; then
        DEST_RAW="$DEST_ARG"
        DEST_ARG=""
    else
        printf "\n\033[1;36mKatalog nowego projektu / New project directory:\033[0m\n"
        printf "  \033[90m• sama nazwa (np. moj-proj)  -> utworzy w %s/\033[0m\n" "$WORKSPACE"
        printf "  \033[90m• ścieżka względna (np. ../x) -> względem %s\033[0m\n" "$PWD"
        printf "  \033[90m• pełna ścieżka (np. /tmp/x)  -> bezpośrednio lub [Enter]\033[0m\n"
        printf "\033[1;36m  [%s]: \033[0m" "$DEFAULT_DEST"
        read -r input || input=""
        DEST_RAW="${input:-$DEFAULT_DEST}"
    fi

    # Usunięcie skrajnych spacji
    DEST_RAW="$(printf '%s' "$DEST_RAW" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')"
    if [[ -z "$DEST_RAW" ]]; then
        printf "\n\033[31mBŁĄD: Ścieżka nie może być pusta.\033[0m\n" >&2
        continue
    fi

    # 1. Rozwinięcie ~ oraz klasyfikacja: pełna / względna / sama nazwa
    if [[ "$DEST_RAW" == "~" ]]; then
        DEST_EXPANDED="$HOME"
    elif [[ "$DEST_RAW" == "~/"* ]]; then
        DEST_EXPANDED="$HOME/${DEST_RAW#~/}"
    elif [[ "$DEST_RAW" == /* ]]; then
        DEST_EXPANDED="$DEST_RAW"
    elif [[ "$DEST_RAW" == "." || "$DEST_RAW" == ".." || "$DEST_RAW" == */* ]]; then
        DEST_EXPANDED="$PWD/$DEST_RAW"
    else
        DEST_EXPANDED="$WORKSPACE/$DEST_RAW"
    fi

    # 2. Normalizacja leksykalna i rozwiązanie symlinków na istniejącym przodku
    DEST_NORM="$(normalize_path "$DEST_EXPANDED")"
    ANC="$DEST_NORM"
    SUFFIX=""
    while [[ ! -e "$ANC" && "$ANC" != "/" ]]; do
        BASE_PART="$(basename "$ANC")"
        ANC="$(dirname "$ANC")"
        if [[ -z "$SUFFIX" ]]; then
            SUFFIX="$BASE_PART"
        else
            SUFFIX="$BASE_PART/$SUFFIX"
        fi
    done

    if [[ ! -d "$ANC" ]]; then
        printf "\n\033[31mBŁĄD: Ścieżka nadrzędna '%s' nie jest katalogiem.\033[0m\n" "$ANC" >&2
        continue
    fi

    ANC_REAL="$(cd "$ANC" && pwd -P)"
    if [[ -n "$SUFFIX" ]]; then
        if [[ "$ANC_REAL" == "/" ]]; then
            DEST_ABS="/$SUFFIX"
        else
            DEST_ABS="$ANC_REAL/$SUFFIX"
        fi
    else
        DEST_ABS="$ANC_REAL"
    fi

    # 3. Walidacja celu (plik, uprawnienia zapisu, ścieżki chronione)
    if [[ -e "$DEST_ABS" && ! -d "$DEST_ABS" ]]; then
        printf "\n\033[31mBŁĄD: '%s' istnieje i nie jest katalogiem.\033[0m\n" "$DEST_ABS" >&2
        continue
    fi

    if [[ ! -d "$DEST_ABS" && ! -w "$ANC_REAL" ]]; then
        printf "\n\033[31mBŁĄD: Brak uprawnień zapisu w katalogu '%s' (niepoprawna ścieżka docelowa '%s').\033[0m\n" "$ANC_REAL" "$DEST_ABS" >&2
        continue
    fi

    if [[ "$DEST_ABS" == "/" || "$DEST_ABS" == "$HOME" || "$DEST_ABS" == "$HOME/Documents" || "$DEST_ABS" == "$HOME/Desktop" || "$DEST_ABS" == "$WORKSPACE" || "$DEST_ABS" == "$AMU_ROOT" || "$DEST_ABS" == "$AMU_ROOT"/* ]]; then
        printf "\n\033[31mBŁĄD KRYTYCZNY: Ścieżka '%s' jest chroniona lub leży wewnątrz źródłowego AMU! Operacja zablokowana.\033[0m\n" "$DEST_ABS" >&2
        continue
    fi

    # 4. Bezpiecznik niepustego katalogu
    NEED_NEW_PATH=0
    WAS_CLEANED=0
    REMOVED_COUNT=0
    REMOVED_PREVIEW=""
    if [[ -d "$DEST_ABS" ]] && [[ -n "$(ls -A "$DEST_ABS" 2>/dev/null)" ]]; then
        printf "\n\033[33m⚠️  UWAGA: Katalog nie jest pusty:\033[0m %s\n" "$DEST_ABS"
        printf "\033[1;36mCzy wyświetlić jego zawartość? [t/N]: \033[0m"
        read -r show_ans || show_ans=""
        case "$show_ans" in
            t|T|tak|Tak|y|Y|yes)
                printf "\033[1;36mCzy rozwinąć zawartość podkatalogów? [t/N]: \033[0m"
                read -r expand_ans || expand_ans=""
                printf "\n\033[90m--- Zawartość: %s ---\033[0m\n" "$DEST_ABS"
                if command -v tree >/dev/null 2>&1; then
                    case "$expand_ans" in
                        t|T|tak|Tak|y|Y|yes)
                            tree -a --dirsfirst "$DEST_ABS" || true
                            ;;
                        *)
                            tree -a -L 1 --dirsfirst "$DEST_ABS" || true
                            ;;
                    esac
                else
                    case "$expand_ans" in
                        t|T|tak|Tak|y|Y|yes)
                            find "$DEST_ABS" -mindepth 1 | sort || true
                            ;;
                        *)
                            find "$DEST_ABS" -mindepth 1 -maxdepth 1 | sort || true
                            ;;
                    esac
                fi
                printf "\033[90m%s\033[0m\n\n" "--------------------------------------------------------"
                ;;
        esac

        while true; do
            printf "\033[1;36mWybierz działanie:\033[0m\n"
            printf "  \033[31m[1]\033[0m Wyczyść katalog CAŁKOWICIE i nadpisz (skopiuj tu AMU)\n"
            printf "  \033[32m[2]\033[0m Wybierz inny katalog\n"
            printf "  \033[90m--------------------------------------------------------\033[0m\n"
            printf "  \033[90m[0]\033[0m Przerwij działanie\n"
            printf "\033[1;36mWybór [1]: \033[0m"
            read -r act || act=""
            act="${act:-1}"
            case "$act" in
                1)
                    printf "\n\033[1;31mAby potwierdzić CAŁKOWITE USUNIĘCIE, wpisz KASUJ lub DELETE:\033[0m "
                    read -r confirm || confirm=""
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
                2)
                    NEED_NEW_PATH=1
                    break
                    ;;
                0|q|Q|exit|abort|przerwij)
                    printf "\nPrzerwano działanie.\n"
                    exit 0
                    ;;
                *)
                    printf "\033[33mNieprawidłowy wybór '%s'. Wybierz 1, 2 lub 0.\033[0m\n\n" "$act"
                    continue
                    ;;
            esac
        done
    fi

    if [[ "$NEED_NEW_PATH" -eq 1 ]]; then
        continue
    fi

    break
done

AMU_VER="$(cat "$AMU_ROOT/VERSION" 2>/dev/null || echo "2.0.0")"
if [[ "$WAS_CLEANED" -eq 1 ]]; then
    CLONE_MODE="Nadpisanie po wyczyszczeniu ($REMOVED_COUNT poz.: $REMOVED_PREVIEW)"
elif [[ -d "$DEST_ABS" ]]; then
    CLONE_MODE="Zapis do pustego katalogu"
else
    CLONE_MODE="Utworzenie nowego katalogu"
fi

printf "\n\033[1;36m======================================================================\033[0m\n"
printf "\033[1;36m  KLONOWANIE FRAMEWORKA AMU (v%s)\033[0m\n" "$AMU_VER"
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
        dumt|dump|dump-txt|tmp|logs|obj|bin|out|dist)
            SKIPPED_LIST+=("$base/")
            continue
            ;;
        pl|en|scripts)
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

PL_COUNT="$(find "$DEST_ABS/pl" -type f 2>/dev/null | wc -l | tr -d ' ')"
EN_COUNT="$(find "$DEST_ABS/en" -type f 2>/dev/null | wc -l | tr -d ' ')"
SCR_COUNT="$(find "$DEST_ABS/scripts" -type f 2>/dev/null | wc -l | tr -d ' ')"
ROOT_STR="${ROOT_FILES[*]:-brak}"
DOT_STR="${DOTFILES_COPIED[*]:-brak}"

printf "      • \033[36m[pl/]\033[0m      moduły narzędziowe, hooki, skrypty i szablony (%s plików) \033[1;32m[OK]\033[0m\n" "$PL_COUNT"
printf "      • \033[36m[en/]\033[0m      moduły narzędziowe, hooki, skrypty i szablony (%s plików) \033[1;32m[OK]\033[0m\n" "$EN_COUNT"
printf "      • \033[36m[scripts/]\033[0m silnik instalatora, aktualizatora i autotesty (%s plików) \033[1;32m[OK]\033[0m\n" "$SCR_COUNT"
printf "      • \033[36m[root]\033[0m     %s \033[1;32m[OK]\033[0m\n" "$ROOT_STR"
printf "      • \033[36m[dotfiles]\033[0m %s \033[1;32m[OK]\033[0m\n" "$DOT_STR"
if (( ${#SKIPPED_LIST[@]} > 0 )); then
    printf "      • \033[33m[pominięto]\033[0m .git, .idea, .DS_Store oraz robocze: %s\n\n" "${SKIPPED_LIST[*]}"
else
    printf "      • \033[33m[pominięto]\033[0m historia .git repozytorium AMU, .idea i .DS_Store\n\n"
fi

printf "\033[1;34m[3/3] Weryfikacja spójności skopiowanej kopii...\033[0m\n"
MISSING_KEY=0
for kf in Makefile .amu-repo scripts/amu-install.sh pl/amu/VERSION en/amu/VERSION; do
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

printf "      • Kluczowe pliki startowe (Makefile, .amu-repo, scripts/amu-install.sh) \033[1;32m[OK]\033[0m\n"
printf "      • Skopiowano łącznie: \033[1;37m%s\033[0m katalogów, \033[1;37m%s\033[0m plików (%s)\n\n" "$TOTAL_DIRS" "$TOTAL_FILES" "$TOTAL_SIZE"

printf "\033[1;32m======================================================================\033[0m\n"
printf "\033[1;32m  SUKCES: Framework AMU został poprawnie sklonowany!\033[0m\n"
printf "\033[1;32m======================================================================\033[0m\n\n"

printf "\033[1;36mCzy chcesz teraz uruchomić instalator (make amu-install) w nowym katalogu? [T/n]: \033[0m"
read -r run_inst || run_inst=""
case "$run_inst" in
    n|N|nie|no)
        printf "\n\033[1;33mNastępny krok (skopiuj i uruchom w terminalu):\033[0m\n"
        printf "  \033[1;32mcd "%s" && make amu-install\033[0m\n\n" "$DEST_ABS"
        ;;
    *)
        printf "\n\033[36m==> Uruchamianie instalatora w katalogu docelowym...\033[0m\n\n"
        (cd "$DEST_ABS" && make amu-install)
        printf "\n\033[90m----------------------------------------------------------------------\033[0m\n"
        printf "\033[33mUwaga terminala:\033[0m okno terminala pozostało w katalogu: %s\n" "$PWD"
        printf "\033[1;36mAby przejść do nowego projektu, wklej:\033[0m\n"
        printf "  \033[1;32mcd "%s"\033[0m\n\n" "$DEST_ABS"
        ;;
esac
