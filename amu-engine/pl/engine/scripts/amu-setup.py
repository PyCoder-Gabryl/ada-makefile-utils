#!/usr/bin/env python3
#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Kreator 5 profili projektu Ada (CLI, TUI, SPARK, Biblioteka).
#  -----------------------------------------------------------------------------
#  PATH:             amu-engine/pl/engine/scripts/amu-setup.py
#  CREATED:          2026-12-23
#  =============================================================================

"""Interaktywny i automatyczny kreator projektów Ada (CLI/TUI/GUI/SPARK/Library)."""

from __future__ import annotations

import argparse
import datetime
import os
import platform
import re
import shutil
import subprocess
import sys
from pathlib import Path


def _use_color() -> bool:
    return sys.stdout.isatty() and not os.environ.get("NO_COLOR")


def _c(code: str, text: str) -> str:
    return f"\033[{code}m{text}\033[0m" if _use_color() else text


def _safe_input(prompt: str, default: str = "") -> str:
    if not sys.stdin.isatty():
        return default
    try:
        raw = input(_c("36;1", prompt)).strip()
        return raw if raw else default
    except EOFError:
        print("\n" + _c("33", "Przerwano / Aborted (Ctrl+D)."))
        raise SystemExit(130)


def _ask_yes(prompt: str, default_yes: bool = False) -> bool:
    if not sys.stdin.isatty():
        return default_yes
    while True:
        ans = _safe_input(prompt, "y" if default_yes else "n").lower()
        if ans in ("t", "tak", "y", "yes"):
            return True
        if ans in ("n", "nie", "no"):
            return False
        print(_c("33", "  Wpisz t/tak/y/yes lub n/nie/no."))


def _slug_crate(name: str) -> str:
    s = re.sub(r"[^a-z0-9_]", "_", name.lower()).strip("_")
    return s or "ada_app"


def _pascal_id(slug: str) -> str:
    parts = [p for p in slug.split("_") if p]
    return "_".join(p[0].upper() + p[1:] for p in parts) if parts else "Ada_App"


def _read_toml_val(path: Path, key: str) -> str:
    if not path.is_file():
        return ""
    for raw in path.read_text(encoding="utf-8", errors="replace").splitlines():
        m = re.match(rf'^\s*{re.escape(key)}\s*=\s*"([^"]*)"', raw)
        if m:
            return m.group(1)
    return ""


def _read_meta_lang(project_dir: Path) -> str:
    meta = project_dir / "amu" / ".amu-meta"
    if meta.is_file():
        for ln in meta.read_text(encoding="utf-8", errors="replace").splitlines():
            if ln.startswith("LANG="):
                val = ln.split("=", 1)[1].strip()
                if val in ("pl", "en"):
                    return val
    return "pl"


def _write_meta_profile(project_dir: Path, profile: str) -> None:
    meta = project_dir / "amu" / ".amu-meta"
    if not meta.is_file():
        return
    lines = meta.read_text(encoding="utf-8", errors="replace").splitlines()
    found = False
    out: list[str] = []
    for ln in lines:
        if ln.startswith("PROFILE="):
            out.append(f"PROFILE={profile}")
            found = True
        else:
            out.append(ln)
    if not found:
        out.append(f"PROFILE={profile}")
    meta.write_text("\n".join(out) + "\n", encoding="utf-8")


def _find_dir(cands: list[Path]) -> Path | None:
    for c in cands:
        if c.is_dir():
            return c
    return None


def _render_file(src: Path, dst: Path, mapping: dict[str, str]) -> None:
    txt = src.read_text(encoding="utf-8", errors="replace")
    for k, v in mapping.items():
        txt = txt.replace(k, v)
    dst.parent.mkdir(parents=True, exist_ok=True)
    dst.write_text(txt, encoding="utf-8")


def _macos_target() -> str:
    if platform.system() == "Darwin" and shutil.which("sw_vers"):
        try:
            ver = subprocess.check_output(["sw_vers", "-productVersion"], text=True).strip()
            maj = ver.split(".")[0]
            if maj.isdigit():
                return f"{maj}.0"
        except Exception:
            pass
    return "26.0"


