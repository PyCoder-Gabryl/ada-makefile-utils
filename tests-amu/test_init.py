#!/usr/bin/env python3
"""Testy inicjatora amu-setup.py dla wszystkich 5 profili (cli, tui, gui, spark, library)."""

from __future__ import annotations

import re
import shutil
from pathlib import Path
from lib_sandbox import AMU_ROOT, run_cmd, sandbox_dir

STRICT_FLAGS = [
    "-gnat2022", "-gnatW8", "-gnatf", "-gnatU", "-gnatwa", "-gnatVa",
    "-gnaty3", "-gnatya", "-gnatyb", "-gnatyc", "-gnatyh", "-gnatyi",
    "-gnatyk", "-gnatyl", "-gnatym", "-gnatyn", "-gnatyp", "-gnatyr",
    "-gnatys", "-gnatyt", "-gnatyM120", "-gnata", "-gnato", "-gnatwe",
]


def _langs(lang: str) -> list[str]:
    return ["pl", "en"] if lang == "both" else [lang]


def _prep(dst: Path, lang: str) -> Path:
    (dst / "amu" / "scripts").mkdir(parents=True)
    (dst / "amu" / ".amu-meta").write_text(f"LANG={lang}\nVERSION=3.5.0\n", encoding="utf-8")
    shutil.copytree(AMU_ROOT / "amu-engine", dst / "amu-engine")
    for s in (AMU_ROOT / "amu-engine" / lang / "engine" / "scripts").glob("amu-*.py"):
        shutil.copy2(s, dst / "amu" / "scripts" / s.name)
    return dst


def run_suite(lang: str = "both", keep_on_fail: bool = False) -> list[str]:
    results: list[str] = []
    has_gnatmake = shutil.which("gnatmake") is not None

    for lg in _langs(lang):
        setup_py = AMU_ROOT / "amu-engine" / lg / "engine" / "scripts" / "amu-setup.py"
        with sandbox_dir(f"amu-init-{lg}-", keep_on_fail) as tmp:
            for prof, extra in (
                ("cli", []),
                ("tui", ["--tui-engine", "none"]),
                ("gui", ["--gui-engine", "none"]),
                ("spark", []),
                ("library", []),
            ):
                name = f"p_{prof}_{lg}"
                p = _prep(tmp / name, lg)
                run_cmd(["python3", "-B", str(setup_py), "--project-dir", str(p), "--name", name,
                         "--profile", prof, "--offline-vendor", "--yes", *extra], cwd=p)
                assert f"PROFILE={prof}" in (p / "amu/.amu-meta").read_text(encoding="utf-8")
                if prof == "spark":
                    assert not re.search(r"(?m)^\s*ada_toml\s*=", (p / "alire.toml").read_text())
                    assert not re.search(r'(?im)^\s*with\s+"ada_toml"\s*;', (p / f"{name}.gpr").read_text())
                    assert not re.search(r'(?im)^\s*with\s+"ada_toml"\s*;', (p / "tests/tests.gpr").read_text())
                    if has_gnatmake:
                        (p / "obj").mkdir(exist_ok=True)
                        run_cmd(["gnatmake", *STRICT_FLAGS, f"-gnatec={p}/data/configs/{name}.adc",
                                 "-D", str(p / "obj"), f"-I{p}/src/core", "-o", str(p / "bin_spk"),
                                 str(p / "src/main.adb")], cwd=p)
                        run_cmd([str(p / "bin_spk")], cwd=p)
                elif prof in ("tui", "gui") and has_gnatmake:
                    (p / "obj").mkdir(exist_ok=True)
                    run_cmd(["gnatmake", *STRICT_FLAGS, f"-gnatec={p}/data/configs/{name}.adc",
                             "-D", str(p / "obj"), f"-I{p}/src/ui", "-o", str(p / f"bin_{prof}"),
                             str(p / "src/main.adb")], cwd=p)
                elif prof == "library":
                    assert "library project" in (p / f"{name}.gpr").read_text().lower()
                results.append(f"init:{prof}:{lg}")

            # Custom user profile (~/.amu/custom-profiles/)
            fake_home = tmp / f"home_{lg}"
            cdir = fake_home / ".amu/custom-profiles/my_custom/src/net"
            cdir.mkdir(parents=True)
            (fake_home / ".amu/custom-profiles/my_custom/profile.toml").write_text(
                'description = "Custom test"\nsubdirs = ["core", "net"]\nstrip_ada_toml = true\n',
                encoding="utf-8",
            )
            (fake_home / ".amu/custom-profiles/my_custom/main.adb.tpl").write_text(
                "procedure @MAIN_PROCEDURE@ is begin null; end @MAIN_PROCEDURE@;\n",
                encoding="utf-8",
            )
            (cdir / "@PROJECT_LOWER@_net.ads.tpl").write_text(
                "package @PROJECT@_Net is end @PROJECT@_Net;\n",
                encoding="utf-8",
            )
            pc = _prep(tmp / f"p_cust_{lg}", lg)
            run_cmd(
                ["python3", "-B", str(setup_py), "--project-dir", str(pc), "--name", f"p_cust_{lg}",
                 "--profile", "custom:my_custom", "--offline-vendor", "--yes"],
                cwd=pc, env={"HOME": str(fake_home)},
            )
            assert "PROFILE=custom:my_custom" in (pc / "amu/.amu-meta").read_text(encoding="utf-8")
            assert (pc / f"src/net/p_cust_{lg}_net.ads").is_file()
            assert not re.search(r"(?m)^\s*ada_toml\s*=", (pc / "alire.toml").read_text())
            results.append(f"init:custom:{lg}")
    return results
