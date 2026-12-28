#!/usr/bin/env python3
#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Wieloprofilowy konfigurator IDE (JetBrains, VS Code/forki,
#                    Zed, GNAT Studio), weryfikacja wtyczek i narzędzi Ady,
#                    bezpieczny diff + backup oraz raport post-install.txt.
#  -----------------------------------------------------------------------------
#  PATH:             amu-engine/pl/engine/scripts/amu-ide.py
#  CREATED:          2026-12-18
#  =============================================================================

import argparse
import datetime
import difflib
import json
import os
import platform
import re
import shutil
import subprocess
import sys
from pathlib import Path

DEFAULT_LANG = "pl"
VALID_PROFILES = ("jetbrains", "vscode", "zed", "gnat-studio", "helix", "kate", "sublime", "neovim", "emacs", "pulsar")

VSCODE_FORKS = [
    ("code", "VS Code", ["/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code"]),
    ("cursor", "Cursor", ["/Applications/Cursor.app/Contents/Resources/app/bin/cursor"]),
    ("agy", "Antigravity IDE", [
        "/Applications/Antigravity.app/Contents/Resources/app/bin/agy",
        "~/Applications/Antigravity.app/Contents/Resources/app/bin/agy",
    ]),
    ("windsurf", "Windsurf", ["/Applications/Windsurf.app/Contents/Resources/app/bin/windsurf"]),
    ("codium", "VSCodium", ["/Applications/VSCodium.app/Contents/Resources/app/bin/codium"]),
]


def use_color() -> bool:
    return sys.stdout.isatty() and not os.environ.get("NO_COLOR")


def c(code: str, text: str) -> str:
    return f"\033[{code}m{text}\033[0m" if use_color() else text


def ask_yes_no(prompt: str, lang: str, default_yes: bool = False) -> bool:
    while True:
        try:
            ans = input(c("36;1", prompt)).strip().lower()
        except EOFError:
            if sys.stdin.isatty():
                print("\n" + c("33", "Przerwano / Aborted (Ctrl+D)."))
                raise SystemExit(130)
            return default_yes
        if not ans:
            return default_yes
        if ans in ("t", "tak", "y", "yes"):
            return True
        if ans in ("n", "nie", "no"):
            return False
        msg = "Wpisz t/tak/y/yes lub n/nie/no." if lang == "pl" else "Enter y/yes/t/tak or n/no/nie."
        print("    " + c("33", msg))


# Zed zapisuje settings.json w JSONC (komentarze i końcowe przecinki)
def strip_jsonc(raw: str) -> str:
    out: list[str] = []
    i, n = 0, len(raw)
    in_str = False
    esc = False
    while i < n:
        ch = raw[i]
        if in_str:
            out.append(ch)
            if esc:
                esc = False
            elif ch == "\\":
                esc = True
            elif ch == '"':
                in_str = False
            i += 1
        else:
            if ch == '"':
                in_str = True
                out.append(ch)
                i += 1
            elif raw[i:i + 2] == "//":
                while i < n and raw[i] != "\n":
                    i += 1
            elif raw[i:i + 2] == "/*":
                i += 2
                while i + 1 < n and raw[i:i + 2] != "*/":
                    i += 1
                i += 2
            else:
                out.append(ch)
                i += 1
    cleaned = "".join(out)
    return re.sub(r",(\s*[}\]])", r"\1", cleaned)


def load_jsonc(path: Path) -> dict | None:
    if not path.is_file():
        return {}
    try:
        data = json.loads(strip_jsonc(path.read_text(encoding="utf-8")))
        return data if isinstance(data, dict) else None
    except Exception:
        return None


# Na macOS aplikacje .app często nie dodają CLI do PATH — sprawdzamy też zasoby .app
def find_cli(cmd: str, extra_paths: list[str]) -> str | None:
    found = shutil.which(cmd)
    if found:
        return found
    for raw_p in extra_paths:
        cand = Path(raw_p).expanduser()
        if cand.is_file() and os.access(cand, os.X_OK):
            return str(cand)
    return None


# Szuka ada_language_server w PATH oraz w katalogach wtyczek VS Code i Zed
def detect_als() -> str | None:
    in_path = shutil.which("ada_language_server")
    if in_path:
        return in_path
    roots = [
        Path.home() / ".vscode" / "extensions",
        Path.home() / ".cursor" / "extensions",
        Path.home() / ".antigravity" / "extensions",
        Path.home() / "Library" / "Application Support" / "Zed" / "extensions",
        Path.home() / ".local" / "share" / "zed" / "extensions",
    ]
    for base in roots:
        if base.is_dir():
            for match in base.rglob("ada_language_server"):
                if match.is_file() and os.access(match, os.X_OK):
                    return str(match)
    return None


