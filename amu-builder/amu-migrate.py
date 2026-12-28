#!/usr/bin/env python3
"""Unified AMU update & migration engine (v0.x/v1.x/v2.x/v3.x -> current)."""

from __future__ import annotations

import argparse
import datetime
import difflib
import hashlib
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

PROTECTED_ROOT_DIRS = {
    "src", "tests", "data", "doc", "vendor", "example",
    ".git", "obj", "bin", "lib", "alire", "config", "gnatcov_rts",
    "dump-txt", "logs", "tmp", "dist", "__pycache__",
}
SKIP_SCAN_LEGACY = PROTECTED_ROOT_DIRS | {
    "amu", "amu-engine", "amu-builder", ".idea", ".vscode", ".zed", "dump",
}
LEGACY_NAMES = {"make", "make-tools", "mk", "makefile-utils"}


def use_color() -> bool:
    return sys.stdout.isatty() and not os.environ.get("NO_COLOR")


def c(code: str, text: str) -> str:
    return f"\033[{code}m{text}\033[0m" if use_color() else text


def parse_semver(ver: str) -> tuple[int, int, int]:
    clean = ver.strip().split("+")[0].split("-")[0]
    parts = clean.split(".")
    nums = []
    for i in range(3):
        try:
            nums.append(int(re.sub(r"[^0-9]", "", parts[i])) if i < len(parts) else 0)
        except ValueError:
            nums.append(0)
    return (nums[0], nums[1], nums[2])


def read_ver(path: Path, default: str = "0.0.0") -> str:
    if path.is_file():
        lines = path.read_text(encoding="utf-8", errors="replace").splitlines()
        if lines and lines[0].strip():
            return lines[0].strip()
    return default


def ask_line(prompt: str, default: str, non_int: bool, lang: str) -> str:
    if non_int:
        return default
    try:
        ans = input(c("36;1", prompt)).strip()
        return ans if ans else default
    except EOFError:
        if sys.stdin.isatty():
            msg = "Przerwano (Ctrl+D)." if lang == "pl" else "Aborted (Ctrl+D)."
            print("\n" + c("33", msg))
            raise SystemExit(130)
        return default


def ask_choice(prompt: str, valid: tuple[str, ...], default: str, non_int: bool, lang: str) -> str:
    if non_int:
        return default
    while True:
        ans = ask_line(prompt, default, non_int=False, lang=lang).lower()
        if ans in valid:
            return ans
        msg = f"Nieprawidłowy wybór '{ans}'." if lang == "pl" else f"Invalid choice '{ans}'."
        print("    " + c("33", msg))


def ask_yn(prompt: str, default_yes: bool, non_int: bool, lang: str) -> bool:
    if non_int:
        return default_yes
    def_s = "y" if default_yes else "n"
    while True:
        ans = ask_line(prompt, def_s, non_int=False, lang=lang).lower()
        if ans in ("t", "tak", "y", "yes"):
            return True
        if ans in ("n", "nie", "no"):
            return False
        msg = "Wpisz t/tak/y/yes lub n/nie/no." if lang == "pl" else "Enter y/yes/t/tak or n/no/nie."
        print("    " + c("33", msg))


def parse_makefile_includes(proj: Path) -> tuple[list[Path], set[str]]:
    mk = proj / "Makefile"
    if not mk.is_file():
        return [], set()
    vars_map: dict[str, str] = {"CURDIR": str(proj)}
    inc_files: list[Path] = []
    inc_top_dirs: set[str] = set()
    raw_lines = mk.read_text(encoding="utf-8", errors="replace").splitlines()
    for raw in raw_lines:
        line = raw.split("#", 1)[0].strip()
        if not line:
            continue
        m_var = re.match(r"^([A-Za-z_][A-Za-z0-9_]*)\s*[:?+]?=\s*(.+)$", line)
        if m_var:
            k, v = m_var.group(1), m_var.group(2).strip()
            for vk, vv in vars_map.items():
                v = v.replace(f"$({vk})", vv).replace(f"${{{vk}}}", vv)
            vars_map[k] = v
            continue
        m_inc = re.match(r"^(?:[-s]?include)\s+(.+)$", line)
        if not m_inc:
            continue
        for tok in m_inc.group(1).split():
            exp = tok
            for vk, vv in vars_map.items():
                exp = exp.replace(f"$({vk})", vv).replace(f"${{{vk}}}", vv)
            if "$(" in exp or "${" in exp:
                continue
            if "amu/tools" in exp or "amu-builder" in exp or exp.endswith("project.mk"):
                continue
            cand = Path(exp) if Path(exp).is_absolute() else (proj / exp)
            matches = sorted(proj.glob(str(cand.relative_to(proj)))) if ("*" in exp and cand.is_relative_to(proj)) else ([cand] if cand.exists() else [])
            for hit in matches:
                if hit.is_file() and hit.resolve().is_relative_to(proj.resolve()):
                    rel = hit.resolve().relative_to(proj.resolve())
                    inc_files.append(hit.resolve())
                    if len(rel.parts) > 1:
                        inc_top_dirs.add(rel.parts[0])
    return inc_files, inc_top_dirs


def read_meta(proj: Path) -> dict[str, str]:
    data = {"LANG": "pl", "VERSION": "", "PROFILE": "", "INSTALLED_DATE": ""}
    meta = proj / "amu" / ".amu-meta"
    if meta.is_file():
        for ln in meta.read_text(encoding="utf-8", errors="replace").splitlines():
            if "=" in ln:
                k, v = ln.split("=", 1)
                data[k.strip()] = v.strip()
    if data["LANG"] not in ("pl", "en"):
        data["LANG"] = "pl"
    return data


