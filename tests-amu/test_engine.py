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

            run_cmd(["make", "--no-print-directory", "bench", "INIT=1"], cwd=proj)
            assert (proj / "bench/bench.gpr").is_file()
            results.append(f"engine:bench-init:{lg}")

            sub_repo = tmp / f"sub_bare_{lg}"
            (sub_repo / "src").mkdir(parents=True)
            (sub_repo / "alire.toml").write_text('name = "ansiada"\nversion = "1.0.0"\nlicenses = "MIT"\n', encoding="utf-8")
            (sub_repo / "ansiada.gpr").write_text("library project Ansiada is\nend Ansiada;\n", encoding="utf-8")
            (sub_repo / "src/ansiada.ads").write_text("package Ansiada is end Ansiada;\n", encoding="utf-8")
            run_cmd(["git", "init", "-b", "main"], cwd=sub_repo)
            run_cmd(["git", "config", "user.email", "t@example.com"], cwd=sub_repo)
            run_cmd(["git", "config", "user.name", "T"], cwd=sub_repo)
            run_cmd(["git", "add", "-A"], cwd=sub_repo)
            run_cmd(["git", "commit", "-m", "init"], cwd=sub_repo)
            run_cmd(["git", "init", "-b", "main"], cwd=proj)
            run_cmd(["git", "config", "user.email", "t@example.com"], cwd=proj)
            run_cmd(["git", "config", "user.name", "T"], cwd=proj)
            run_cmd(["make", "--no-print-directory", "vendor-add", "LIB=ansiada", "MODE=submodule", f"OFFLINE_SRC={sub_repo}", "AUTO=1"], cwd=proj)
            assert (proj / ".gitmodules").is_file() and (proj / "vendor/ansiada/alire.toml").is_file()
            (sub_repo / "alire.toml").write_text('name = "ansiada"\nversion = "1.2.0"\nlicenses = "MIT"\n', encoding="utf-8")
            run_cmd(["git", "commit", "-am", "v1.2"], cwd=sub_repo)
            run_cmd(["make", "--no-print-directory", "vendor-update", "LIB=ansiada", "AUTO=1"], cwd=proj)
            assert "1.2.0" in (proj / "vendor/ansiada/alire.toml").read_text()
            run_cmd(["make", "--no-print-directory", "vendor-rollback", "LIB=ansiada", "AUTO=1"], cwd=proj)
            assert "1.0.0" in (proj / "vendor/ansiada/alire.toml").read_text()
            run_cmd(["make", "--no-print-directory", "vendor-remove", "LIB=ansiada", "AUTO=1"], cwd=proj)
            assert not (proj / "vendor/ansiada").exists()
            results.append(f"engine:vendor-submodule:{lg}")
            doc_dir = proj / "doc/api"
            doc_dir.mkdir(parents=True, exist_ok=True)
            sample_html = doc_dir / "sample.html"
            sample_html.write_text(
                "<html><body><h2>Description</h2><p>====\nPROJECT: X\nAUTHOR: A\n"
                "DESCRIPTION: Mod desc\nCREATED: 2026-01-01\n====\nPakiet opis</p>"
                "<p>---- SEKCJA GŁÓWNA ----</p><p>Zachowany tekst</p>"
                "<dl><dt><code>A</code></dt><dd></dd></dl>"
                "<pre class=\"ada-code-snippet\"><code>"
                "function F (X : <a href=\"pkg--sub.html\">Int</a>) return String is &quot;a&quot;; -- kom"
                "</code></pre></body></html>",
                encoding="utf-8",
            )
            run_cmd(["python3", "-B", str(proj / "amu/scripts/ada-doc-highlight.py"), str(doc_dir)], cwd=proj)
            res1 = sample_html.read_text(encoding="utf-8")
            assert "doc-desc-box" in res1 and "Mod desc" in res1 and "Pakiet opis" in res1
            assert "SEKCJA GŁÓWNA" not in res1 and "Zachowany tekst" in res1
            assert "doc-params-compact" in res1
            assert "<a href=\"pkg--sub.html\">" in res1 and "<span class=\"s\">&quot;a&quot;</span>" in res1
            run_cmd(["python3", "-B", str(proj / "amu/scripts/ada-doc-highlight.py"), str(doc_dir)], cwd=proj)
            assert sample_html.read_text(encoding="utf-8") == res1
            results.append(f"engine:doc-highlight:{lg}")
    return results
