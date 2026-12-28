#!/usr/bin/env python3
#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Aktualizacja metadanych i nagłówków projektu Ada (z wykluczeniem amu/ i IDE).
#  -----------------------------------------------------------------------------
#  PATH:             amu-engine/pl/engine/scripts/update-project-meta.py
#  CREATED:          2026-12-20
#  =============================================================================

import argparse
import datetime
import re
import shutil
import sys
from pathlib import Path

DEFAULT_LANG = "pl"
# Katalogi bezwzględnie wykluczone (silnik AMU Engine i konfiguracje edytorów)
SKIP_DIRS = {
    "vendor",
    "amu", ".git", ".idea", ".vscode", ".zed", "dump-txt", "dump",
    "obj", "bin", "lib", "alire", "config", "gnatcov_rts", "__pycache__",
}
ADA_EXTS = (".ads", ".adb", ".gpr", ".adc")


def read_defaults(proj: Path) -> dict[str, str]:
    cur = {
        "author": "PyCoder Gabryl",
        "email": "pycoder.gabryl@gmail.com",
        "github_user": "PyCoder-Gabryl",
        "license": "Apache-2.0",
    }
    cfg = Path.home() / ".amu" / "user-config.toml"
    if cfg.is_file():
        for line in cfg.read_text(encoding="utf-8", errors="replace").splitlines():
            if "=" in line and not line.strip().startswith("#"):
                k, v = line.split("=", 1)
                cur[k.strip()] = v.strip().strip('"')
    alr = proj / "alire.toml"
    if alr.is_file():
        txt = alr.read_text(encoding="utf-8", errors="replace")
        for key, pat in (
            ("license", r'(?m)^licenses\s*=\s*"([^"]+)"'),
            ("author", r'(?m)^authors\s*=\s*\["([^"]+)"'),
            ("github_user", r'(?m)^maintainers-logins\s*=\s*\["([^"]+)"'),
            ("email", r'(?m)^maintainers\s*=\s*\["[^"]*<([^>]+)>"'),
        ):
            m = re.search(pat, txt)
            if m:
                cur[key] = m.group(1)
    return cur


def backup_write(fp: Path, proj: Path, stamp: str, new_txt: str, old_txt: str) -> bool:
    if new_txt == old_txt:
        return False
    rel = fp.relative_to(proj).as_posix()
    bkp = proj / "dump-txt" / "backup" / stamp / rel.replace("/", "__")
    bkp.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(str(fp), str(bkp))
    fp.write_text(new_txt, encoding="utf-8")
    return True


def update_alire(fp: Path, meta: dict[str, str], proj: Path, stamp: str) -> bool:
    old = fp.read_text(encoding="utf-8", errors="replace")
    auth, mail = meta["author"], meta["email"]
    gh, lic = meta["github_user"], meta["license"]
    gh_url = f"https://github.com/{gh}"
    new = re.sub(r"(?m)^authors\s*=\s*.*$", f'authors = ["{auth}"]', old)
    new = re.sub(r"(?m)^maintainers\s*=\s*.*$", f'maintainers = ["{auth} <{mail}>"]', new)
    new = re.sub(r"(?m)^maintainers-logins\s*=\s*.*$", f'maintainers-logins = ["{gh}"]', new)
    new = re.sub(r"(?m)^licenses\s*=\s*.*$", f'licenses = "{lic}"', new)
    new = re.sub(r'(?m)^website\s*=\s*"https://github\.com/[^/]+/', f'website = "{gh_url}/', new)
    return backup_write(fp, proj, stamp, new, old)


