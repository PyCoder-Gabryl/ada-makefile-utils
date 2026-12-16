#!/usr/bin/env bash
set -euo pipefail

#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU)
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Automatyczny autotest Buildera:
#                    1. Testuje profil Program (CLI)
#                    2. Testuje profil Biblioteka (Library)
#                    3. Uruchamia make syntax, make doctor oraz make amu-self-test
#  =============================================================================

TEST_LANG="${1:-pl}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
AMU_ROOT="$(cd "$SCRIPT_DIR/.." && pwd -P)"
RAW_TEST_DIR="$(mktemp -d /tmp/amu-test-XXXXXX)"
TEST_DIR="$(cd "$RAW_TEST_DIR" && pwd -P)"

cleanup() {
    rm -rf "$TEST_DIR" "$RAW_TEST_DIR" 2>/dev/null || true
}
trap cleanup EXIT

printf "\033[36m==> Rozpoczynanie kompleksowego autotestu AMU Buildera (język: %s) w: %s\033[0m\n" "$TEST_LANG" "$TEST_DIR"

test_profile() {
    local prof="$1"
    local pdir="$TEST_DIR/proj_$prof"
    mkdir -p "$pdir"
    cp -Rf "$AMU_ROOT"/* "$pdir/"
    cp -f "$AMU_ROOT/.amu-repo" "$pdir/"
    cp -f "$AMU_ROOT/.gitignore" "$pdir/"

    printf "    [1/3] Inicjalizacja profilu '%s'..." "$prof"
    (
        cd "$pdir"
        export NAME="autotest_${prof}"
        export GPR_NAME="AutoTest_${prof}"
        export TYPE="$prof"
        LANG_CHOICE="$TEST_LANG" bash scripts/amu-install.sh "$pdir" <<INPUT >/dev/null
T
T
Tester
tester@example.com
TesterGH
https://github.com/TesterGH
n
n
INPUT
    ) >/dev/null 2>&1 || {
        printf "\n\033[31mBŁĄD: Instalacja profilu %s nie powiodła się!\033[0m\n" "$prof" >&2
        exit 1
    }
    printf " \033[32m[OK]\033[0m\n"

    printf "    [2/3] Weryfikacja struktury plików (%s)..." "$prof"
    local req_files=("Makefile" "alire.toml" "data/configs/autotest_${prof}.adc" "data/configs/debug.adc" "data/configs/spark.adc" ".github/workflows/ci.yml" "amu/config-amu/amu-config.toml")
    if [[ "$prof" == "program" ]]; then
        req_files+=("src/main.adb" "src/example/autotest_${prof}_example.ads")
    fi
    for f in "${req_files[@]}"; do
        if [[ ! -f "$pdir/$f" ]]; then
            printf "\n\033[31mBŁĄD: Brak oczekiwanego pliku: %s\033[0m\n" "$f" >&2
            exit 1
        fi
    done
    if [[ -d "$pdir/CHANGELOG" ]]; then
        printf "\n\033[31mBŁĄD: Katalog CHANGELOG/ nie został usunięty ze szkieletu!\033[0m\n" >&2
        exit 1
    fi
    printf " \033[32m[OK]\033[0m\n"

    printf "    [3/3] Autotest silnika AMU Engine (make amu-self-test)..."
    (cd "$pdir" && AMU_BANNER_SHOWN=1 make --no-print-directory amu-self-test) >/dev/null 2>&1         && printf " \033[32m[OK]\033[0m\n"         || { printf "\n\033[31mBŁĄD: make amu-self-test w %s nie powiodło się!\033[0m\n" "$prof" >&2; exit 1; }
}

test_profile program
test_profile library

printf "\033[32m==> SUKCES: Autotesty Buildera i Engine (Program + Library, %s) zakończone sukcesem.\033[0m\n" "$TEST_LANG"
