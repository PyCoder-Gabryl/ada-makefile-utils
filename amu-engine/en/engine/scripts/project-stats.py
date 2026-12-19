#!/usr/bin/env python3
#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Ada source code and unit test statistics analyzer (src/ and tests/).
#  -----------------------------------------------------------------------------
#  PATH:             amu-engine/en/engine/scripts/project-stats.py
#  CREATED:          2026-12-14
#  =============================================================================

from pathlib import Path


def count_ada(root: Path):
    files = sorted([p for p in root.rglob("*") if p.suffix in (".ads", ".adb")])
    total_lines = code_lines = comment_lines = spark_units = 0
    for f in files:
        text = f.read_text(encoding="utf-8", errors="replace")
        if "SPARK_Mode" in text:
            spark_units += 1
        for line in text.splitlines():
            total_lines += 1
            s = line.strip()
            if not s:
                continue
            if s.startswith("--"):
                comment_lines += 1
            else:
                code_lines += 1
    return len(files), total_lines, code_lines, comment_lines, spark_units


src_stats = count_ada(Path("src")) if Path("src").is_dir() else (0, 0, 0, 0, 0)
tst_stats = count_ada(Path("tests")) if Path("tests").is_dir() else (0, 0, 0, 0, 0)

print(
    f"  Ada src (src/)   : {src_stats[0]} files | {src_stats[1]} lines "
    f"(code: {src_stats[2]}, comments: {src_stats[3]}, SPARK: {src_stats[4]})"
)
print(
    f"  Tests (tests/)   : {tst_stats[0]} files | {tst_stats[1]} lines "
    f"(code: {tst_stats[2]}, comments: {tst_stats[3]})"
)
