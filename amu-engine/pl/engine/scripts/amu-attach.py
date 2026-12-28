#!/usr/bin/env python3
#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Bezpieczne wpinanie AMU Engine w istniejący projekt Ada
#                    (audyt, backup starych Makefile/katalogów, scalanie
#                    .gitignore, brakujące pliki uniwersalne, IDE i hooki).
#  -----------------------------------------------------------------------------
#  PATH:             amu-engine/pl/engine/scripts/amu-attach.py
#  CREATED:          2026-12-20
#  =============================================================================

import argparse
import datetime
import difflib
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

SKIP_SCAN = {
    ".git", ".idea", ".vscode", ".zed", "amu", "amu-engine", "amu-builder",
    "example", "tests", "obj", "bin", "lib", "alire", "config", "gnatcov_rts",
    "dump", "dump-txt", "logs", "tmp", "dist", "data", "doc", "vendor", "__pycache__",
}


def c(code: str, text: str) -> str:
    return f"\033[{code}m{text}\033[0m" if sys.stdout.isatty() and not os.environ.get("NO_COLOR") else text


def ask(prompt: str, default: str, non_int: bool) -> str:
    if non_int:
        return default
    try:
        return input(c("36;1", prompt)).strip() or default
    except EOFError:
        if sys.stdin.isatty():
            print("\n" + c("33", "Przerwano / Aborted (Ctrl+D)."))
            raise SystemExit(130)
        return default


def ask_choice(prompt: str, valid: tuple[str, ...], default: str, non_int: bool, lang: str) -> str:
    if non_int:
        return default
    while True:
        try:
            ans = input(c("36;1", prompt)).strip() or default
        except EOFError:
            if sys.stdin.isatty():
                print("\n" + c("33", "Przerwano / Aborted (Ctrl+D)."))
                raise SystemExit(130)
            return default
        if ans in valid:
            return ans
        msg = f"Nieprawidłowy wybór '{ans}'." if lang == "pl" else f"Invalid choice '{ans}'."
        print("    " + c("33", msg))


def find_legacy_dirs(proj: Path) -> list[Path]:
    found: list[Path] = []
    for item in sorted(proj.iterdir()):
        if not item.is_dir() or item.name in SKIP_SCAN:
            continue
        has_mk = any(item.rglob("*.mk")) or (item / "Makefile").is_file()
        is_named = item.name.lower() in ("make", "make-tools", "mk", "makefile-utils")
        if has_mk or (is_named and any(item.iterdir())):
            found.append(item)
    return found


def backup_item(src: Path, proj: Path, stamp: str, move: bool, backups: list[str]) -> str:
    dst = proj / "dump-txt" / "backup" / stamp / src.name
    dst.parent.mkdir(parents=True, exist_ok=True)
    if move:
        shutil.move(str(src), str(dst))
    elif src.is_dir():
        shutil.copytree(str(src), str(dst), dirs_exist_ok=True)
    else:
        shutil.copy2(str(src), str(dst))
    rel = f"dump-txt/backup/{stamp}/{src.name}"
    backups.append(f"{src.name} -> {rel} ({'moved' if move else 'copied'})")
    return rel


def handle_legacy_dirs(
    proj: Path, stamp: str, lang: str, non_int: bool, archive_mode: str,
    backups: list[str], manual: list[str],
) -> None:
    dirs = find_legacy_dirs(proj)
    if not non_int:
        q_ext = (
            "Czy wskazać dodatkowy stary katalog z narzędziami do backupu? [Enter = nie]: "
            if lang == "pl" else
            "Specify an extra legacy tooling directory to back up? [Enter = none]: "
        )
        extra = ask(q_ext, "", non_int)
        if extra:
            ep = proj / extra
            if ep.is_dir() and ep not in dirs and ep.name not in SKIP_SCAN:
                dirs.append(ep)

    for d in dirs:
        msg = f"Wykryto stary katalog automatyzacji: {d.name}/" if lang == "pl" else f"Detected legacy tooling dir: {d.name}/"
        print(f"\n  {c('33;1', '!')} {msg}")
        if archive_mode:
            ch = {"move": "1", "copy": "2", "skip": "3"}.get(archive_mode, "2")
        else:
            print("    [1] Przenieś do backupu i wyczyść katalog projektu" if lang == "pl" else "    [1] Move to backup and clean project root")
            print("    [2] Tylko skopiuj do backupu (zostaw oryginał)" if lang == "pl" else "    [2] Copy to backup only (keep original)")
            print("    [3] Pomiń" if lang == "pl" else "    [3] Skip")
            ch = ask_choice("    Wybór [1]: " if lang == "pl" else "    Choice [1]: ", ("1", "2", "3"), "1", non_int, lang)
        if ch == "1":
            rel = backup_item(d, proj, stamp, True, backups)
            print(f"      • {d.name}/ -> {rel} {c('32', '[przeniesiono]' if lang == 'pl' else '[moved]')}")
        elif ch == "2":
            rel = backup_item(d, proj, stamp, False, backups)
            print(f"      • {d.name}/ -> {rel} {c('32', '[skopiowano]' if lang == 'pl' else '[copied]')}")
            manual.append(f"Usuń ręcznie po testach: {d.name}/" if lang == "pl" else f"Remove manually after testing: {d.name}/")
        else:
            manual.append(f"Sprawdź stary katalog: {d.name}/" if lang == "pl" else f"Review legacy directory: {d.name}/")


