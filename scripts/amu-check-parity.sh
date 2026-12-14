#!/usr/bin/env bash
set -euo pipefail

#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Weryfikator parzystości strukturalnej i celów (pl/ vs en/).
#  =============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
AMU_ROOT="$(cd "$SCRIPT_DIR/.." && pwd -P)"

PL_DIR="$AMU_ROOT/pl"
EN_DIR="$AMU_ROOT/en"

printf "\033[36m======================================================================\n"
printf "         KONTROLA PARZYSTOŚCI JĘZYKOWEJ AMU (pl/ <-> en/)             \n"
printf "======================================================================\033[0m\n"

ERRORS=0

printf "  [1/2] Porównanie drzewa plików...\n"
PL_FILES=$(cd "$PL_DIR" && find . -type f | sort)
EN_FILES=$(cd "$EN_DIR" && find . -type f | sort)

DIFF_FILES=$(comm -3 <(echo "$PL_FILES") <(echo "$EN_FILES") || true)
if [[ -z "$DIFF_FILES" ]]; then
    printf "        \033[32m[OK] Wszystkie pliki są w 100%% sparowane (pl/ i en/).\033[0m\n"
else
    printf "        \033[31m[BŁĄD] Różnice w strukturze plików:\033[0m\n%s\n" "$DIFF_FILES"
    ERRORS=$((ERRORS + 1))
fi

printf "  [2/2] Porównanie celów Makefile w modułach tools/...\n"
PL_TARGETS=$(grep -h '^## ' "$PL_DIR/amu/tools/"*.mk | cut -d: -f1 | sed 's/^## //' | sort -u)
EN_TARGETS=$(grep -h '^## ' "$EN_DIR/amu/tools/"*.mk | cut -d: -f1 | sed 's/^## //' | sort -u)

DIFF_TARGETS=$(comm -3 <(echo "$PL_TARGETS") <(echo "$EN_TARGETS") || true)
if [[ -z "$DIFF_TARGETS" ]]; then
    printf "        \033[32m[OK] Wszystkie cele Make są w 100%% sparowane.\033[0m\n"
else
    printf "        \033[31m[BŁĄD] Rozbieżności w celach Make:\033[0m\n%s\n" "$DIFF_TARGETS"
    ERRORS=$((ERRORS + 1))
fi

echo "----------------------------------------------------------------------"
if [[ $ERRORS -eq 0 ]]; then
    printf "\033[32m==> SUKCES: Pełna zgodność parzystości między wersją PL i EN.\033[0m\n"
else
    printf "\033[31m==> BŁĄD: Wykryto niespójności w parzystości językowej!\033[0m\n" >&2
    exit 1
fi
