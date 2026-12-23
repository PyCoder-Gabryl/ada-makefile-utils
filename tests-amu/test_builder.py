#!/usr/bin/env python3
"""Testy trybu AMU Builder (amu-dev.mk)."""

from __future__ import annotations

from lib_sandbox import AMU_ROOT, copy_amu_repo, run_cmd, sandbox_dir


def run_suite(lang: str = "both", keep_on_fail: bool = False) -> list[str]:
    results: list[str] = []

    run_cmd(["make", "--no-print-directory", "check-parity"], cwd=AMU_ROOT)
    results.append("builder:check-parity")

    with sandbox_dir("amu-tb-", keep_on_fail) as tmp:
        repo = copy_amu_repo(tmp / "builder_copy")
        run_cmd(["make", "--no-print-directory", "amu-status"], cwd=repo)
        results.append("builder:amu-status")

        out_info = tmp / "info.txt"
        run_cmd(["make", "--no-print-directory", "amu-info", f"OUT={out_info}"], cwd=repo)
        assert out_info.is_file() and out_info.stat().st_size > 100
        results.append("builder:amu-info")

        run_cmd(["make", "--no-print-directory", "amu-doctor"], cwd=repo)
        results.append("builder:amu-doctor")

        run_cmd(["make", "--no-print-directory", "dump-builder-tree"], cwd=repo)
        assert (repo / "dump-txt/snapshots/dump-builder-tree.txt").is_file()
        results.append("builder:dump-builder-tree")

    return results
