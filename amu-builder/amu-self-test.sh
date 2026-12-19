#!/usr/bin/env bash
#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Automatyczny autotest Buildera dla profili Program oraz Biblioteka.
#  -----------------------------------------------------------------------------
#  PATH:             scripts/amu-self-test.sh
#  CREATED:          2026-12-14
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

printf "\033[36m==> Autotest AMU Buildera i Engine (język: %s) w: %s\033[0m\n" \
    "$TEST_LANG" "$TEST_DIR"

test_profile() {
    local prof="$1"
    local pdir="$TEST_DIR/proj_$prof"
    mkdir -p "$pdir"
    cp -Rf "$AMU_ROOT"/* "$pdir/"
    cp -f "$AMU_ROOT/.amu-repo" "$pdir/"
    cp -f "$AMU_ROOT/.gitignore" "$pdir/"

    printf "    [1/4] Inicjalizacja profilu '%s'..." "$prof"
    (
        cd "$pdir"
        export NAME="autotest_${prof}"
        export GPR_NAME="AutoTest_${prof}"
        export TYPE="$prof"
        export AMU_SKIP_GH_PROMPT=1
        export AMU_NO_UPDATE_PROMPT=1
        export AMU_IDE="jetbrains,vscode,zed"
        export AMU_IDE_SKIP_PLUGINS=1
        export AMU_NO_SAVE_PREF=1
        if [[ "$prof" == "program" ]]; then
            LANG_CHOICE="$TEST_LANG" bash amu-builder/amu-install.sh "$pdir" <<'INPUT' >/dev/null
T
T
Tester
tester@example.com
TesterGH
https://github.com/TesterGH
1
n
INPUT
        else
            LANG_CHOICE="$TEST_LANG" bash amu-builder/amu-install.sh "$pdir" <<'INPUT' >/dev/null
T
T
Tester
tester@example.com
TesterGH
https://github.com/TesterGH
n
INPUT
        fi
    ) >"$TEST_DIR/install_${prof}.log" 2>&1 || {
        printf "\n\033[31mBŁĄD: Instalacja profilu %s nie powiodła się! Ostatnie linie logu:\033[0m\n" "$prof" >&2
        tail -n 30 "$TEST_DIR/install_${prof}.log" >&2
        exit 1
    }
    printf " \033[32m[OK]\033[0m\n"

    printf "    [2/4] Weryfikacja struktury i nagłówków Engine (%s)..." "$prof"
    local req_files=(
        "Makefile"
        "alire.toml"
        "data/configs/autotest_${prof}.adc"
        "data/configs/debug.adc"
        "data/configs/spark.adc"
        ".github/workflows/ci.yml"
        ".gitmodules"
        ".idea/runConfigurations/Build.xml"
        ".vscode/tasks.json"
        ".zed/settings.json"
        "dump-txt/reports/post-install.txt"
        "amu/config-amu/amu-config.toml"
        "amu/ide/universal/.gitignore.tpl"
    )
    if [[ "$prof" == "program" ]]; then
        req_files+=("src/main.adb" ".idea/runConfigurations/Run.xml" "src/example/autotest_${prof}_example.ads")
    fi
    for f in "${req_files[@]}"; do
        if [[ ! -f "$pdir/$f" ]]; then
            printf "\n\033[31mBŁĄD: Brak oczekiwanego pliku: %s\033[0m\n" "$f" >&2
            exit 1
        fi
    done
    [[ -s "$pdir/.gitmodules" ]] || { printf "\n\033[31mBŁĄD: Pusty .gitmodules!\033[0m\n" >&2; exit 1; }
    if [[ -d "$pdir/CHANGELOG" ]]; then
        printf "\n\033[31mBŁĄD: Katalog CHANGELOG/ nie został usunięty!\033[0m\n" >&2
        exit 1
    fi
    if ! grep -q "(AMU Engine)" "$pdir/amu/tools/00-core.mk"; then
        printf "\n\033[31mBŁĄD: Brak konwersji nagłówka na (AMU Engine)!\033[0m\n" >&2
        exit 1
    fi
    if grep -q "AMU Builder" "$pdir/amu/tools/00-core.mk"; then
        printf "\n\033[31mBŁĄD: W zainstalowanym Engine pozostał napis AMU Builder!\033[0m\n" >&2
        exit 1
    fi
    if [[ "$prof" == "program" ]] && grep -q "@MAIN_PROCEDURE@" "$pdir/src/main.adb"; then
        printf "\n\033[31mBŁĄD: Niepodmieniony @MAIN_PROCEDURE@ w main.adb!\033[0m\n" >&2
        exit 1
    fi
    printf " \033[32m[OK]\033[0m\n"

    printf "    [3/4] Test celów Engine (doctor, blokady Library, syntax)..."
    (
        cd "$pdir" || exit 1
        AMU_BANNER_SHOWN=1 make --no-print-directory doctor >/dev/null || exit 1
        AMU_BANNER_SHOWN=1 make --no-print-directory amu-doctor >/dev/null || exit 1
        AMU_BANNER_SHOWN=1 make --no-print-directory amu-info >/dev/null || exit 1
        AMU_IDE_SKIP_PLUGINS=1 AMU_NO_SAVE_PREF=1 AMU_BANNER_SHOWN=1 make --no-print-directory ide-setup IDE=jetbrains,vscode,zed AUTO=1 >/dev/null || exit 1
        [[ -f "dump-txt/reports/amu-info.txt" ]] || exit 1
        grep -q "(AMU Engine)" "dump-txt/reports/amu-info.txt" || exit 1
        if [[ "$prof" == "library" ]]; then
            run_out="$(AMU_BANNER_SHOWN=1 make --no-print-directory run)" || exit 1
            printf '%s' "$run_out" | grep -qiE "BIBLIOTEK|LIBRARY" || exit 1
            cov_out="$(AMU_BANNER_SHOWN=1 make --no-print-directory coverage-app)" || exit 1
            printf '%s' "$cov_out" | grep -qiE "BIBLIOTEK|LIBRARY" || exit 1
        fi
        if command -v alr >/dev/null 2>&1 && \
           alr exec -- command -v gprbuild >/dev/null 2>&1; then
            AMU_BANNER_SHOWN=1 make --no-print-directory syntax >/dev/null 2>&1 || true
        fi
    ) || {
        printf "\n\033[31mBŁĄD: Test celów Engine w %s nie powiódł się!\033[0m\n" "$prof" >&2
        exit 1
    }
    printf " \033[32m[OK]\033[0m\n"

    printf "    [4/4] Autotest silnika (make amu-self-test)..."
    (cd "$pdir" && AMU_BANNER_SHOWN=1 make --no-print-directory amu-self-test) >/dev/null 2>&1 \
        && printf " \033[32m[OK]\033[0m\n" \
        || {
            printf "\n\033[31mBŁĄD: make amu-self-test w %s nie powiódło się!\033[0m\n" "$prof" >&2
            exit 1
        }
}

test_profile program
test_profile library

printf "\033[32m==> SUKCES: Autotesty Buildera i Engine (Program + Library, %s) OK.\033[0m\n" \
    "$TEST_LANG"