def detect_ada_tools() -> dict[str, str]:
    info: dict[str, str] = {}
    info["python3"] = ".".join(map(str, sys.version_info[:3]))
    info["alr"] = shutil.which("alr") or ""
    tc_out = ""
    if info["alr"]:
        try:
            r = subprocess.run(["alr", "toolchain"], capture_output=True, text=True, timeout=5)
            tc_out = r.stdout
        except Exception:
            pass
    info["gprbuild"] = shutil.which("gprbuild") or ("alr-toolchain" if "gprbuild" in tc_out else "")
    info["gnat"] = shutil.which("gnat") or ("alr-toolchain" if "gnat_native" in tc_out else "")
    alr_rel = Path.home() / ".local" / "share" / "alire" / "releases"
    def find_alr_bin(name: str) -> str:
        direct = shutil.which(name)
        if direct:
            return direct
        if alr_rel.is_dir():
            for hit in alr_rel.rglob(name):
                if hit.is_file() and os.access(hit, os.X_OK):
                    return str(hit)
        return ""
    info["gnatprove"] = find_alr_bin("gnatprove")
    info["gnatcov"] = find_alr_bin("gnatcov")
    info["gnatpp"] = shutil.which("gnatpp") or ""
    info["als"] = detect_als() or ""
    return info


def zed_ext_dir() -> Path:
    if platform.system() == "Darwin":
        return Path.home() / "Library" / "Application Support" / "Zed" / "extensions" / "installed" / "ada"
    xdg = Path(os.environ.get("XDG_DATA_HOME", str(Path.home() / ".local" / "share")))
    return xdg / "zed" / "extensions" / "installed" / "ada"


# Wyświetla diff przed nadpisaniem i archiwizuje oryginał w dump-txt/backup/
def backup_and_write(
    target: Path, new_text: str, project_dir: Path, backup_stamp: str,
    lang: str, non_interactive: bool, manual_steps: list[str], backups_made: list[str],
    created_files: list[str],
) -> None:
    rel_label = str(target)
    try:
        rel_label = str(target.relative_to(project_dir))
    except ValueError:
        pass

    if not target.exists():
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_text(new_text, encoding="utf-8")
        created_files.append(rel_label)
        print(f"      • {rel_label:<38} {c('32;1', '[OK]')}")
        return

    old_text = target.read_text(encoding="utf-8", errors="replace")
    if old_text == new_text:
        msg = "[zgodny]" if lang == "pl" else "[unchanged]"
        print(f"      • {rel_label:<38} {c('90', msg)}")
        return

    diff_lines = list(difflib.unified_diff(
        old_text.splitlines(), new_text.splitlines(),
        fromfile=f"a/{rel_label}", tofile=f"b/{rel_label}", lineterm="",
    ))
    print(f"\n  {c('33;1', '!')} {rel_label}:")
    for dl in diff_lines[:30]:
        if dl.startswith("+") and not dl.startswith("+++"):
            print("    " + c("32", dl))
        elif dl.startswith("-") and not dl.startswith("---"):
            print("    " + c("31", dl))
        else:
            print("    " + c("90", dl))
    if len(diff_lines) > 30:
        print("    " + c("90", f"... (+{len(diff_lines) - 30} linii)"))

    do_overwrite = True
    if not non_interactive:
        q = (f"  Nadpisać {rel_label} (kopia trafi do dump-txt/backup/)? [t/N]: "
             if lang == "pl" else
             f"  Overwrite {rel_label} (backup saved in dump-txt/backup/)? [y/N]: ")
        do_overwrite = ask_yes_no(q, lang, default_yes=False)
    else:
        do_overwrite = False

    if not do_overwrite:
        msg = "[pominięto — zachowano oryginał]" if lang == "pl" else "[skipped — kept existing]"
        print(f"      • {rel_label:<38} {c('33', msg)}")
        step = (f"Sprawdź różnice i zaktualizuj ręcznie: {rel_label}"
                if lang == "pl" else f"Review diff and update manually: {rel_label}")
        manual_steps.append(step)
        return

    bkp_name = rel_label.lstrip("/").replace("/", "__")
    bkp_path = project_dir / "dump-txt" / "backup" / backup_stamp / bkp_name
    bkp_path.parent.mkdir(parents=True, exist_ok=True)
    bkp_path.write_text(old_text, encoding="utf-8")
    target.write_text(new_text, encoding="utf-8")
    bkp_rel = f"dump-txt/backup/{backup_stamp}/{bkp_name}"
    backups_made.append(f"{rel_label} -> {bkp_rel}")
    created_files.append(rel_label)
    lbl = f"[nadpisano; backup: {bkp_rel}]" if lang == "pl" else f"[overwritten; backup: {bkp_rel}]"
    print(f"      • {rel_label:<38} {c('32', lbl)}")


def detect_project_meta(project_dir: Path) -> tuple[str, str, bool]:
    gprs = sorted(p for p in project_dir.glob("*.gpr") if p.name != "gnatcov_rts.gpr")
    if not gprs:
        low = re.sub(r"[^a-z0-9_]", "_", project_dir.name.lower()).strip("_") or "ada_app"
        pas = "".join(w.capitalize() for w in low.split("_")) or "Ada_App"
        return pas, low, False
    gpr_p = gprs[0]
    txt = gpr_p.read_text(encoding="utf-8", errors="replace")
    is_lib = bool(re.search(r"(?im)^\s*library\s+project\b", txt))
    m = re.search(r"(?im)^\s*(?:library\s+)?project\s+([A-Za-z0-9_]+)\s+is\b", txt)
    pas = m.group(1) if m else gpr_p.stem
    return pas, gpr_p.stem, is_lib


def render_tpl(raw: str, proj_pas: str, proj_low: str) -> str:
    return raw.replace("@PROJECT@", proj_pas).replace("@PROJECT_LOWER@", proj_low)




