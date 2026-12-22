#!/usr/bin/env python3
#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Detailed Ada source code and language construct statistics (src/ + tests/).
#  -----------------------------------------------------------------------------
#  PATH:             amu-engine/en/engine/scripts/project-stats.py
#  CREATED:          2026-12-20
#  =============================================================================

import argparse
import re
from pathlib import Path

LANG = "en"
ADA_EXTS = {".ads", ".adb"}
SKIP_DIRS = {"obj", "bin", "lib", "alire", "gnatcov_rts", "gnatcov-instr", ".git"}


def clean_line(line: str) -> str:
    res, in_str, i = [], False, 0
    while i < len(line):
        ch = line[i]
        if ch == '"':
            res.append(ch)
            if in_str and i + 1 < len(line) and line[i + 1] == '"':
                res.append('"')
                i += 2
                continue
            in_str = not in_str
        elif not in_str and line[i:i + 2] == "--":
            break
        else:
            res.append(ch)
        i += 1
    return "".join(res)


def remove_strings(source: str) -> str:
    return re.sub(r'"(?:""|[^"])*"', '""', source)


def collect_ada(tree_dir: Path) -> dict:
    files = sorted(p for p in tree_dir.rglob("*") if p.is_file() and p.suffix.lower() in ADA_EXTS and not any(x in SKIP_DIRS for x in p.relative_to(tree_dir).parts)) if tree_dir.is_dir() else []
    dirs = sum(1 for p in tree_dir.rglob("*") if p.is_dir() and not any(x in SKIP_DIRS for x in p.relative_to(tree_dir).parts)) if tree_dir.is_dir() else 0
    code_l = comm_l = empty_l = tot_l = tot_b = spark_u = 0
    chunks, sizes = [], {}
    for fp in files:
        tot_b += fp.stat().st_size
        raw = fp.read_text(encoding="utf-8", errors="replace")
        if "SPARK_Mode" in raw:
            spark_u += 1
        lines = raw.splitlines()
        sizes[fp] = len(lines)
        for line in lines:
            tot_l += 1
            if not line.strip():
                empty_l += 1
                continue
            cleaned = clean_line(line)
            if not cleaned.strip():
                comm_l += 1
            else:
                code_l += 1
                chunks.append(cleaned)
    return {
        "files": files, "dirs": dirs, "code_l": code_l, "comm_l": comm_l,
        "empty_l": empty_l, "tot_l": tot_l, "tot_b": tot_b, "spark_u": spark_u,
        "chunks": chunks, "sizes": sizes,
    }


