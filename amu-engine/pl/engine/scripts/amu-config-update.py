#!/usr/bin/env python3
#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Interaktywny konfigurator amu-config.toml oraz ~/.amu/user-config.toml.
#  -----------------------------------------------------------------------------
#  PATH:             amu-engine/pl/engine/scripts/amu-config-update.py
#  CREATED:          2026-12-14
#  =============================================================================

"""Interaktywny konfigurator polityki aktualizacji (amu-config.toml) oraz profilu ~/.amu/user-config.toml."""

import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import importlib.util

spec = importlib.util.spec_from_file_location(
    "amu_check_update", str(Path(__file__).resolve().parent / "amu-check-update.py")
)
acu = importlib.util.module_from_spec(spec)
spec.loader.exec_module(acu)


def configure_project(proj_dir: Path) -> int:
    amu_dir = proj_dir / "amu"
    if not amu_dir.is_dir():
        print("\033[31mBŁĄD: Brak zainstalowanego katalogu amu/ w bieżącym projekcie.\033[0m")
        return 1

    cfg_path = amu_dir / "config-amu" / "amu-config.toml"
    cfg = acu.read_config(cfg_path, amu_dir)
    lang = acu.read_meta_lang(amu_dir)

    auto = cfg.get("auto_check", True)
    days = cfg.get("check_interval_days", 7)
    last_chk = cfg.get("last_check_date", "") or "-"
    ver = cfg.get("version", "3.8.0")

    print("\n\033[1;36m======================================================================\033[0m")
    if lang == "pl":
        print("\033[1;36m  KONFIGURACJA AKTUALIZACJI FRAMEWORKA AMU\033[0m")
        print("\033[1;36m======================================================================\033[0m")
        print(f"  Plik konfiguracyjny  : {cfg_path}")
        print(f"  Aktualna wersja AMU  : v{ver}")
        print(f"  Auto-sprawdzanie     : {'TAK' if auto else 'WYŁĄCZONE'}")
        print(f"  Częstotliwość        : co {days} dni")
        print(f"  Ostatnie sprawdzenie : {last_chk}")
        print("\033[90m----------------------------------------------------------------------\033[0m")
        print("Wybierz nową politykę sprawdzania aktualizacji:")
        print("  \033[32m[1]\033[0m Co tydzień (7 dni)")
        print("  \033[32m[2]\033[0m Co 2 tygodnie (14 dni)")
        print("  \033[32m[3]\033[0m Co miesiąc (30 dni)")
        print("  \033[33m[4]\033[0m Wyłącz automatyczne sprawdzanie aktualizacji")
        print("  \033[36m[5]\033[0m Wymuś natychmiastowe sprawdzenie przy następnym poleceniu")
        print("  \033[36m[6]\033[0m Przełącz sprawdzanie aktualizacji systemu (brew/Linux): " + ("TAK" if cfg.get("check_system_updates", False) else "NIE"))
        print("  \033[36m[7]\033[0m Przełącz sprawdzanie aktualizacji vendor/: " + ("TAK" if cfg.get("check_vendor_updates", True) else "NIE"))
        print("  \033[90m--------------------------------------------------\033[0m")
        print("  \033[90m[0]\033[0m Powrót (bez zmian)")
        prompt = "\033[1;36mTwój wybór [0]: \033[0m"
    else:
        print("\033[1;36m  AMU FRAMEWORK UPDATE CONFIGURATION\033[0m")
        print("\033[1;36m======================================================================\033[0m")
        print(f"  Config file          : {cfg_path}")
        print(f"  Installed version    : v{ver}")
        print(f"  Auto-check           : {'ENABLED' if auto else 'DISABLED'}")
        print(f"  Interval             : every {days} days")
        print(f"  Last check date      : {last_chk}")
        print("\033[90m----------------------------------------------------------------------\033[0m")
        print("Select update check frequency:")
        print("  \033[32m[1]\033[0m Weekly (7 days)")
        print("  \033[32m[2]\033[0m Biweekly (14 days)")
        print("  \033[32m[3]\033[0m Monthly (30 days)")
        print("  \033[33m[4]\033[0m Disable automatic update checks")
        print("  \033[36m[5]\033[0m Reset last check date (force check on next command)")
        print("  \033[36m[6]\033[0m Toggle system package update check (brew/Linux): " + ("ON" if cfg.get("check_system_updates", False) else "OFF"))
        print("  \033[36m[7]\033[0m Toggle vendor/ updates check: " + ("ON" if cfg.get("check_vendor_updates", True) else "OFF"))
        print("  \033[90m--------------------------------------------------\033[0m")
        print("  \033[90m[0]\033[0m Back (no changes)")
        prompt = "\033[1;36mYour choice [0]: \033[0m"

    while True:
        try:
            choice = input(prompt).strip() or "0"
        except EOFError:
            if sys.stdin.isatty():
                print("\n\033[33mPrzerwano / Aborted (Ctrl+D).\033[0m")
                raise SystemExit(130)
            return 0
        if choice in ("0", "1", "2", "3", "4", "5", "6", "7"):
            break
        msg = f"Nieprawidłowy wybór '{choice}' — spróbuj ponownie." if lang == "pl" else f"Invalid choice '{choice}' — please try again."
        print(f"\033[33m{msg}\033[0m")
    if choice == "1":
        cfg["auto_check"] = True
        cfg["check_interval_days"] = 7
    elif choice == "2":
        cfg["auto_check"] = True
        cfg["check_interval_days"] = 14
    elif choice == "3":
        cfg["auto_check"] = True
        cfg["check_interval_days"] = 30
    elif choice == "4":
        cfg["auto_check"] = False
    elif choice == "5":
        cfg["auto_check"] = True
        cfg["last_check_date"] = ""
    elif choice == "6":
        cfg["check_system_updates"] = not bool(cfg.get("check_system_updates", False))
    elif choice == "7":
        cfg["check_vendor_updates"] = not bool(cfg.get("check_vendor_updates", True))
    elif choice == "0":
        print("Bez zmian / No changes.")
        return 0
    else:
        print(f"\033[33mNieznana opcja '{choice}' — bez zmian.\033[0m")
        return 0

    acu.write_config(cfg_path, cfg)
    if lang == "pl":
        print(f"\033[32m==> Zapisano konfigurację w {cfg_path}.\033[0m")
    else:
        print(f"\033[32m==> Configuration saved to {cfg_path}.\033[0m")
    return 0