def check_jetbrains(detected_ides: list[str]) -> None:
    tb = Path.home() / "Library" / "Application Support" / "JetBrains" / "Toolbox" / "scripts"
    for name, cli in (("IntelliJ IDEA", "idea"), ("CLion", "clion")):
        hit = shutil.which(cli) or (str(tb / cli) if (tb / cli).is_file() else "")
        if hit:
            detected_ides.append(f"{name} ({hit})")
            continue
        if platform.system() == "Darwin":
            for base in (Path("/Applications"), Path.home() / "Applications"):
                for app in (f"{name}.app", f"{name} CE.app"):
                    if (base / app).is_dir():
                        detected_ides.append(f"{name} ({base / app})")
                        break


def check_extra_editors(selected: list[str], detected_ides: list[str]) -> None:
    checks = [
        ("helix", "Helix", ("hx", "helix"), []),
        ("kate", "Kate", ("kate",), []),
        ("sublime", "Sublime Text", ("subl",), ["/Applications/Sublime Text.app/Contents/SharedSupport/bin/subl"]),
        ("neovim", "Vim/Neovim", ("nvim", "vim"), []),
        ("emacs", "Emacs", ("emacs",), ["/Applications/Emacs.app/Contents/MacOS/Emacs"]),
        ("pulsar", "Pulsar", ("pulsar",), ["/Applications/Pulsar.app/Contents/MacOS/Pulsar"]),
    ]
    for key, title, cmds, extras in checks:
        if key not in selected:
            continue
        for cmd in cmds:
            hit = find_cli(cmd, extras)
            if hit:
                detected_ides.append(f"{title} ({hit})")
                break

def check_vscode_plugins(
    lang: str, non_interactive: bool, auto_yes: bool,
    detected_ides: list[str], manual_steps: list[str],
) -> None:
    found_any = False
    for cmd, title, extras in VSCODE_FORKS:
        cli = find_cli(cmd, extras)
        if not cli:
            continue
        found_any = True
        detected_ides.append(f"{title} ({cli})")
        try:
            res = subprocess.run([cli, "--list-extensions"], capture_output=True, text=True, timeout=12)
            exts = res.stdout.splitlines() if res.returncode == 0 else []
        except Exception:
            exts = []
        has_ada = any(e.strip().lower() == "adacore.ada" for e in exts)
        if has_ada:
            print(f"      • {title:<18} AdaCore.ada {c('32;1', '[OK]')}")
            continue
        msg = "brak wtyczki AdaCore.ada" if lang == "pl" else "missing AdaCore.ada extension"
        print(f"      • {title:<18} {c('33', msg)}")
        do_inst = auto_yes
        if not non_interactive and not auto_yes:
            q = (f"        Zainstalować AdaCore.ada w {title}? [t/N]: "
                 if lang == "pl" else f"        Install AdaCore.ada in {title}? [y/N]: ")
            do_inst = ask_yes_no(q, lang, default_yes=False)
        if do_inst:
            try:
                r = subprocess.run([cli, "--install-extension", "AdaCore.ada"], timeout=45)
                if r.returncode == 0:
                    print(f"        -> AdaCore.ada {c('32;1', '[OK]')}")
                    continue
            except Exception:
                pass
        manual_steps.append(f"{cli} --install-extension AdaCore.ada")
    if platform.system() == "Darwin":
        for app_name, cli_name in (("Visual Studio Code.app", "code"), ("Antigravity.app", "agy"), ("Cursor.app", "cursor")):
            for base in (Path("/Applications"), Path.home() / "Applications"):
                if (base / app_name).is_dir() and not any(app_name.split(".")[0] in d for d in detected_ides):
                    cli_miss = "poza PATH" if lang == "pl" else "not in PATH"
                    detected_ides.append(f"{app_name} (CLI '{cli_name}' {cli_miss})")
                    step = (
                        f"{app_name}: zainstaluj wtyczkę AdaCore.ada lub włącz CLI '{cli_name}' w PATH"
                        if lang == "pl" else
                        f"{app_name}: install AdaCore.ada extension or add CLI '{cli_name}' to PATH"
                    )
                    manual_steps.append(step)
    if not found_any:
        hint = ("Zainstaluj wtyczkę 'AdaCore.ada' w VS Code / Cursor / Antigravity"
                if lang == "pl" else "Install 'AdaCore.ada' extension in VS Code / Cursor / Antigravity")
        manual_steps.append(hint)