def handle_makefile(
    proj: Path, amu_root: Path, stamp: str, lang: str, non_int: bool,
    archive_mode: str, backups: list[str], added: list[str], manual: list[str],
) -> None:
    mk_src = amu_root / "Makefile"
    if not mk_src.is_file():
        mk_src = Path.home() / ".amu" / "Makefile"
    if not mk_src.is_file():
        return
    mk_dst = proj / "Makefile"
    new_txt = mk_src.read_text(encoding="utf-8")
    if not mk_dst.is_file():
        mk_dst.write_text(new_txt, encoding="utf-8")
        added.append("Makefile")
        print(f"      • Makefile {'[utworzono]' if lang == 'pl' else '[created]'}")
        return
    old_txt = mk_dst.read_text(encoding="utf-8", errors="replace")
    if old_txt == new_txt:
        print(f"      • Makefile {c('90', '[zgodny]' if lang == 'pl' else '[unchanged]')}")
        return
    diff = list(difflib.unified_diff(old_txt.splitlines(), new_txt.splitlines(), "a/Makefile", "b/Makefile", lineterm=""))
    print(f"\n  {c('33;1', '!')} Makefile {'już istnieje (pokazuję fragment różnic):' if lang == 'pl' else 'already exists (diff preview):'}")
    for dl in diff[:20]:
        col = "32" if dl.startswith("+") and not dl.startswith("+++") else ("31" if dl.startswith("-") and not dl.startswith("---") else "90")
        print("    " + c(col, dl))
    if archive_mode in ("move", "copy"):
        ch = "1"
    elif archive_mode == "skip":
        ch = "2"
    else:
        print("    [1] Zastąp cienkim Makefile AMU (stary do backupu; własne reguły przenieś do project.mk)" if lang == "pl" else "    [1] Replace with thin AMU Makefile (backup old; custom rules go in project.mk)")
        print("    [2] Zachowaj stary Makefile" if lang == "pl" else "    [2] Keep existing Makefile")
        ch = ask_choice("    Wybór [1]: " if lang == "pl" else "    Choice [1]: ", ("1", "2"), "1", non_int, lang)
    if ch == "1":
        rel = backup_item(mk_dst, proj, stamp, False, backups)
        mk_dst.write_text(new_txt, encoding="utf-8")
        added.append("Makefile")
        manual.append(
            f"Jeśli stary Makefile miał własne cele, przenieś je z {rel} do project.mk"
            if lang == "pl" else
            f"If old Makefile had custom targets, move them from {rel} into project.mk"
        )
    else:
        manual.append(
            "Dołącz ręcznie moduły amu/tools/*.mk do istniejącego Makefile"
            if lang == "pl" else
            "Include amu/tools/*.mk manually in your existing Makefile"
        )


def norm_gi(line: str) -> str:
    return line.strip().lstrip("/")


