#!/usr/bin/env python3
#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Wykrywanie narzedzi systemowych i wersji GNAT/Alire przed pobraniem biblioteki.
#  -----------------------------------------------------------------------------
#  PATH:             amu-engine/pl/engine/scripts/amu-vendor-preflight.py
#  CREATED:          2026-12-23
#  =============================================================================

"""Kontrola wstepna narzedzi systemowych i toolchaina Ada dla bibliotek vendor/."""

from __future__ import annotations

import json
import os
import platform
import re
import shutil
import subprocess
from pathlib import Path


def parse_ver(text: str) -> tuple[int, int, int] | None:
    m = re.search(r"(\d+)(?:\.(\d+))?(?:\.(\d+))?", text)
    if not m:
        return None
    return (int(m.group(1)), int(m.group(2) or 0), int(m.group(3) or 0))


def ver_str(ver: tuple[int, int, int] | None) -> str:
    if ver is None:
        return ""
    return f"{ver[0]}.{ver[1]}.{ver[2]}"


def ver_ge(have: tuple[int, int, int] | None, need_raw: str) -> bool:
    need = parse_ver(need_raw)
    if have is None or need is None:
        return False
    return have >= need


def _run_first_line(cmd: list[str], timeout: float = 5.0) -> str:
    try:
        r = subprocess.run(cmd, capture_output=True, text=True, timeout=timeout)
        out = (r.stdout or r.stderr or "").strip()
        return out.splitlines()[0].strip() if out else ""
    except Exception:
        return ""


def _find_alr_release_bin(name: str) -> str:
    direct = shutil.which(name)
    if direct:
        return direct
    rel_dir = Path.home() / ".local" / "share" / "alire" / "releases"
    if rel_dir.is_dir():
        for hit in rel_dir.rglob(name):
            if hit.is_file() and os.access(hit, os.X_OK):
                return str(hit)
    return ""


def detect_os() -> str:
    sys_name = platform.system().lower()
    if sys_name == "darwin":
        return "macos"
    if sys_name == "linux":
        return "linux"
    if sys_name == "windows":
        return "windows"
    return "other"


def detect_environment() -> dict:
    info: dict = {
        "os": detect_os(),
        "arch": platform.machine(),
        "git": shutil.which("git") or "",
        "curl": shutil.which("curl") or "",
        "m4": shutil.which("m4") or "",
        "cc": shutil.which("cc") or shutil.which("gcc") or shutil.which("clang") or "",
        "pkg-config": shutil.which("pkg-config") or "",
        "alr": shutil.which("alr") or "",
        "alr_ver": None,
        "gnat": shutil.which("gnat") or "",
        "gnat_ver": None,
        "gprbuild": shutil.which("gprbuild") or "",
        "gnatprove": _find_alr_release_bin("gnatprove"),
    }
    if info["alr"]:
        info["alr_ver"] = parse_ver(_run_first_line([info["alr"], "--version"]))
        tc_out = ""
        try:
            r = subprocess.run([info["alr"], "toolchain"], capture_output=True, text=True, timeout=6.0)
            tc_out = r.stdout or ""
        except Exception:
            tc_out = ""
        if not info["gprbuild"] and "gprbuild" in tc_out:
            info["gprbuild"] = "alr-toolchain"
        if not info["gnat"] and "gnat_native" in tc_out:
            info["gnat"] = "alr-toolchain"
            m = re.search(r"gnat_native\s+(\d+\.\d+(?:\.\d+)?)", tc_out)
            if m:
                info["gnat_ver"] = parse_ver(m.group(1))
    if info["gnat"] and info["gnat"] != "alr-toolchain" and info["gnat_ver"] is None:
        info["gnat_ver"] = parse_ver(_run_first_line([info["gnat"], "--version"]))
    return info