def update_ada_header(fp: Path, meta: dict[str, str], proj: Path, stamp: str) -> bool:
    old = fp.read_text(encoding="utf-8", errors="replace")
    if "--  AUTHOR:" not in old and "--  LICENSE:" not in old:
        return False
    gh_url = f"https://github.com/{meta['github_user']}"
    new = re.sub(r"(?m)^(--  AUTHOR:\s+).*$", lambda m: m.group(1) + meta["author"], old)
    new = re.sub(r"(?m)^(--  EMAIL:\s+).*$", lambda m: m.group(1) + meta["email"], new)
    new = re.sub(r"(?m)^(--  GITHUB:\s+).*$", lambda m: m.group(1) + gh_url, new)
    new = re.sub(r"(?m)^(--  LICENSE:\s+).*$", lambda m: m.group(1) + meta["license"], new)
    return backup_write(fp, proj, stamp, new, old)


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--project-dir", default=".")
    ap.add_argument("--author", default="")
    ap.add_argument("--email", default="")
    ap.add_argument("--github", default="")
    ap.add_argument("--license", default="")
    ap.add_argument("--non-interactive", action="store_true")
    args = ap.parse_args()

    proj = Path(args.project_dir).resolve()
    cur = read_defaults(proj)
    old_lic = cur["license"]
    lang = DEFAULT_LANG
    meta_f = proj / "amu" / ".amu-meta"
    if meta_f.is_file():
        for l in meta_f.read_text(encoding="utf-8", errors="replace").splitlines():
            if l.startswith("LANG="):
                val = l.split("=", 1)[1].strip()
                if val in ("pl", "en"):
                    lang = val

    if args.non_interactive or not sys.stdin.isatty():
        meta = {
            "author": args.author or cur["author"],
            "email": args.email or cur["email"],
            "github_user": args.github or cur["github_user"],
            "license": args.license or cur["license"],
        }
    else:
        hdr = "AKTUALIZACJA METADANYCH I NAGŁÓWKÓW PROJEKTU ADA" if lang == "pl" else "UPDATE ADA PROJECT METADATA & HEADERS"
        note = "Pomija: amu/ (AMU Engine) oraz konfiguracje edytorów." if lang == "pl" else "Skips: amu/ (AMU Engine) and editor configs."
        print(f"\n=== {hdr} ===\n  {note}")
        if lang == "pl":
            p_auth, p_mail, p_gh, p_lic = "  1. Autor", "  2. E-mail", "  3. GitHub", "  4. Licencja SPDX"
        else:
            p_auth, p_mail, p_gh, p_lic = "  1. Author", "  2. E-mail", "  3. GitHub", "  4. License SPDX"
        try:
            meta = {
                "author": input(f"{p_auth} [{cur['author']}]: ").strip() or cur["author"],
                "email": input(f"{p_mail} [{cur['email']}]: ").strip() or cur["email"],
                "github_user": input(f"{p_gh} [{cur['github_user']}]: ").strip() or cur["github_user"],
                "license": input(f"{p_lic} [{cur['license']}]: ").strip() or cur["license"],
            }
        except EOFError:
            print("\nPrzerwano / Aborted (Ctrl+D).")
            return 130
    stamp = datetime.datetime.now().strftime("%Y%m%d-%H%M%S")
    changed: list[str] = []
    for alr_p in (proj / "alire.toml", proj / "example" / "alire.toml"):
        if alr_p.is_file() and update_alire(alr_p, meta, proj, stamp):
            changed.append(str(alr_p.relative_to(proj)))

    for fp in sorted(proj.rglob("*")):
        if not fp.is_file() or any(part in SKIP_DIRS for part in fp.relative_to(proj).parts):
            continue
        if fp.suffix in ADA_EXTS and update_ada_header(fp, meta, proj, stamp):
            changed.append(str(fp.relative_to(proj)))

    lbl = "Zaktualizowano plików" if lang == "pl" else "Updated files"
    print(f"==> {lbl}: {len(changed)}")
    for rel in changed:
        print(f"    • {rel}")
    if meta["license"] != old_lic:
        new_lic = meta["license"]
        msg = (
            f"UWAGA: Zmieniono identyfikator licencji ({old_lic} -> {new_lic}). "
            "Sprawdź i podmień ręcznie treść pliku prawnego LICENSE!"
            if lang == "pl" else
            f"WARN: License changed ({old_lic} -> {new_lic}). "
            "Review and update the legal LICENSE file manually!"
        )
        print("\n  " + msg)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