def audit_checksums(amu_dir: Path) -> tuple[list[str], list[str]]:
    chk = amu_dir / ".amu-checksums"
    if not chk.is_file():
        return [], []
    expected: dict[str, str] = {}
    for ln in chk.read_text(encoding="utf-8", errors="replace").splitlines():
        parts = ln.strip().split(None, 1)
        if len(parts) == 2:
            expected[parts[1].strip()] = parts[0].strip()
    mods, added = [], []
    for rel, digest in expected.items():
        fp = amu_dir / rel
        if fp.is_file() and hashlib.sha256(fp.read_bytes()).hexdigest() != digest:
            mods.append(rel)
    for cat in ("tools", "scripts", "hooks", "ide", "misc"):
        cdir = amu_dir / cat
        if cdir.is_dir():
            for fp in sorted(cdir.rglob("*")):
                if fp.is_file() and "__pycache__" not in fp.parts and fp.name != ".DS_Store":
                    rel = fp.relative_to(amu_dir).as_posix()
                    if rel not in expected:
                        added.append(rel)
    return mods, added


def collect_manual_notes(proj: Path, lang: str) -> list[str]:
    notes: list[str] = []
    gprs = sorted(p for p in proj.glob("*.gpr") if p.name != "gnatcov_rts.gpr")
    if gprs:
        gtxt = gprs[0].read_text(encoding="utf-8", errors="replace")
        if "BUILD_MODE" not in gtxt or "SPARK_MODE" not in gtxt:
            notes.append(f"{gprs[0].name}: brak BUILD_MODE/SPARK_MODE (porównaj z szablonem v3)"
                         if lang == "pl" else f"{gprs[0].name}: missing BUILD_MODE/SPARK_MODE (compare with v3 template)")
        if '"sanitized"' not in gtxt:
            notes.append(f"{gprs[0].name}: brak trybu kompilacji 'sanitized' (ASan/UBSan)"
                         if lang == "pl" else f"{gprs[0].name}: missing 'sanitized' build mode (ASan/UBSan)")
        if "-D1M" in gtxt:
            notes.append(f"{gprs[0].name}: zawiera przestarzałą flagę -D1M (problem na macOS ARM64)"
                         if lang == "pl" else f"{gprs[0].name}: contains obsolete -D1M flag (breaks on macOS ARM64)")
    alr = proj / "alire.toml"
    if alr.is_file():
        atxt = alr.read_text(encoding="utf-8", errors="replace")
        if re.search(r'(?m)^\s*aunit\s*=\s*"\*"', atxt) or re.search(r'(?m)^\s*aunit\s*=\s*"27\.0\.0', atxt):
            notes.append('alire.toml: pod [[depends-on]] ustaw dokładnie: aunit = "/=27.0.0 & <28.0.0" (wyklucza wadliwe 27.0.0: Tested_Line=0 -> CONSTRAINT_ERROR)'
                         if lang == "pl" else 'alire.toml: under [[depends-on]] set exactly: aunit = "/=27.0.0 & <28.0.0" (excludes broken 27.0.0)')
    if (proj / "dump").is_dir() and not (proj / "dump-txt").is_dir():
        notes.append("Stary katalog dump/ pozostaje nietknięty (v3 używa dump-txt/)"
                     if lang == "pl" else "Legacy dump/ directory kept intact (v3 uses dump-txt/)")
    return notes


def detect_state(proj: Path, target_ver: str) -> dict:
    if (proj / ".amu-repo").is_file():
        return {"state": "BUILDER_REPO", "lang": "pl", "local_ver": read_ver(proj / "VERSION")}
    inc_files, inc_dirs = parse_makefile_includes(proj)
    legacy_dirs: list[Path] = []
    unrelated_mk_dirs: list[Path] = []
    for item in sorted(proj.iterdir()):
        if not item.is_dir():
            continue
        if item.name in inc_dirs and item.name not in ("amu",):
            legacy_dirs.append(item)
            continue
        if item.name in SKIP_SCAN_LEGACY:
            continue
        if item.name.lower() in LEGACY_NAMES and any(item.iterdir()):
            legacy_dirs.append(item)
        elif any(item.rglob("*.mk")) or any(item.rglob("Makefile")):
            unrelated_mk_dirs.append(item)
    legacy_root_mks = [p for p in sorted(proj.glob("*.mk")) if p.name != "project.mk" and p in inc_files]

    has_amu = (proj / "amu").is_dir()
    has_ada = bool(list(proj.glob("*.gpr"))) or (proj / "alire.toml").is_file() or (proj / "src").is_dir()
    meta = read_meta(proj)
    lang = meta["LANG"]
    local_ver = read_ver(proj / "amu" / "VERSION", meta["VERSION"] or "0.0.0") if has_amu else "0.0.0"
    mods, added = audit_checksums(proj / "amu") if has_amu else ([], [])

    if has_amu:
        lt, rt = parse_semver(local_ver), parse_semver(target_ver)
        if lt == rt:
            state = "AMU_CURRENT"
        elif lt > rt:
            state = "AMU_NEWER"
        elif lt[0] < rt[0]:
            state = "AMU_MAJOR_OLD"
        else:
            state = "AMU_COMPAT"
    elif legacy_dirs or legacy_root_mks:
        state = "LEGACY_AMU"
    elif has_ada:
        state = "ADA_NO_AMU"
    else:
        state = "EMPTY"

    return {
        "state": state,
        "lang": lang,
        "local_ver": local_ver,
        "meta": meta,
        "legacy_dirs": legacy_dirs,
        "legacy_root_mks": legacy_root_mks,
        "unrelated_mk_dirs": unrelated_mk_dirs,
        "checksum_mods": mods,
        "checksum_new": added,
        "manual_notes": collect_manual_notes(proj, lang),
    }


