#!/usr/bin/env python3
#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Kontekstowy raport o środowisku AMU (Builder / Engine / Global CLI).
#                    W trybach Builder/Engine zapisuje czysty raport w dump-txt/reports/.
#  -----------------------------------------------------------------------------
#  PATH:             amu-engine/pl/engine/scripts/amu-info.py
#  CREATED:          2026-12-17
#  =============================================================================

DEFAULT_LANG = "pl"
import argparse
import os
import platform
import re
import shutil
import subprocess
import sys
from pathlib import Path

ANSI_RE = re.compile(r"\x1b\[[0-9;]*m")
C_RESET = "\033[0m"
C_CYAN = "\033[36;1m"
C_BLUE = "\033[34;1m"
C_GREEN = "\033[32;1m"
C_YELLOW = "\033[33;1m"
C_GRAY = "\033[90m"
C_WHITE = "\033[37;1m"

LABELS = {
    "pl": {
        "title_builder": "INFORMACJE O ŚRODOWISKU — (AMU Builder)",
        "title_engine": "INFORMACJE O PROJEKCIE I SILNIKU — (AMU Engine)",
        "title_global": "INFORMACJE O GLOBALNYM CLI — AMU",
        "sec_amu": "FRAMEWORK AMU",
        "sec_sys": "SYSTEM I ŚRODOWISKO",
        "sec_repo": "REPOZYTORIUM GIT I ZASOBY BUILDERA",
        "sec_proj": "PROJEKT ADA",
        "sec_git_eng": "GIT, HOOKI I SDK",
        "sec_tools": "NARZĘDZIA W PATH",
        "mode": "Tryb pracy",
        "ver": "Wersja AMU",
        "lang": "Język AMU",
        "dir": "Katalog roboczy",
        "amu_dir": "Katalog silnika",
        "cache": "Cache (~/.amu)",
        "cli": "Globalne CLI (amu)",
        "profile": "Profil (~/.amu)",
        "upd_cfg": "Auto-aktualizacja",
        "os": "System operacyjny",
        "arch": "Architektura / CPU",
        "shell": "Powłoka / Terminal",
        "locale": "Locale (LANG/LC_ALL)",
        "branch": "Gałąź Git",
        "commit": "Ostatni commit",
        "tag": "Ostatni tag",
        "dirty": "Stan drzewa Git",
        "origin": "Zdalne origin",
        "counts": "Zasoby repozytorium",
        "changelogs": "Pliki CHANGELOG",
        "proj_name": "Nazwa projektu",
        "gpr": "Plik projektu (.gpr)",
        "ptype": "Typ projektu",
        "proj_ver": "Wersja projektu",
        "ada_stats": "Źródła Ada (src/tests)",
        "data_stats": "Zasoby (data/)",
        "hooks": "Hooki Git",
        "sdk": "Zmienne SDK / OS",
        "saved": "Zapisano raport do",
        "yes": "tak",
        "no": "nie",
        "none": "brak",
        "clean": "czyste",
        "changed": "zmienionych poz.",
        "prog": "Program (aplikacja wykonywalna)",
        "lib": "Biblioteka / Pakiet Ada",
        "enabled": "włączone",
        "disabled": "wyłączone",
    },
    "en": {
        "title_builder": "ENVIRONMENT INFORMATION — (AMU Builder)",
        "title_engine": "PROJECT & ENGINE INFORMATION — (AMU Engine)",
        "title_global": "GLOBAL CLI INFORMATION — AMU",
        "sec_amu": "AMU FRAMEWORK",
        "sec_sys": "SYSTEM & ENVIRONMENT",
        "sec_repo": "GIT REPOSITORY & BUILDER ASSETS",
        "sec_proj": "ADA PROJECT",
        "sec_git_eng": "GIT, HOOKS & SDK",
        "sec_tools": "TOOLS IN PATH",
        "mode": "Operation mode",
        "ver": "AMU version",
        "lang": "AMU language",
        "dir": "Working directory",
        "amu_dir": "Engine directory",
        "cache": "Cache (~/.amu)",
        "cli": "Global CLI (amu)",
        "profile": "User profile",
        "upd_cfg": "Auto-update",
        "os": "Operating system",
        "arch": "Architecture / CPU",
        "shell": "Shell / Terminal",
        "locale": "Locale (LANG/LC_ALL)",
        "branch": "Git branch",
        "commit": "Latest commit",
        "tag": "Latest tag",
        "dirty": "Git working tree",
        "origin": "Remote origin",
        "counts": "Repository assets",
        "changelogs": "CHANGELOG files",
        "proj_name": "Project name",
        "gpr": "Project file (.gpr)",
        "ptype": "Project type",
        "proj_ver": "Project version",
        "ada_stats": "Ada sources (src/tests)",
        "data_stats": "Data assets (data/)",
        "hooks": "Git hooks",
        "sdk": "SDK / OS env vars",
        "saved": "Report saved to",
        "yes": "yes",
        "no": "no",
        "none": "none",
        "clean": "clean",
        "changed": "modified item(s)",
        "prog": "Program (executable)",
        "lib": "Ada Library / Package",
        "enabled": "enabled",
        "disabled": "disabled",
    },
}


