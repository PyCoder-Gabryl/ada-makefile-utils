#!/usr/bin/env python3
#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Nieblokujący sprawdzacz aktualizacji AMU z obsługą TOML i CHANGELOG.
#  -----------------------------------------------------------------------------
#  PATH:             amu-engine/pl/engine/scripts/amu-check-update.py
#  CREATED:          2026-12-14
#  =============================================================================

"""Nieblokujący sprawdzacz aktualizacji AMU z obsługą TOML, zegara i CHANGELOG."""

import argparse
import datetime
import os
import re
import subprocess
import sys
import urllib.error
import urllib.request
from pathlib import Path

DEFAULT_RAW_BASE = "https://raw.githubusercontent.com/PyCoder-Gabryl/ada-makefile-utils/main"
DEFAULT_UPSTREAM = "https://github.com/PyCoder-Gabryl/ada-makefile-utils.git"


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


def read_meta_lang(amu_dir: Path) -> str:
    meta = amu_dir / ".amu-meta"
    if meta.is_file():
        for line in meta.read_text(encoding="utf-8", errors="replace").splitlines():
            if line.startswith("LANG="):
                val = line.split("=", 1)[1].strip()
                if val in ("pl", "en"):
                    return val
    return "pl"


def read_config(cfg_path: Path, amu_dir: Path) -> dict:
    ver_file = amu_dir / "VERSION"
    fallback_ver = ver_file.read_text(encoding="utf-8").strip() if ver_file.is_file() else "3.9.0"
    cfg = {
        "version": fallback_ver,
        "auto_check": True,
        "check_system_updates": False,
        "check_vendor_updates": True,
        "check_interval_days": 7,
        "last_check_date": "",
        "clock_warned_date": "",
        "upstream_url": DEFAULT_UPSTREAM,
        "raw_base_url": DEFAULT_RAW_BASE,
    }
    if not cfg_path.is_file():
        return cfg

    for raw_line in cfg_path.read_text(encoding="utf-8", errors="replace").splitlines():
        line = raw_line.strip()
        if not line or line.startswith("#") or line.startswith("[") or "=" not in line:
            continue
        k, v = line.split("=", 1)
        k = k.strip()
        v = v.strip()
        if v.startswith('"') and v.endswith('"'):
            cfg[k] = v[1:-1]
        elif v.lower() == "true":
            cfg[k] = True
        elif v.lower() == "false":
            cfg[k] = False
        else:
            try:
                cfg[k] = int(v)
            except ValueError:
                cfg[k] = v
    return cfg


def write_config(cfg_path: Path, cfg: dict) -> None:
    cfg_path.parent.mkdir(parents=True, exist_ok=True)
    auto_str = "true" if cfg.get("auto_check", True) else "false"
    lines = [
        "# =============================================================================",
        "# Konfiguracja automatycznych aktualizacji frameworka AMU",
        "# =============================================================================",
        f'version = "{cfg.get("version", "3.9.0")}"',
        f"auto_check = {auto_str}",
        f'check_system_updates = {"true" if cfg.get("check_system_updates", False) else "false"}',
        f'check_vendor_updates = {"true" if cfg.get("check_vendor_updates", True) else "false"}',
        f'check_interval_days = {int(cfg.get("check_interval_days", 7))}',
        f'last_check_date = "{cfg.get("last_check_date", "")}"',
        f'clock_warned_date = "{cfg.get("clock_warned_date", "")}"',
        f'upstream_url = "{cfg.get("upstream_url", DEFAULT_UPSTREAM)}"',
        f'raw_base_url = "{cfg.get("raw_base_url", DEFAULT_RAW_BASE)}"',
    ]
    cfg_path.write_text("\n".join(lines) + "\n", encoding="utf-8")


def fetch_text(url: str, timeout: float = 2.5) -> str | None:
    try:
        import ssl
        ctx = ssl.create_default_context()
        req = urllib.request.Request(url, headers={"User-Agent": "AMU-Updater/3.2"})
        with urllib.request.urlopen(req, timeout=timeout, context=ctx) as resp:
            if resp.status == 200:
                return resp.read().decode("utf-8", errors="replace")
    except Exception:
        pass
    try:
        res = subprocess.run(["curl", "-fsSL", "--connect-timeout", str(int(timeout) + 1), url], stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True)
        if res.returncode == 0 and res.stdout.strip():
            return res.stdout.strip()
    except Exception:
        pass
    return None