def print_two_listings(proj: Path, info: dict, target_ver: str, is_migration: bool, lang: str) -> None:
    hdr_u = "LISTING 1 — NIETKNIĘTE (chronione)" if lang == "pl" else "LISTING 1 — UNTOUCHED (protected)"
    hdr_c = "LISTING 2 — ZMIENIANE / USUWANE / DODAWANE" if lang == "pl" else "LISTING 2 — CHANGED / REMOVED / ADDED"
    print("\n" + c("32;1", f"  {hdr_u}"))
    untouched = []
    for item in sorted(proj.iterdir()):
        if item.name in ("amu", "Makefile", ".gitignore"):
            continue
        if item in info["legacy_dirs"] or item in info["legacy_root_mks"]:
            continue
        if item.name in PROTECTED_ROOT_DIRS or item.name in ("alire.toml", "project.mk", "README.md", "ROADMAP.md", "VERSION", "LICENSE", "NOTICE") or item.suffix == ".gpr":
            untouched.append(item.name + ("/" if item.is_dir() else ""))
    if untouched:
        print("    " + ", ".join(untouched[:18]) + (" ..." if len(untouched) > 18 else ""))
    else:
        print("    (brak plików projektu)" if lang == "pl" else "    (no project files yet)")
    for ud in info["unrelated_mk_dirs"]:
        print("    " + c("90", f"• {ud.name}/ — nieładowany przez Makefile (zostaje nietknięty)" if lang == "pl"
                             else f"• {ud.name}/ — not included by root Makefile (untouched)"))

    print("\n" + c("33;1", f"  {hdr_c}"))
    if (proj / "amu").is_dir():
        lbl_del = "pełny backup -> usunięcie starego amu/" if is_migration else "aktualizacja plików w amu/"
        print(f"    [BACKUP -> {'ZASTĄP' if is_migration else 'UPDATE'}] amu/ (v{info['local_ver']} -> v{target_ver}; {lbl_del})")
        print("    [ZACHOWANE]        amu/config-amu/amu-config.toml, LANG/PROFILE/INSTALLED_DATE")
    else:
        print(f"    [NOWE]             amu/ (v{target_ver})")
    if info["checksum_mods"]:
        print(c("33", f"    [LOKALNE ZMIANY]   {len(info['checksum_mods'])} plik(ów) zmienionych w amu/: {', '.join(info['checksum_mods'][:5])}"))
    for ld in info["legacy_dirs"]:
        print(f"    [LEGACY -> WYBÓR]  {ld.name}/")
    for lm in info["legacy_root_mks"]:
        print(f"    [LEGACY -> WYBÓR]  {lm.name}")
    if is_migration or info["state"] == "ADA_NO_AMU":
        print("    [DIFF + WYBÓR]     Makefile, .gitignore, .git/hooks/commit-msg, .git/hooks/pre-push")
        print("    [UZUPEŁNIĆ]        brakujące pliki uniwersalne (.editorconfig, .cz.toml, ci.yml) i profile IDE")
    if info["manual_notes"]:
        print("\n" + c("36;1", "  UWAGI RĘCZNE (bez modyfikacji):" if lang == "pl" else "  MANUAL NOTES (no automatic edit):"))
        for note in info["manual_notes"]:
            print(f"    [i] {note}")


