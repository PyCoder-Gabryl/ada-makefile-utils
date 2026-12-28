#!/usr/bin/env python3
"""Testy migracji amu-migrate.py (legacy v1, v2 MAJOR, v3 compat, dry-run, external/Makefile, EOF)."""

from __future__ import annotations

import hashlib
import subprocess
from pathlib import Path
from lib_sandbox import AMU_ROOT, run_cmd, sandbox_dir

MIG_PY = AMU_ROOT / "amu-builder" / "amu-migrate.py"


def _mk_ada_src(p: Path) -> None:
    (p / "src").mkdir(parents=True, exist_ok=True)
    (p / "src" / "main.adb").write_text("procedure Main is begin null; end Main;\n", encoding="utf-8")
    (p / "demo.gpr").write_text('project Demo is\n   for Source_Dirs use ("src");\nend Demo;\n', encoding="utf-8")
    (p / "alire.toml").write_text('name = "demo"\nversion = "0.1.0"\n[[depends-on]]\naunit = "*"\n', encoding="utf-8")


def run_suite(lang: str = "both", keep_on_fail: bool = False) -> list[str]:
    results: list[str] = []
    with sandbox_dir("amu-mig-", keep_on_fail) as tmp:
        # 1. Legacy v1 (make-tools/ + include + unrelated external/Makefile)
        leg = tmp / "legacy_v1"
        _mk_ada_src(leg)
        (leg / "make-tools").mkdir()
        (leg / "make-tools" / "01.mk").write_text("OLD_MK=1\n", encoding="utf-8")
        (leg / "external" / "c_lib").mkdir(parents=True)
        (leg / "external" / "c_lib" / "Makefile").write_text("all:\n\t@true\n", encoding="utf-8")
        (leg / "Makefile").write_text("-include make-tools/*.mk\nall:\n\t@echo old\n", encoding="utf-8")
        (leg / ".gitignore").write_text("*.o\nsecret_local.env\n", encoding="utf-8")

        r_dry = run_cmd(["python3", "-B", str(MIG_PY), "--project-dir", str(leg), "--src-root", str(AMU_ROOT), "--dry-run", "--non-interactive"])
        assert "LEGACY_AMU" in r_dry.stdout
        assert "external/" in r_dry.stdout
        assert not (leg / "amu").exists()
        assert not (leg / "dump-txt").exists()
        results.append("migrate:legacy-dry-run")

        run_cmd([
            "python3", "-B", str(MIG_PY), "--project-dir", str(leg), "--src-root", str(AMU_ROOT),
            "--non-interactive", "--git-mode", "skip", "--legacy-mode", "move",
            "--makefile-mode", "replace", "--gitignore-mode", "merge-new", "--skip-ide",
        ])
        assert (leg / "amu" / "tools" / "10-vendor.mk").is_file()
        assert not (leg / "make-tools").exists()
        assert (leg / "external" / "c_lib" / "Makefile").is_file(), "external/ must not be touched"
        assert "secret_local.env" in (leg / ".gitignore").read_text(encoding="utf-8")
        assert list((leg / "dump-txt" / "backup").glob("amu-migrate-*/make-tools/01.mk"))
        results.append("migrate:legacy-apply")

        # 2. v2.3.0 MAJOR -> v3.8.0 (cleans stale file, keeps config interval & local code)
        v2 = tmp / "proj_v2"
        _mk_ada_src(v2)
        (v2 / "amu" / "tools").mkdir(parents=True)
        (v2 / "amu" / "scripts").mkdir(parents=True)
        (v2 / "amu" / "config-amu").mkdir(parents=True)
        (v2 / "amu" / "VERSION").write_text("2.3.0\n", encoding="utf-8")
        (v2 / "amu" / ".amu-meta").write_text("LANG=pl\nVERSION=2.3.0\nINSTALLED_DATE=2026-12-18\n", encoding="utf-8")
        (v2 / "amu" / "config-amu" / "amu-config.toml").write_text('version = "2.3.0"\ncheck_interval_days = 30\nauto_check = false\n', encoding="utf-8")
        (v2 / "amu" / "scripts" / "obsolete_v2.sh").write_text("#!/bin/sh\n", encoding="utf-8")
        (v2 / "Makefile").write_text("OLD=1\n", encoding="utf-8")
        (v2 / ".gitignore").write_text("*.o\n", encoding="utf-8")

        run_cmd([
            "python3", "-B", str(MIG_PY), "--project-dir", str(v2), "--src-root", str(AMU_ROOT),
            "--non-interactive", "--git-mode", "skip", "--makefile-mode", "replace",
            "--gitignore-mode", "merge-new", "--skip-ide",
        ])
        assert not (v2 / "amu" / "scripts" / "obsolete_v2.sh").exists()
        cfg = (v2 / "amu" / "config-amu" / "amu-config.toml").read_text(encoding="utf-8")
        assert "check_interval_days = 30" in cfg and "check_vendor_updates = true" in cfg
        meta = (v2 / "amu" / ".amu-meta").read_text(encoding="utf-8")
        assert "INSTALLED_DATE=2026-12-18" in meta
        results.append("migrate:v2-major")

        # 3. v3.6.0 compat -> preserves PROFILE and Makefile
        v3 = tmp / "proj_v3"
        _mk_ada_src(v3)
        (v3 / "amu").mkdir(parents=True)
        (v3 / "amu" / "VERSION").write_text("3.6.0\n", encoding="utf-8")
        (v3 / "amu" / ".amu-meta").write_text("LANG=en\nVERSION=3.6.0\nPROFILE=tui\nINSTALLED_DATE=2026-12-24\n", encoding="utf-8")
        (v3 / "Makefile").write_text("CUSTOM_MK=1\n", encoding="utf-8")
        run_cmd(["python3", "-B", str(MIG_PY), "--project-dir", str(v3), "--src-root", str(AMU_ROOT), "--non-interactive"])
        assert (v3 / "Makefile").read_text(encoding="utf-8") == "CUSTOM_MK=1\n"
        assert "PROFILE=tui" in (v3 / "amu" / ".amu-meta").read_text(encoding="utf-8")
        results.append("migrate:v3-compat")

        # 4. ADA_NO_AMU without Makefile
        no_mk = tmp / "ada_no_mk"
        _mk_ada_src(no_mk)
        run_cmd([
            "python3", "-B", str(MIG_PY), "--project-dir", str(no_mk), "--src-root", str(AMU_ROOT),
            "--non-interactive", "--git-mode", "skip", "--skip-ide",
        ])
        assert (no_mk / "Makefile").is_file() and (no_mk / "amu" / "tools" / "00-core.mk").is_file()
        results.append("migrate:ada-no-mk")

        # 5. Builder repo protection (.amu-repo)
        bld = tmp / "bld_guard"
        bld.mkdir()
        (bld / ".amu-repo").write_text("AMU_REPO=1\n", encoding="utf-8")
        r_blk = subprocess.run(
            ["python3", "-B", str(MIG_PY), "--project-dir", str(bld), "--src-root", str(AMU_ROOT), "--non-interactive"],
            capture_output=True, text=True,
        )
        assert r_blk.returncode != 0
        results.append("migrate:builder-guard")

    return results
