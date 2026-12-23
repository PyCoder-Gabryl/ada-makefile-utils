#!/usr/bin/env python3
#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Rejestr proponowanych bibliotek zewnetrznych dla vendor/ i Alire.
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
        "gpr_name": "ncursesada",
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
        "note": "Duzy mirror C (Blady-Com/ncurses) — domyslnie indeks Alire, vendor opcjonalnie.",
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
        "note": "Brak detekcji TTY; swietnie laczy sie z Termicap.",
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
        "desc": "Detekcja mozliwosci terminala (TTY, kolory, rozmiar, Unicode, SIGWINCH)",
        "note": "Zalezy od sparklib (wymaga GNAT >= 16); nie zawiera warstwy renderowania.",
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