def _macos_sdk() -> str:
    if platform.system() == "Darwin" and shutil.which("xcrun"):
        try:
            sdk = subprocess.check_output(["xcrun", "--show-sdk-path"], text=True).strip()
            if sdk:
                return sdk
        except Exception:
            pass
    return "/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk"


def _discover_custom_profiles() -> dict[str, dict]:
    base = Path.home() / ".amu" / "custom-profiles"
    found: dict[str, dict] = {}
    if not base.is_dir():
        return found
    for pdir in sorted(p for p in base.iterdir() if p.is_dir() and not p.name.startswith(".")):
        meta = {
            "name": pdir.name,
            "path": pdir,
            "description": "",
            "subdirs": [],
            "strip_ada_toml": False,
            "extra_gpr_withs": [],
        }
        pt = pdir / "profile.toml"
        if pt.is_file():
            data: dict = {}
            try:
                import tomllib
                data = tomllib.loads(pt.read_text(encoding="utf-8"))
            except Exception:
                for raw in pt.read_text(encoding="utf-8", errors="replace").splitlines():
                    ln = raw.strip()
                    if not ln or ln.startswith("#") or "=" not in ln:
                        continue
                    k, v = (x.strip() for x in ln.split("=", 1))
                    if v.lower() == "true":
                        data[k] = True
                    elif v.lower() == "false":
                        data[k] = False
                    elif v.startswith('"') and v.endswith('"'):
                        data[k] = v[1:-1]
            meta["description"] = str(data.get("description", ""))
            if isinstance(data.get("subdirs"), list):
                meta["subdirs"] = [str(x) for x in data["subdirs"] if str(x).strip()]
            meta["strip_ada_toml"] = bool(data.get("strip_ada_toml", False))
            if isinstance(data.get("extra_gpr_withs"), list):
                meta["extra_gpr_withs"] = [str(x) for x in data["extra_gpr_withs"] if str(x).strip()]
        found[pdir.name] = meta
    return found


def _deploy_custom_profile(cdir: Path, proj: Path, main_file: str, mapping: dict[str, str]) -> None:
    main_tpl = cdir / "main.adb.tpl"
    if main_tpl.is_file():
        _render_file(main_tpl, proj / "src" / main_file, mapping)
    src_root = cdir / "src"
    if src_root.is_dir():
        for item in sorted(src_root.rglob("*")):
            if not item.is_file():
                continue
            rel = item.relative_to(src_root)
            if item.name.endswith(".tpl"):
                out_name = rel.name[:-4]
                for k, v in (("@PROJECT_LOWER@", mapping["@PROJECT_LOWER@"]), ("@MAIN_FILE@", main_file)):
                    out_name = out_name.replace(k, v)
                _render_file(item, proj / "src" / rel.parent / out_name, mapping)
            else:
                dst = proj / "src" / rel
                dst.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(item, dst)


def _choose_profile(args: argparse.Namespace, custom_map: dict[str, dict]) -> str:
    if args.profile:
        raw = args.profile.strip()
        low = raw.lower()
        if low in ("cli", "tui", "gui", "spark", "library"):
            return low
        cname = raw[7:] if low.startswith("custom:") else raw
        if cname in custom_map:
            return f"custom:{cname}"
    if args.type:
        t = args.type.strip().lower()
        if t in ("2", "lib", "library"):
            return "library"
        return "cli"
    if not sys.stdin.isatty() or args.yes:
        return "cli"
    print("\nWybierz profil projektu Ada:")
    print("  [1] Program CLI (lekki, domyślnie zero zewnętrznych bibliotek)")
    print("  [2] Program TUI (pełnoekranowy / gry, wybór silnika terminalowego)")
    print("  [3] Program GUI (okienkowy / webowy: Ada_GUI, Gnoga, SDLAda, ASFML, AICWL, GWindows)")
    print("  [4] Czysta domena SPARK (src/main.adb + src/core/, zero I/O, AoRTE)")
    print("  [5] Biblioteka Ada (z podprojektem demonstracyjnym example/)")
    custom_keys = list(custom_map.keys())
    if custom_keys:
        print("  --- Własne profile (~/.amu/custom-profiles/): ---")
        for idx, ck in enumerate(custom_keys, 1):
            cdesc = custom_map[ck].get("description", "") or "Własny profil"
            print(f"  [c{idx}] {ck} — {cdesc}")
    while True:
        ch = _safe_input("Profil [1]: ", "1").lower()
        if ch in ("1", "cli"):
            return "cli"
        if ch in ("2", "tui"):
            return "tui"
        if ch in ("3", "gui"):
            return "gui"
        if ch in ("4", "spark"):
            return "spark"
        if ch in ("5", "lib", "library"):
            return "library"
        if ch.startswith("c") and ch[1:].isdigit():
            cidx = int(ch[1:]) - 1
            if 0 <= cidx < len(custom_keys):
                return f"custom:{custom_keys[cidx]}"
        if ch in custom_map:
            return f"custom:{ch}"
        print(_c("33", "  Nieprawidłowy wybór — spróbuj ponownie."))