def _install_hint(tool: str, os_name: str) -> str:
    hints = {
        "git": {"macos": "xcode-select --install", "linux": "apt/dnf install git"},
        "curl": {"macos": "brew install curl", "linux": "apt/dnf install curl"},
        "m4": {"macos": "brew install m4", "linux": "apt/dnf install m4"},
        "cc": {"macos": "xcode-select --install", "linux": "apt/dnf install build-essential"},
        "alr": {"macos": "brew install alire", "linux": "https://alire.ada.dev/"},
        "gnat": {"macos": "alr toolchain --select", "linux": "alr toolchain --select"},
        "gprbuild": {"macos": "alr toolchain --select", "linux": "alr toolchain --select"},
        "pkg-config": {"macos": "brew install pkg-config", "linux": "apt/dnf install pkg-config"},
        "pkg:sdl2": {"macos": "brew install sdl2", "linux": "apt install libsdl2-dev"},
        "pkg:sfml-graphics": {"macos": "brew install sfml csfml", "linux": "apt install libcsfml-dev"},
        "pkg:gtk+-3.0": {"macos": "brew install gtk+3", "linux": "apt install libgtk-3-dev"},
    }
    by_os = hints.get(tool, {})
    return by_os.get(os_name, by_os.get("linux", "https://alire.ada.dev/"))


def check_requirements(
    requires: list[str],
    platforms: list[str],
    info: dict | None = None,
) -> tuple[list[str], list[str]]:
    env = info if info is not None else detect_environment()
    errors: list[str] = []
    warnings: list[str] = []
    os_name = env["os"]

    if platforms and os_name not in platforms:
        warnings.append(
            f"Biblioteka nie deklaruje pelnego wsparcia dla OS: {os_name} ({', '.join(platforms)})"
        )

    for req in requires:
        parts = req.split(">=")
        tool = parts[0].strip().lower()
        min_ver = parts[1].strip() if len(parts) > 1 else ""
        if tool.startswith("pkg:"):
            pkg_name = tool.split(":", 1)[1]
            pc = env.get("pkg-config", "")
            if not pc:
                warnings.append(f"Brak pkg-config do sprawdzenia '{pkg_name}' ({_install_hint('pkg-config', os_name)})")
                continue
            r = subprocess.run([pc, "--exists", pkg_name], capture_output=True, check=False)
            if r.returncode != 0:
                warnings.append(f"Brak biblioteki systemowej '{pkg_name}' ({_install_hint(tool, os_name)})")
            continue
        present = bool(env.get(tool, ""))
        if not present:
            hint = _install_hint(tool, os_name)
            msg = f"Brak narzedzia '{tool}' ({hint})"
            if tool in ("git", "alr"):
                errors.append(msg)
            else:
                warnings.append(msg)
            continue
        if min_ver:
            have_ver = env.get(f"{tool}_ver")
            if have_ver is None:
                warnings.append(f"Nie udalo sie odczytac wersji '{tool}' (>= {min_ver})")
            elif not ver_ge(have_ver, min_ver):
                warnings.append(
                    f"Wykryta wersja jest nizsza niz zalecana dla '{tool}': {ver_str(have_ver)} < {min_ver}"
                )
    return errors, warnings


def format_env_line(info: dict) -> str:
    gnat_lbl = ver_str(info["gnat_ver"]) or ("alr" if info["gnat"] else "brak")
    alr_lbl = ver_str(info["alr_ver"]) or ("ok" if info["alr"] else "brak")
    gpr_lbl = "ok" if info["gprbuild"] else "brak"
    m4_lbl = "ok" if info["m4"] else "brak"
    cc_lbl = "ok" if info["cc"] else "brak"
    return (
        f"OS={info['os']} ({info['arch']}) | alr={alr_lbl} | gnat={gnat_lbl} "
        f"| gprbuild={gpr_lbl} | m4={m4_lbl} | cc={cc_lbl}"
    )


def main() -> int:
    info = detect_environment()
    print(format_env_line(info))
    if os.environ.get("AMU_PREFLIGHT_JSON") == "1":
        print(json.dumps(info, indent=2, default=str))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