def run_cmd(args: list[str], cwd: Path | None = None) -> str:
    try:
        res = subprocess.run(
            args,
            cwd=str(cwd) if cwd else None,
            stdout=subprocess.PIPE,
            stderr=subprocess.DEVNULL,
            text=True,
            timeout=2.0,
        )
        if res.returncode == 0:
            return res.stdout.strip()
    except Exception:
        pass
    return ""


def read_first_line(p: Path, default: str = "") -> str:
    if p.is_file():
        lines = p.read_text(encoding="utf-8", errors="replace").splitlines()
        if lines:
            return lines[0].strip()
    return default


def os_pretty() -> str:
    sys_name = platform.system()
    if sys_name == "Darwin":
        ver = run_cmd(["sw_vers", "-productVersion"])
        bld = run_cmd(["sw_vers", "-buildVersion"])
        return f"macOS {ver} ({bld})".strip() if ver else "macOS"
    if sys_name == "Linux":
        os_rel = Path("/etc/os-release")
        if os_rel.is_file():
            for line in os_rel.read_text(encoding="utf-8", errors="replace").splitlines():
                if line.startswith("PRETTY_NAME="):
                    return line.split("=", 1)[1].strip().strip('"')
        return f"Linux {platform.release()}"
    return f"{sys_name} {platform.release()}"


def read_toml_kv(path: Path) -> dict[str, str]:
    data: dict[str, str] = {}
    if not path.is_file():
        return data
    for raw in path.read_text(encoding="utf-8", errors="replace").splitlines():
        line = raw.strip()
        if not line or line.startswith("#") or line.startswith("[") or "=" not in line:
            continue
        k, v = line.split("=", 1)
        data[k.strip()] = v.strip().strip('"')
    return data


def count_files(root: Path, exts: tuple[str, ...] | None = None) -> int:
    if not root.is_dir():
        return 0
    total = 0
    for p in root.rglob("*"):
        if not p.is_file() or "__pycache__" in p.parts or "vendor" in p.parts or p.name == ".DS_Store":
            continue
        if p.name == ".gitkeep":
            continue
        if exts is None or p.suffix in exts:
            total += 1
    return total


def git_info(target: Path, lbl: dict[str, str]) -> dict[str, str]:
    if not (target / ".git").exists():
        return {
            "branch": lbl["none"],
            "commit": lbl["none"],
            "tag": lbl["none"],
            "dirty": lbl["none"],
            "origin": lbl["none"],
        }
    br = run_cmd(["git", "rev-parse", "--abbrev-ref", "HEAD"], target) or "-"
    cm = run_cmd(["git", "log", "-1", "--pretty=format:%h (%ad)", "--date=short"], target) or "-"
    tg = run_cmd(["git", "describe", "--tags", "--abbrev=0"], target) or lbl["none"]
    st = run_cmd(["git", "status", "--porcelain"], target)
    cnt = len([x for x in st.splitlines() if x.strip()]) if st else 0
    dirty = lbl["clean"] if cnt == 0 else f"{cnt} {lbl['changed']}"
    org = run_cmd(["git", "remote", "get-url", "origin"], target) or lbl["none"]
    return {"branch": br, "commit": cm, "tag": tg, "dirty": dirty, "origin": org}


def detect_lang(target: Path, forced: str) -> str:
    if forced in ("pl", "en"):
        return forced
    meta = target / "amu" / ".amu-meta"
    if meta.is_file():
        for line in meta.read_text(encoding="utf-8", errors="replace").splitlines():
            if line.startswith("LANG="):
                val = line.split("=", 1)[1].strip()
                if val in ("pl", "en"):
                    return val
    return DEFAULT_LANG


