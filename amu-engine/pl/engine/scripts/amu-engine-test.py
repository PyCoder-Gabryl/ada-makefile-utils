#!/usr/bin/env python3
#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Tester zdrowia i audytor modyfikacji lokalnych dla AMU Engine.
#  -----------------------------------------------------------------------------
#  PATH:             amu-engine/pl/engine/scripts/amu-engine-test.py
#  CREATED:          2026-12-14
#  =============================================================================

"""Kompleksowy tester zdrowia i audytor modyfikacji lokalnych dla AMU Engine."""

import argparse
import os
import ast
import subprocess
import sys
from pathlib import Path

def test_engine(proj_dir: Path) -> int:
    amu_dir = proj_dir / "amu"
    if not amu_dir.is_dir():
        print("\033[31mBŁĄD: W tym katalogu nie znaleziono podkatalogu amu/.\033[0m")
        return 1

    lang = "pl"
    meta_file = amu_dir / ".amu-meta"
    if meta_file.is_file():
        for line in meta_file.read_text(encoding="utf-8", errors="replace").splitlines():
            if line.startswith("LANG="):
                lang = line.split("=", 1)[1].strip() or "pl"

    ver_file = amu_dir / "VERSION"
    version = ver_file.read_text(encoding="utf-8").strip() if ver_file.is_file() else "nieznana"

    title_plain = (
        f"AUTOTEST ZDROWIA I AUDYT MODYFIKACJI LOKALNYCH — (AMU Engine) v{version}"
        if lang == "pl"
        else f"HEALTH SELF-TEST & LOCAL CUSTOMIZATION AUDIT — (AMU Engine) v{version}"
    )
    pad = max(0, 78 - len(title_plain))
    lp, rp = pad // 2, pad - (pad // 2)
    title_col = title_plain.replace("(AMU Engine)", "\033[1;32m(AMU Engine)\033[1;36m")
    print("\n\033[1;36m╔" + "═" * 78 + "╗\033[0m")
    print(f"\033[1;36m║{' ' * lp}{title_col}{' ' * rp}║\033[0m")
    print("\033[1;36m╚" + "═" * 78 + "╝\033[0m\n")

    errors = 0

    # 1. Weryfikacja 11 modułów Makefile (00..10)
    print("\033[1;34m[1/6] Kontrola modułów automatyzacji (amu/tools/*.mk)...\033[0m")
    tools_dir = amu_dir / "tools"
    expected_tools = [
        "00-core.mk", "01-init.mk", "02-build.mk", "03-test.mk",
        "04-utils.mk", "05-git.mk", "06-dump.mk", "07-help.mk", "08-amu.mk", "09-example.mk", "10-vendor.mk"
    ]
    for mk in expected_tools:
        mk_path = tools_dir / mk
        if not mk_path.is_file():
            print(f"      • \033[31m[BRAK] {mk}\033[0m")
            errors += 1
        else:
            res = subprocess.run(
                ["make", "-f", str(mk_path), "-n", "--no-print-directory", "__amu_syntax_check__"],
                stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.PIPE,
                text=True, timeout=5, env={**os.environ, "LC_ALL": "C"},
            )
            err_txt = res.stderr.strip()
            bad_mk = (res.returncode not in (0, 2)) or (
                bool(err_txt) and "No rule to make target" not in err_txt
            )
            if bad_mk:
                print(f"      • \033[31m[BŁĄD SKŁADNI MAKE] {mk}: {err_txt}\033[0m")
                errors += 1
            else:
                print(f"      • {mk:<16} \033[1;32m[OK]\033[0m")

    # 2. Składnia i uprawnienia skryptów Bash
    print("\n\033[1;34m[2/6] Kontrola składni i praw wykonywania skryptów powłoki (*.sh)...\033[0m")
    scripts_dir = amu_dir / "scripts"
    for sh in sorted(scripts_dir.glob("*.sh")):
        res = subprocess.run(["bash", "-n", str(sh)], stdout=subprocess.DEVNULL, stderr=subprocess.PIPE, text=True)
        is_exec = os.access(sh, os.X_OK)
        if res.returncode != 0:
            print(f"      • \033[31m[BŁĄD SKŁADNI BASH] {sh.name}: {res.stderr.strip()}\033[0m")
            errors += 1
        elif not is_exec:
            print(f"      • {sh.name:<24} \033[33m[BRAK +x — naprawiam]\033[0m")
            sh.chmod(sh.stat().st_mode | 0o111)
        else:
            print(f"      • {sh.name:<24} \033[1;32m[OK]\033[0m")

    # 3. Kompilacja i składnia skryptów Pythona
    print("\n\033[1;34m[3/6] Kompilacja i weryfikacja składni skryptów Pythona (*.py)...\033[0m")
    for py in sorted(scripts_dir.glob("*.py")):
        try:
            ast.parse(py.read_text(encoding="utf-8"), filename=str(py))
            print(f"      • {py.name:<24} \033[1;32m[OK]\033[0m")
        except SyntaxError as pe:
            print(f"      • \033[31m[BŁĄD SKŁADNI PYTHON] {py.name}: {pe}\033[0m")
            errors += 1

    # 4. Spójność metadanych i konfiguracji TOML
    print("\n\033[1;34m[4/6] Weryfikacja metadanych (.amu-meta) i konfiguracji TOML...\033[0m")
    cfg_toml = amu_dir / "config-amu" / "amu-config.toml"
    if not cfg_toml.is_file():
        print("      • \033[33m[UWAGA] Brak pliku amu/config-amu/amu-config.toml — zostanie odtworzony przy update\033[0m")
    else:
        text = cfg_toml.read_text(encoding="utf-8", errors="replace")
        has_ver = "version =" in text
        has_auto = "auto_check =" in text
        if has_ver and has_auto:
            print("      • amu-config.toml      \033[1;32m[OK]\033[0m")
        else:
            print("      • \033[33m[OSTRZEŻENIE] amu-config.toml ma niekompletną strukturę\033[0m")

    if not meta_file.is_file():
        print("      • \033[31m[BRAK] .amu-meta\033[0m")
        errors += 1
    else:
        print("      • .amu-meta            \033[1;32m[OK]\033[0m")

    # 5. Sprawdzenie hooków Git
    print("\n\033[1;34m[5/6] Kontrola hooków jakości w .git/hooks/...\033[0m")
    git_hooks = proj_dir / ".git" / "hooks"
    for hk in ("commit-msg", "pre-push"):
        hk_p = git_hooks / hk
        if hk_p.is_file():
            is_exec = os.access(hk_p, os.X_OK)
            res = subprocess.run(["bash", "-n", str(hk_p)], stdout=subprocess.DEVNULL, stderr=subprocess.PIPE, text=True)
            if res.returncode != 0:
                print(f"      • \033[31m[BŁĄD SKŁADNI] .git/hooks/{hk}: {res.stderr.strip()}\033[0m")
                errors += 1
            elif not is_exec:
                print(f"      • .git/hooks/{hk:<12} \033[33m[BRAK +x — naprawiam]\033[0m")
                hk_p.chmod(hk_p.stat().st_mode | 0o111)
            else:
                print(f"      • .git/hooks/{hk:<12} \033[1;32m[OK]\033[0m")
        else:
            print(f"      • .git/hooks/{hk:<12} \033[33m[niezainstalowany — uruchom make git-init]\033[0m")

    # 6. Audyt integralności i modyfikacji lokalnych (względem .amu-checksums)
    print("\n\033[1;34m[6/6] Audyt integralności i wykrywanie lokalnych modyfikacji...\033[0m")
    chk_file = amu_dir / ".amu-checksums"
    local_mods = []
    new_files = []
    missing_files = []

    if chk_file.is_file():
        expected = {}
        for line in chk_file.read_text(encoding="utf-8", errors="replace").splitlines():
            line = line.strip()
            if not line:
                continue
            parts = line.split(None, 1)
            if len(parts) == 2:
                expected[parts[1].strip()] = parts[0].strip()

        import hashlib
        for rel_path, exp_hash in expected.items():
            f_p = amu_dir / rel_path
            if not f_p.is_file():
                missing_files.append(rel_path)
            else:
                curr_hash = hashlib.sha256(f_p.read_bytes()).hexdigest()
                if curr_hash != exp_hash:
                    local_mods.append(rel_path)

        for category in ("tools", "scripts", "hooks", "misc", "ide"):
            c_dir = amu_dir / category
            if c_dir.is_dir():
                for p_item in c_dir.rglob("*"):
                    if p_item.is_file() and "__pycache__" not in p_item.parts and p_item.name != ".DS_Store":
                        rel = p_item.relative_to(amu_dir).as_posix()
                        if rel not in expected:
                            new_files.append(rel)

        if not local_mods and not new_files and not missing_files:
            print("      • Wszystkie pliki narzędziowe są w 100% zgodne z oficjalnym wydaniem \033[1;32m[ZGODNE]\033[0m")
        else:
            if missing_files:
                print("      • \033[31mBrakujące pliki narzędziowe:\033[0m")
                for mf in missing_files:
                    print(f"        - {mf}")
                errors += len(missing_files)
            if local_mods:
                print("      • \033[1;33mWYKRYTO TWOJE LOKALNE MODYFIKACJE (ulepszenia/zmiany robocze):\033[0m")
                for lm in local_mods:
                    print(f"         \033[33m✎ {lm}\033[0m (zmodyfikowany lokalnie)")
                print("        \033[90mTip: Zanotuj te pliki, jeśli chcesz przekazać je do oficjalnego AMU Buildera!\033[0m")
            if new_files:
                print("      • \033[36mWykryto nowe pliki dodane do silnika AMU:\033[0m")
                for nf in new_files:
                    print(f"         \033[36m+ {nf}\033[0m")
    else:
        print("      • \033[90m(Brak pliku sum kontrolnych .amu-checksums — pomijam audyt różnic)\033[0m")

    print("\n\033[90m----------------------------------------------------------------------\033[0m")
    if errors == 0:
        print(f"\033[1;32m==> SUKCES: Silnik AMU Engine v{version} jest w 100% sprawny technicznie!\033[0m")
        print("    (Sprawdzenie nowszej wersji na GitHubie: make amu-status)")
        if local_mods:
            print(f"    (Wykryto {len(local_mods)} plików zmodyfikowanych lokalnie — działają poprawnie).")
        print()
        return 0
    else:
        print(f"\033[1;31m==> OSTRZEŻENIE: Wykryto {errors} problemów w silniku AMU Engine.\033[0m\n")
        return 1

def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--project-dir", default=".")
    args = parser.parse_args()
    return test_engine(Path(args.project_dir).resolve())

if __name__ == "__main__":
    raise SystemExit(main())
