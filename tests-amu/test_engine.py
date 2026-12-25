#!/usr/bin/env python3
"""Testy celów AMU Engine (doctor, amu-status, amu-self-test, pełny cykl vendor/)."""

from __future__ import annotations

from lib_sandbox import copy_amu_repo, run_cmd, sandbox_dir


def _langs(lang: str) -> list[str]:
    return ["pl", "en"] if lang == "both" else [lang]


def run_suite(lang: str = "both", keep_on_fail: bool = False) -> list[str]:
    results: list[str] = []
    for lg in _langs(lang):
        with sandbox_dir(f"amu-eng-{lg}-", keep_on_fail) as tmp:
            proj = copy_amu_repo(tmp / f"eng_{lg}")
            preset = tmp / f"p_{lg}.toml"
            preset.write_text(
                f'[installer]\nquiet = true\nlang = "{lg}"\nide = "0"\n'
                'skip_ide_prompt = true\nskip_global_prompt = true\nskip_gh_prompt = true\n'
                'create_project = true\nrun_verify = false\n\n'
                f'[ada_project]\nname = "eng_{lg}"\nprofile = "tui"\ntui_engine = "none"\n'
                'offline_vendor = true\nauto = true\n',
                encoding="utf-8",
            )
            run_cmd(["bash", str(proj / "amu-builder/amu-install.sh"), str(proj), "--config", str(preset)], cwd=proj)

            for tgt in ("doctor", "amu-status", "amu-self-test", "help-vendor"):
                run_cmd(["make", "--no-print-directory", tgt], cwd=proj)
                results.append(f"engine:{tgt}:{lg}")

            v1 = tmp / f"ansi_v1_{lg}"
            (v1 / "src").mkdir(parents=True)
            (v1 / "alire.toml").write_text('name = "ansiada"\nversion = "1.0.0"\nlicenses = "MIT"\n', encoding="utf-8")
            (v1 / "ansiada.gpr").write_text("library project Ansiada is\nend Ansiada;\n", encoding="utf-8")
            (v1 / "src/ansiada.ads").write_text("package Ansiada is end Ansiada;\n", encoding="utf-8")

            v2 = tmp / f"ansi_v2_{lg}"
            (v2 / "src").mkdir(parents=True)
            (v2 / "alire.toml").write_text('name = "ansiada"\nversion = "1.1.0"\nlicenses = "MIT"\n', encoding="utf-8")
            (v2 / "ansiada.gpr").write_text("library project Ansiada is\nend Ansiada;\n", encoding="utf-8")
            (v2 / "src/ansiada.ads").write_text("package Ansiada is -- v2\nend Ansiada;\n", encoding="utf-8")

            run_cmd(["make", "--no-print-directory", "vendor-add", "LIB=ansiada", f"OFFLINE_SRC={v1}", "AUTO=1"], cwd=proj)
            assert 'with "ansiada";' in (proj / f"eng_{lg}.gpr").read_text()
            assert 'with "ansiada";' in (proj / "tests/tests.gpr").read_text()
            run_cmd(["make", "--no-print-directory", "vendor-list"], cwd=proj)
            run_cmd(["make", "--no-print-directory", "vendor-update", "LIB=ansiada", f"OFFLINE_SRC={v2}", "AUTO=1"], cwd=proj)
            assert "1.1.0" in (proj / "vendor/ansiada/alire.toml").read_text()
            run_cmd(["make", "--no-print-directory", "vendor-rollback", "LIB=ansiada", "AUTO=1"], cwd=proj)
            assert "1.0.0" in (proj / "vendor/ansiada/alire.toml").read_text()
            run_cmd(["make", "--no-print-directory", "vendor-remove", "LIB=ansiada", "AUTO=1"], cwd=proj)
            assert not (proj / "vendor/ansiada").exists()
            assert 'with "ansiada";' not in (proj / "tests/tests.gpr").read_text()
            run_cmd(["make", "--no-print-directory", "vendor-backup-clean", "ALL=1", "CONFIRM=1"], cwd=proj)
            results.append(f"engine:vendor-cycle:{lg}")

            gout = proj / "obj/debug/gnatprove/gnatprove.out"
            gout.parent.mkdir(parents=True, exist_ok=True)
            gout.write_text('{"proof":[{"rule":"VC_RANGE","result":"Valid"}],"flow":[{"severity":"info"}]}', encoding="utf-8")
            srep = proj / "dump-txt/reports/spark_l1.txt"
            srep.parent.mkdir(parents=True, exist_ok=True)
            srep.write_text("info: proved\n", encoding="utf-8")
            sr = run_cmd(["python3", "-B", str(proj / "amu/scripts/amu-spark-summary.py"), "--work-dir", str(proj), "--level", "L1", "--report", str(srep)], cwd=proj)
            assert "SPARK L1" in sr.stdout and "|      1 |      1 |        0 |       0 |" in sr.stdout
            results.append(f"engine:spark-summary:{lg}")
    return results