def show_changelog(raw_base: str, remote_ver: str, lang: str) -> None:
    url = f"{raw_base.rstrip('/')}/CHANGELOG/changelog-{remote_ver}.txt"
    content = fetch_text(url, timeout=2.5)
    if content:
        print(f"\n\033[36m{content.strip()}\033[0m\n")
    else:
        if lang == "pl":
            print(f"\033[33m(Brak pliku CHANGELOG/changelog-{remote_ver}.txt na serwerze)\033[0m\n")
        else:
            print(f"\033[33m(No CHANGELOG/changelog-{remote_ver}.txt found on server)\033[0m\n")


def ask_yes_no(prompt: str, default_no: bool = True) -> bool:
    while True:
        try:
            ans = input(prompt).strip().lower()
        except EOFError:
            if sys.stdin.isatty():
                print("\n\033[33mPrzerwano / Aborted (Ctrl+D).\033[0m")
                raise SystemExit(130)
            return not default_no
        if not ans:
            return not default_no
        if ans in ("t", "tak", "y", "yes"):
            return True
        if ans in ("n", "nie", "no"):
            return False
        print("\033[33m  [t/tak/y/yes | n/nie/no]\033[0m")




def check_system_updates_opt(cfg: dict, lang: str) -> None:
    if not cfg.get("check_system_updates", False):
        return
    import platform
    if platform.system() == "Darwin" and subprocess.run(["which", "brew"], capture_output=True).returncode == 0:
        r = subprocess.run(["brew", "outdated", "--quiet"], capture_output=True, text=True, timeout=10)
        pkgs = [x for x in r.stdout.splitlines() if x.strip()]
        if pkgs:
            msg = f"[AMU] Homebrew ma {len(pkgs)} pakiet(ów) do aktualizacji ({', '.join(pkgs[:5])}). Zaktualizować teraz? [t/N]: " if lang == "pl" else f"[AMU] Homebrew has {len(pkgs)} outdated package(s). Upgrade now? [y/N]: "
            if ask_yes_no("\033[33m" + msg + "\033[0m", default_no=True):
                subprocess.run(["brew", "upgrade"], check=False)


def check_vendor_updates_opt(amu_dir: Path, cfg: dict, lang: str) -> None:
    if not cfg.get("check_vendor_updates", True):
        return
    proj_dir = amu_dir.parent
    lock_file = proj_dir / "vendor" / "vendor-lock.toml"
    vendor_py = amu_dir / "scripts" / "amu-vendor.py"
    if not lock_file.is_file() or not vendor_py.is_file():
        return
    try:
        subprocess.run(
            ["python3", "-B", str(vendor_py), "--project-dir", str(proj_dir), "check", "--passive"],
            timeout=12,
            check=False,
        )
    except Exception:
        pass

