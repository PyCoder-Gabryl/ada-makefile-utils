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
trap cleanup EXIT INT TERM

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
        st_out="$(AMU_BANNER_SHOWN=1 make --no-print-directory stats)" || exit 1
        if printf "%s" "$st_out" | grep -q "b__test_runner"; then printf "BŁĄD: stats zlicza tests/obj!\n" >&2; exit 1; fi
        AMU_BANNER_SHOWN=1 make --no-print-directory dump-src-data >/dev/null || exit 1
        if command -v zip >/dev/null 2>&1; then
            AMU_BANNER_SHOWN=1 make --no-print-directory package >/dev/null || exit 1
            ls dist/*.zip >/dev/null 2>&1 || exit 1
        fi

        python3 -B amu/scripts/update-project-meta.py --project-dir "$pdir" --author "New Author" --license "MIT" --non-interactive >/dev/null || exit 1
        grep -q 'licenses = "MIT"' "$pdir/alire.toml" || exit 1
        grep -q "AMU Engine" "$pdir/amu/tools/00-core.mk" || exit 1

        AMU_IDE_SKIP_PLUGINS=1 AMU_NO_SAVE_PREF=1 AMU_BANNER_SHOWN=1 make --no-print-directory ide-setup IDE=jetbrains,vscode,zed AUTO=1 >/dev/null || exit 1
        if [[ "$prof" == "program" ]]; then
            h_all="$(AMU_BANNER_SHOWN=1 make --no-print-directory help-all)"
            if printf '%s' "$h_all" | grep -qE "init-example|help-example|example-"; then
                printf "\n\033[31mBŁĄD: Program nie powinien pokazywać celów example-*!\033[0m\n" >&2
                exit 1
            fi
        fi
        if [[ "$prof" == "library" ]]; then
            [[ -f "example/alire.toml" && -f "example/src/main.adb" ]] || exit 1
            [[ -f ".idea/runConfigurations/Example_Run.xml" ]] || exit 1
            if AMU_BANNER_SHOWN=1 make --no-print-directory example-git-init >/dev/null 2>&1; then
                printf "\n\033[31mBŁĄD: example-git-init powinien być zablokowany!\033[0m\n" >&2
                exit 1
            fi
            AMU_BANNER_SHOWN=1 make --no-print-directory dump-src >/dev/null || exit 1
            AMU_BANNER_SHOWN=1 make --no-print-directory example-dump-src >/dev/null || exit 1
            [[ -f "dump-txt/snapshots/library/src.txt" && -f "dump-txt/snapshots/example/src.txt" ]] || exit 1
            AMU_FORCE_EXAMPLE=1 AMU_BANNER_SHOWN=1 make --no-print-directory init-example >/dev/null || exit 1
            ls dump-txt/backup/*/example/alire.toml >/dev/null 2>&1 || exit 1
        fi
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

test_attach_legacy() {
    local ldir="$TEST_DIR/legacy_ada"
    mkdir -p "$ldir/src" "$ldir/my-custom-mk"
    printf 'project Old_App is\n   for Source_Dirs use ("src");\nend Old_App;\n' > "$ldir/old_app.gpr"
    printf 'all:\n\t@echo old\n' > "$ldir/Makefile"
    printf 'OLD=1\n' > "$ldir/my-custom-mk/helper.mk"
    printf '*.o\n/config/\nmy_secret.txt\n' > "$ldir/.gitignore"
    printf '%s\n' '-- legacy code' > "$ldir/src/main.adb"
    printf "    [attach] Test wpinania AMU w stary projekt Ada..."
    (
        cd "$AMU_ROOT"
        export LANG_CHOICE="$TEST_LANG" AMU_NONINTERACTIVE=1 AMU_ARCHIVE_MODE=move
        export AMU_GITIGNORE_MODE=merge-new AMU_IDE="jetbrains,vscode,zed"
        export AMU_IDE_SKIP_PLUGINS=1 AMU_NO_SAVE_PREF=1
        printf 'T\n' | bash "$AMU_ROOT/amu-builder/amu-install.sh" "$ldir"
    ) >"$TEST_DIR/attach.log" 2>&1 || { tail -n 25 "$TEST_DIR/attach.log" >&2; exit 1; }
    [[ ! -d "$ldir/my-custom-mk" ]] || exit 1
    ls "$ldir"/dump-txt/backup/*/my-custom-mk/helper.mk >/dev/null 2>&1 || exit 1
    ls "$ldir"/dump-txt/backup/*/Makefile >/dev/null 2>&1 || exit 1
    grep -q "my_secret.txt" "$ldir/.gitignore" && grep -q "^config/$" "$ldir/.gitignore" || exit 1
    grep -q "legacy code" "$ldir/src/main.adb" || exit 1
    [[ -f "$ldir/.editorconfig" && -f "$ldir/.idea/runConfigurations/Build.xml" ]] || exit 1
    grep -q "BUILD_MODE" "$ldir/dump-txt/reports/post-install.txt" || exit 1
    printf " \033[32m[OK]\033[0m\n"
}

test_attach_legacy


printf "\033[32m==> SUKCES: Autotesty Buildera i Engine (Program + Library, %s) OK.\033[0m\n" \
    "$TEST_LANG"
