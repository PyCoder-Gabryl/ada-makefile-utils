#!/usr/bin/env python3
#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Generator tabeli podsumowania wynikow gnatprove (Proved/Flow/Unproved/Timeout).
#  -----------------------------------------------------------------------------
#  PATH:             amu-engine/pl/engine/scripts/amu-spark-summary.py
#  CREATED:          2026-12-24
#  =============================================================================

"""Parser i tabela podsumowania dla wynikow gnatprove (SPARK L1..L3)."""

from __future__ import annotations

import argparse
import json
import re
from pathlib import Path


def _collect_counts(work_dir: Path, report_path: Path | None) -> dict[str, int]:
    counts = {"proved": 0, "flow": 0, "unproved": 0, "timeout": 0}
    out_files = sorted(work_dir.glob("obj/**/gnatprove/gnatprove.out"))
    if out_files:
        for fp in out_files:
            try:
                data = json.loads(fp.read_text(encoding="utf-8", errors="replace"))
            except Exception:
                continue
            for item in data.get("proof", []):
                rule = str(item.get("rule", "")).lower()
                res = str(item.get("result", "")).lower()
                if "timeout" in res:
                    counts["timeout"] += 1
                elif res == "valid" or "proved" in res:
                    counts["proved"] += 1
                elif rule:
                    counts["unproved"] += 1
            for item in data.get("flow", []):
                sev = str(item.get("severity", "")).lower()
                if sev in ("info", ""):
                    counts["flow"] += 1
                else:
                    counts["unproved"] += 1
        return counts

    if report_path is not None and report_path.is_file():
        for raw in report_path.read_text(encoding="utf-8", errors="replace").splitlines():
            low = raw.lower()
            if "timeout" in low or "step limit" in low:
                counts["timeout"] += 1
            elif ": info:" in low and "proved" in low:
                counts["proved"] += 1
            elif ": info:" in low and ("flow" in low or "initialized" in low):
                counts["flow"] += 1
            elif any(sev in low for sev in (": medium:", ": high:", ": low:", "might fail", "not proved")):
                counts["unproved"] += 1
    return counts


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--work-dir", default=".")
    parser.add_argument("--level", default="L1")
    parser.add_argument("--report", default="")
    args = parser.parse_args()

    work_dir = Path(args.work_dir).resolve()
    rep_p = Path(args.report) if args.report else None
    c = _collect_counts(work_dir, rep_p)
    total = c["proved"] + c["flow"] + c["unproved"] + c["timeout"]
    if total == 0 and (rep_p is None or not rep_p.is_file()):
        return 0

    lvl = args.level.upper()
    border = "+------------+--------+--------+----------+---------+"
    hdr = f"| SPARK {lvl:<4} | Proved | Flow   | Unproved | Timeout |"
    row = f"| Wyniki     | {c['proved']:>6} | {c['flow']:>6} | {c['unproved']:>8} | {c['timeout']:>7} |"
    table = "\n".join(["", border, hdr, border, row, border])
    print(table)
    if rep_p is not None and rep_p.is_file():
        with rep_p.open("a", encoding="utf-8") as fh:
            fh.write(table + "\n")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
