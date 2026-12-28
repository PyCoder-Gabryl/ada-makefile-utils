#!/usr/bin/env python3
#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Health self-test and local customization auditor for AMU Engine.
#  -----------------------------------------------------------------------------
#  PATH:             amu-engine/en/engine/scripts/amu-engine-test.py
#  CREATED:          2026-12-14
#  =============================================================================

import argparse
import hashlib
import os
import ast
import subprocess
from pathlib import Path


def test_engine(proj_dir: Path) -> int:
    amu_dir = proj_dir / "amu"
    if not amu_dir.is_dir():
        print("\033[31mERROR: Missing amu/ directory in current project.\033[0m")
        return 1

    ver_file = amu_dir / "VERSION"
    version = ver_file.read_text(encoding="utf-8").strip() if ver_file.is_file() else "unknown"

    title_plain = f"HEALTH SELF-TEST & LOCAL CUSTOMIZATION AUDIT — (AMU Engine) v{version}"
    pad = max(0, 78 - len(title_plain))
    lp, rp = pad // 2, pad - (pad // 2)
    title_col = title_plain.replace("(AMU Engine)", "\033[1;32m(AMU Engine)\033[1;36m")
    print("\n\033[1;36m╔" + "═" * 78 + "╗\033[0m")
    print(f"\033[1;36m║{' ' * lp}{title_col}{' ' * rp}║\033[0m")
    print("\033[1;36m╚" + "═" * 78 + "╝\033[0m\n")

    errors = 0

    print("\033[1;34m[1/6] Checking automation modules (amu/tools/*.mk)...\033[0m")
    tools_dir = amu_dir / "tools"
    expected_tools = [
        "00-core.mk", "01-init.mk", "02-build.mk", "03-test.mk",
        "04-utils.mk", "05-git.mk", "06-dump.mk", "07-help.mk", "08-amu.mk", "09-example.mk", "10-vendor.mk",
    ]
    for mk in expected_tools:
        mk_path = tools_dir / mk
        if not mk_path.is_file():
            print(f"      • \033[31m[MISSING] {mk}\033[0m")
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
                print(f"      • \033[31m[MAKE SYNTAX ERROR] {mk}: {err_txt}\033[0m")
                errors += 1
            else:
                print(f"      • {mk:<16} \033[1;32m[OK]\033[0m")

    print("\n\033[1;34m[2/6] Checking shell script syntax and +x permissions (*.sh)...\033[0m")
    scripts_dir = amu_dir / "scripts"
    for sh in sorted(scripts_dir.glob("*.sh")):
        res = subprocess.run(["bash", "-n", str(sh)], stdout=subprocess.DEVNULL, stderr=subprocess.PIPE, text=True)
        is_exec = os.access(sh, os.X_OK)
        if res.returncode != 0:
            print(f"      • \033[31m[BASH SYNTAX ERROR] {sh.name}: {res.stderr.strip()}\033[0m")
            errors += 1
        elif not is_exec:
            print(f"      • {sh.name:<24} \033[33m[MISSING +x — fixing]\033[0m")
            sh.chmod(sh.stat().st_mode | 0o111)
        else:
            print(f"      • {sh.name:<24} \033[1;32m[OK]\033[0m")

    print("\n\033[1;34m[3/6] Compiling and verifying Python scripts (*.py)...\033[0m")
    for py in sorted(scripts_dir.glob("*.py")):
        try:
            ast.parse(py.read_text(encoding="utf-8"), filename=str(py))
            print(f"      • {py.name:<24} \033[1;32m[OK]\033[0m")
        except SyntaxError as pe:
            print(f"      • \033[31m[PYTHON SYNTAX ERROR] {py.name}: {pe}\033[0m")
            errors += 1

    print("\n\033[1;34m[4/6] Verifying metadata (.amu-meta) and TOML config...\033[0m")
    meta_file = amu_dir / ".amu-meta"
    cfg_toml = amu_dir / "config-amu" / "amu-config.toml"
    if not cfg_toml.is_file():
        print("      • \033[33m[WARN] Missing amu/config-amu/amu-config.toml — recreated on update\033[0m")
    else:
        text = cfg_toml.read_text(encoding="utf-8", errors="replace")
        if "version =" in text and "auto_check =" in text:
            print("      • amu-config.toml      \033[1;32m[OK]\033[0m")
        else:
            print("      • \033[33m[WARN] amu-config.toml has incomplete structure\033[0m")

    if not meta_file.is_file():
        print("      • \033[31m[MISSING] .amu-meta\033[0m")
        errors += 1
    else:
        print("      • .amu-meta            \033[1;32m[OK]\033[0m")

    print("\n\033[1;34m[5/6] Checking Git quality hooks in .git/hooks/...\033[0m")
    git_hooks = proj_dir / ".git" / "hooks"
    for hk in ("commit-msg", "pre-push"):
        hk_p = git_hooks / hk
        if hk_p.is_file():
            is_exec = os.access(hk_p, os.X_OK)
            res = subprocess.run(["bash", "-n", str(hk_p)], stdout=subprocess.DEVNULL, stderr=subprocess.PIPE, text=True)
            if res.returncode != 0:
                print(f"      • \033[31m[SYNTAX ERROR] .git/hooks/{hk}: {res.stderr.strip()}\033[0m")
                errors += 1
            elif not is_exec:
                print(f"      • .git/hooks/{hk:<12} \033[33m[MISSING +x — fixing]\033[0m")
                hk_p.chmod(hk_p.stat().st_mode | 0o111)
            else:
                print(f"      • .git/hooks/{hk:<12} \033[1;32m[OK]\033[0m")
        else:
            print(f"      • .git/hooks/{hk:<12} \033[33m[not installed — run make git-init]\033[0m")

    print("\n\033[1;34m[6/6] Integrity audit and local customization detection...\033[0m")
    chk_file = amu_dir / ".amu-checksums"
    local_mods, new_files, missing_files = [], [], []

    if chk_file.is_file():
        expected = {}
        for line in chk_file.read_text(encoding="utf-8", errors="replace").splitlines():
            parts = line.strip().split(None, 1)
            if len(parts) == 2:
                expected[parts[1].strip()] = parts[0].strip()

        for rel_path, exp_hash in expected.items():
            f_p = amu_dir / rel_path
            if not f_p.is_file():
                missing_files.append(rel_path)
            elif hashlib.sha256(f_p.read_bytes()).hexdigest() != exp_hash:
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
            print("      • All tooling files match the official release 100% \033[1;32m[MATCH]\033[0m")
        else:
            if missing_files:
                print("      • \033[31mMissing tooling files:\033[0m")
                for mf in missing_files:
                    print(f"        - {mf}")
                errors += len(missing_files)
            if local_mods:
                print("      • \033[1;33mLOCAL MODIFICATIONS DETECTED:\033[0m")
                for lm in local_mods:
                    print(f"         \033[33m✎ {lm}\033[0m (modified locally)")
            if new_files:
                print("      • \033[36mNew files added to AMU Engine:\033[0m")
                for nf in new_files:
                    print(f"         \033[36m+ {nf}\033[0m")
    else:
        print("      • \033[90m(No .amu-checksums file — skipping diff audit)\033[0m")

    print("\n\033[90m----------------------------------------------------------------------\033[0m")
    if errors == 0:
        print(f"\033[1;32m==> SUCCESS: AMU Engine v{version} is 100% healthy!\033[0m")
        print("    (Check for a newer version on GitHub: make amu-status)")
        if local_mods:
            print(f"    ({len(local_mods)} locally modified files verified).")
        print()
        return 0
    print(f"\033[1;31m==> WARNING: Detected {errors} issue(s) in AMU Engine.\033[0m\n")
    return 1


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--project-dir", default=".")
    args = parser.parse_args()
    return test_engine(Path(args.project_dir).resolve())


if __name__ == "__main__":
    raise SystemExit(main())
