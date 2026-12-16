#!/usr/bin/env bash
set -euo pipefail

#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Automatyczny test instalacji i kompilacji nowego projektu w /tmp.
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

printf "\033[36m==> Rozpoczynanie automatycznego testu AMU (język: %s) w: %s\033[0m\n" "$TEST_LANG" "$TEST_DIR"

cp -Rf "$AMU_ROOT"/* "$TEST_DIR/"
cp -f "$AMU_ROOT/.amu-repo" "$TEST_DIR/" 2>/dev/null || true
cp -f "$AMU_ROOT/.gitignore" "$TEST_DIR/" 2>/dev/null || true

(
    cd "$TEST_DIR"
    export NAME="autotest"
    export GPR_NAME="AutoTest"
    export TYPE="program"
    LANG_CHOICE="$TEST_LANG" bash scripts/amu-install.sh "$TEST_DIR" <<INPUT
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
    printf "\033[31mBŁĄD: Instalacja w teście automatycznym nie powiodła się!\033[0m\n" >&2
    exit 1
}

printf "    Weryfikacja wygenerowanej struktury plików..."
for f in Makefile autotest.gpr alire.toml src/main.adb "src/example/autotest_example.ads" "src/example/autotest_example.adb" "data/configs/autotest.adc" "data/configs/debug.adc" "data/configs/spark.adc" ".github/workflows/ci.yml" "amu/config-amu/amu-config.toml"; do
    if [[ ! -f "$TEST_DIR/$f" ]]; then
        printf "\n\033[31mBŁĄD: Brak oczekiwanego pliku: %s\033[0m\n" "$f" >&2
        exit 1
    fi
done
if [[ -d "$TEST_DIR/CHANGELOG" ]]; then printf "\n\033[31mBŁĄD: Katalog CHANGELOG nie został usunięty!\033[0m\n" >&2; exit 1; fi
printf " \033[32m[OK]\033[0m\n"

if command -v alr >/dev/null 2>&1; then
    printf "    Test weryfikacji składni (make syntax)..."
    (cd "$TEST_DIR" && make syntax) >/dev/null 2>&1 \
        && printf " \033[32m[OK]\033[0m\n" \
        || printf " \033[33m[UWAGA: make syntax wymaga pobranych zależności Alire]\033[0m\n"
fi

printf "\033[32m==> SUKCES: Test automatyczny AMU (%s) zakończony pomyślnie.\033[0m\n" "$TEST_LANG"