def _choose_libs(profile: str, args: argparse.Namespace) -> tuple[str, list[str], str]:
    custom_url = args.vendor_url.strip()
    if profile not in ("cli", "tui", "gui"):
        return "none", [], ""
    if custom_url:
        return "custom", [], custom_url

    eng = args.tui_engine.strip().lower()
    use_tcap_raw = args.termicap.strip().lower()

    if profile == "gui":
        geng = args.gui_engine.strip().lower()
        gmap = {"1": "ada_gui", "2": "gnoga", "3": "sdlada", "4": "asfml", "5": "aicwl", "6": "gwindows"}
        while not geng and sys.stdin.isatty() and not args.yes:
            print("\n" + _c("36;1", "Wybierz silnik GUI (domyślnie indeks Alire):"))
            print("  " + _c("32;1", "[1]") + " Ada_GUI   [macOS | Linux | Windows] (alire)")
            print("  " + _c("32;1", "[2]") + " Gnoga     [macOS | Linux | Windows] (alire)")
            print("  " + _c("32;1", "[3]") + " SDLAda    [macOS | Linux | Windows] (alire, pkg:sdl2)")
            print("  " + _c("32;1", "[4]") + " ASFML     [macOS | Linux | Windows] (alire, pkg:sfml-graphics)")
            print("  " + _c("32;1", "[5]") + " AICWL     [macOS | Linux | Windows] (alire, pkg:gtk+-3.0)")
            print("  " + _c("32;1", "[6]") + " GWindows  [Windows]                 (alire)")
            print("  " + _c("32;1", "[7]") + " Własny adres GitHub")
            print("")
            print("  " + _c("90", "[0]") + " Bez zewnętrznych bibliotek")
            ch = _safe_input("\nWybór [1]: ", "1").lower()
            if ch in ("0", "none"):
                return "none", [], ""
            if ch in ("7", "u"):
                u = _safe_input("\nPodaj adres repozytorium z GitHub: ", "")
                if u:
                    return "custom", [], u
                continue
            if ch not in gmap:
                print(_c("33", "  Nieprawidłowy wybór — spróbuj ponownie."))
                continue
            geng = gmap[ch]
        if geng in ("", "0", "none"):
            return "none", [], ""
        if geng in ("ada_gui", "gnoga", "sdlada", "asfml", "aicwl", "gwindows"):
            return geng, [geng], ""
        return "none", [], ""

    if profile == "cli":
        while not eng and sys.stdin.isatty() and not args.yes:
            print("\n" + _c("36;1", "Opcjonalna biblioteka dla CLI:"))
            print("  " + _c("32;1", "[1]") + " ANSI-Ada  [macOS | Linux | Windows]")
            print("  " + _c("32;1", "[2]") + " Termicap  [macOS | Linux | Windows] (parser Terminfo + TTY/kolory, GNAT >= 16)")
            print("  " + _c("32;1", "[3]") + " ANSI-Ada + Termicap")
            print("  " + _c("32;1", "[4]") + " Własny adres GitHub")
            print("")
            print("  " + _c("90", "[0]") + " Bez zewnętrznych bibliotek")
            ch = _safe_input("\nWybór [0]: ", "0").lower()
            if ch in ("0", "none"):
                return "none", [], ""
            if ch == "1":
                return "ansiada", ["ansiada"], ""
            if ch == "2":
                return "termicap", ["termicap"], ""
            if ch == "3":
                return "ansi_termicap", ["ansiada", "termicap"], ""
            if ch in ("4", "u"):
                u = _safe_input("\nPodaj adres repozytorium z GitHub: ", "")
                if u:
                    return "custom", [], u
                continue
            print(_c("33", "  Nieprawidłowy wybór — spróbuj ponownie."))
        if eng == "ansiada" and use_tcap_raw in ("1", "yes", "true", "y", "t"):
            return "ansi_termicap", ["ansiada", "termicap"], ""
        if eng == "ansiada":
            return "ansiada", ["ansiada"], ""
        if eng == "termicap":
            return "termicap", ["termicap"], ""
        if eng == "ansi_termicap":
            return "ansi_termicap", ["ansiada", "termicap"], ""
        return "none", [], ""

    cards = {
        "flyology_tui": ("Flyology TUI", "https://github.com/flyology-ada/flyology-tui", "Czysta Ada 2022, architektura Elm (okna, komponenty, mysz, rolka).\nBackend POSIX wspiera macOS i Linux; idealne do gier i aplikacji TUI."),
        "ncursesada": ("Ncursesada", "https://github.com/Blady-Com/ncurses", "Klasyczny binding Ada do ncurses/terminfo (lib_adacurses.gpr).\nDomyślnie instalowane z indeksu Alire (wymaga m4 i cc)."),
        "ansiada": ("ANSI-Ada", "https://github.com/mosteo/ansi-ada", "Lekki pakiet czystych sekwencji ANSI (kolory, kursor, ekran).\nBrak detekcji TTY; możesz opcjonalnie dołożyć Termicap."),
    }
    while not eng and sys.stdin.isatty() and not args.yes:
        print("\nWybierz silnik TUI:")
        print("  [1] Flyology TUI  [macOS | Linux] (rekomendowany do gier)")
        print("  [2] Ncursesada    [macOS | Linux] (domyślnie indeks Alire, vendor opcjonalnie)")
        print("  [3] ANSI-Ada      [macOS | Linux | Windows]")
        print("  [4] Własny adres GitHub")
        print("")
        print("  [0] Bez zewnętrznych bibliotek")
        ch = _safe_input("Wybór [1]: ", "1").lower()
        if ch in ("0", "none"):
            return "none", [], ""
        if ch in ("4", "u"):
            u = _safe_input("\nPodaj adres repozytorium z GitHub: ", "")
            if u:
                return "custom", [], u
            continue
        pick_map = {"1": "flyology_tui", "2": "ncursesada", "3": "ansiada"}
        if ch not in pick_map:
            print(_c("33", "  Nieprawidłowy wybór — spróbuj ponownie."))
            continue
        cand = pick_map[ch]
        cname, curl, cdesc = cards[cand]
        print(f"\n  Wybrana biblioteka: {cname}")
        print(f"  Repo: {curl}")
        for _dl in cdesc.splitlines():
            print(f"  {_dl}")
        if _ask_yes("\n  Potwierdzić wybór tej biblioteki? [T/n]: ", default_yes=True):
            eng = cand

    if eng in ("", "0", "none"):
        return "none", [], ""
    if eng == "ansi_termicap":
        return "ansi_termicap", ["ansiada", "termicap"], ""
    if eng not in ("flyology_tui", "ncursesada", "ansiada"):
        return "none", [], ""

    libs = [eng]
    if use_tcap_raw in ("1", "yes", "true", "y", "t"):
        add_tcap = True
    elif use_tcap_raw in ("0", "no", "false", "n"):
        add_tcap = False
    elif sys.stdin.isatty() and not args.yes and eng == "ansiada":
        add_tcap = _ask_yes("Dodać Termicap (detekcja TTY/kolorów/Unicode/SIGWINCH)? [T/n]: ", default_yes=True)
    else:
        add_tcap = False

    if add_tcap:
        libs.append("termicap")
    variant = "ansi_termicap" if (eng == "ansiada" and add_tcap) else eng
    return variant, libs, ""


