#!/usr/bin/env bash
#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Weryfikator parzystości językowej i składniowej amu-engine/pl <-> en.
#  -----------------------------------------------------------------------------
#  PATH:             amu-builder/amu-check-parity.sh
#  CREATED:          2026-12-18
#  =============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
AMU_ROOT="$(cd "$SCRIPT_DIR/.." && pwd -P)"

PL_DIR="$AMU_ROOT/amu-engine/pl"
EN_DIR="$AMU_ROOT/amu-engine/en"
BLD_DIR="$AMU_ROOT/amu-builder"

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

printf "  [1b/3] Kontrola niepustości sparowanych plików...\n"
EMPTY_MISMATCH=0
while IFS= read -r relf; do
    sz_pl=$(wc -c < "$PL_DIR/$relf" | tr -d " ")
    sz_en=$(wc -c < "$EN_DIR/$relf" | tr -d " ")
    if [[ ( "$sz_pl" -le 1 && "$sz_en" -gt 10 ) || ( "$sz_en" -le 1 && "$sz_pl" -gt 10 ) ]]; then
        printf "        \033[31m[BŁĄD] Pusty plik po jednej stronie: %s\033[0m\n" "$relf"
        EMPTY_MISMATCH=$((EMPTY_MISMATCH + 1))
    fi
done <<< "$PL_FILES"
[[ $EMPTY_MISMATCH -eq 0 ]] && printf "        \033[32m[OK] Brak pustych plików.\033[0m\n" || ERRORS=$((ERRORS + EMPTY_MISMATCH))

printf "  [2/3] Porównanie celów Makefile w modułach tools/...\n"
PL_TOOLS="$PL_DIR/engine/tools"
[[ -d "$PL_TOOLS" ]] || PL_TOOLS="$PL_DIR/amu/tools"
EN_TOOLS="$EN_DIR/engine/tools"
[[ -d "$EN_TOOLS" ]] || EN_TOOLS="$EN_DIR/amu/tools"

PL_TARGETS=$(grep -h '^## ' "$PL_TOOLS/"*.mk | cut -d: -f1 | sed 's/^## //' | sort -u)
EN_TARGETS=$(grep -h '^## ' "$EN_TOOLS/"*.mk | cut -d: -f1 | sed 's/^## //' | sort -u)

DIFF_TARGETS=$(comm -3 <(echo "$PL_TARGETS") <(echo "$EN_TARGETS") || true)
if [[ -z "$DIFF_TARGETS" ]]; then
    printf "        \033[32m[OK] Wszystkie cele Make są w 100%% sparowane.\033[0m\n"
else
    printf "        \033[31m[BŁĄD] Rozbieżności w celach Make:\033[0m\n%s\n" "$DIFF_TARGETS"
    ERRORS=$((ERRORS + 1))
fi

printf "  [3/3] Kontrola składni skryptów (.sh/.py) oraz nagłówków (AMU Builder)...\n"
BAD_SCRIPTS=0
PL_SCR="$PL_DIR/engine/scripts"; [[ -d "$PL_SCR" ]] || PL_SCR="$PL_DIR/amu/scripts"
EN_SCR="$EN_DIR/engine/scripts"; [[ -d "$EN_SCR" ]] || EN_SCR="$EN_DIR/amu/scripts"

while IFS= read -r shf; do
    if ! bash -n "$shf" >/dev/null 2>&1; then
        printf "        \033[31m[BŁĄD bash -n] %s\033[0m\n" "$shf"
        BAD_SCRIPTS=$((BAD_SCRIPTS + 1))
    fi
done < <(find "$BLD_DIR" "$PL_SCR" "$EN_SCR" -name "*.sh" | sort)

while IFS= read -r pyf; do
    if ! python3 -B -c "import ast, sys; ast.parse(open(sys.argv[1], encoding='utf-8').read())" "$pyf" >/dev/null 2>&1; then
        printf "        \033[31m[BŁĄD ast.parse] %s\033[0m\n" "$pyf"
        BAD_SCRIPTS=$((BAD_SCRIPTS + 1))
    fi
done < <(find "$BLD_DIR" "$PL_SCR" "$EN_SCR" -name "*.py" | sort)

ENG_PAT="^#[[:space:]]+PROJECT:.*\(AMU ""Engine\)"
if grep -rnE "$ENG_PAT" "$BLD_DIR" "$PL_DIR" "$EN_DIR" >/dev/null 2>&1; then
    printf "        \033[31m[BŁĄD] Wykryto nagłówek (AMU Engine) w źródłach Buildera!\033[0m\n"
    BAD_SCRIPTS=$((BAD_SCRIPTS + 1))
fi

BAD_PRINTF=$(grep -rnE 'printf[[:space:]]+"-' "$PL_TOOLS" "$EN_TOOLS" || true)
if [[ -n "$BAD_PRINTF" ]]; then
    printf "        \033[31m[BŁĄD] Niebezpieczne printf \"-...\" bez \"--\":\033[0m\n%s\n" "$BAD_PRINTF"
    BAD_SCRIPTS=$((BAD_SCRIPTS + 1))