def handle_gitignore(
    proj: Path, tpl_path: Path, stamp: str, lang: str, non_int: bool,
    gi_mode: str, backups: list[str], added: list[str], manual: list[str],
) -> None:
    dst = proj / ".gitignore"
    new_txt = tpl_path.read_text(encoding="utf-8")
    if not dst.is_file():
        dst.write_text(new_txt, encoding="utf-8")
        added.append(".gitignore")
        print(f"      • .gitignore {'[utworzono]' if lang == 'pl' else '[created]'}")
        return

    old_txt = dst.read_text(encoding="utf-8", errors="replace")
    old_rules = [l.strip() for l in old_txt.splitlines() if l.strip() and not l.strip().startswith("#")]
    new_rules = [l.strip() for l in new_txt.splitlines() if l.strip() and not l.strip().startswith("#")]
    old_norm = {norm_gi(x) for x in old_rules}
    new_norm = {norm_gi(x) for x in new_rules}
    only_old = [x for x in old_rules if norm_gi(x) not in new_norm]
    only_new = [x for x in new_rules if norm_gi(x) not in old_norm]
    if not only_old and not only_new:
        print(f"      • .gitignore {c('90', '[zgodny]' if lang == 'pl' else '[unchanged]')}")
        return

    print(f"\n  {c('33;1', '!')} .gitignore — {'porównanie reguł:' if lang == 'pl' else 'rule comparison:'}")
    print(f"    - {'Tylko w starym pliku' if lang == 'pl' else 'Only in existing'}: {len(only_old)} ({', '.join(only_old[:6])})")
    print(f"    - {'Tylko w szablonie AMU' if lang == 'pl' else 'Only in AMU template'}: {len(only_new)} ({', '.join(only_new[:6])})")
    if gi_mode:
        ch = {"merge-new": "1", "merge-old": "2", "replace": "3", "skip": "4"}.get(gi_mode, "1")
    else:
        print("    [1] Nowy .gitignore AMU + dopisz unikalne reguły ze starego" if lang == "pl" else "    [1] New AMU .gitignore + append unique rules from existing")
        print("    [2] Stary .gitignore + dopisz brakujące reguły AMU na końcu" if lang == "pl" else "    [2] Keep existing .gitignore + append missing AMU rules")
        print("    [3] Zastąp całkowicie nowym .gitignore AMU" if lang == "pl" else "    [3] Replace completely with AMU .gitignore")
        print("    [4] Pomiń" if lang == "pl" else "    [4] Skip")
        ch = ask_choice("    Wybór [1]: " if lang == "pl" else "    Choice [1]: ", ("1", "2", "3", "4"), "1", non_int, lang)
    if ch == "4":
        manual.append("Porównaj ręcznie .gitignore z amu/ide/universal/.gitignore.tpl" if lang == "pl" else "Manually compare .gitignore with amu/ide/universal/.gitignore.tpl")
        return
    backup_item(dst, proj, stamp, False, backups)
    if ch == "1":
        hdr = "\n#  Zachowane reguły z poprzedniego .gitignore\n" if lang == "pl" else "\n#  Preserved rules from previous .gitignore\n"
        out = new_txt.rstrip() + "\n" + ((hdr + "\n".join(only_old) + "\n") if only_old else "")
    elif ch == "2":
        hdr = "\n#  Reguły dopisane przez AMU Framework\n" if lang == "pl" else "\n#  Rules appended by AMU Framework\n"
        out = old_txt.rstrip() + "\n" + ((hdr + "\n".join(only_new) + "\n") if only_new else "")
    else:
        out = new_txt
    dst.write_text(out, encoding="utf-8")
    added.append(".gitignore")