def print_ada_report(base: Path, short: bool) -> None:
    src = collect_ada(base / "src")
    tst = collect_ada(base / "tests")
    if short:
        if LANG == "pl":
            print(f"  Kod Ada (src/)   : {len(src['files'])} plików | {src['tot_l']} linii (kod: {src['code_l']}, kom.: {src['comm_l']}, SPARK: {src['spark_u']})")
            print(f"  Testy (tests/)   : {len(tst['files'])} plików | {tst['tot_l']} linii (kod: {tst['code_l']}, kom.: {tst['comm_l']})")
        else:
            print(f"  Ada src (src/)   : {len(src['files'])} files | {src['tot_l']} lines (code: {src['code_l']}, comments: {src['comm_l']}, SPARK: {src['spark_u']})")
            print(f"  Tests (tests/)   : {len(tst['files'])} files | {tst['tot_l']} lines (code: {tst['code_l']}, comments: {tst['comm_l']})")
        return

    all_files = src["files"] + tst["files"]
    ads_n = sum(1 for f in all_files if f.suffix.lower() == ".ads")
    adb_n = sum(1 for f in all_files if f.suffix.lower() == ".adb")
    tot_l = src["tot_l"] + tst["tot_l"]
    code_l = src["code_l"] + tst["code_l"]
    comm_l = src["comm_l"] + tst["comm_l"]
    empty_l = src["empty_l"] + tst["empty_l"]
    tot_b = src["tot_b"] + tst["tot_b"]
    all_sizes = {**src["sizes"], **tst["sizes"]}
    biggest = max(all_sizes, key=all_sizes.get) if all_sizes else None

    code_txt = remove_strings("\n".join(src["chunks"] + tst["chunks"]))
    def cnt(pat: str) -> int:
        return len(re.findall(pat, code_txt, re.IGNORECASE))

    constructs = [
        ("Package declarations" if LANG == "en" else "Deklaracje pakietów (.ads)", cnt(r"\bpackage\s+(?!body\b)[a-z][\w.]*\s+(?:is|renames|new)\b")),
        ("Package bodies" if LANG == "en" else "Treści pakietów (.adb)", cnt(r"\bpackage\s+body\s+[a-z][\w.]*\s+is\b")),
        ("Procedures" if LANG == "en" else "Procedury", cnt(r"\bprocedure\b")),
        ("Functions" if LANG == "en" else "Funkcje", cnt(r"\bfunction\b")),
        ("Types" if LANG == "en" else "Typy", cnt(r"\btype\b")),
        ("Subtypes" if LANG == "en" else "Podtypy", cnt(r"\bsubtype\b")),
        ("Records" if LANG == "en" else "Rekordy", cnt(r"\brecord\b")),
        ("Generics" if LANG == "en" else "Jednostki ogólne (generic)", cnt(r"\bgeneric\b")),
        ("Tasks" if LANG == "en" else "Zadania (task)", cnt(r"\btask\b")),
        ("Protected types" if LANG == "en" else "Obiekty chronione", cnt(r"\bprotected\b")),
        ("Exceptions" if LANG == "en" else "Deklaracje wyjątków", cnt(r"\b[a-z][\w]*\s*:\s*exception\b")),
        ("Pragmas" if LANG == "en" else "Pragmy", cnt(r"\bpragma\b")),
        ("With clauses" if LANG == "en" else "Zależności (with)", cnt(r"\bwith\b")),
        ("Use clauses" if LANG == "en" else "Klauzule (use)", cnt(r"\buse\b")),
        ("Loops" if LANG == "en" else "Pętle (loop)", cnt(r"\bloop\b")),
        ("If statements" if LANG == "en" else "Instrukcje if", cnt(r"\bif\b")),
        ("Case statements" if LANG == "en" else "Instrukcje case", cnt(r"\bcase\b")),
        ("Return statements" if LANG == "en" else "Powroty (return)", cnt(r"\breturn\b")),
        ("Raise statements" if LANG == "en" else "Wywołania raise", cnt(r"\braise\b")),
    ]

    title = "STATYSTYKI PROJEKTU ADA (src/ + tests/)" if LANG == "pl" else "ADA PROJECT STATISTICS (src/ + tests/)"
    print("\n" + "=" * 54 + f"\n  {title}\n" + "=" * 54)
    print(f"  {'Pliki .ads / .adb' if LANG == 'pl' else 'ADS / ADB files':<28}: {ads_n} / {adb_n} (razem: {len(all_files)})")
    print(f"  {'Jednostki ze SPARK_Mode' if LANG == 'pl' else 'SPARK_Mode units':<28}: {src['spark_u']}")
    print(f"  {'Linie (kod/kom./puste/razem)' if LANG == 'pl' else 'Lines (code/comm/empty/tot)':<28}: {code_l} / {comm_l} / {empty_l} / {tot_l}")
    pct_c = (code_l / tot_l * 100) if tot_l else 0.0
    pct_m = (comm_l / tot_l * 100) if tot_l else 0.0
    avg_l = (tot_l / len(all_files)) if all_files else 0.0
    print(f"  {'Udział kodu / komentarzy' if LANG == 'pl' else 'Code / Comment ratio':<28}: {pct_c:.1f}% / {pct_m:.1f}% (avg: {avg_l:.1f} l/plik)")
    print(f"  {'Rozmiar źródeł' if LANG == 'pl' else 'Source size':<28}: {tot_b / 1024:.2f} KB ({tot_b} B)")
    if biggest:
        print(f"  {'Największy plik' if LANG == 'pl' else 'Largest file':<28}: {biggest.relative_to(base)} ({all_sizes[biggest]} l.)")
    print("\n  " + ("KONSTRUKCJE JĘZYKA ADA:" if LANG == "pl" else "ADA LANGUAGE CONSTRUCTS:"))
    print("  " + "-" * 50)
    for k, v in constructs:
        print(f"  {k:<32}: {v:>8}")
    print("=" * 54 + "\n")


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--short", action="store_true")
    args = ap.parse_args()
    print_ada_report(Path.cwd(), args.short)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