def fmt_row(key: str, val: str) -> str:
    return f"  {C_GRAY}{key:<24}:{C_RESET} {val}"


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--target-dir", default=".")
    parser.add_argument("--lang", default="auto", choices=["auto", "pl", "en"])
    parser.add_argument("--out", default="")
    parser.add_argument("--no-save", action="store_true")
    args = parser.parse_args()

    target = Path(args.target_dir).resolve()
    lang = detect_lang(target, args.lang)
    lbl = LABELS[lang]

    is_builder = (target / ".amu-repo").is_file()
    is_engine = (target / "amu").is_dir() and not is_builder

    lines: list[str] = []
    if is_builder:
        title = lbl["title_builder"]
    elif is_engine:
        title = lbl["title_engine"]
    else:
        title = lbl["title_global"]

    lines.append(f"{C_CYAN}{'=' * 72}{C_RESET}")
    lines.append(f"{C_CYAN}  {title}{C_RESET}")
    lines.append(f"{C_CYAN}{'=' * 72}{C_RESET}")

    cache_dir = Path.home() / ".amu"
    cache_ver = read_first_line(cache_dir / "VERSION", lbl["none"])
    cache_str = f"{cache_dir} (v{cache_ver})" if cache_dir.is_dir() else lbl["none"]
    cli_path = shutil.which("amu") or lbl["none"]
    usr_cfg = read_toml_kv(cache_dir / "user-config.toml")

    # Sekcja 1: AMU
    lines.append(f"\n{C_BLUE}[1] {lbl['sec_amu']}{C_RESET}")
    if is_builder:
        ver = read_first_line(target / "VERSION", "?")
        lines.append(fmt_row(lbl["mode"], f"{C_YELLOW}AMU Builder{C_RESET}"))
        lines.append(fmt_row(lbl["ver"], f"{C_GREEN}v{ver}{C_RESET}"))
        lines.append(fmt_row(lbl["dir"], str(target)))
        lines.append(fmt_row(lbl["cache"], cache_str))
        lines.append(fmt_row(lbl["cli"], cli_path))
    elif is_engine:
        ver = read_first_line(target / "amu" / "VERSION", "?")
        meta_lang = detect_lang(target, "auto")
        cfg = read_toml_kv(target / "amu" / "config-amu" / "amu-config.toml")
        auto_s = lbl["enabled"] if cfg.get("auto_check", "true") == "true" else lbl["disabled"]
        iv = cfg.get("check_interval_days", "7")
        last_c = cfg.get("last_check_date", "-") or "-"
        lines.append(fmt_row(lbl["mode"], f"{C_GREEN}AMU Engine{C_RESET}"))
        lines.append(fmt_row(lbl["ver"], f"{C_GREEN}v{ver}{C_RESET} ({lbl['lang']}: {meta_lang})"))
        lines.append(fmt_row(lbl["dir"], str(target)))
        lines.append(fmt_row(lbl["amu_dir"], str(target / "amu")))
        lines.append(fmt_row(lbl["upd_cfg"], f"{auto_s} (co {iv}d | {last_c})" if lang == "pl" else f"{auto_s} (every {iv}d | {last_c})"))
        lines.append(fmt_row(lbl["cache"], cache_str))
        lines.append(fmt_row(lbl["cli"], cli_path))
    else:
        lines.append(fmt_row(lbl["mode"], f"{C_CYAN}Global CLI{C_RESET}"))
        lines.append(fmt_row(lbl["cli"], cli_path))
        lines.append(fmt_row(lbl["cache"], cache_str))
        if usr_cfg:
            prof = f"{usr_cfg.get('author', '-')} <{usr_cfg.get('email', '-')}>"
        else:
            prof = lbl["none"]
        lines.append(fmt_row(lbl["profile"], prof))

    # Sekcja 2: System lub Projekt Ada
    if is_engine:
        gprs = sorted(
            p for p in target.glob("*.gpr") if p.name != "gnatcov_rts.gpr"
        )
        gpr_name = gprs[0].name if gprs else lbl["none"]
        proj_name = gprs[0].stem if gprs else target.name
        is_lib = False
        if gprs:
            gpr_txt = gprs[0].read_text(encoding="utf-8", errors="replace")
            is_lib = bool(re.search(r"(?im)^\s*library\s+project\b", gpr_txt))
        ptype = lbl["lib"] if is_lib else lbl["prog"]
        pver = read_first_line(target / "VERSION", "0.1.0")
        src_c = count_files(target / "src", (".ads", ".adb"))
        tst_c = count_files(target / "tests", (".ads", ".adb"))
        dat_c = count_files(target / "data")
        lines.append(f"\n{C_BLUE}[2] {lbl['sec_proj']}{C_RESET}")
        lines.append(fmt_row(lbl["proj_name"], f"{C_WHITE}{proj_name}{C_RESET}"))
        lines.append(fmt_row(lbl["gpr"], gpr_name))
        lines.append(fmt_row(lbl["ptype"], ptype))
        lines.append(fmt_row(lbl["proj_ver"], pver))
        lines.append(fmt_row(lbl["ada_stats"], f"src: {src_c} | tests: {tst_c}"))
        lines.append(fmt_row(lbl["data_stats"], f"{dat_c}"))

    lines.append(f"\n{C_BLUE}[{'3' if is_engine else '2'}] {lbl['sec_sys']}{C_RESET}")
    lines.append(fmt_row(lbl["os"], os_pretty()))
    lines.append(fmt_row(lbl["arch"], f"{platform.machine()} / {platform.release()}"))
    sh_val = os.environ.get("SHELL", "-")
    term_val = os.environ.get("TERM_PROGRAM") or os.environ.get("TERM") or "-"
    lines.append(fmt_row(lbl["shell"], f"{sh_val} ({term_val})"))
    loc_l = os.environ.get("LANG", "-")
    loc_a = os.environ.get("LC_ALL", "-")
    lines.append(fmt_row(lbl["locale"], f"LANG={loc_l} | LC_ALL={loc_a}"))

    # Sekcja ostatnia: Git / Zasoby / Narzędzia
    if is_builder:
        gi = git_info(target, lbl)
        pl_c = count_files(target / "amu-engine" / "pl")
        en_c = count_files(target / "amu-engine" / "en")
        sc_c = count_files(target / "amu-builder")
        chg_c = count_files(target / "CHANGELOG", (".txt",))
        lines.append(f"\n{C_BLUE}[3] {lbl['sec_repo']}{C_RESET}")
        lines.append(fmt_row(lbl["branch"], gi["branch"]))
        lines.append(fmt_row(lbl["commit"], gi["commit"]))
        lines.append(fmt_row(lbl["tag"], gi["tag"]))
        lines.append(fmt_row(lbl["dirty"], gi["dirty"]))
        lines.append(fmt_row(lbl["origin"], gi["origin"]))
        lines.append(fmt_row(lbl["counts"], f"engine-pl: {pl_c} | engine-en: {en_c} | builder: {sc_c}"))
        lines.append(fmt_row(lbl["changelogs"], str(chg_c)))
    elif is_engine:
        gi = git_info(target, lbl)
        hk_cm = (target / ".git/hooks/commit-msg").is_file()
        hk_pp = (target / ".git/hooks/pre-push").is_file()
        hk_s = f"commit-msg: {'OK' if hk_cm else '-'} | pre-push: {'OK' if hk_pp else '-'}"
        sdk_v = os.environ.get("SDKROOT", "-")
        alr_os = os.environ.get("ALIRE_HOST_OS", "-")
        lines.append(f"\n{C_BLUE}[4] {lbl['sec_git_eng']}{C_RESET}")
        lines.append(fmt_row(lbl["branch"], gi["branch"]))
        lines.append(fmt_row(lbl["commit"], gi["commit"]))
        lines.append(fmt_row(lbl["dirty"], gi["dirty"]))
        lines.append(fmt_row(lbl["hooks"], hk_s))
        lines.append(fmt_row(lbl["sdk"], f"ALIRE_HOST_OS={alr_os} | SDKROOT={sdk_v}"))
    else:
        lines.append(f"\n{C_BLUE}[3] {lbl['sec_tools']}{C_RESET}")
        for tool in ("alr", "gprbuild", "gnatprove", "gnatcov", "git", "gh", "python3", "fzf"):
            tp = shutil.which(tool)
            st = f"{C_GREEN}{tp}{C_RESET}" if tp else f"{C_YELLOW}{lbl['none']}{C_RESET}"
            lines.append(fmt_row(tool, st))

    lines.append(f"{C_CYAN}{'=' * 72}{C_RESET}")
    rendered = "\n".join(lines)
    print(rendered)

    out_path: Path | None = None
    if not args.no_save:
        if args.out:
            out_path = Path(args.out).expanduser()
        elif is_builder or is_engine:
            out_path = target / "dump-txt" / "reports" / "amu-info.txt"

    if out_path is not None:
        out_path.parent.mkdir(parents=True, exist_ok=True)
        plain = ANSI_RE.sub("", rendered) + "\n"
        out_path.write_text(plain, encoding="utf-8")
        try:
            disp = out_path.relative_to(target)
        except ValueError:
            disp = out_path
        print(f"  {C_GREEN}{lbl['saved']}:{C_RESET} {disp}\n")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
