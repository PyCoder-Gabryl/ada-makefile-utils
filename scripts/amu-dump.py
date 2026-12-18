#!/usr/bin/env python3
#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Silnik zrzutów kodu i drzewa dla repozytorium AMU Builder.
#                    Zostawia jeden wzorzec nagłówka, czyści powtórzenia oraz
#                    wspiera tryb COMPACT=1 redukujący szum i tokeny dla AI.
#  -----------------------------------------------------------------------------
#  PATH:             scripts/amu-dump.py
#  CREATED:          2026-12-18
#  =============================================================================

import argparse
import os
import re
from pathlib import Path

SKIP_DIRS = {
    ".git", ".idea", ".vscode", ".zed", "__pycache__",
    "dump", "dump-txt", "logs", "tmp", "dist",
    "obj", "bin", "lib", "alire", "gnatcov_rts",
}
SKIP_FILES = {".DS_Store", ".Thumbs.db", "Thumbs.db"}
NON_CODE_PL = {"LICENSE", "LICENSE_PL.md", "NOTICE"}

HEADER_SAMPLE = """=== WZORCE NAGŁÓWKÓW PLIKÓW AMU (RAMKA 80 ZNAKÓW — NIE POWTARZANE PONIŻEJ) ===
#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Opis modułu (skrypty Python/Bash/Makefile/YAML/TOML).
#  -----------------------------------------------------------------------------
#  PATH:             sciezka/do/pliku
#  CREATED:          YYYY-MM-DD
#  =============================================================================

--  ============================================================================
--  PROJECT:          @PROJECT@
--  AUTHOR:           @AUTHOR@
--  EMAIL:            @EMAIL@
--  GITHUB:           @GITHUB@
--  LICENSE:          Apache License 2.0
--  ----------------------------------------------------------------------------
--  DESCRIPTION:      Opis pakietu Ada / GPR / ADC.
--  ----------------------------------------------------------------------------
--  PATH:             src/sciezka.ad[sb]
--  CREATED:          @DATE@
--  ============================================================================
"""


def collect_files(root: Path, mode: str) -> list[Path]:
    all_files: list[Path] = []
    for p in sorted(root.rglob("*")):
        if any(part in SKIP_DIRS for part in p.parts):
            continue
        if not p.is_file() or p.name in SKIP_FILES or p.name.endswith(".pyc"):
            continue
        all_files.append(p)

    if mode == "builder":
        return all_files

    selected: list[Path] = []
    for p in all_files:
        rel = p.relative_to(root)
        top = rel.parts[0]
        if mode == "builder-installer":
            if top in ("scripts", "amu-builder") or (
                len(rel.parts) == 1
                and p.name in ("Makefile", ".amu-repo", ".cz.toml", ".gitignore", ".editorconfig", "VERSION")
            ):
                selected.append(p)
        elif mode == "engine-pl":
            if top == "pl" or rel.parts[:2] == ("amu-engine", "pl"):
                selected.append(p)
        elif mode == "engine-en":
            if top == "en" or rel.parts[:2] == ("amu-engine", "en"):
                selected.append(p)
        elif mode == "builder-pl":
            if top in ("en", "CHANGELOG") or rel.parts[:2] == ("amu-engine", "en"):
                continue
            if len(rel.parts) == 1 and p.name in NON_CODE_PL:
                continue
            if len(rel.parts) == 1 and p.name in ("README_EN.md", "ROADMAP_EN.md"):
                continue
            selected.append(p)
    return selected


def strip_file_header(text: str) -> str:
    lines = text.splitlines()
    if not lines:
        return ""
    shebang = ""
    idx = 0
    if lines[0].startswith("#!"):
        shebang = lines[0]
        idx = 1
        while idx < len(lines) and not lines[idx].strip():
            idx += 1

    # Ramka #  ==== ... #  ==== lub --  ==== ... --  ==== lub <!-- === ... -->
    if idx < len(lines) and (
        re.match(r"^#\s*={10,}", lines[idx]) or re.match(r"^--\s*={10,}", lines[idx])
    ):
        pat = r"^#\s*={10,}" if lines[idx].startswith("#") else r"^--\s*={10,}"
        eq_c = 0
        j = idx
        while j < len(lines):
            if re.match(pat, lines[j]):
                eq_c += 1
                if eq_c == 2:
                    j += 1
                    break
            j += 1
        idx = j
    elif idx < len(lines) and lines[idx].strip() == "<!--":
        j = idx + 1
        while j < len(lines):
            if lines[j].strip() == "-->":
                j += 1
                break
            j += 1
        idx = j

    while idx < len(lines) and not lines[idx].strip():
        idx += 1
    body = "\n".join(lines[idx:])
    return (shebang + "\n" + body) if shebang else body