def run_passive(amu_dir: Path, cfg_path: Path, cfg: dict, lang: str) -> int:
    if not sys.stdin.isatty() or not sys.stdout.isatty():
        return 0
    if os.environ.get("AMU_NO_UPDATE_PROMPT") == "1":
        return 0
    if not cfg.get("auto_check", True):
        return 0

    interval = int(cfg.get("check_interval_days", 7))
    if interval <= 0:
        return 0

    today = datetime.date.today()
    last_str = str(cfg.get("last_check_date", "")).strip()

    if last_str:
        try:
            last_date = datetime.date.fromisoformat(last_str)
            if today == last_date:
                return 0
            if today < last_date:
                warned = str(cfg.get("clock_warned_date", "")).strip()
                if warned != today.isoformat():
                    cfg["clock_warned_date"] = today.isoformat()
                    write_config(cfg_path, cfg)
                    if lang == "pl":
                        print(f"\033[33m[AMU] Uwaga: zegar systemowy ({today}) jest starszy niż data sprawdzenia ({last_date}) — pomijam check aktualizacji.\033[0m")
                    else:
                        print(f"\033[33m[AMU] Warning: system clock ({today}) is older than last check date ({last_date}) — skipping update check.\033[0m")
                return 0
            if (today - last_date).days < interval:
                return 0
        except ValueError:
            pass

    cfg["last_check_date"] = today.isoformat()
    write_config(cfg_path, cfg)

    raw_base = str(cfg.get("raw_base_url", DEFAULT_RAW_BASE)).rstrip("/")
    remote_raw = fetch_text(f"{raw_base}/VERSION", timeout=1.5)
    if not remote_raw:
        return 0

    remote_ver = remote_raw.strip().splitlines()[0].strip()
    local_ver = str(cfg.get("version", "3.9.0")).strip()
    loc_t = parse_semver(local_ver)
    rem_t = parse_semver(remote_ver)

    check_system_updates_opt(cfg, lang)
    check_vendor_updates_opt(amu_dir, cfg, lang)
    if rem_t <= loc_t:
        return 0

    print("\n\033[1;36m----------------------------------------------------------------------\033[0m")
    if rem_t[0] > loc_t[0]:
        if lang == "pl":
            print(f"\033[1;31m  [AMU] DOSTĘPNE WYDANIE GŁÓWNE (MAJOR): v{local_ver} -> v{remote_ver}\033[0m")
            print("  Uwaga: zmiana głównej wersji może wymagać ręcznej migracji projektu!")
            q_chg = "\033[1;36mCzy wyświetlić CHANGELOG dla v" + remote_ver + "? [t/N]: \033[0m"
        else:
            print(f"\033[1;31m  [AMU] MAJOR RELEASE AVAILABLE: v{local_ver} -> v{remote_ver}\033[0m")
            print("  Warning: major version bump may require manual project migration!")
            q_chg = "\033[1;36mDisplay CHANGELOG for v" + remote_ver + "? [y/N]: \033[0m"
        print("\033[1;36m----------------------------------------------------------------------\033[0m")
        if ask_yes_no(q_chg, default_no=True):
            show_changelog(raw_base, remote_ver, lang)
        if lang == "pl":
            print("  Aby wymusić aktualizację po sprawdzeniu zmian: \033[33mmake amu-update FORCE=1\033[0m\n")
        else:
            print("  To force migration after reviewing changes: \033[33mmake amu-update FORCE=1\033[0m\n")
        return 0

    if lang == "pl":
        print(f"\033[1;32m  [AMU] Dostępna aktualizacja narzędzi: v{local_ver} -> v{remote_ver}\033[0m")
        print("  Polecenie aktualizacji: \033[36mmake amu-update\033[0m")
        q_chg = f"\033[1;36mCzy wyświetlić listę zmian (changelog-{remote_ver}.txt)? [t/N]: \033[0m"
        q_upd = "\033[1;36mCzy pobrać i zaktualizować AMU teraz? [t/N]: \033[0m"
    else:
        print(f"\033[1;32m  [AMU] Tooling update available: v{local_ver} -> v{remote_ver}\033[0m")
        print("  Update command: \033[36mmake amu-update\033[0m")
        q_chg = f"\033[1;36mDisplay changelog (changelog-{remote_ver}.txt)? [y/N]: \033[0m"
        q_upd = "\033[1;36mDownload and update AMU now? [y/N]: \033[0m"
    print("\033[1;36m----------------------------------------------------------------------\033[0m")

    if ask_yes_no(q_chg, default_no=True):
        show_changelog(raw_base, remote_ver, lang)

    if ask_yes_no(q_upd, default_no=True):
        subprocess.run(["make", "AMU_BANNER_SHOWN=1", "amu-update"], check=False)

    return 0