def configure_user_profile() -> int:
    user_cfg = Path.home() / ".amu" / "user-config.toml"
    cur = {"author": "PyCoder Gabryl", "email": "pycoder.gabryl@gmail.com", "github_user": "PyCoder-Gabryl", "license": "Apache-2.0"}
    if user_cfg.is_file():
        for line in user_cfg.read_text(encoding="utf-8", errors="replace").splitlines():
            if "=" in line and not line.strip().startswith("#"):
                k, v = line.split("=", 1)
                cur[k.strip()] = v.strip().strip('"')

    print("\n\033[1;36m======================================================================\033[0m")
    print("\033[1;36m  GLOBALNY PROFIL UŻYTKOWNIKA AMU (~/.amu/user-config.toml)\033[0m")
    print("\033[1;36m======================================================================\033[0m")
    try:
        a = input(f"\033[1;36m  1. Domyślny Autor [{cur['author']}]: \033[0m").strip() or cur["author"]
        e = input(f"\033[1;36m  2. Domyślny E-mail [{cur['email']}]: \033[0m").strip() or cur["email"]
        g = input(f"\033[1;36m  3. Domyślny GitHub [{cur['github_user']}]: \033[0m").strip() or cur["github_user"]
        print("\033[90m     Przykłady SPDX: Apache-2.0, MIT, GPL-3.0-or-later, BSD-3-Clause, MPL-2.0, Proprietary\033[0m")
        lic = input(f"\033[1;36m  4. Domyślna licencja (SPDX) [{cur['license']}]: \033[0m").strip() or cur["license"]
    except EOFError:
        print("\n\033[33mPrzerwano / Aborted (Ctrl+D).\033[0m")
        return 130
    user_cfg.parent.mkdir(parents=True, exist_ok=True)
    user_cfg.write_text(
        f'author = "{a}"\nemail = "{e}"\ngithub_user = "{g}"\nlicense = "{lic}"\n',
        encoding="utf-8",
    )
    print(f"\033[32m==> Zapisano profil użytkownika w {user_cfg}.\033[0m\n")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--project-dir", default=".")
    parser.add_argument("--user-profile", action="store_true")
    args = parser.parse_args()
    if args.user_profile:
        return configure_user_profile()
    return configure_project(Path(args.project_dir).resolve())


if __name__ == "__main__":
    raise SystemExit(main())