def git_safety_checkpoint(proj: Path, local_ver: str, target_ver: str, lang: str, non_int: bool, git_mode: str) -> str:
    if not (proj / ".git").is_dir():
        msg = "Brak repozytorium Git — brak punktu przywracania w Git (będzie sam backup katalogowy)." if lang == "pl" else "No Git repository — relying on filesystem backup only."
        print("\n  " + c("33", "! " + msg))
        if git_mode == "skip" or non_int:
            return ""
        print()
        print("    " + c("32", "[1]") + (" Zainicjuj Git i utwórz commit bazowy" if lang == "pl" else " Initialize Git and create baseline commit"))
        print("    " + c("36", "[2]") + (" Kontynuuj tylko z backupem katalogowym" if lang == "pl" else " Continue with filesystem backup only"))
        print("    " + c("31", "[0]") + (" Anuluj" if lang == "pl" else " Abort"))
        print()
        ch = ask_choice("    Wybór [2]: " if lang == "pl" else "    Choice [2]: ", ("1", "2", "0"), "2", False, lang)
        if ch == "0":
            raise SystemExit(130)
        if ch == "1":
            subprocess.run(["git", "init", "-b", "main"], cwd=proj, check=False)
            subprocess.run(["git", "add", "-A"], cwd=proj, check=False)
            subprocess.run(["git", "commit", "-m", f"chore: punkt bezpieczenstwa przed migracja AMU v{local_ver} -> v{target_ver}"], cwd=proj, check=False)
            r = subprocess.run(["git", "rev-parse", "--short", "HEAD"], cwd=proj, capture_output=True, text=True)
            return r.stdout.strip()
        return ""

    st = subprocess.run(["git", "status", "-s"], cwd=proj, capture_output=True, text=True).stdout.strip()
    head = subprocess.run(["git", "rev-parse", "--short", "HEAD"], cwd=proj, capture_output=True, text=True).stdout.strip()
    if not st:
        lbl = f"Git czysty (HEAD: {head}). Cofnięcie w razie potrzeby: git reset --hard {head}" if lang == "pl" else f"Git clean (HEAD: {head}). Rollback: git reset --hard {head}"
        print("\n  " + c("32", "[OK] ") + lbl)
        return head

    lines = st.splitlines()
    print("\n  " + c("33;1", f"! Wykryto niezatwierdzone zmiany w Git ({len(lines)} poz.):" if lang == "pl" else f"! Uncommitted Git changes ({len(lines)} items):"))
    for ln in lines[:10]:
        print("    " + ln)
    if len(lines) > 10:
        print(f"    ... (+{len(lines) - 10})")
    print("    " + c("90", "(Pliki ignorowane przez .gitignore i tak zapisze backup w dump-txt/backup/.)" if lang == "pl"
                        else "(Gitignored files are still saved in dump-txt/backup/.)"))
    if git_mode == "commit":
        ch = "1"
    elif git_mode == "skip":
        ch = "2"
    elif non_int:
        ch = "2"
    else:
        print()
        print("    " + c("32", "[1]") + (" Utwórz commit bezpieczeństwa (chore: ...)" if lang == "pl" else " Create safety commit (chore: ...)"))
        print("    " + c("36", "[2]") + (" Pomiń commit (tylko backup katalogowy)" if lang == "pl" else " Skip commit (filesystem backup only)"))
        print("    " + c("31", "[0]") + (" Anuluj" if lang == "pl" else " Abort"))
        print()
        ch = ask_choice("    Wybór [1]: " if lang == "pl" else "    Choice [1]: ", ("1", "2", "0"), "1", False, lang)
    if ch == "0":
        raise SystemExit(130)
    if ch == "1":
        subprocess.run(["git", "add", "-A"], cwd=proj, check=False)
        msg_c = f"chore: punkt bezpieczenstwa przed migracja AMU v{local_ver} -> v{target_ver}"
        r = subprocess.run(["git", "commit", "-m", msg_c], cwd=proj, capture_output=True, text=True)
        if r.returncode != 0:
            print("    " + c("33", f"! Nie udało się wykonać commitu ({r.stderr.strip()[:120]}) — zostaje backup katalogowy."))
            return head
        head = subprocess.run(["git", "rev-parse", "--short", "HEAD"], cwd=proj, capture_output=True, text=True).stdout.strip()
        print("    " + c("32", f"[OK] Commit bezpieczeństwa: {head}"))
    return head


def show_friendly_diff(label: str, role_desc: str, old_txt: str, new_txt: str, lang: str, non_int: bool, mode: str) -> str:
    if old_txt == new_txt:
        print(f"      • {label:<28} {c('90', '[zgodny]' if lang == 'pl' else '[unchanged]')}")
        return "keep"
    diff_lines = list(difflib.unified_diff(old_txt.splitlines(), new_txt.splitlines(), f"stary/{label}", f"nowy/{label}", lineterm=""))
    added = sum(1 for l in diff_lines if l.startswith("+") and not l.startswith("+++"))
    removed = sum(1 for l in diff_lines if l.startswith("-") and not l.startswith("---"))
    print(f"\n  {c('33;1', '!')} {label} — {role_desc}")
    print(f"    " + (f"Zmiany: +{added} nowych linii, -{removed} starych linii (legenda: '+' nowe z AMU, '-' stare)"
                     if lang == "pl" else f"Changes: +{added} added, -{removed} removed ('+' new AMU, '-' old)"))
    if mode in ("replace", "apply"):
        return "replace"
    if mode == "keep":
        return "keep"
    if non_int:
        return "keep"
    while True:
        print()
        print("    " + c("32", "[1]") + (" Zaktualizuj do wersji z AMU (kopia starego trafi do backupu)" if lang == "pl" else " Update to AMU version (backup old)"))
        print("    " + c("36", "[2]") + (" Zostaw obecny plik bez zmian" if lang == "pl" else " Keep existing file"))
        print("    " + c("33", "[d]") + (" Pokaż pełne różnice" if lang == "pl" else " Show full diff"))
        print("    " + c("31", "[0]") + (" Anuluj" if lang == "pl" else " Abort"))
        print()
        ch = ask_choice("    Wybór [1]: " if lang == "pl" else "    Choice [1]: ", ("1", "2", "d", "0"), "1", False, lang)
        if ch == "d":
            for dl in diff_lines[:60]:
                col = "32" if dl.startswith("+") and not dl.startswith("+++") else ("31" if dl.startswith("-") and not dl.startswith("---") else "90")
                print("      " + c(col, dl))
            if len(diff_lines) > 60:
                print(f"      ... (+{len(diff_lines) - 60} linii)")
            continue
        if ch == "0":
            raise SystemExit(130)
        return "replace" if ch == "1" else "keep"


def backup_file(src: Path, backup_dir: Path, rel_name: str) -> None:
    dst = backup_dir / rel_name
    dst.parent.mkdir(parents=True, exist_ok=True)
    if src.is_dir():
        shutil.copytree(src, dst, dirs_exist_ok=True, symlinks=True)
    elif src.is_file():
        shutil.copy2(src, dst)


