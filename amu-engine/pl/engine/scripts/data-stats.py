#!/usr/bin/env python3
#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Szczegółowe statystyki zasobów w katalogu data/ (tekstowe/binarne/rozszerzenia).
#  -----------------------------------------------------------------------------
#  PATH:             amu-engine/pl/engine/scripts/data-stats.py
#  CREATED:          2026-12-20
#  =============================================================================

import argparse
from collections import defaultdict
from pathlib import Path

LANG = "pl"
SKIP_FILES = {".gitkeep", ".DS_Store"}


def is_text_file(path: Path) -> bool:
    try:
        sample = path.read_bytes()[:8192]
        if not sample:
            return True
        if b"\x00" in sample:
            return False
        sample.decode("utf-8")
        return True
    except (UnicodeDecodeError, OSError):
        return False


def format_size(size: int) -> str:
    val = float(size)
    for unit in ("B", "KB", "MB", "GB"):
        if val < 1024 or unit == "GB":
            return f"{val:,.1f} {unit}"
        val /= 1024
    return f"{size} B"


def collect_data(data_dir: Path) -> dict | None:
    if not data_dir.is_dir():
        return None
    files = sorted(p for p in data_dir.rglob("*") if p.is_file() and p.name not in SKIP_FILES)
    dirs = sum(1 for p in data_dir.rglob("*") if p.is_dir())
    tot_b = txt_b = bin_b = txt_f = bin_f = empty_f = tot_l = empty_l = chars = 0
    exts = defaultdict(lambda: {"files": 0, "bytes": 0, "text": 0, "binary": 0})
    biggest, big_sz = None, -1
    for p in files:
        sz = p.stat().st_size
        tot_b += sz
        ext = p.suffix.lower() or "[brak]"
        exts[ext]["files"] += 1
        exts[ext]["bytes"] += sz
        if sz > big_sz:
            big_sz, biggest = sz, p
        if sz == 0:
            empty_f += 1
        if is_text_file(p):
            txt_f += 1; txt_b += sz; exts[ext]["text"] += 1
            for line in p.read_text(encoding="utf-8-sig", errors="replace").splitlines():
                tot_l += 1
                chars += len(line)
                if not line.strip():
                    empty_l += 1
        else:
            bin_f += 1; bin_b += sz; exts[ext]["binary"] += 1
    return {
        "files": files, "dirs": dirs, "tot_b": tot_b, "txt_b": txt_b, "bin_b": bin_b,
        "txt_f": txt_f, "bin_f": bin_f, "empty_f": empty_f, "tot_l": tot_l,
        "empty_l": empty_l, "chars": chars, "exts": exts, "biggest": biggest, "big_sz": big_sz,
    }


def print_data_report(base: Path, short: bool) -> None:
    data_dir = base / "data"
    d = collect_data(data_dir)
    if d is None:
        print("  Zasoby (data/)   : brak katalogu data/" if LANG == "pl" else "  Assets (data/)   : missing data/ directory")
        return
    if short:
        n = len(d["files"])
        print(f"  Zasoby (data/)   : {n} plików | {d['tot_b'] / 1024:.1f} KB" if LANG == "pl" else f"  Assets (data/)   : {n} files | {d['tot_b'] / 1024:.1f} KB")
        return

    title = "STATYSTYKI ZASOBÓW (data/)" if LANG == "pl" else "DATA DIRECTORY STATISTICS (data/)"
    print("=" * 58 + f"\n  {title}\n" + "=" * 58)
    print(f"  {'Pliki / Katalogi' if LANG == 'pl' else 'Files / Dirs':<26}: {len(d['files'])} / {d['dirs']} (txt: {d['txt_f']}, bin: {d['bin_f']}, puste: {d['empty_f']})")
    print(f"  {'Rozmiar łączny' if LANG == 'pl' else 'Total size':<26}: {format_size(d['tot_b'])} (txt: {format_size(d['txt_b'])}, bin: {format_size(d['bin_b'])})")
    print(f"  {'Linie / Znaki' if LANG == 'pl' else 'Lines / Characters':<26}: {d['tot_l']} / {d['chars']}")
    if d["biggest"]:
        print(f"  {'Największy plik' if LANG == 'pl' else 'Largest file':<26}: {d['biggest'].relative_to(base)} ({format_size(d['big_sz'])})")
    print("\n  " + f"{'Rozszerzenie' if LANG == 'pl' else 'Extension':<18}{'Pliki' if LANG == 'pl' else 'Files':>8}{'Rozmiar' if LANG == 'pl' else 'Size':>12}{'Txt':>8}{'Bin':>8}")
    print("  " + "-" * 54)
    for ext, info in sorted(d["exts"].items()):
        print(f"  {ext:<18}{info['files']:>8}{format_size(info['bytes']):>12}{info['text']:>8}{info['binary']:>8}")
    print("=" * 58 + "\n")


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--short", action="store_true")
    args = ap.parse_args()
    print_data_report(Path.cwd(), args.short)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
