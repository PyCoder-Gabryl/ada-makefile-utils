#!/usr/bin/env python3
#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Kalkulator statystyk liczby plików i rozmiaru zasobów w data/.
#  -----------------------------------------------------------------------------
#  PATH:             amu-engine/pl/engine/scripts/data-stats.py
#  CREATED:          2026-12-14
#  =============================================================================

from pathlib import Path

data_dir = Path("data")
if not data_dir.is_dir():
    print("  Zasoby (data/)   : brak katalogu data/")
else:
    files = [p for p in data_dir.rglob("*") if p.is_file() and p.name != ".gitkeep"]
    total_bytes = sum(p.stat().st_size for p in files)
    print(f"  Zasoby (data/)   : {len(files)} plików | {total_bytes / 1024:.1f} KB")