def check_zed_plugin(
    project_dir: Path, backup_stamp: str, lang: str, non_interactive: bool,
    auto_yes: bool, detected_ides: list[str], manual_steps: list[str],
    backups_made: list[str], created_files: list[str],
) -> None:
    ext_dir = zed_ext_dir()
    zed_cli = find_cli("zed", ["/Applications/Zed.app/Contents/MacOS/cli"])
    if zed_cli or ext_dir.parent.parent.exists():
        detected_ides.append(f"Zed ({zed_cli or 'Zed.app'})")
    if ext_dir.is_dir():
        print(f"      • {'Zed (ada)':<18} {c('32;1', '[OK]')}")
        return

    print(f"      • {'Zed (ada)':<18} {c('33', 'brak wtyczki ada' if lang == 'pl' else 'missing ada extension')}")
    z_cfg = Path.home() / ".config" / "zed" / "settings.json"
    parsed = load_jsonc(z_cfg)
    if parsed is None:
        step = ('Dodaj ręcznie do ~/.config/zed/settings.json: "auto_install_extensions": { "ada": true }'
                if lang == "pl" else
                'Add manually to ~/.config/zed/settings.json: "auto_install_extensions": { "ada": true }')
        manual_steps.append(step)
        return

    auto_map = parsed.get("auto_install_extensions")
    if isinstance(auto_map, dict) and auto_map.get("ada") is True:
        print(f"      • ~/.config/zed/settings.json -> auto_install_extensions.ada=true {c('32', '[OK]')}")
        return

    do_zed = auto_yes
    if not non_interactive and not auto_yes:
        q = ('        Dopisać "auto_install_extensions": {"ada": true} do ~/.config/zed/settings.json? [t/N]: '
             if lang == "pl" else
             '        Add "auto_install_extensions": {"ada": true} to ~/.config/zed/settings.json? [y/N]: ')
        do_zed = ask_yes_no(q, lang, default_yes=False)
    if do_zed:
        if not isinstance(auto_map, dict):
            auto_map = {}
        auto_map["ada"] = True
        parsed["auto_install_extensions"] = auto_map
        new_z = json.dumps(parsed, indent=2, ensure_ascii=False) + "\n"
        backup_and_write(
            z_cfg, new_z, project_dir, backup_stamp, lang,
            non_interactive=True if auto_yes else non_interactive,
            manual_steps=manual_steps, backups_made=backups_made, created_files=created_files,
        )
    else:
        manual_steps.append('Zed: ustaw "auto_install_extensions": { "ada": true } w ~/.config/zed/settings.json')


# Bezpieczne scalanie ustawień JSON bez kasowania istniejącej konfiguracji użytkownika
def merge_json_dict(dst: Path, tpl_txt: str) -> str:
    new_d = json.loads(tpl_txt)
    if not dst.is_file():
        return json.dumps(new_d, indent=2, ensure_ascii=False) + "\n"
    old_d = load_jsonc(dst)
    if old_d is None:
        return tpl_txt
    merged = dict(old_d)
    for k, v in new_d.items():
        if k in merged and isinstance(merged[k], dict) and isinstance(v, dict):
            sub = dict(merged[k]); sub.update(v); merged[k] = sub
        elif k in merged and isinstance(merged[k], list) and isinstance(v, list):
            merged[k] = merged[k] + [x for x in v if x not in merged[k]]
        else:
            merged[k] = v
    return json.dumps(merged, indent=2, ensure_ascii=False) + "\n"



def add_example_ide_tasks(
    selected: list[str], project_dir: Path, backup_stamp: str, lang: str,
    non_interactive: bool, manual_steps: list[str], backups_made: list[str],
    created_files: list[str],
) -> None:
    if not (project_dir / "example" / "alire.toml").is_file():
        return
    lbls = (
        [("Example: Buduj", "Example_Build.xml", "make example-build"),
         ("Example: Uruchom", "Example_Run.xml", "make example-run"),
         ("Example: Testy AUnit", "Example_Test_AUnit.xml", "make example-test-aunit")]
        if lang == "pl" else
        [("Example: Build", "Example_Build.xml", "make example-build"),
         ("Example: Run", "Example_Run.xml", "make example-run"),
         ("Example: Test AUnit", "Example_Test_AUnit.xml", "make example-test-aunit")]
    )
    if "jetbrains" in selected:
        jb_dst = project_dir / ".idea" / "runConfigurations"
        for name, fname, cmd in lbls:
            xml = (
                '<component name="ProjectRunConfigurationManager">\n'
                f'  <configuration default="false" name="{name}" type="ShConfigurationType">\n'
                f'    <option name="SCRIPT_TEXT" value="{cmd}" />\n'
                '    <option name="INDEPENDENT_SCRIPT_PATH" value="true" />\n'
                '    <option name="SCRIPT_PATH" value="" />\n'
                '    <option name="SCRIPT_OPTIONS" value="" />\n'
                '    <option name="INDEPENDENT_SCRIPT_WORKING_DIRECTORY" value="false" />\n'
                '    <option name="SCRIPT_WORKING_DIRECTORY" value="$PROJECT_DIR$" />\n'
                '    <option name="INDEPENDENT_INTERPRETER_PATH" value="true" />\n'
                '    <option name="INTERPRETER_PATH" value="/bin/sh" />\n'
                '    <option name="INTERPRETER_OPTIONS" value="" />\n'
                '    <option name="EXECUTE_IN_TERMINAL" value="true" />\n'
                '    <option name="EXECUTE_SCRIPT_FILE" value="false" />\n'
                '    <envs />\n    <method v="2" />\n  </configuration>\n</component>\n'
            )
            backup_and_write(jb_dst / fname, xml, project_dir, backup_stamp, lang,
                             non_interactive, manual_steps, backups_made, created_files)
    if "vscode" in selected:
        tp = project_dir / ".vscode" / "tasks.json"
        if tp.is_file():
            data = json.loads(tp.read_text(encoding="utf-8"))
            existing = {t.get("label") for t in data.get("tasks", [])}
            for name, _, cmd in lbls:
                if name not in existing:
                    grp = "test" if "Test" in name else ("build" if "Bud" in name or "Build" in name else "none")
                    data.setdefault("tasks", []).append(
                        {"label": name, "type": "shell", "command": cmd, "group": grp, "problemMatcher": []}
                    )
            backup_and_write(tp, json.dumps(data, indent=2, ensure_ascii=False) + "\n",
                             project_dir, backup_stamp, lang, non_interactive,
                             manual_steps, backups_made, created_files)
    if "zed" in selected:
        zp = project_dir / ".zed" / "tasks.json"
        if zp.is_file():
            data = json.loads(zp.read_text(encoding="utf-8"))
            existing = {t.get("label") for t in data}
            for name, _, cmd in lbls:
                if name not in existing:
                    parts = cmd.split()
                    data.append({"label": name, "command": parts[0], "args": parts[1:],
                                 "use_new_terminal": False, "allow_concurrent_runs": False, "reveal": "always"})
            backup_and_write(zp, json.dumps(data, indent=2, ensure_ascii=False) + "\n",
                             project_dir, backup_stamp, lang, non_interactive,
                             manual_steps, backups_made, created_files)