def _strip_ada_toml_from_alire(path: Path) -> None:
    if not path.is_file():
        return
    kept = [
        ln.replace("ada_toml, ", "")
        for ln in path.read_text(encoding="utf-8", errors="replace").splitlines()
        if not re.match(r"^\s*ada_toml\s*=", ln)
    ]
    path.write_text("\n".join(kept) + "\n", encoding="utf-8")


def _strip_ada_toml_from_gpr(path: Path) -> None:
    if not path.is_file():
        return
    kept = [ln for ln in path.read_text(encoding="utf-8", errors="replace").splitlines() if not re.match(r'(?i)^\s*with\s+"ada_toml"\s*;', ln)]
    path.write_text("\n".join(kept) + "\n", encoding="utf-8")


def _patch_spark_test_sample(proj: Path, gpr_id: str) -> None:
    ts = proj / "tests" / "test_sample.adb"
    if not ts.is_file():
        return
    txt = ts.read_text(encoding="utf-8", errors="replace")
    if "_Example" not in txt:
        return
    txt = txt.replace(f"{gpr_id}_Example", f"{gpr_id}_Core")
    txt = txt.replace("Add_Positive", "Add_Safe")
    ts.write_text(txt, encoding="utf-8")


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--project-dir", default=".")
    parser.add_argument("--name", default="")
    parser.add_argument("--gpr-name", default="")
    parser.add_argument("--type", default="")
    parser.add_argument("--profile", default="")
    parser.add_argument("--tui-engine", default="")
    parser.add_argument("--gui-engine", default="")
    parser.add_argument("--termicap", default="")
    parser.add_argument("--vendor-url", default="")
    parser.add_argument("--vendor-mode", default="")
    parser.add_argument("--src-subdirs", default="app configs core dbase driver example i18n")
    parser.add_argument("--author", default="PyCoder Gabryl")
    parser.add_argument("--email", default="pycoder.gabryl@gmail.com")
    parser.add_argument("--github-user", default="PyCoder-Gabryl")
    parser.add_argument("--license", default="Apache License 2.0")
    parser.add_argument("--offline-vendor", action="store_true")
    parser.add_argument("--yes", action="store_true")
    args = parser.parse_args()

    proj = Path(args.project_dir).resolve()
    existing_gprs = sorted(p for p in proj.glob("*.gpr") if p.name != "gnatcov_rts.gpr")
    if (proj / "alire.toml").is_file() and existing_gprs:
        print(f"Projekt Ada jest już zainicjalizowany ({existing_gprs[0].name} + alire.toml).")
        return 0

    slug = _slug_crate(args.name or proj.name)
    pascal_sugg = _pascal_id(slug)
    gpr_id = args.gpr_name or (_safe_input(f"Nazwa głównego pakietu Ada [{pascal_sugg}]: ", pascal_sugg) if not args.yes else pascal_sugg)

    custom_map = _discover_custom_profiles()
    profile = _choose_profile(args, custom_map)
    custom_meta = custom_map.get(profile[7:], {}) if profile.startswith("custom:") else {}
    variant, libs, custom_url = _choose_libs(profile, args)

    user_cfg = Path.home() / ".amu" / "user-config.toml"
    def_auth = _read_toml_val(user_cfg, "author") or args.author
    def_mail = _read_toml_val(user_cfg, "email") or args.email
    def_gh = _read_toml_val(user_cfg, "github_user") or args.github_user
    lic_val = _read_toml_val(user_cfg, "license") or args.license

    if args.yes or not sys.stdin.isatty():
        auth, mail, gh_usr = def_auth, def_mail, def_gh
        gh_url = f"https://github.com/{gh_usr}"
    else:
        while True:
            print("\nDane autora (używane w nagłówkach plików Ada, alire.toml, LICENSE i linkach GitHub):")
            auth = _safe_input(f"  1. Autor projektu [{def_auth}]: ", def_auth)
            mail = _safe_input(f"  2. Adres e-mail [{def_mail}]: ", def_mail)
            gh_usr = _safe_input(f"  3. Użytkownik GitHub [{def_gh}]: ", def_gh)
            def_url = f"https://github.com/{gh_usr}"
            gh_url = _safe_input(f"  4. URL GitHub [{def_url}]: ", def_url)
            print("\n  Podsumowanie danych autora:")
            print(f"    1. {auth}\n    2. {mail}\n    3. {gh_usr}\n    4. {gh_url}")
            if _ask_yes("\n  Potwierdzasz te dane? [T/n]: ", default_yes=True):
                break
            def_auth, def_mail, def_gh = auth, mail, gh_usr

    main_file = "main.adb"
    if profile != "library" and sys.stdin.isatty() and not args.yes:
        while True:
            print("\n" + _c("36;1", "Wybierz główny plik startowy w src/:"))
            print("  " + _c("32;1", "[1]") + " main.adb")
            print("  " + _c("32;1", "[2]") + f" {slug}.adb")
            print("  " + _c("32;1", "[3]") + " Własna nazwa pliku")
            mc = _safe_input("\nWybór [1]: ", "1")
            if mc == "1":
                main_file = "main.adb"
                break
            if mc == "2":
                main_file = f"{slug}.adb"
                break
            if mc == "3":
                custom_m = Path(_safe_input("\nNazwa pliku (.adb): ", "main.adb")).name
                main_file = custom_m if custom_m.endswith(".adb") else f"{custom_m}.adb"
                break
            print(_c("33", "  Nieprawidłowy wybór — spróbuj ponownie."))
    main_base = _slug_crate(main_file.removesuffix(".adb").replace("-", "_"))
    main_proc = _pascal_id(main_base)

    lang = _read_meta_lang(proj)
    tdir = _find_dir([
        proj / "amu-engine" / lang / "ada-init",
        proj / "amu-engine" / "pl" / "ada-init",
        Path.home() / ".amu" / "amu-engine" / lang / "ada-init",
        Path.home() / ".amu" / "amu-engine" / "pl" / "ada-init",
    ])
    idir = _find_dir([
        proj / "amu" / "ide" / "universal",
        proj / "amu-engine" / lang / "ide" / "universal",
        Path.home() / ".amu" / "amu-engine" / lang / "ide" / "universal",
        Path.home() / ".amu" / "amu-engine" / "pl" / "ide" / "universal",
    ])
    if tdir is None:
        print("BŁĄD: Nie znaleziono katalogu szablonów ada-init/.")
        return 1

    today = datetime.date.today().isoformat()
    year = str(datetime.date.today().year)
    mapping = {
        "@PROJECT@": gpr_id,
        "@PROJECT_LOWER@": slug,
        "@YEAR@": year,
        "@DATE@": today,
        "@AUTHOR@": auth,
        "@EMAIL@": mail,
        "@LICENSE@": lic_val,
        "@GITHUB_USER@": gh_usr,
        "@GITHUB@": gh_url,
        "@MACOS_TARGET@": _macos_target(),
        "@MACOS_SDK@": _macos_sdk(),
        "@MAIN_PROCEDURE@": main_proc,
        "@MAIN_FILE@": main_file,
    }

    print(f"\n[1/6] Inicjalizacja manifestu Alire ({slug} | {profile})...")
    if not (proj / "alire.toml").is_file() and shutil.which("alr"):
        subprocess.run(["alr", "-n", "init", "--in-place", "--no-skel", slug], cwd=proj, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, check=False)

    print("[2/6] Tworzenie struktury katalogów...")
    if profile.startswith("custom:") and custom_meta.get("subdirs"):
        subdirs = list(custom_meta["subdirs"])
    elif profile == "spark":
        subdirs = ["core"]
    elif profile in ("tui", "gui"):
        subdirs = [d for d in args.src_subdirs.split() if d != "dbase"]
        if "ui" not in subdirs:
            subdirs.append("ui")
    else:
        subdirs = args.src_subdirs.split()
        if variant != "none" and "ui" not in subdirs:
            subdirs.append("ui")
    for sub in subdirs:
        sd = proj / "src" / sub
        sd.mkdir(parents=True, exist_ok=True)
        (sd / ".gitkeep").touch()
    for d in ("tests", "doc", "data/configs", "data/toml", "data/json", "data/dbase", "data/i18n", "data/text/md", "data/assets/images", "data/assets/audio", "data/assets/fonts", "dump-txt/snapshots", "dump-txt/reports", "dump-txt/tests", "dump-txt/backup", "dump-txt/build"):
        (proj / d).mkdir(parents=True, exist_ok=True)
    if (tdir / "doc/gnatdoc_html").is_dir():
        shutil.copytree(tdir / "doc/gnatdoc_html", proj / "doc/gnatdoc_html", dirs_exist_ok=True)
    stray = proj / "src" / f"{slug}.adb"
    if stray.is_file() and main_file != f"{slug}.adb":
        stray.unlink()

    print("[3/6] Generowanie plików konfiguracyjnych, alire.toml i *.gpr...")
    pairs = [
        (".editorconfig.tpl", ".editorconfig"), (".clang-format.tpl", ".clang-format"),
        (".cz.toml.tpl", ".cz.toml"), (".gitignore.tpl", ".gitignore"),
        (".gitmodules.tpl", ".gitmodules"), ("README.md.tpl", "README.md"),
        ("ROADMAP.md.tpl", "ROADMAP.md"), ("VERSION.tpl", "VERSION"),
        ("CONTRIBUTING.md.tpl", "CONTRIBUTING.md"), ("LICENSE.tpl", "LICENSE"),
        ("NOTICE.tpl", "NOTICE"),
    ]
    for src_name, dst_name in pairs:
        dst_p = proj / dst_name
        if dst_p.is_file():
            continue
        src_p = tdir / src_name
        if not src_p.is_file() and idir is not None:
            src_p = idir / src_name
        if src_p.is_file():
            _render_file(src_p, dst_p, mapping)

    alire_tpl = tdir / "alire.toml.tpl"
    if alire_tpl.is_file():
        _render_file(alire_tpl, proj / "alire.toml", mapping)
        if profile == "library":
            al_txt = (proj / "alire.toml").read_text(encoding="utf-8")
            (proj / "alire.toml").write_text("\n".join(ln for ln in al_txt.splitlines() if not ln.startswith("executables = ")) + "\n", encoding="utf-8")
        if profile == "spark" or custom_meta.get("strip_ada_toml"):
            _strip_ada_toml_from_alire(proj / "alire.toml")

    gpr_tpl = (tdir / "library.gpr.tpl") if (profile == "library" and (tdir / "library.gpr.tpl").is_file()) else (tdir / "project.gpr.tpl")
    if gpr_tpl.is_file():
        gpr_dst = proj / f"{slug}.gpr"
        _render_file(gpr_tpl, gpr_dst, mapping)
        if profile != "library" and main_file != "main.adb":
            gtxt = gpr_dst.read_text(encoding="utf-8").replace('"main.adb"', f'"{main_file}"')
            gpr_dst.write_text(gtxt, encoding="utf-8")
        if profile == "spark" or custom_meta.get("strip_ada_toml"):
            _strip_ada_toml_from_gpr(gpr_dst)
        for ew in custom_meta.get("extra_gpr_withs", []):
            gtxt = gpr_dst.read_text(encoding="utf-8")
            if f'with "{ew}";' not in gtxt:
                gpr_dst.write_text(f'with "{ew}";\n' + gtxt, encoding="utf-8")

    print("[4/6] Wdrażanie 4 plików pragm GNAT (data/configs/)...")
    for tpl_n, dst_n in (("project.adc.tpl", f"{slug}.adc"), ("debug.adc.tpl", "debug.adc"), ("release.adc.tpl", "release.adc"), ("spark.adc.tpl", "spark.adc")):
        src_adc = tdir / tpl_n
        if src_adc.is_file():
            _render_file(src_adc, proj / "data" / "configs" / dst_n, mapping)

    print("[5/6] Wdrażanie kodu startowego profilu...")
    prof_root = tdir / "profiles"
    if profile.startswith("custom:") and custom_meta:
        _deploy_custom_profile(custom_meta["path"], proj, main_file, mapping)
    elif profile == "spark" and (prof_root / "spark").is_dir():
        _render_file(prof_root / "spark" / "main.adb.tpl", proj / "src" / main_file, mapping)
        _render_file(prof_root / "spark" / "core.ads.tpl", proj / "src" / "core" / f"{slug}_core.ads", mapping)
        _render_file(prof_root / "spark" / "core.adb.tpl", proj / "src" / "core" / f"{slug}_core.adb", mapping)
    elif profile == "gui" and (prof_root / "gui" / variant).is_dir():
        pdir = prof_root / "gui" / variant
        _render_file(pdir / "main.adb.tpl", proj / "src" / main_file, mapping)
        _render_file(pdir / "ui.ads.tpl", proj / "src" / "ui" / f"{slug}_ui.ads", mapping)
        _render_file(pdir / "ui.adb.tpl", proj / "src" / "ui" / f"{slug}_ui.adb", mapping)
    elif profile == "tui" and (prof_root / "tui" / variant).is_dir():
        pdir = prof_root / "tui" / variant
        _render_file(pdir / "main.adb.tpl", proj / "src" / main_file, mapping)
        _render_file(pdir / "ui.ads.tpl", proj / "src" / "ui" / f"{slug}_ui.ads", mapping)
        _render_file(pdir / "ui.adb.tpl", proj / "src" / "ui" / f"{slug}_ui.adb", mapping)
    elif profile == "cli" and variant != "none" and (prof_root / "cli" / variant).is_dir():
        pdir = prof_root / "cli" / variant
        _render_file(pdir / "main.adb.tpl", proj / "src" / main_file, mapping)
        _render_file(pdir / "ui.ads.tpl", proj / "src" / "ui" / f"{slug}_ui.ads", mapping)
        _render_file(pdir / "ui.adb.tpl", proj / "src" / "ui" / f"{slug}_ui.adb", mapping)
    else:
        if profile != "library" and (tdir / "main.adb.tpl").is_file():
            _render_file(tdir / "main.adb.tpl", proj / "src" / main_file, mapping)
        ex_ads = tdir / "example" / "example.ads.tpl"
        ex_adb = tdir / "example" / "example.adb.tpl"
        if ex_ads.is_file() and ex_adb.is_file():
            _render_file(ex_ads, proj / "src" / "example" / f"{slug}_example.ads", mapping)
            _render_file(ex_adb, proj / "src" / "example" / f"{slug}_example.adb", mapping)

    print("[6/6] Wdrażanie testów AUnit i CI...")
    tests_src = tdir / "tests"
    if tests_src.is_dir():
        for ts in sorted(tests_src.glob("*.tpl")):
            _render_file(ts, proj / "tests" / ts.stem, mapping)
    if profile == "spark" or custom_meta.get("strip_ada_toml"):
        _strip_ada_toml_from_gpr(proj / "tests" / "tests.gpr")
        _patch_spark_test_sample(proj, gpr_id)

    if idir is not None:
        ci_tpl = idir / "github" / "ci.yml.tpl"
        ci_dst = proj / ".github" / "workflows" / "ci.yml"
        if ci_tpl.is_file() and not ci_dst.is_file():
            _render_file(ci_tpl, ci_dst, mapping)

    _write_meta_profile(proj, profile)

    vendor_py = proj / "amu" / "scripts" / "amu-vendor.py"
    if not args.offline_vendor and vendor_py.is_file() and (libs or custom_url):
        if custom_url:
            cmd = ["python3", "-B", str(vendor_py), "--project-dir", str(proj), "add", "--url", custom_url]
            if args.vendor_mode:
                cmd.extend(["--mode", args.vendor_mode])
            if args.yes:
                cmd.append("--yes")
            subprocess.run(cmd, check=False)
        else:
            for lib in libs:
                cmd = ["python3", "-B", str(vendor_py), "--project-dir", str(proj), "add", "--lib", lib]
                if args.vendor_mode:
                    cmd.extend(["--mode", args.vendor_mode])
                if args.yes:
                    cmd.append("--yes")
                subprocess.run(cmd, check=False)

    print("\n" + _c("36;1", f"  {chr(45)*56}"))
    print(_c("36;1", "  Wygenerowana struktura projektu:"))
    print(f"  {slug}/")
    print(f"  ├── Makefile, alire.toml, {slug}.gpr, VERSION, README.md")
    print(f"  ├── amu/        (tools/, hooks/, scripts/, ide/, misc/)")
    print(f"  ├── data/configs/ ({slug}.adc, debug.adc, release.adc, spark.adc)")
    print(f"  ├── src/        ({chr(44).join(subdirs)})")
    print(f"  └── tests/      (tests.gpr, test_runner.adb, test_sample.ads/adb)")
    if (proj / "vendor").is_dir():
        print(f"  └── vendor/     (vendor-lock.toml, README.md)")
    print(_c("36;1", f"  {chr(45)*56}"))
    print("\n" + _c("32;1", f"==> Struktura projektu Ada została przygotowana ({slug} | {gpr_id} | {profile} | {variant})"))
    if profile == "library":
        subprocess.run(["make", "--no-print-directory", "AMU_BANNER_SHOWN=1", "init-example"], cwd=proj, check=False)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