def run_status(amu_dir: Path, cfg_path: Path, cfg: dict, lang: str) -> int:
    auto_str = "włączone" if cfg.get("auto_check", True) else "wyłączone"
    if lang == "en":
        auto_str = "enabled" if cfg.get("auto_check", True) else "disabled"

    days = cfg.get("check_interval_days", 7)
    last_chk = cfg.get("last_check_date", "") or "-"
    local_ver = str(cfg.get("version", "3.9.0")).strip()
    raw_base = str(cfg.get("raw_base_url", DEFAULT_RAW_BASE)).rstrip("/")

    if lang == "pl":
        print(f"  Auto-sprawdzanie (GH)     : {auto_str} (co {days} dni | ostatnio: {last_chk})")
    else:
        print(f"  Auto-check (GitHub)       : {auto_str} (every {days} days | last: {last_chk})")

    remote_raw = fetch_text(f"{raw_base}/VERSION", timeout=2.0)
    if not remote_raw:
        if lang == "pl":
            print("  Wersja na GitHubie        : \033[33m[brak połączenia lub timeout — pominięto]\033[0m")
        else:
            print("  Latest version on GitHub  : \033[33m[offline or timeout — skipped]\033[0m")
        return 0

    cfg["last_check_date"] = datetime.date.today().isoformat()
    write_config(cfg_path, cfg)

    remote_ver = remote_raw.strip().splitlines()[0].strip()
    loc_t = parse_semver(local_ver)
    rem_t = parse_semver(remote_ver)

    if rem_t <= loc_t:
        if lang == "pl":
            print(f"  Wersja na GitHubie        : \033[32mv{remote_ver} [AKTUALNA]\033[0m")
        else:
            print(f"  Latest version on GitHub  : \033[32mv{remote_ver} [UP TO DATE]\033[0m")
        return 0

    is_major = rem_t[0] > loc_t[0]
    if is_major:
        if lang == "pl":
            print(f"  Wersja na GitHubie        : \033[1;31mv{remote_ver} [NOWE WYDANIE GŁÓWNE — WYMAGANA MIGRACJA!]\033[0m")
        else:
            print(f"  Latest version on GitHub  : \033[1;31mv{remote_ver} [NEW MAJOR RELEASE — MIGRATION REQUIRED!]\033[0m")
    else:
        if lang == "pl":
            print(f"  Wersja na GitHubie        : \033[1;33mv{remote_ver} [DOSTĘPNA AKTUALIZACJA]\033[0m")
        else:
            print(f"  Latest version on GitHub  : \033[1;33mv{remote_ver} [UPDATE AVAILABLE]\033[0m")

    show_changelog(raw_base, remote_ver, lang)

    if sys.stdin.isatty() and sys.stdout.isatty():
        if is_major:
            q = "\033[1;31mCzy wymusić migrację do v" + remote_ver + " teraz? [t/N]: \033[0m" if lang == "pl" else f"\033[1;31mForce migration to v{remote_ver} now? [y/N]: \033[0m"
            if ask_yes_no(q, default_no=True):
                env = os.environ.copy()
                env["AMU_FORCE_UPDATE"] = "1"
                subprocess.run(["make", "AMU_BANNER_SHOWN=1", "amu-update"], env=env, check=False)
        else:
            q = f"\033[1;36mCzy zaktualizować AMU do v{remote_ver} teraz? [T/n]: \033[0m" if lang == "pl" else f"\033[1;36mUpdate AMU to v{remote_ver} now? [Y/n]: \033[0m"
            if ask_yes_no(q, default_no=False):
                subprocess.run(["make", "AMU_BANNER_SHOWN=1", "amu-update"], check=False)

    return 0


def run_compare(cfg: dict) -> int:
    local_ver = str(cfg.get("version", "3.9.0")).strip()
    raw_base = str(cfg.get("raw_base_url", DEFAULT_RAW_BASE)).rstrip("/")
    remote_raw = fetch_text(f"{raw_base}/VERSION", timeout=2.0)
    if not remote_raw:
        print(f"OFFLINE|{local_ver}")
        return 0
    remote_ver = remote_raw.strip().splitlines()[0].strip()
    loc_t = parse_semver(local_ver)
    rem_t = parse_semver(remote_ver)
    if rem_t <= loc_t:
        print(f"UP_TO_DATE|{local_ver}|{remote_ver}")
    elif rem_t[0] > loc_t[0]:
        print(f"MAJOR_JUMP|{local_ver}|{remote_ver}")
    else:
        print(f"UPDATE_OK|{local_ver}|{remote_ver}")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--project-dir", default=".")
    parser.add_argument("--mode", choices=["passive", "status", "compare-only", "show-changelog"], default="passive")
    parser.add_argument("--version", default="")
    args = parser.parse_args()

    proj = Path(args.project_dir).resolve()
    amu_dir = proj / "amu"
    if not amu_dir.is_dir():
        return 0

    cfg_path = amu_dir / "config-amu" / "amu-config.toml"
    cfg = read_config(cfg_path, amu_dir)
    lang = read_meta_lang(amu_dir)

    if args.mode == "passive":
        return run_passive(amu_dir, cfg_path, cfg, lang)
    if args.mode == "status":
        return run_status(amu_dir, cfg_path, cfg, lang)
    if args.mode == "compare-only":
        return run_compare(cfg)
    if args.mode == "show-changelog" and args.version:
        show_changelog(str(cfg.get("raw_base_url", DEFAULT_RAW_BASE)), args.version, lang)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
