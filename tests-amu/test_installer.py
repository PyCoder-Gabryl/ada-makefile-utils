#!/usr/bin/env python3
"""Testy instalatora (cichy + TOML preset, attach) i klonera."""

from __future__ import annotations

import os
import subprocess

from lib_sandbox import AMU_ROOT, copy_amu_repo, run_cmd, sandbox_dir


def _langs(lang: str) -> list[str]:
    return ["pl", "en"] if lang == "both" else [lang]


def run_suite(lang: str = "both", keep_on_fail: bool = False) -> list[str]:
    results: list[str] = []
    for lg in _langs(lang):
        with sandbox_dir(f"amu-ti-{lg}-", keep_on_fail) as tmp:
            fake_home = tmp / f"home_{lg}"
            fake_home.mkdir(parents=True, exist_ok=True)
            base_env = {**os.environ, "HOME": str(fake_home)}

            qdir = copy_amu_repo(tmp / f"quiet_{lg}")
            (qdir / "tests-amu").mkdir()
            (qdir / "tests-amu/dummy.txt").write_text("x", encoding="utf-8")
            preset = tmp / f"preset_{lg}.toml"
            preset.write_text(
                f'[installer]\nquiet = true\nlang = "{lg}"\nide = "vscode,helix"\n'
                'skip_ide_prompt = true\nskip_global_prompt = true\nskip_gh_prompt = true\n'
                'create_project = true\nrun_verify = false\n\n'
                f'[ada_project]\nname = "q_app_{lg}"\nprofile = "spark"\nauto = true\n',
                encoding="utf-8",
            )
            run_cmd(
                ["bash", str(qdir / "amu-builder/amu-install.sh"), str(qdir), "--config", str(preset)],
                cwd=qdir,
                env=base_env,
            )
            log_p = qdir / "dump-txt/reports/install.log"
            assert log_p.is_file() and "\x1b[" not in log_p.read_text(encoding="utf-8")
            assert (qdir / "dump-txt/reports/post-install.txt").is_file()
            assert (qdir / "dump-txt/reports/install-report.txt").is_file()
            post_txt = (qdir / "dump-txt/reports/post-install.txt").read_text(encoding="utf-8")
            assert "REMAINING STEPS" not in post_txt, f"Unexpected REMAINING STEPS: {post_txt}"
            assert "DONE Ada project created successfully" in log_p.read_text(encoding="utf-8")
            assert (qdir / "amu/misc/GUIDE_GNATDOC.md").is_file()
            assert not (qdir / "tests-amu").exists(), "tests-amu was not stripped during install"
            assert (qdir / ".helix/languages.toml").is_file()
            assert (qdir / f"src/core/q_app_{lg}_core.ads").is_file()
            results.append(f"installer:quiet-toml:{lg}")

            ldir = tmp / f"legacy_{lg}"
            (ldir / "src").mkdir(parents=True)
            (ldir / "old_mk").mkdir()
            (ldir / "old_app.gpr").write_text(
                'project Old_App is\n   for Source_Dirs use ("src");\nend Old_App;\n',
                encoding="utf-8",
            )
            (ldir / "Makefile").write_text("all:\n\t@echo old\n", encoding="utf-8")
            (ldir / "old_mk/x.mk").write_text("X=1\n", encoding="utf-8")
            (ldir / ".gitignore").write_text("*.o\nkeep_me.txt\n", encoding="utf-8")
            (ldir / "src/main.adb").write_text("-- keep code\n", encoding="utf-8")
            run_cmd(
                ["bash", str(AMU_ROOT / "amu-builder/amu-install.sh"), str(ldir), "--quiet"],
                cwd=AMU_ROOT,
                env={
                    **base_env,
                    "LANG_CHOICE": lg,
                    "AMU_NONINTERACTIVE": "1",
                    "AMU_ARCHIVE_MODE": "move",
                    "AMU_GITIGNORE_MODE": "merge-new",
                    "AMU_IDE": "jetbrains,kate",
                    "AMU_SKIP_IDE_PROMPT": "1",
                    "AMU_IDE_SKIP_PLUGINS": "1",
                    "AMU_NO_SAVE_PREF": "1",
                },
            )
            assert not (ldir / "old_mk").exists()
            assert (ldir / ".kateproject").is_file()
            assert "keep_me.txt" in (ldir / ".gitignore").read_text(encoding="utf-8")
            assert "DONE AMU attached to existing project" in (ldir / "dump-txt/reports/install.log").read_text(encoding="utf-8")
            assert "REMAINING STEPS" not in (ldir / "dump-txt/reports/post-install.txt").read_text(encoding="utf-8")
            assert (ldir / "amu/misc/GUIDE_GNATDOC.md").is_file()
            results.append(f"installer:attach-quiet:{lg}")

            # Test klonowania (amu-clone.sh) w trybie nieinteraktywnym
            cldir = tmp / f"clone_{lg}"
            proc_cl = subprocess.run(
                ["bash", str(AMU_ROOT / "amu-builder/amu-clone.sh"), str(cldir)],
                text=True,
                capture_output=True,
                cwd=AMU_ROOT,
                env={**base_env, "AMU_NONINTERACTIVE": "1"},
            )
            assert proc_cl.returncode == 0, f"amu-clone failed: {proc_cl.stdout}\n{proc_cl.stderr}"
            assert (cldir / "Makefile").is_file(), f"Brak Makefile w {cldir}: {proc_cl.stdout}\n{proc_cl.stderr}"
            assert (cldir / ".amu-repo").is_file()
            results.append(f"installer:clone:{lg}")

            # Test negatywnej walidacji promptu w amu-install.sh:
            # 1. niepoprawny wybór języka 'nieznany' -> ponowienie -> '1' (PL)
            # 2. 'n' na utworzenie szkieletu projektu Ada (szybkie zakończenie)
            proc = subprocess.run(
                ["bash", str(cldir / "amu-builder/amu-install.sh"), str(cldir)],
                input="nieznany\n1\nn\n",
                text=True,
                capture_output=True,
                cwd=cldir,
                env={
                    **base_env,
                    "AMU_IDE": "0",
                    "AMU_SKIP_IDE_PROMPT": "1",
                    "AMU_SKIP_GLOBAL_PROMPT": "1",
                    "AMU_NO_SAVE_PREF": "1",
                },
            )
            out = proc.stdout + proc.stderr
            assert proc.returncode == 0, f"amu-install failed: {out}"
            assert "Nieprawidłowy wybór" in out or "Invalid choice" in out, f"Brak walidacji promptu: {out}"
            results.append(f"installer:prompt-validation:{lg}")

    return results
