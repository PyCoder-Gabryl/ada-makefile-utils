#!/usr/bin/env python3
#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Registry of curated external libraries for vendor/ and Alire.
#  -----------------------------------------------------------------------------
#  PATH:             amu-engine/en/engine/scripts/amu-vendor-catalog.py
#  CREATED:          2026-12-23
#  =============================================================================

"""Registry of curated Ada libraries for CLI/TUI profiles and vendor/."""

from __future__ import annotations

VENDOR_DIR_NAME = "vendor"
LOCK_FILE_NAME = "vendor-lock.toml"

CATALOG: dict[str, dict] = {
    "flyology_tui": {
        "display_name": "Flyology TUI",
        "crate_name": "flyology_tui",
        "gpr_name": "flyology_tui",
        "repo_url": "https://github.com/flyology-ada/flyology-tui.git",
        "branch": "main",
        "license": "MIT OR Apache-2.0",
        "platforms": ["macos", "linux"],
        "default_mode": "vendor",
        "allow_vendor": True,
        "profiles": ["tui"],
        "category": "tui_engine",
        "requires": ["git", "alr>=2.1", "gnat>=13"],
        "addon_suggest": ["termicap"],
        "addon_default_yes": False,
        "size_warning": False,
        "desc": "Pure Ada 2022, Elm-like architecture (windows, widgets, mouse, keyboard)",
        "note": "POSIX backend supports macOS and Linux; recommended for TUI apps and games.",
    },
    "ncursesada": {
        "display_name": "Ncursesada",
        "crate_name": "ncursesada",
        "gpr_name": "lib_adacurses",
        "repo_url": "https://github.com/Blady-Com/ncurses.git",
        "branch": "master",
        "license": "X11 OR MIT",
        "platforms": ["macos", "linux"],
        "default_mode": "alire",
        "allow_vendor": True,
        "profiles": ["tui"],
        "category": "tui_engine",
        "requires": ["alr", "m4", "cc"],
        "addon_suggest": ["termicap"],
        "addon_default_yes": False,
        "size_warning": True,
        "desc": "Classic Ada binding to ncurses/terminfo",
        "note": "Large C mirror (Blady-Com/ncurses) — defaults to Alire index, vendor optional.",
    },
    "ansiada": {
        "display_name": "ANSI-Ada",
        "crate_name": "ansiada",
        "gpr_name": "ansiada",
        "repo_url": "https://github.com/mosteo/ansi-ada.git",
        "branch": "master",
        "license": "MIT",
        "platforms": ["macos", "linux", "windows"],
        "default_mode": "vendor",
        "allow_vendor": True,
        "profiles": ["cli", "tui"],
        "category": "tui_engine",
        "requires": ["git", "alr", "gnat"],
        "addon_suggest": ["termicap"],
        "addon_default_yes": True,
        "size_warning": False,
        "desc": "Lightweight pure ANSI escape sequence package (colors, cursor, screen)",
        "note": "No TTY detection; pairs nicely with Termicap.",
    },
    "ada_gui": {
        "display_name": "Ada_GUI",
        "crate_name": "ada_gui",
        "gpr_name": "ada_gui",
        "repo_url": "https://github.com/bracke/Ada_GUI.git",
        "branch": "main",
        "license": "BSD-3-Clause",
        "platforms": ["macos", "linux", "windows"],
        "default_mode": "alire",
        "allow_vendor": True,
        "profiles": ["gui"],
        "category": "gui_engine",
        "requires": ["alr", "gnat"],
        "addon_suggest": [],
        "addon_default_yes": False,
        "size_warning": False,
        "desc": "High-level Ada-oriented GUI (built on internal adapted Gnoga)",
        "note": "No external C system libs required; renders via local browser.",
    },
    "gnoga": {
        "display_name": "Gnoga",
        "crate_name": "gnoga",
        "gpr_name": "lib_gnoga",
        "repo_url": "https://github.com/Blady-Com/gnoga.git",
        "branch": "dev_2.2",
        "license": "GPL-3.0-only WITH GCC-exception-3.1",
        "platforms": ["macos", "linux", "windows"],
        "default_mode": "alire",
        "allow_vendor": True,
        "profiles": ["gui"],
        "category": "gui_engine",
        "requires": ["alr", "gnat"],
        "addon_suggest": [],
        "addon_default_yes": False,
        "size_warning": True,
        "desc": "The GNU Omnificent GUI for Ada (desktop & web UI)",
        "note": "Uses lib_gnoga.gpr; defaults to Alire index (large repository).",
    },
    "sdlada": {
        "display_name": "SDLAda",
        "crate_name": "sdlada",
        "gpr_name": "sdlada",
        "repo_url": "https://github.com/Lucretia/sdlada.git",
        "branch": "master",
        "license": "Zlib",
        "platforms": ["macos", "linux", "windows"],
        "default_mode": "alire",
        "allow_vendor": True,
        "profiles": ["gui"],
        "category": "gui_engine",
        "requires": ["alr", "gnat", "pkg:sdl2"],
        "linker_macos": ["-L/opt/homebrew/lib", "-L/usr/local/lib", "-lSDL2main", "-lSDL2", "-Wl,-framework,Cocoa"],
        "linker_other": ["-lSDL2"],
        "linker_note": ['EDUCATION (SDLAda on macOS/Linux): the Alire sdlada crate does not automatically', 'propagate C linker flags for SDL2. On Apple Silicon (ARM64) Homebrew installs', 'libSDL2 under /opt/homebrew/lib and macOS also requires -lSDL2main and Cocoa.'],
        "addon_suggest": [],
        "addon_default_yes": False,
        "size_warning": False,
        "desc": "Ada 2012/2022 bindings to SDL 2.x (windows, 2D, audio, games)",
        "note": "Requires system sdl2 library (pkg-config).",
    },
    "asfml": {
        "display_name": "ASFML",
        "crate_name": "asfml",
        "gpr_name": "asfml",
        "repo_url": "https://github.com/mgrojo/ASFML.git",
        "branch": "master",
        "license": "custom-zlib-acknowledgement",
        "platforms": ["macos", "linux", "windows"],
        "default_mode": "alire",
        "allow_vendor": True,
        "profiles": ["gui"],
        "category": "gui_engine",
        "requires": ["alr", "gnat", "pkg:sfml-graphics"],
        "addon_suggest": [],
        "addon_default_yes": False,
        "size_warning": False,
        "desc": "Ada binding to SFML/CSFML (2D graphics, multimedia, games)",
        "note": "Requires system SFML/CSFML libraries (pkg-config).",
    },
    "aicwl": {
        "display_name": "AICWL",
        "crate_name": "aicwl",
        "gpr_name": "aicwl",
        "repo_url": "https://github.com/HeisenbugLtd/aicwl.git",
        "branch": "master",
        "license": "GPL-2.0-or-later WITH GCC-exception-3.1",
        "platforms": ["macos", "linux", "windows"],
        "default_mode": "alire",
        "allow_vendor": True,
        "profiles": ["gui"],
        "category": "gui_engine",
        "requires": ["alr", "gnat", "pkg:gtk+-3.0"],
        "addon_suggest": [],
        "addon_default_yes": False,
        "size_warning": True,
        "desc": "Industrial Control Widgets Library (gauges, plotters, GtkAda)",
        "note": "Requires GtkAda / gtk+-3.0; defaults to Alire index.",
    },
    "gwindows": {
        "display_name": "GWindows",
        "crate_name": "gwindows",
        "gpr_name": "gwindows",
        "repo_url": "https://github.com/zertovitch/gwindows.git",
        "branch": "master",
        "license": "GPL-3.0-or-later WITH GCC-exception-3.1",
        "platforms": ["windows"],
        "default_mode": "alire",
        "allow_vendor": False,
        "profiles": ["gui"],
        "category": "gui_engine",
        "requires": ["alr", "gnat"],
        "addon_suggest": [],
        "addon_default_yes": False,
        "size_warning": False,
        "desc": "Native Win32 GUI framework for Windows",
        "note": "Windows-only framework (Alire index).",
    },
    "termicap": {
        "display_name": "Termicap",
        "crate_name": "termicap",
        "gpr_name": "termicap",
        "repo_url": "https://github.com/adarium-labs/termicap.git",
        "branch": "main",
        "license": "Apache-2.0 WITH LLVM-exception",
        "platforms": ["macos", "linux", "windows"],
        "default_mode": "vendor",
        "allow_vendor": True,
        "profiles": ["cli", "tui"],
        "category": "addon",
        "requires": ["git", "alr", "gnat>=16"],
        "addon_suggest": [],
        "addon_default_yes": False,
        "size_warning": False,
        "desc": "Terminal capability detection (TTY, colors, size, Unicode, SIGWINCH)",
        "note": "Includes built-in pure Terminfo binary parser; depends on sparklib (GNAT >= 16).",
    },
}

