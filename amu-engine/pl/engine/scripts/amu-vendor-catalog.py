#!/usr/bin/env python3
#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Rejestr proponowanych bibliotek zewnętrznych dla vendor/ i Alire.
#  -----------------------------------------------------------------------------
#  PATH:             amu-engine/pl/engine/scripts/amu-vendor-catalog.py
#  CREATED:          2026-12-23
#  =============================================================================

"""Rejestr proponowanych bibliotek Ada dla profili CLI/TUI oraz podsystemu vendor/."""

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
        "desc": "Czysta Ada 2022, architektura Elm (okna, komponenty, mysz, klawiatura)",
        "note": "Backend POSIX wspiera macOS i Linux; zalecane do gier i aplikacji TUI.",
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
        "desc": "Klasyczny binding Ada do biblioteki ncurses/terminfo",
        "note": "Duży mirror C (Blady-Com/ncurses) — domyślnie indeks Alire, vendor opcjonalnie.",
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
        "desc": "Lekki pakiet czystych sekwencji ANSI (kolory, kursor, ekran)",
        "note": "Brak detekcji TTY; świetnie łączy się z Termicap.",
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
        "desc": "Wysokopoziomowe GUI w czystej Adzie (oparte na wewnętrznej Gnodze)",
        "note": "Brak zależności systemowych C; otwiera okno w przeglądarce.",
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
        "desc": "The GNU Omnificent GUI for Ada (aplikacje okienkowe i webowe)",
        "note": "Używa lib_gnoga.gpr; domyślnie indeks Alire (duże repozytorium).",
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
        "linker_note": ['EDUKACJA (SDLAda na macOS/Linux): skrzynka sdlada z indeksu Alire nie przekazuje', 'automatycznie flag linkera dla biblioteki C SDL2. Na Apple Silicon (ARM64) Homebrew', 'instaluje libSDL2 w /opt/homebrew/lib, a macOS wymaga tez -lSDL2main oraz Cocoa.'],
        "addon_suggest": [],
        "addon_default_yes": False,
        "size_warning": False,
        "desc": "Binding Ada 2012/2022 do SDL 2.x (okna, 2D, audio, gry)",
        "note": "Wymaga systemowej biblioteki sdl2 (pkg-config).",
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
        "desc": "Binding Ada do SFML/CSFML (grafika 2D, multimedia, gry)",
        "note": "Wymaga systemowych bibliotek SFML/CSFML (pkg-config).",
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
        "desc": "Industrial Control Widgets Library (wykresy, wskaźniki, GtkAda)",
        "note": "Wymaga GtkAda / gtk+-3.0; domyślnie indeks Alire.",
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
        "desc": "Natywne GUI Win32 dla Windows",
        "note": "Wyłącznie dla systemu Windows (indeks Alire).",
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
        "desc": "Detekcja możliwości terminala (TTY, kolory, rozmiar, Unicode, SIGWINCH)",
        "note": "Zawiera wbudowany parser binarny Terminfo; zależy od sparklib (GNAT >= 16).",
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
