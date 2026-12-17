#!/usr/bin/env bash
#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Weryfikator parzystości strukturalnej i celów Make (pl/ <-> en/).
#  -----------------------------------------------------------------------------
#  PATH:             scripts/amu-check-parity.sh
#  CREATED:          2026-12-14
#  =============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
AMU_ROOT="$(cd "$SCRIPT_DIR/.." && pwd -P)"

PL_DIR="$AMU_ROOT/pl"
EN_DIR="$AMU_ROOT/en"

printf "\033[36m======================================================================\n"
printf "         KONTROLA PARZYSTOŚCI JĘZYKOWEJ AMU (pl/ <-> en/)             \n"
printf "======================================================================\033[0m\n"

ERRORS=0

printf "  [1/3] Porównanie drzewa plików...\n"
PL_FILES=$(cd "$PL_DIR" && find . -type f ! -path '*/__pycache__/*' ! -name '*.pyc' ! -name '.DS_Store' | sort)
EN_FILES=$(cd "$EN_DIR" && find . -type f ! -path '*/__pycache__/*' ! -name '*.pyc' ! -name '.DS_Store' | sort)

DIFF_FILES=$(comm -3 <(echo "$PL_FILES") <(echo "$EN_FILES") || true)
if [[ -z "$DIFF_FILES" ]]; then
    printf "        \033[32m[OK] Wszystkie pliki są w 100%% sparowane (pl/ i en/).\033[0m\n"
else
    printf "        \033[31m[BŁĄD] Różnice w strukturze plików:\033[0m\n%s\n" "$DIFF_FILES"
    ERRORS=$((ERRORS + 1))
fi

printf "  [2/3] Porównanie celów Makefile w modułach tools/...\n"
PL_TARGETS=$(grep -h '^## ' "$PL_DIR/amu/tools/"*.mk | cut -d: -f1 | sed 's/^## //' | sort -u)
EN_TARGETS=$(grep -h '^## ' "$EN_DIR/amu/tools/"*.mk | cut -d: -f1 | sed 's/^## //' | sort -u)

DIFF_TARGETS=$(comm -3 <(echo "$PL_TARGETS") <(echo "$EN_TARGETS") || true)
if [[ -z "$DIFF_TARGETS" ]]; then
    printf "        \033[32m[OK] Wszystkie cele Make są w 100%% sparowane.\033[0m\n"
else
    printf "        \033[31m[BŁĄD] Rozbieżności w celach Make:\033[0m\n%s\n" "$DIFF_TARGETS"
    ERRORS=$((ERRORS + 1))
fi

printf "  [3/3] Kontrola składni skryptów (.sh/.py) oraz nagłówków (AMU Builder)...\n"
BAD_SCRIPTS=0
while IFS= read -r shf; do
    if ! bash -n "$shf" >/dev/null 2>&1; then
        printf "        \033[31m[BŁĄD bash -n] %s\033[0m\n" "$shf"
        BAD_SCRIPTS=$((BAD_SCRIPTS + 1))
    fi
done < <(find "$AMU_ROOT/scripts" "$PL_DIR/amu/scripts" "$EN_DIR/amu/scripts" -name "*.sh" | sort)

while IFS= read -r pyf; do
    if ! python3 -B -c "import ast, sys; ast.parse(open(sys.argv[1], encoding='utf-8').read())" "$pyf" >/dev/null 2>&1; then
        printf "        \033[31m[BŁĄD ast.parse] %s\033[0m\n" "$pyf"
        BAD_SCRIPTS=$((BAD_SCRIPTS + 1))
    fi
done < <(find "$AMU_ROOT/scripts" "$PL_DIR/amu/scripts" "$EN_DIR/amu/scripts" -name "*.py" | sort)

ENG_PAT="^#[[:space:]]+PROJECT:.*\(AMU ""Engine\)"
if grep -rnE "$ENG_PAT" "$AMU_ROOT/scripts" "$PL_DIR/amu" "$EN_DIR/amu" >/dev/null 2>&1; then
    printf "        \033[31m[BŁĄD] Wykryto nagłówek (AMU Engine) w źródłach Buildera!\033[0m\n"
    BAD_SCRIPTS=$((BAD_SCRIPTS + 1))
fi

if [[ $BAD_SCRIPTS -eq 0 ]]; then
    printf "        \033[32m[OK] Składnia skryptów i nagłówki (AMU Builder) poprawne.\033[0m\n"
else
    ERRORS=$((ERRORS + BAD_SCRIPTS))
fi

echo "----------------------------------------------------------------------"
if [[ $ERRORS -eq 0 ]]; then
    printf "\033[32m==> SUKCES: Pełna zgodność parzystości i składni PL/EN.\033[0m\n"
else
    printf "\033[31m==> BŁĄD: Wykryto niespójności (liczba błędów: %s)!\033[0m\n" "$ERRORS" >&2
    exit 1
fi