def compact_body(text: str, ext: str) -> str:
    if ext in (".md", ".txt", ""):
        lines = [l for l in text.splitlines() if l.strip()]
        return "\n".join(lines)
    out = []
    for l in text.splitlines():
        s = l.strip()
        if not s:
            continue
        if s.startswith("#!") or s.startswith("## "):
            out.append(l)
            continue
        if ext in (".mk", ".sh", ".py", ".githook", ".toml", ".yml", ".yaml") and s.startswith("#"):
            continue
        if ext in (".ads", ".adb", ".gpr", ".adc", ".tpl") and (s.startswith("--") or s.startswith("#")):
            continue
        out.append(l)
    return "\n".join(out)


def print_stats(out_file: Path, file_count: int) -> None:
    raw = out_file.read_text(encoding="utf-8", errors="replace")
    lines = len(raw.splitlines())
    kb = out_file.stat().st_size / 1024
    tokens = max(1, len(raw) // 4)
    print(f"  \033[32;1mPlik docelowy :\033[0m {out_file.relative_to(Path.cwd())}")
    print(
        f"  \033[90mPliki: {file_count} | Linie: {lines} | "
        f"Rozmiar: {kb:.1f} KB | Szacowane tokeny AI: ~{tokens}\033[0m\n"
    )


def build_tree(root: Path, files: list[Path]) -> str:
    grouped: dict[str, list[Path]] = {}
    for f in files:
        rel = f.relative_to(root)
        key = rel.parts[0] if len(rel.parts) > 1 else "(root)"
        grouped.setdefault(key, []).append(f)

    out = ["=== STATYSTYKA DRZEWA AMU BUILDER ===", ""]
    tot_l = tot_b = 0
    for k in sorted(grouped.keys()):
        grp = grouped[k]
        gl = sum(len(x.read_text(encoding="utf-8", errors="replace").splitlines()) for x in grp)
        gb = sum(x.stat().st_size for x in grp)
        tot_l += gl
        tot_b += gb
        out.append(f"  {k:<18} : {len(grp):>3} plików | {gl:>6} linii | {gb / 1024:>6.1f} KB")
    out.append("  " + "-" * 56)
    out.append(f"  {'RAZEM':<18} : {len(files):>3} plików | {tot_l:>6} linii | {tot_b / 1024:>6.1f} KB")
    out.append("\n=== TREE ===")
    out.extend(str(f.relative_to(root)) for f in files)
    return "\n".join(out) + "\n"


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "--mode",
        required=True,
        choices=[
            "builder",
            "builder-installer",
            "engine-pl",
            "engine-en",
            "builder-pl",
            "builder-tree",
        ],
    )
    parser.add_argument("--compact", action="store_true")
    parser.add_argument("--full-headers", action="store_true")
    args = parser.parse_args()

    root = Path.cwd()
    dump_dir = root / "dump"
    dump_dir.mkdir(parents=True, exist_ok=True)

    names = {
        "builder": "dump-builder.txt",
        "builder-installer": "dump-builder-installer.txt",
        "engine-pl": "dump-engine-pl.txt",
        "engine-en": "dump-engine-en.txt",
        "builder-pl": "dump-builder-pl.txt",
        "builder-tree": "dump-builder-tree.txt",
    }
    out_file = dump_dir / names[args.mode]
    if out_file.exists():
        out_file.unlink()

    if args.mode == "builder-tree":
        files = collect_files(root, "builder")
        out_file.write_text(build_tree(root, files), encoding="utf-8")
        print_stats(out_file, len(files))
        return 0

    files = collect_files(root, args.mode)
    chunks: list[str] = []
    if not args.full_headers:
        chunks.append(HEADER_SAMPLE)
    chunks.append("=== TREE ===")
    chunks.extend(str(f.relative_to(root)) for f in files)
    chunks.append(f"\nTOTAL FILES: {len(files)}\n")

    for f in files:
        rel = f.relative_to(root)
        content = f.read_text(encoding="utf-8", errors="replace")
        if not args.full_headers:
            content = strip_file_header(content)
        if args.compact:
            ext = f.suffix if not f.name.endswith(".tpl") else Path(f.stem).suffix
            content = compact_body(content, ext)
        chunks.append(f"\n===== {rel} =====")
        chunks.append(content.rstrip())

    out_file.write_text("\n".join(chunks) + "\n", encoding="utf-8")
    print_stats(out_file, len(files))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
