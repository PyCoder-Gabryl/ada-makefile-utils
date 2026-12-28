#!/usr/bin/env python3
"""Opcjonalne testy live (--suite live): pobieranie z GitHuba + realny alr build."""

from __future__ import annotations

import shutil
from lib_sandbox import AMU_ROOT, run_cmd, sandbox_dir


def run_suite(lang: str = "pl", keep_on_fail: bool = False) -> list[str]:
    results: list[str] = []
    lg = "en" if lang == "en" else "pl"
    setup_py = AMU_ROOT / "amu-engine" / lg / "engine" / "scripts" / "amu-setup.py"
    if not shutil.which("alr"):
        raise AssertionError("alr is required for --suite live")

    tui_cases = (("none", "0"), ("ansiada", "0"), ("ansiada", "1"), ("flyology_tui", "0"), ("ncursesada", "0"))
    for idx, (eng, tcap) in enumerate(tui_cases, 1):
        lbl = f"{eng}{'+termicap' if tcap == '1' else ''}"
        print(f"   • [{idx}/{len(tui_cases)}] tui:{lbl} ({lg})...", end="", flush=True)
        with sandbox_dir(f"amu-live-{eng}-", keep_on_fail) as tmp:
            p = tmp / f"live_{eng}"
            (p / "amu" / "scripts").mkdir(parents=True)
            (p / "amu" / ".amu-meta").write_text(f"LANG={lg}\nVERSION=3.5.0\n", encoding="utf-8")
            shutil.copytree(AMU_ROOT / "amu-engine", p / "amu-engine")
            for s in (AMU_ROOT / "amu-engine" / lg / "engine" / "scripts").glob("amu-*.py"):
                shutil.copy2(s, p / "amu" / "scripts" / s.name)
            run_cmd(["python3", "-B", str(setup_py), "--project-dir", str(p), "--name", f"live_{eng}",
                     "--profile", "tui", "--tui-engine", eng, "--termicap", tcap, "--yes"], cwd=p)
            alr_p = p / "alire.toml"
            alr_p.write_text(
                "\n".join(ln for ln in alr_p.read_text(encoding="utf-8").splitlines()
                          if not ln.startswith(("gnatprove ", "gnatcov "))),
                encoding="utf-8",
            )
            run_cmd(["alr", "-n", "build"], cwd=p, timeout=240)
            run_cmd(["alr", "-n", "build", "--release", "--", "-j0", "-XBUILD_MODE=release"], cwd=p, timeout=240)
            if eng != "ncursesada":
                run_cmd(["alr", "-n", "build", "--", "-j0", "-XBUILD_MODE=sanitized"], cwd=p, timeout=240)
            run_cmd(["alr", "-n", "exec", "--", "gprbuild", "-p", "-P", "tests/tests.gpr"], cwd=p, timeout=120)
            run_cmd([str(p / "tests/bin/test_runner")], cwd=p)
            results.append(f"live:tui:{lbl}:{lg}")
            print(" OK", flush=True)
    return results


def run_gui_suite(lang: str = "pl", keep_on_fail: bool = False) -> list[str]:
    import subprocess as _sp
    results: list[str] = []
    lg = "en" if lang == "en" else "pl"
    setup_py = AMU_ROOT / "amu-engine" / lg / "engine" / "scripts" / "amu-setup.py"
    if not shutil.which("alr"):
        raise AssertionError("alr is required for --suite live-gui")
    gui_libs = ["ada_gui", "gnoga"]
    if shutil.which("pkg-config") and _sp.run(["pkg-config", "--exists", "sdl2"], capture_output=True).returncode == 0:
        gui_libs.append("sdlada")
    for idx, eng in enumerate(gui_libs, 1):
        print(f"   • [{idx}/{len(gui_libs)}] gui:{eng} ({lg})...", end="", flush=True)
        with sandbox_dir(f"amu-livegui-{eng}-", keep_on_fail) as tmp:
            p = tmp / f"gui_{eng}"
            (p / "amu" / "scripts").mkdir(parents=True)
            (p / "amu" / ".amu-meta").write_text(f"LANG={lg}\nVERSION=3.9.1\n", encoding="utf-8")
            shutil.copytree(AMU_ROOT / "amu-engine", p / "amu-engine")
            for s in (AMU_ROOT / "amu-engine" / lg / "engine" / "scripts").glob("amu-*.py"):
                shutil.copy2(s, p / "amu" / "scripts" / s.name)
            run_cmd(["python3", "-B", str(setup_py), "--project-dir", str(p), "--name", f"gui_{eng}",
                     "--profile", "gui", "--gui-engine", eng, "--yes"], cwd=p)
            alr_p = p / "alire.toml"
            alr_p.write_text(
                "\n".join(ln for ln in alr_p.read_text(encoding="utf-8").splitlines()
                          if not ln.startswith(("gnatprove ", "gnatcov "))),
                encoding="utf-8",
            )
            run_cmd(["alr", "-n", "build"], cwd=p, timeout=240)
            run_cmd(["alr", "-n", "exec", "--", "gprbuild", "-p", "-P", "tests/tests.gpr"], cwd=p, timeout=120)
            run_cmd([str(p / "tests/bin/test_runner")], cwd=p)
            results.append(f"live:gui:{eng}:{lg}")
            print(" OK", flush=True)
    return results
