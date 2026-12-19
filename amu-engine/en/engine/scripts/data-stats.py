#!/usr/bin/env python3
#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Asset file count and total size calculator for data/ directory.
#  -----------------------------------------------------------------------------
#  PATH:             amu-engine/en/engine/scripts/data-stats.py
#  CREATED:          2026-12-14
#  =============================================================================

from pathlib import Path

data_dir = Path("data")
if not data_dir.is_dir():
    print("  Assets (data/)   : missing data/ directory")
else:
    files = [p for p in data_dir.rglob("*") if p.is_file() and p.name != ".gitkeep"]
    total_bytes = sum(p.stat().st_size for p in files)
    print(f"  Assets (data/)   : {len(files)} files | {total_bytes / 1024:.1f} KB")