fi
if [[ $BAD_SCRIPTS -eq 0 ]]; then
    printf "        \033[32m[OK] Składnia skryptów i nagłówki (AMU Builder) poprawne.\033[0m\n"
else
    ERRORS=$((ERRORS + BAD_SCRIPTS))
fi


printf "  [4/4] Kontrola struktury kodu Python (AST) oraz kluczy IDE JSON/XML...\n"
STRUCT_ERR=0
if ! python3 -B - "$PL_DIR" "$EN_DIR" <<'PYPAR'
import ast, json, sys, xml.etree.ElementTree as ET
from pathlib import Path

pl_dir, en_dir = Path(sys.argv[1]), Path(sys.argv[2])
errs = 0

def py_sigs(path: Path):
    tree = ast.parse(path.read_text(encoding="utf-8"))
    return sorted(
        (n.name, [a.arg for a in n.args.args])
        for n in ast.walk(tree) if isinstance(n, ast.FunctionDef)
    )

for p_py in sorted((pl_dir / "engine" / "scripts").glob("*.py")):
    e_py = en_dir / "engine" / "scripts" / p_py.name
    if py_sigs(p_py) != py_sigs(e_py):
        print(f"        [BŁĄD AST] Różne funkcje w {p_py.name}")
        errs += 1

for p_json in sorted((pl_dir / "ide" / "profiles").rglob("*.json.tpl")):
    e_json = en_dir / "ide" / "profiles" / p_json.relative_to(pl_dir / "ide" / "profiles")
    pj, ej = json.loads(p_json.read_text(encoding="utf-8")), json.loads(e_json.read_text(encoding="utf-8"))
    if type(pj) is not type(ej) or (isinstance(pj, dict) and set(pj.keys()) != set(ej.keys())) or (isinstance(pj, list) and len(pj) != len(ej)):
        print(f"        [BŁĄD JSON] Różna struktura {p_json.name}")
        errs += 1

for p_xml in sorted((pl_dir / "ide" / "profiles").rglob("*.xml.tpl")):
    e_xml = en_dir / "ide" / "profiles" / p_xml.relative_to(pl_dir / "ide" / "profiles")
    pt, et = ET.fromstring(p_xml.read_text(encoding="utf-8")), ET.fromstring(e_xml.read_text(encoding="utf-8"))
    if [el.tag for el in pt.iter()] != [el.tag for el in et.iter()]:
        print(f"        [BŁĄD XML] Różne tagi w {p_xml.name}")
        errs += 1

raise SystemExit(1 if errs else 0)
PYPAR
then
    STRUCT_ERR=1
fi
if [[ $STRUCT_ERR -eq 0 ]]; then
    printf "        \033[32m[OK] Struktura kodu AST oraz klucze JSON/XML zgodne w 100%%.\033[0m\n"
else
    ERRORS=$((ERRORS + 1))
fi

printf "  [5/5] Kontrola zgodnosci liczby celow Make z dokumentacja...\n"
DOC_ERR=0
if ! python3 -B - "$AMU_ROOT" "$PL_TOOLS" <<'PYDOC'
import re, sys
from pathlib import Path

root, tools_dir = Path(sys.argv[1]), Path(sys.argv[2])
total = 0
for mk in sorted(tools_dir.glob("*.mk")):
    total += len(re.findall(r"^##\s+[a-zA-Z0-9_%-]+:", mk.read_text(encoding="utf-8"), flags=re.M))

checks = [
    (root / "docs/pl/COMMANDS.md", f"{total} celów", "docs/pl/COMMANDS.md"),
    (root / "docs/en/COMMANDS.md", f"{total} targets", "docs/en/COMMANDS.md"),
    (root / "README.md", f"{total} celów", "README.md"),
    (root / "README_EN.md", f"{total} Make targets", "README_EN.md"),
]
errs = 0
for fp, needle, lbl in checks:
    if not fp.is_file():
        print(f"        [BŁĄD DOC] Brak pliku: {lbl}")
        errs += 1
        continue
    if needle not in fp.read_text(encoding="utf-8"):
        print(f"        [BŁĄD DOC] {lbl} nie zawiera aktualnej liczby '{needle}'")
        errs += 1
if errs == 0:
    print(f"        [OK] Dokumentacja zgodna z liczba celow Make ({total}).")
raise SystemExit(1 if errs else 0)
PYDOC
then
    DOC_ERR=1
fi
if [[ $DOC_ERR -ne 0 ]]; then
    ERRORS=$((ERRORS + 1))
fi

echo "----------------------------------------------------------------------"
if [[ $ERRORS -eq 0 ]]; then
    printf "\033[32m==> SUKCES: Pełna zgodność parzystości i składni PL/EN.\033[0m\n"
else
    printf "\033[31m==> BŁĄD: Wykryto niespójności (liczba błędów: %s)!\033[0m\n" "$ERRORS" >&2
    exit 1
fi