def update_config_file(dst: Path, ver: str) -> None:
    today = datetime.date.today().isoformat()
    dst.parent.mkdir(parents=True, exist_ok=True)
    if not dst.is_file():
        dst.write_text(
            "# =============================================================================\n"
            "# Konfiguracja automatycznych aktualizacji frameworka AMU\n"
            "# =============================================================================\n"
            f'version = "{ver}"\nauto_check = true\ncheck_system_updates = false\n'
            f'check_vendor_updates = true\ncheck_interval_days = 7\n'
            f'last_check_date = "{today}"\nclock_warned_date = ""\n'
            'upstream_url = "https://github.com/PyCoder-Gabryl/ada-makefile-utils.git"\n'
            'raw_base_url = "https://raw.githubusercontent.com/PyCoder-Gabryl/ada-makefile-utils/main"\n',
            encoding="utf-8",
        )
        return
    raw = dst.read_text(encoding="utf-8", errors="replace").splitlines()
    out = []
    for l in raw:
        if l.startswith("version = "):
            out.append(f'version = "{ver}"')
        elif l.startswith("last_check_date = "):
            out.append(f'last_check_date = "{today}"')
        else:
            out.append(l)
    joined = "\n".join(out)
    if "check_system_updates" not in joined:
        out.append("check_system_updates = false")
    if "check_vendor_updates" not in joined:
        out.append("check_vendor_updates = true")
    dst.write_text("\n".join(out) + "\n", encoding="utf-8")


def convert_builder_to_engine(amu_dir: Path) -> None:
    src_tag = "(AMU " + "Builder)"
    dst_tag = "(AMU " + "Engine)"
    for item in amu_dir.rglob("*"):
        if not item.is_file() or item.suffix not in (".mk", ".sh", ".py", ".githook", ".md", ""):
            continue
        try:
            txt = item.read_text(encoding="utf-8")
        except Exception:
            continue
        nt = (
            txt.replace(src_tag, dst_tag)
            .replace("PATH:             amu-engine/pl/engine/scripts/", "PATH:             amu/scripts/")
            .replace("PATH:             amu-engine/en/engine/scripts/", "PATH:             amu/scripts/")
            .replace("PATH:             amu-builder/", "PATH:             amu/scripts/")
            .replace("PATH:             amu-engine/pl/engine/", "PATH:             amu/")
            .replace("PATH:             amu-engine/en/engine/", "PATH:             amu/")
        )
        if nt != txt:
            item.write_text(nt, encoding="utf-8")


def write_checksums(amu_dir: Path) -> None:
    lines = []
    for cat in ("tools", "scripts", "hooks", "ide", "misc"):
        cdir = amu_dir / cat
        if not cdir.is_dir():
            continue
        for fp in sorted(cdir.rglob("*")):
            if fp.is_file() and "__pycache__" not in fp.parts and fp.name != ".DS_Store":
                rel = fp.relative_to(amu_dir).as_posix()
                lines.append(f"{hashlib.sha256(fp.read_bytes()).hexdigest()}  {rel}")
    (amu_dir / ".amu-checksums").write_text("\n".join(lines) + "\n", encoding="utf-8")


def atomic_replace_amu(proj: Path, src_root: Path, lang: str, target_ver: str, info: dict, backup_dir: Path) -> None:
    src_lang = src_root / "amu-engine" / lang
    src_eng = src_lang / "engine"
    if not src_eng.is_dir():
        raise FileNotFoundError(f"Missing {src_eng}")

    stage_root = Path(tempfile.mkdtemp(prefix="amu-stage-"))
    rollback_tmp = Path(tempfile.mkdtemp(prefix="amu-old-")) / "amu"
    old_amu = proj / "amu"
    try:
        stage_amu = stage_root / "amu"
        for sub in ("tools", "hooks", "scripts", "misc", "config-amu"):
            (stage_amu / sub).mkdir(parents=True, exist_ok=True)
        shutil.copy2(src_eng / "VERSION", stage_amu / "VERSION")
        for f in (src_eng / "tools").glob("*.mk"):
            shutil.copy2(f, stage_amu / "tools" / f.name)
        for f in (src_eng / "hooks").iterdir():
            if f.is_file():
                shutil.copy2(f, stage_amu / "hooks" / f.name)
                os.chmod(stage_amu / "hooks" / f.name, 0o755)
        for f in (src_eng / "scripts").iterdir():
            if f.is_file():
                shutil.copy2(f, stage_amu / "scripts" / f.name)
                if f.suffix == ".sh":
                    os.chmod(stage_amu / "scripts" / f.name, 0o755)
        for f in (src_eng / "misc").iterdir():
            if f.is_file():
                shutil.copy2(f, stage_amu / "misc" / f.name)
        if (src_root / "docs").is_dir():
            for f in (src_root / "docs").iterdir():
                if f.is_file():
                    shutil.copy2(f, stage_amu / "misc" / f.name)
            if (src_root / "docs" / lang).is_dir():
                for f in (src_root / "docs" / lang).iterdir():
                    if f.is_file():
                        shutil.copy2(f, stage_amu / "misc" / f.name)
        if (src_lang / "ide").is_dir():
            shutil.copytree(src_lang / "ide", stage_amu / "ide", dirs_exist_ok=True)

        old_cfg = old_amu / "config-amu" / "amu-config.toml"
        if old_cfg.is_file():
            shutil.copy2(old_cfg, stage_amu / "config-amu" / "amu-config.toml")
        update_config_file(stage_amu / "config-amu" / "amu-config.toml", target_ver)

        meta = info["meta"]
        meta_lines = [
            f"LANG={lang}",
            f"VERSION={target_ver}",
        ]
        if meta.get("PROFILE"):
            meta_lines.append(f"PROFILE={meta['PROFILE']}")
        if meta.get("INSTALLED_DATE"):
            meta_lines.append(f"INSTALLED_DATE={meta['INSTALLED_DATE']}")
        meta_lines.append("UPSTREAM=https://github.com/PyCoder-Gabryl/ada-makefile-utils.git")
        meta_lines.append(f"UPDATED_DATE={datetime.date.today().isoformat()}")
        (stage_amu / ".amu-meta").write_text("\n".join(meta_lines) + "\n", encoding="utf-8")

        convert_builder_to_engine(stage_amu)
        write_checksums(stage_amu)

        if old_amu.is_dir():
            backup_file(old_amu, backup_dir, "amu")
            shutil.move(str(old_amu), str(rollback_tmp))
        shutil.move(str(stage_amu), str(old_amu))
    except Exception:
        if rollback_tmp.exists() and not old_amu.exists():
            shutil.move(str(rollback_tmp), str(old_amu))
        raise
    finally:
        shutil.rmtree(stage_root, ignore_errors=True)
        shutil.rmtree(rollback_tmp.parent, ignore_errors=True)