def apply_profiles(
    selected: list[str], ide_dir: Path, project_dir: Path, backup_stamp: str,
    lang: str, non_interactive: bool, manual_steps: list[str],
    backups_made: list[str], created_files: list[str],
) -> None:
    proj_pas, proj_low, is_lib = detect_project_meta(project_dir)
    pdir = ide_dir / "profiles"

    if "jetbrains" in selected:
        jb_src = pdir / "jetbrains" / "runConfigurations"
        jb_dst = project_dir / ".idea" / "runConfigurations"
        for tpl in sorted(jb_src.glob("*.xml.tpl")):
            if is_lib and tpl.name == "Run.xml.tpl":
                continue
            txt = render_tpl(tpl.read_text(encoding="utf-8"), proj_pas, proj_low)
            backup_and_write(
                jb_dst / tpl.name[:-4], txt, project_dir, backup_stamp, lang,
                non_interactive, manual_steps, backups_made, created_files,
            )

    if "vscode" in selected:
        v_src = pdir / "vscode"
        v_dst = project_dir / ".vscode"
        for tpl in sorted(v_src.glob("*.json.tpl")):
            raw = render_tpl(tpl.read_text(encoding="utf-8"), proj_pas, proj_low)
            out_p = v_dst / tpl.name[:-4]
            if tpl.name in ("settings.json.tpl", "extensions.json.tpl"):
                raw = merge_json_dict(out_p, raw)
            backup_and_write(
                out_p, raw, project_dir, backup_stamp, lang,
                non_interactive, manual_steps, backups_made, created_files,
            )

    if "zed" in selected:
        z_src = pdir / "zed"
        z_dst = project_dir / ".zed"
        for tpl in sorted(z_src.glob("*.json.tpl")):
            raw = render_tpl(tpl.read_text(encoding="utf-8"), proj_pas, proj_low)
            out_p = z_dst / tpl.name[:-4]
            if tpl.name == "settings.json.tpl":
                raw = merge_json_dict(out_p, raw)
            backup_and_write(
                out_p, raw, project_dir, backup_stamp, lang,
                non_interactive, manual_steps, backups_made, created_files,
            )

    if is_lib:
        add_example_ide_tasks(selected, project_dir, backup_stamp, lang,
                              non_interactive, manual_steps, backups_made, created_files)

    if "gnat-studio" in selected:
        gprs = sorted(p for p in project_dir.glob("*.gpr") if p.name != "gnatcov_rts.gpr")
        snip = pdir / "gnat-studio" / "ide-gpr.txt"
        if gprs and snip.is_file():
            gtxt = gprs[0].read_text(encoding="utf-8", errors="replace")
            if re.search(r"(?im)^\s*package\s+Ide\b", gtxt):
                print(f"      • {gprs[0].name} (package Ide)        {c('90', '[OK]')}")
            else:
                manual_steps.append(
                    f"GNAT Studio: dodaj sekcję package Ide z {snip} do {gprs[0].name}"
                    if lang == "pl" else
                    f"GNAT Studio: add the package Ide section from {snip} to {gprs[0].name}"
                )


    if "helix" in selected:
        tpl = pdir / "helix" / "languages.toml.tpl"
        if tpl.is_file():
            backup_and_write(
                project_dir / ".helix" / "languages.toml",
                render_tpl(tpl.read_text(encoding="utf-8"), proj_pas, proj_low),
                project_dir, backup_stamp, lang, non_interactive, manual_steps, backups_made, created_files,
            )

    if "kate" in selected:
        tpl = pdir / "kate" / ".kateproject.tpl"
        if tpl.is_file():
            backup_and_write(
                project_dir / ".kateproject",
                render_tpl(tpl.read_text(encoding="utf-8"), proj_pas, proj_low),
                project_dir, backup_stamp, lang, non_interactive, manual_steps, backups_made, created_files,
            )
            manual_steps.append(
                f"Kate LSP: ustaw serwer Ada na ada_language_server (projectFile: {proj_low}.gpr)"
                if lang == "pl" else
                f"Kate LSP: configure Ada server as ada_language_server (projectFile: {proj_low}.gpr)"
            )

    if "sublime" in selected:
        tpl = pdir / "sublime" / "project.sublime-project.tpl"
        if tpl.is_file():
            backup_and_write(
                project_dir / f"{proj_low}.sublime-project",
                render_tpl(tpl.read_text(encoding="utf-8"), proj_pas, proj_low),
                project_dir, backup_stamp, lang, non_interactive, manual_steps, backups_made, created_files,
            )
            manual_steps.append(
                "Sublime Text: zainstaluj pakiet 'LSP' przez Package Control dla obsługi ada_language_server"
                if lang == "pl" else
                "Sublime Text: install 'LSP' via Package Control to enable ada_language_server"
            )

    if "neovim" in selected:
        tpl = pdir / "neovim" / ".nvim.lua.tpl"
        if tpl.is_file():
            backup_and_write(
                project_dir / ".nvim.lua",
                render_tpl(tpl.read_text(encoding="utf-8"), proj_pas, proj_low),
                project_dir, backup_stamp, lang, non_interactive, manual_steps, backups_made, created_files,
            )
            manual_steps.append(
                "Neovim/Vim: włącz 'exrc' dla .nvim.lua (lub użyj vim-lsp z ada_language_server)"
                if lang == "pl" else
                "Neovim/Vim: enable 'exrc' for .nvim.lua (or configure vim-lsp with ada_language_server)"
            )

    if "emacs" in selected:
        tpl = pdir / "emacs" / ".dir-locals.el.tpl"
        if tpl.is_file():
            backup_and_write(
                project_dir / ".dir-locals.el",
                render_tpl(tpl.read_text(encoding="utf-8"), proj_pas, proj_low),
                project_dir, backup_stamp, lang, non_interactive, manual_steps, backups_made, created_files,
            )
            manual_steps.append(
                "Emacs: zainstaluj ada-mode/ada-ts-mode i uruchom M-x eglot z ada_language_server"
                if lang == "pl" else
                "Emacs: install ada-mode/ada-ts-mode and run M-x eglot with ada_language_server"
            )

    if "pulsar" in selected:
        tpl = pdir / "pulsar" / "ada-lsp.json.tpl"
        if tpl.is_file():
            backup_and_write(
                project_dir / ".pulsar" / "ada-lsp.json",
                render_tpl(tpl.read_text(encoding="utf-8"), proj_pas, proj_low),
                project_dir, backup_stamp, lang, non_interactive, manual_steps, backups_made, created_files,
            )
            manual_steps.append(
                "Pulsar: zainstaluj pakiet editorconfig oraz wtyczkę LSP/ide-ada (wzór: .pulsar/ada-lsp.json)"
                if lang == "pl" else
                "Pulsar: install editorconfig and an LSP/ide-ada package (see .pulsar/ada-lsp.json)"
            )

