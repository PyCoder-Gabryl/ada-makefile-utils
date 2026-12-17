#!/usr/bin/env python3
from pathlib import Path

data_dir = Path("data")
if not data_dir.is_dir():
    print("  Zasoby (data/)   : brak katalogu data/")
else:
    files = [p for p in data_dir.rglob("*") if p.is_file() and p.name != ".gitkeep"]
    total_bytes = sum(p.stat().st_size for p in files)
    print(f"  Zasoby (data/)   : {len(files)} plików | {total_bytes / 1024:.1f} KB")