def handle_gitignore_friendly(proj: Path, tpl_path: Path, backup_dir: Path, lang: str, non_int: bool, gi_mode: str) -> None:
    dst = proj / ".gitignore"
    new_txt = tpl_path.read_text(encoding="utf-8")
    if not dst.is_file():
        dst.write_text(new_txt, encoding="utf-8")
        print(f"      • .gitignore {'[utworzono]' if lang == 'pl' else '[created]'}")
        return
    old_txt = dst.read_text(encoding="utf-8", errors="replace")
    norm = lambda s: s.strip().lstrip("/")
    old_r = [l.strip() for l in old_txt.splitlines() if l.strip() and not l.strip().startswith("#")]
    new_r = [l.strip() for l in new_txt.splitlines() if l.strip() and not l.strip().startswith("#")]
    only_old = [x for x in old_r if norm(x) not in {norm(y) for y in new_r}]
    only_new = [x for x in new_r if norm(x) not in {norm(y) for y in old_r}]
    if not only_old and not only_new:
        print(f"      • .gitignore {c('90', '[zgodny]' if lang == 'pl' else '[unchanged]')}")
        return
    print(f"\n  {c('33;1', '!')} .gitignore — lista ignorowanych plików Git:")
    print(f"    - Tylko w starym ({len(only_old)}): {', '.join(only_old[:6])}")
    print(f"    - Tylko w nowym AMU ({len(only_new)}): {', '.join(only_new[:6])}")
    if gi_mode:
        ch = {"merge-new": "1", "merge-old": "2", "replace": "3", "skip": "4"}.get(gi_mode, "1")
    elif non_int:
        ch = "1"
    else:
        print()
        print("    " + c("32", "[1]") + (" Nowy .gitignore AMU + zachowaj unikalne wpisy ze starego" if lang == "pl" else " New AMU .gitignore + preserve unique old rules"))
        print("    " + c("36", "[2]") + (" Stary .gitignore + dopisz brakujące wpisy AMU" if lang == "pl" else " Keep old .gitignore + append missing AMU rules"))
        print("    " + c("33", "[3]") + (" Zastąp w całości nowym .gitignore AMU" if lang == "pl" else " Replace with AMU .gitignore"))
        print("    " + c("90", "[4]") + (" Zostaw bez zmian" if lang == "pl" else " Keep unchanged"))
        print("    " + c("31", "[0]") + (" Anuluj" if lang == "pl" else " Abort"))
        print()
        ch = ask_choice("    Wybór [1]: " if lang == "pl" else "    Choice [1]: ", ("1", "2", "3", "4", "0"), "1", False, lang)
        if ch == "0":
            raise SystemExit(130)
    if ch == "4":
        return
    backup_file(dst, backup_dir, ".gitignore")
    if ch == "1":
        hdr = "\n#  Zachowane reguły z poprzedniego .gitignore\n" if lang == "pl" else "\n#  Preserved rules from previous .gitignore\n"
        out = new_txt.rstrip() + "\n" + ((hdr + "\n".join(only_old) + "\n") if only_old else "")
    elif ch == "2":
        hdr = "\n#  Reguły dopisane przez AMU Framework\n" if lang == "pl" else "\n#  Rules appended by AMU Framework\n"
        out = old_txt.rstrip() + "\n" + ((hdr + "\n".join(only_new) + "\n") if only_new else "")
    else:
        out = new_txt
    dst.write_text(out, encoding="utf-8")