def save_ide_pref(selected: list[str]) -> None:
    cfg = Path.home() / ".amu" / "ide-config.toml"
    cfg.parent.mkdir(parents=True, exist_ok=True)
    cfg.write_text('profiles = "' + ",".join(selected) + '"\n', encoding="utf-8")


def load_ide_pref() -> list[str]:
    cfg = Path.home() / ".amu" / "ide-config.toml"
    if not cfg.is_file():
        return []
    for line in cfg.read_text(encoding="utf-8", errors="replace").splitlines():
        if line.startswith("profiles"):
            val = line.split("=", 1)[1].strip().strip('"')
            return [x for x in val.split(",") if x in VALID_PROFILES]
    return []


def prompt_ides(lang: str, prefill: list[str], mode: str = "install") -> list[str]:
    def_str = ",".join(str(VALID_PROFILES.index(x) + 1) for x in prefill) if prefill else "0"
    print(f"\n{c('36;1', '======================================================================')}")
    if lang == "pl":
        print(c("36;1", "  WYBÓR DOCELOWYCH ŚRODOWISK IDE ") + c("90", "(wybór wielokrotny, np. 1,2,3)"))
        print(c("36;1", "======================================================================"))
        print(f"  {c('32;1', '[1]')} JetBrains IDE " + c("90", "(IntelliJ IDEA, CLion, PyCharm, RustRover, DataGrip, ...)"))
        print(f"  {c('32;1', '[2]')} VS Code i klony " + c("90", "(VS Code, Cursor, Antigravity, Windsurf, VSCodium)"))
        print(f"  {c('32;1', '[3]')} Zed")
        print(f"  {c('32;1', '[4]')} GNAT Studio " + c("90", "(sekcja package Ide w *.gpr)"))
        print(f"  {c('32;1', '[5]')} Helix " + c("90", "(.helix/languages.toml + ada_language_server)"))
        print(f"  {c('32;1', '[6]')} Kate " + c("90", "(.kateproject + wskazówka LSP)"))
        print(f"  {c('32;1', '[7]')} Sublime Text " + c("90", "(*.sublime-project + LSP)"))
        print(f"  {c('32;1', '[8]')} Vim / Neovim " + c("90", "(.nvim.lua + opcjonalne ada_ls)"))
        print(f"  {c('32;1', '[9]')} Emacs " + c("90", "(.dir-locals.el + eglot)"))
        print(f"  {c('32;1', '[10]')} Pulsar " + c("90", "(.pulsar/ada-lsp.json + .editorconfig)"))
        print()
        print(f"  {c('36;1', '[a]')} Wszystkie powyższe")
        print()
        print(f"  {c('33', '[0]')} Tylko pliki uniwersalne")
        print("      " + c("90", "(.editorconfig, .gitignore, .cz.toml — bez folderów .idea, .vscode, .zed)"))
        q_lbl = "Przerwij instalację AMU Engine" if mode == "install" else "Anuluj / Wyjdź"
        print(f"  {c('31', '[q]')} {q_lbl}")
        q = f"Twój wybór [{def_str}]: "
    else:
        print(c("36;1", "  SELECT TARGET IDEs ") + c("90", "(multi-select supported, e.g. 1,2,3)"))
        print(c("36;1", "======================================================================"))
        print(f"  {c('32;1', '[1]')} JetBrains IDE " + c("90", "(IntelliJ IDEA, CLion, PyCharm, RustRover, DataGrip, ...)"))
        print(f"  {c('32;1', '[2]')} VS Code & forks " + c("90", "(VS Code, Cursor, Antigravity, Windsurf, VSCodium)"))
        print(f"  {c('32;1', '[3]')} Zed")
        print(f"  {c('32;1', '[4]')} GNAT Studio " + c("90", "(package Ide section in *.gpr)"))
        print(f"  {c('32;1', '[5]')} Helix " + c("90", "(.helix/languages.toml + ada_language_server)"))
        print(f"  {c('32;1', '[6]')} Kate " + c("90", "(.kateproject + LSP hint)"))
        print(f"  {c('32;1', '[7]')} Sublime Text " + c("90", "(*.sublime-project + LSP)"))
        print(f"  {c('32;1', '[8]')} Vim / Neovim " + c("90", "(.nvim.lua + optional ada_ls)"))
        print(f"  {c('32;1', '[9]')} Emacs " + c("90", "(.dir-locals.el + eglot)"))
        print(f"  {c('32;1', '[10]')} Pulsar " + c("90", "(.pulsar/ada-lsp.json + .editorconfig)"))
        print()
        print(f"  {c('36;1', '[a]')} All of the above")
        print()
        print(f"  {c('33', '[0]')} Universal files only")
        print("      " + c("90", "(.editorconfig, .gitignore, .cz.toml — no .idea, .vscode, .zed folders)"))
        q_lbl = "Abort AMU Engine installation" if mode == "install" else "Cancel / Exit"
        print(f"  {c('31', '[q]')} {q_lbl}")
        q = f"Your choice [{def_str}]: "

    while True:
        try:
            raw = input(c("35;1", q.split("[")[0]) + c("32;1", "[" + q.split("[")[1])).strip().lower() or def_str
        except EOFError:
            if sys.stdin.isatty():
                print("\n" + c("33", "Przerwano / Aborted (Ctrl+D)."))
                raise SystemExit(130)
            raw = def_str
        if raw in ("q", "quit", "exit", "abort", "przerwij"):
            msg = ("Instalacja przerwana przez użytkownika." if mode == "install" else "Anulowano bez zmian.") if lang == "pl" else ("Installation aborted by user." if mode == "install" else "Canceled with no changes.")
            print("\n" + c("33", msg))
            raise SystemExit(130)
        if raw in ("0", "none"):
            return []
        if raw in ("a", "all"):
            return list(VALID_PROFILES)
        chosen: list[str] = []
        bad: list[str] = []
        tok_map = {"1": "jetbrains", "jetbrains": "jetbrains", "2": "vscode", "vscode": "vscode",
                   "3": "zed", "zed": "zed", "4": "gnat-studio", "gnat-studio": "gnat-studio",
                   "gnatstudio": "gnat-studio", "5": "helix", "helix": "helix", "hx": "helix",
                   "6": "kate", "kate": "kate", "7": "sublime", "sublime": "sublime",
                   "sublime-text": "sublime", "subl": "sublime", "8": "neovim", "neovim": "neovim",
                   "nvim": "neovim", "vim": "neovim", "9": "emacs", "emacs": "emacs",
                   "10": "pulsar", "pulsar": "pulsar"}
        for tok in [t for t in re.split(r"[,\s]+", raw) if t]:
            if tok in tok_map:
                chosen.append(tok_map[tok])
            else:
                bad.append(tok)
        if chosen and not bad:
            return list(dict.fromkeys(chosen))
        err_m = f"Nieprawidłowy wybór: {', '.join(bad) or raw}" if lang == "pl" else f"Invalid choice: {', '.join(bad) or raw}"
        print("  " + c("33", err_m))