ALIASES: dict[str, str] = {
    "flyology": "flyology_tui",
    "flyology-tui": "flyology_tui",
    "flyology_tui": "flyology_tui",
    "ncurses": "ncursesada",
    "ncursesada": "ncursesada",
    "ansi": "ansiada",
    "ansi-ada": "ansiada",
    "ansiada": "ansiada",
    "termicap": "termicap",
    "ada_gui": "ada_gui",
    "ada-gui": "ada_gui",
    "gnoga": "gnoga",
    "sdlada": "sdlada",
    "sdl": "sdlada",
    "asfml": "asfml",
    "sfml": "asfml",
    "aicwl": "aicwl",
    "gwindows": "gwindows",
}


def resolve_key(raw: str) -> str:
    return ALIASES.get(raw.strip().lower(), raw.strip().lower())


def get_entry(raw: str) -> dict | None:
    key = resolve_key(raw)
    entry = CATALOG.get(key)
    return dict(entry) if entry is not None else None


def list_by_profile(profile: str) -> list[dict]:
    prof = profile.strip().lower()
    return [dict(v) for v in CATALOG.values() if prof in v["profiles"]]


def list_primary_engines(profile: str) -> list[dict]:
    return [e for e in list_by_profile(profile) if e["category"] == "tui_engine"]


def format_tags(platforms: list[str]) -> str:
    labels = {"macos": "macOS", "linux": "Linux", "windows": "Windows"}
    return "[" + " | ".join(labels.get(p, p) for p in platforms) + "]"