def detect_gpr_info(proj: Path) -> tuple[str, str, bool, bool]:
    gprs = sorted(p for p in proj.glob("*.gpr") if p.name != "gnatcov_rts.gpr")
    if not gprs:
        low = re.sub(r"[^a-z0-9_]", "_", proj.name.lower()).strip("_") or "ada_app"
        return "".join(w.capitalize() for w in low.split("_")) or "Ada_App", low, False, False
    txt = gprs[0].read_text(encoding="utf-8", errors="replace")
    m = re.search(r"(?im)^\s*(?:library\s+)?project\s+([A-Za-z0-9_]+)\s+is\b", txt)
    pas = m.group(1) if m else gprs[0].stem
    has_modes = "BUILD_MODE" in txt and "SPARK_MODE" in txt
    is_lib = bool(re.search(r"(?im)^\s*library\s+project\b", txt))
    return pas, gprs[0].stem, is_lib, has_modes


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--project-dir", required=True)
    ap.add_argument("--amu-root", required=True)
    ap.add_argument("--lang", default="pl", choices=["pl", "en"])
    ap.add_argument("--non-interactive", action="store_true")
    ap.add_argument("--archive-mode", default="", choices=["", "move", "copy", "skip"])
    ap.add_argument("--gitignore-mode", default="", choices=["", "merge-new", "merge-old", "replace", "skip"])
    args = ap.parse_args()

    proj = Path(args.project_dir).resolve()
    amu_root = Path(args.amu_root).resolve()
    non_int = args.non_interactive or (not sys.stdin.isatty())
    stamp = datetime.datetime.now().strftime("%Y%m%d-%H%M%S")
    backups, added, manual = [], [], []
    pas, low, is_lib, has_modes = detect_gpr_info(proj)

    uni = proj / "amu" / "ide" / "universal"
    if not uni.is_dir():
        uni = Path.home() / ".amu" / "amu-engine" / args.lang / "ide" / "universal"

    print(f"\n{c('36;1', '=== INTEGRACJA AMU ENGINE Z ISTNIEJĄCYM PROJEKTEM ADA ===' if args.lang == 'pl' else '=== ATTACHING AMU ENGINE TO EXISTING ADA PROJECT ===')}")
    handle_legacy_dirs(proj, stamp, args.lang, non_int, args.archive_mode, backups, manual)
    handle_makefile(proj, amu_root, stamp, args.lang, non_int, args.archive_mode, backups, added, manual)

    if uni.is_dir():
        if (uni / ".gitignore.tpl").is_file():
            handle_gitignore(proj, uni / ".gitignore.tpl", stamp, args.lang, non_int, args.gitignore_mode, backups, added, manual)
        for src_name, dst_rel in (
            (".editorconfig.tpl", ".editorconfig"), (".clang-format.tpl", ".clang-format"),
            (".cz.toml.tpl", ".cz.toml"), (".gitmodules.tpl", ".gitmodules"),
            ("github/ci.yml.tpl", ".github/workflows/ci.yml"),
        ):
            src_f, dst_f = uni / src_name, proj / dst_rel
            if src_f.is_file() and not dst_f.exists():
                dst_f.parent.mkdir(parents=True, exist_ok=True)
                content = src_f.read_text(encoding="utf-8").replace("@PROJECT@", pas).replace("@PROJECT_LOWER@", low)
                dst_f.write_text(content, encoding="utf-8")
                added.append(dst_rel)
                print(f"      • {dst_rel:<34} {c('32', '[dodano]' if args.lang == 'pl' else '[added]')}")

    if (proj / ".git").is_dir():
        for hk in ("commit-msg", "pre-push"):
            hk_src = proj / "amu" / "hooks" / f"{hk}.githook"
            hk_dst = proj / ".git" / "hooks" / hk
            if hk_src.is_file() and not hk_dst.exists():
                hk_dst.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(str(hk_src), str(hk_dst))
                os.chmod(hk_dst, 0o755)
                added.append(f".git/hooks/{hk}")

    if not has_modes:
        manual.append(
            "Twój plik *.gpr nie definiuje BUILD_MODE/SPARK_MODE — porównaj z ~/.amu/amu-engine/pl/ada-init/"
            if args.lang == "pl" else
            "Your *.gpr lacks BUILD_MODE/SPARK_MODE — compare with ~/.amu/amu-engine/en/ada-init/"
        )

    ide_py = proj / "amu" / "scripts" / "amu-ide.py"
    if ide_py.is_file():
        cmd = [sys.executable, "-B", str(ide_py), "--project-dir", str(proj), "--lang", args.lang, "--mode", "project-setup"]
        if non_int:
            cmd.append("--non-interactive")
        subprocess.run(cmd, check=False)

    rep = proj / "dump-txt" / "reports" / "post-install.txt"
    rep.parent.mkdir(parents=True, exist_ok=True)
    extra = ["", "--- ATTACH / MIGRATION SUMMARY ---"]
    extra.extend(f"  [BAK] {b}" for b in backups) if backups else extra.append("  (no backups)")
    extra.extend(f"  [ADD] {a}" for a in added)
    extra.extend(f"  [ ] {m}" for m in manual)
    rep.write_text((rep.read_text(encoding="utf-8") if rep.is_file() else "") + "\n".join(extra) + "\n", encoding="utf-8")
    print(f"  {c('32', '==> Zakończono integrację AMU.' if args.lang == 'pl' else '==> AMU attach finished.')} ({rep.relative_to(proj)})")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