def write_post_install(
    project_dir: Path, lang: str, mode: str, selected: list[str],
    tools: dict[str, str], detected_ides: list[str], created_files: list[str],
    backups_made: list[str], manual_steps: list[str],
) -> Path:
    rep = project_dir / "dump-txt" / "reports" / "post-install.txt"
    rep.parent.mkdir(parents=True, exist_ok=True)
    now = datetime.datetime.now().strftime("%Y-%m-%d %H:%M:%S")

    if not tools.get("alr"):
        manual_steps.append("Alire: brew install alire (macOS) / https://alire.ada.dev/")
    if not tools.get("als"):
        manual_steps.append(
            "ada_language_server (LSP): zainstaluj z rozszerzeniem AdaCore.ada / Zed lub przez Alire"
            if lang == "pl" else
            "ada_language_server (LSP): install via AdaCore.ada / Zed extension or Alire"
        )
    if platform.system() == "Darwin":
        manual_steps.append(
            "macOS GUI PATH: jeśli IDE uruchamiane z Docka nie widzi alr/gnat, dodaj ~/.alire/bin do launchctl/PATH"
            if lang == "pl" else
            "macOS GUI PATH: if Dock-launched IDEs cannot find alr/gnat, ensure ~/.alire/bin is in PATH"
        )

    lines = [
        "======================================================================",
        f"  AMU POST-INSTALL REPORT ({lang.upper()}) — {now}",
        "======================================================================",
        f"Project dir    : {project_dir}",
        f"Mode           : {mode}",
        f"OS / Arch      : {platform.system()} {platform.release()} ({platform.machine()})",
        f"Selected IDEs  : {', '.join(selected) if selected else 'universal-only'}",
        f"Detected IDEs  : {', '.join(detected_ides) if detected_ides else '-'}",
        "",
        "--- NARZĘDZIA ADA I SYSTEM ---" if lang == "pl" else "--- ADA & SYSTEM TOOLS ---",
    ]
    miss_lbl = "BRAK" if lang == "pl" else "MISSING"
    for k, v in tools.items():
        lines.append(f"  {k:<12}: {v or miss_lbl}")
    lines.extend(["", "--- UTWORZONE / ZAKTUALIZOWANE PLIKI ---" if lang == "pl" else "--- CREATED / UPDATED FILES ---"])
    none_lbl = "  (brak)" if lang == "pl" else "  (none)"
    lines.extend(f"  [OK] {x}" for x in created_files) if created_files else lines.append(none_lbl)
    if backups_made:
        lines.extend(["", "--- KOPIE ZAPASOWE W dump-txt/backup/ ---" if lang == "pl" else "--- BACKUPS IN dump-txt/backup/ ---"])
        lines.extend(f"  [BAK] {x}" for x in backups_made)
    lines.extend(["", "--- CHECKLISTA KROKÓW RĘCZNYCH [ ] ---" if lang == "pl" else "--- MANUAL CHECKLIST [ ] ---"])
    done_lbl = "  (wszystko gotowe)" if lang == "pl" else "  (all set)"
    lines.extend(f"  [ ] {x}" for x in manual_steps) if manual_steps else lines.append(done_lbl)
    lines.append("======================================================================")
    rep.write_text("\n".join(lines) + "\n", encoding="utf-8")
    return rep