def handle_git_hooks(proj: Path, backup_dir: Path, lang: str, non_int: bool, hooks_mode: str) -> None:
    if not (proj / ".git").is_dir():
        return
    roles = {
        "commit-msg": "sprawdza format opisu commita (add:, fix:, docs:...)" if lang == "pl" else "checks commit message format",
        "pre-push": "uruchamia bramkę jakości przed wysłaniem na main" if lang == "pl" else "runs quality gate before push to main",
    }
    for hk in ("commit-msg", "pre-push"):
        src = proj / "amu" / "hooks" / f"{hk}.githook"
        dst = proj / ".git" / "hooks" / hk
        if not src.is_file():
            continue
        new_txt = src.read_text(encoding="utf-8")
        if not dst.is_file():
            dst.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(src, dst)
            os.chmod(dst, 0o755)
            print(f"      • .git/hooks/{hk:<14} {c('32', '[dodano]' if lang == 'pl' else '[added]')}")
            continue
        old_txt = dst.read_text(encoding="utf-8", errors="replace")
        dec = show_friendly_diff(f".git/hooks/{hk}", roles[hk], old_txt, new_txt, lang, non_int, hooks_mode)
        if dec == "replace":
            backup_file(dst, backup_dir, f"git-hooks/{hk}")
            shutil.copy2(src, dst)
            os.chmod(dst, 0o755)


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--project-dir", required=True)
    ap.add_argument("--src-root", required=True)
    ap.add_argument("--lang", default="auto", choices=["auto", "pl", "en"])
    ap.add_argument("--dry-run", action="store_true")
    ap.add_argument("--force", action="store_true")
    ap.add_argument("--force-migrate", action="store_true")
    ap.add_argument("--non-interactive", action="store_true")
    ap.add_argument("--git-mode", default="", choices=["", "commit", "skip"])
    ap.add_argument("--makefile-mode", default="", choices=["", "replace", "keep"])
    ap.add_argument("--gitignore-mode", default="", choices=["", "merge-new", "merge-old", "replace", "skip"])
    ap.add_argument("--hooks-mode", default="", choices=["", "replace", "keep"])
    ap.add_argument("--legacy-mode", default="", choices=["", "move", "copy", "skip"])
    ap.add_argument("--skip-ide", action="store_true")
    args = ap.parse_args()

    proj = Path(args.project_dir).resolve()
    src_root = Path(args.src_root).resolve()
    non_int = args.non_interactive or (not sys.stdin.isatty())
    target_ver = read_ver(src_root / "VERSION", "3.9.1")
    info = detect_state(proj, target_ver)
    lang = info["lang"] if args.lang == "auto" else args.lang

    if info["state"] == "BUILDER_REPO":
        print(c("31", "BŁĄD: Wykryto źródłowe repozytorium AMU Builder (.amu-repo). Migracja zablokowana."))
        return 1
    if info["state"] == "EMPTY":
        print(c("33", "Katalog jest pusty — użyj: amu install / amu new." if lang == "pl" else "Directory is empty — use: amu install / amu new."))
        return 0
    if info["state"] == "AMU_CURRENT" and not args.force and not args.force_migrate:
        print(c("32", f"==> AMU jest już w aktualnej wersji (v{target_ver})." if lang == "pl" else f"==> AMU is already up to date (v{target_ver})."))
        return 0
    if info["state"] == "AMU_NEWER" and not args.force:
        print(c("33", f"==> Projekt ma nowsze AMU (v{info['local_ver']}) niż źródło (v{target_ver}) — pominięto."))
        return 0

    is_migration = info["state"] in ("AMU_MAJOR_OLD", "LEGACY_AMU") or args.force_migrate
    title = (
        f"MIGRACJA AMU v{info['local_ver']} -> v{target_ver}" if is_migration
        else (f"INTEGRACJA AMU v{target_ver} Z ISTNIEJĄCYM PROJEKTEM" if info["state"] == "ADA_NO_AMU"
              else f"AKTUALIZACJA AMU v{info['local_ver']} -> v{target_ver}")
    )
    print("\n" + c("36;1", "=" * 72))
    print(c("36;1", f"  {title}  [stan: {info['state']}]"))
    print(c("36;1", "=" * 72))
    print(f"  Katalog projektu : {proj}")
    print(f"  Źródło AMU       : {src_root} (v{target_ver})")
    print_two_listings(proj, info, target_ver, is_migration or info["state"] == "ADA_NO_AMU", lang)

    if args.dry_run:
        print("\n" + c("36;1", "==> TRYB DRY-RUN: zero zapisów na dysku." if lang == "pl" else "==> DRY-RUN: zero files written."))
        return 0

    if not ask_yn("\nRozpocząć operację? [T/n]: " if lang == "pl" else "\nProceed? [Y/n]: ", True, non_int, lang):
        print("Anulowano." if lang == "pl" else "Aborted.")
        return 0

    stamp = datetime.datetime.now().strftime("%Y%m%d-%H%M%S")
    backup_dir = proj / "dump-txt" / "backup" / f"amu-migrate-{stamp}"
    rep_dir = proj / "dump-txt" / "reports"
    rep_dir.mkdir(parents=True, exist_ok=True)
    log_p = rep_dir / "amu-update.log"
    rep_p = rep_dir / "amu-update-report.txt"
    actions_log: list[str] = [f"START {stamp} {title} state={info['state']} src={src_root}"]
    git_head = ""
    if is_migration or info["state"] == "ADA_NO_AMU":
        git_head = git_safety_checkpoint(proj, info["local_ver"], target_ver, lang, non_int, args.git_mode)

    atomic_replace_amu(proj, src_root, lang, target_ver, info, backup_dir)
    actions_log.append(f"REPLACED amu/ {info['local_ver']} -> {target_ver}")
    print(f"\n  {c('32', '[OK]')} Podmieniono amu/ -> v{target_ver}" if lang == "pl" else f"\n  {c('32', '[OK]')} Replaced amu/ -> v{target_ver}")

    if is_migration or info["state"] == "ADA_NO_AMU":
        for ld in info["legacy_dirs"]:
            if args.legacy_mode:
                ch = {"move": "1", "copy": "2", "skip": "3"}[args.legacy_mode]
            elif non_int:
                ch = "2"
            else:
                print(f"\n  {c('33;1', '!')} Wykryto stary katalog narzędziowy: {ld.name}/")
                print()
                print("    " + c("32", "[1]") + " Przenieś do backupu i usuń z projektu")
                print("    " + c("36", "[2]") + " Skopiuj do backupu")
                print("    " + c("90", "[3]") + " Pomiń")
                print("    " + c("31", "[0]") + " Anuluj")
                print()
                ch = ask_choice("    Wybór [1]: ", ("1", "2", "3", "0"), "1", False, lang)
                if ch == "0":
                    raise SystemExit(130)
            if ch in ("1", "2"):
                backup_file(ld, backup_dir, ld.name)
                if ch == "1":
                    shutil.rmtree(ld)
        for lm in info["legacy_root_mks"]:
            if args.legacy_mode != "skip":
                backup_file(lm, backup_dir, lm.name)
                if args.legacy_mode == "move":
                    lm.unlink()

        mk_src = src_root / "Makefile"
        mk_dst = proj / "Makefile"
        if mk_src.is_file():
            new_mk = mk_src.read_text(encoding="utf-8")
            if not mk_dst.is_file():
                mk_dst.write_text(new_mk, encoding="utf-8")
                print("      • Makefile [utworzono]" if lang == "pl" else "      • Makefile [created]")
            else:
                old_mk = mk_dst.read_text(encoding="utf-8", errors="replace")
                role = "główny plik ładujący moduły amu/tools/*.mk (własne cele przenieś do project.mk)" if lang == "pl" else "thin loader for amu/tools/*.mk (put custom targets in project.mk)"
                dec = show_friendly_diff("Makefile", role, old_mk, new_mk, lang, non_int, args.makefile_mode)
                if dec == "replace":
                    backup_file(mk_dst, backup_dir, "Makefile")
                    mk_dst.write_text(new_mk, encoding="utf-8")

        uni = proj / "amu" / "ide" / "universal"
        if (uni / ".gitignore.tpl").is_file():
            handle_gitignore_friendly(proj, uni / ".gitignore.tpl", backup_dir, lang, non_int, args.gitignore_mode)
        for src_n, dst_r in (
            (".editorconfig.tpl", ".editorconfig"), (".clang-format.tpl", ".clang-format"),
            (".cz.toml.tpl", ".cz.toml"), (".gitmodules.tpl", ".gitmodules"),
            ("github/ci.yml.tpl", ".github/workflows/ci.yml"),
        ):
            sf, df = uni / src_n, proj / dst_r
            if sf.is_file() and not df.exists():
                df.parent.mkdir(parents=True, exist_ok=True)
                gprs = sorted(p for p in proj.glob("*.gpr") if p.name != "gnatcov_rts.gpr")
                low = gprs[0].stem if gprs else re.sub(r"[^a-z0-9_]", "_", proj.name.lower())
                pas = "".join(w.capitalize() for w in low.split("_")) or "Ada_App"
                df.write_text(sf.read_text(encoding="utf-8").replace("@PROJECT@", pas).replace("@PROJECT_LOWER@", low), encoding="utf-8")
                print(f"      • {dst_r:<28} {c('32', '[dodano]' if lang == 'pl' else '[added]')}")

        handle_git_hooks(proj, backup_dir, lang, non_int, args.hooks_mode)

        if not args.skip_ide and (proj / "amu" / "scripts" / "amu-ide.py").is_file():
            cmd = [sys.executable, "-B", str(proj / "amu" / "scripts" / "amu-ide.py"), "--project-dir", str(proj), "--lang", lang, "--mode", "project-setup"]
            if non_int:
                cmd.append("--non-interactive")
            subprocess.run(cmd, check=False)

    test_py = proj / "amu" / "scripts" / "amu-engine-test.py"
    if test_py.is_file():
        subprocess.run([sys.executable, "-B", str(test_py), "--project-dir", str(proj)], check=False)

    actions_log.append(f"GIT_HEAD={git_head or '-'}")
    actions_log.append(f"BACKUP={backup_dir.relative_to(proj) if backup_dir.exists() else '-'}")
    actions_log.append(f"DONE {datetime.datetime.now().strftime('%Y%m%d-%H%M%S')}")
    with log_p.open("a", encoding="utf-8") as fh:
        fh.write("\n".join(actions_log) + "\n---\n")
    rep_lines = [
        "=" * 72,
        f"  RAPORT: {title}",
        "=" * 72,
        f"Data          : {datetime.datetime.now().strftime('%Y-%m-%d %H:%M:%S')}",
        f"Projekt       : {proj}",
        f"Stan wykryty  : {info['state']}",
        f"Wersja        : v{info['local_ver']} -> v{target_ver}",
        f"Backup        : {backup_dir.relative_to(proj) if backup_dir.exists() else '-'}",
        f"Git rollback  : {'git reset --hard ' + git_head if git_head else '-'}",
        "",
        "Uwagi ręczne:",
        *([f"  [ ] {n}" for n in info["manual_notes"]] or ["  (brak)"]),
        "=" * 72,
    ]
    rep_p.write_text("\n".join(rep_lines) + "\n", encoding="utf-8")

    print("\n" + c("32;1", "=" * 72))
    print(c("32;1", f"  SUKCES: {title}"))
    print(c("32;1", "=" * 72))
    if backup_dir.exists():
        print(f"  Backup       : {backup_dir.relative_to(proj)}")
    print(f"  Raport       : {rep_p.relative_to(proj)}")
    print(f"  Log działań  : {log_p.relative_to(proj)}")
    if (rep_dir / "post-install.txt").is_file():
        print("  Post-install : dump-txt/reports/post-install.txt")
    if git_head:
        print(f"  Git rollback : git reset --hard {git_head}")
    if info["manual_notes"]:
        print("  Uwagi ręczne :")
        for n in info["manual_notes"]:
            print(f"    [ ] {n}")
    print(c("32;1", "=" * 72) + "\n")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