def find_ide_dir(project_dir: Path, lang: str) -> Path | None:
    for cand in (
        project_dir / "amu" / "ide",
        project_dir / "amu-engine" / lang / "ide",
        Path.home() / ".amu" / "amu-engine" / lang / "ide",
    ):
        if cand.is_dir():
            return cand
    return None


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--project-dir", default=".")
    parser.add_argument("--lang", default=DEFAULT_LANG, choices=["pl", "en"])
    parser.add_argument("--mode", default="project-setup", choices=["install", "project-setup"])
    parser.add_argument("--ide", default=os.environ.get("AMU_IDE", ""))
    parser.add_argument("--non-interactive", action="store_true")
    parser.add_argument("--yes", action="store_true")
    parser.add_argument("--skip-plugins", action="store_true")
    parser.add_argument("--quiet-report", action="store_true")
    args = parser.parse_args()

    project_dir = Path(args.project_dir).resolve()
    non_int = args.non_interactive or (not sys.stdin.isatty())
    prefill = load_ide_pref()

    if args.ide:
        raw = args.ide.strip().lower()
        if raw in ("0", "none", "universal"):
            selected: list[str] = []
        elif raw == "all":
            selected = list(VALID_PROFILES)
        else:
            selected = [x for x in re.split(r"[,\s]+", raw) if x in VALID_PROFILES]
    elif non_int:
        selected = prefill
    else:
        selected = prompt_ides(args.lang, prefill, args.mode)

    if os.environ.get("AMU_NO_SAVE_PREF") != "1":
        save_ide_pref(selected)
    stamp = datetime.datetime.now().strftime("%Y%m%d-%H%M%S")
    detected_ides, created_files, backups_made, manual_steps = [], [], [], []
    tools = detect_ada_tools()

    if args.mode == "project-setup":
        ide_dir = find_ide_dir(project_dir, args.lang)
        if ide_dir is None:
            print(c("31", "BŁĄD / ERROR: Brak katalogu ide/ w amu/ lub ~/.amu/amu-engine/."))
            return 1
        if selected:
            apply_profiles(
                selected, ide_dir, project_dir, stamp, args.lang,
                non_int, manual_steps, backups_made, created_files,
            )

    if "jetbrains" in selected:
        check_jetbrains(detected_ides)
    check_extra_editors(selected, detected_ides)
    if not args.skip_plugins and os.environ.get("AMU_IDE_SKIP_PLUGINS") != "1":
        if "vscode" in selected:
            check_vscode_plugins(args.lang, non_int, args.yes, detected_ides, manual_steps)
        if "zed" in selected:
            check_zed_plugin(
                project_dir, stamp, args.lang, non_int, args.yes,
                detected_ides, manual_steps, backups_made, created_files,
            )

    rep = write_post_install(
        project_dir, args.lang, args.mode, selected, tools,
        detected_ides, created_files, backups_made, manual_steps,
    )
    if not args.quiet_report:
        print(f"  {c('32', '==> post-install.txt:')} {rep.relative_to(project_dir)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
