#!/usr/bin/env python3
#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Podsystem zrzutów AMU Buildera do katalogu dump-txt/snapshots/
#                    oraz obsługa dump-diff i schowka systemowego (CLIP=1).
#  -----------------------------------------------------------------------------
#  PATH:             amu-builder/amu-dump.py
#  CREATED:          2026-12-18
#  =============================================================================
import argparse
import platform
import re
import shutil
import subprocess
from pathlib import Path

SKIP_DIRS = {
    "vendor",
    ".git", "__pycache__", "dump", "dump-txt", "logs", "tmp", "dist",
    "obj", "bin", "lib", "alire", "gnatcov_rts",
}
SKIP_FILES = {".DS_Store", ".Thumbs.db", "Thumbs.db"}
NON_CODE_PL = {"LICENSE", "LICENSE_PL.md", "NOTICE"}
KEEP_IDEA = {"runConfigurations"}
KEEP_VSCODE = {"tasks.json", "settings.json", "launch.json", "extensions.json"}

HEADER_SAMPLE = """=== WZORZEC NAGŁÓWKA PLIKÓW AMU (RAMKA 80 ZNAKÓW — NIE POWTARZANE PONIŻEJ) ===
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
"""


def should_skip(rel: Path) -> bool:
    parts = rel.parts
    if any(p in SKIP_DIRS for p in parts):
        return True
    if parts[0] == ".idea":
        return not (len(parts) >= 3 and parts[1] in KEEP_IDEA and rel.suffix == ".xml")
    if parts[0] == ".vscode":
        return not (len(parts) == 2 and parts[1] in KEEP_VSCODE)
    return False


def collect_files(root: Path, mode: str) -> list[Path]:
    all_files: list[Path] = []
    for p in sorted(root.rglob("*")):
        if not p.is_file() or p.name in SKIP_FILES or p.name.endswith(".pyc"):
            continue
        rel = p.relative_to(root)
        if should_skip(rel):
            continue
        all_files.append(p)

    if mode == "builder":
        return all_files

    selected: list[Path] = []
    for p in all_files:
        rel = p.relative_to(root)
        top = rel.parts[0]
        if mode == "builder-installer":
            root_cfg = (
                "Makefile", ".amu-repo", ".cz.toml", ".gitignore", ".editorconfig", "VERSION"
            )
            if top in ("amu-builder", ".idea", ".vscode") or (
                len(rel.parts) == 1 and p.name in root_cfg
            ):
                selected.append(p)
        elif mode == "engine-pl":
            if rel.parts[:2] == ("amu-engine", "pl") or top == "pl":
                selected.append(p)
        elif mode == "engine-en":
            if rel.parts[:2] == ("amu-engine", "en") or top == "en":
                selected.append(p)
        elif mode in ("builder-pl", "builder-newchat"):
            if top in ("en", "CHANGELOG") or rel.parts[:2] == ("amu-engine", "en"):
                continue
            if rel.parts[:2] == ("docs", "en"):
                continue
            if len(rel.parts) == 1 and (
                p.name in NON_CODE_PL or p.name in ("README_EN.md", "ROADMAP_EN.md")
            ):
                continue
            selected.append(p)
        elif mode == "builder-translate-en":
            # Wyłącznie pliki podlegające lokalizacji i parzystości
            if len(rel.parts) == 1 and p.name in ("README.md", "README_EN.md", "ROADMAP.md", "ROADMAP_EN.md"):
                selected.append(p)
            elif top == "docs" and len(rel.parts) >= 2 and rel.parts[1] in ("pl", "en"):
                selected.append(p)
            elif rel.parts[:2] in (("amu-engine", "pl"), ("amu-engine", "en")):
                sub = rel.parts[2] if len(rel.parts) > 2 else ""
                if sub in ("engine", "ada-init"):
                    if p.suffix in (".mk", ".sh", ".py", ".githook", ".md", ".tpl", ".adc"):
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

    while idx < len(lines) and not lines[idx].strip():
        idx += 1
    body = "\n".join(lines[idx:])
    return (shebang + "\n" + body) if shebang else body


def compact_body(text: str, ext: str) -> str:
    if ext in (".md", ".txt", ""):
        return "\n".join(l for l in text.splitlines() if l.strip())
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
        if ext in (".ads", ".adb", ".gpr", ".adc", ".tpl") and s.startswith(("--", "#")):
            continue
        out.append(l)
    return "\n".join(out)


def copy_to_clipboard(text: str) -> None:
    sys_name = platform.system()
    cmd: list[str] | None = None
    if sys_name == "Darwin" and shutil.which("pbcopy"):
        cmd = ["pbcopy"]
    elif sys_name == "Linux":
        if shutil.which("wl-copy"):
            cmd = ["wl-copy"]
        elif shutil.which("xclip"):
            cmd = ["xclip", "-selection", "clipboard"]
        elif shutil.which("xsel"):
            cmd = ["xsel", "--clipboard", "--input"]

    if not cmd:
        print("  \033[33m[UWAGA] Brak narzędzia schowka (pbcopy/wl-copy/xclip) — pominięto CLIP=1.\033[0m")
        return
    try:
        subprocess.run(cmd, input=text, text=True, check=True)
        print("  \033[32m[OK]\033[0m Skopiowano zawartość zrzutu do schowka systemowego.")
    except Exception as exc:
        print(f"  \033[33m[UWAGA] Nie udało się skopiować do schowka: {exc}\033[0m")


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


def build_diff(root: Path) -> str:
    if not (root / ".git").exists():
        return "Brak repozytorium Git w bieżącym katalogu.\n"
    def git_out(args: list[str]) -> str:
        res = subprocess.run(["git", *args], cwd=str(root), stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
        return res.stdout.strip()

    status = git_out(["status", "-s"]) or "(czyste drzewo robocze)"
    staged = git_out(["diff", "--cached"])
    unstaged = git_out(["diff"])
    parts = [
        "=== AMU BUILDER GIT DIFF ===",
        "\n--- GIT STATUS (-s) ---",
        status,
        "\n--- STAGED DIFF (--cached) ---",
        staged or "(brak zmian w poczekalni)",
        "\n--- WORKTREE DIFF ---",
        unstaged or "(brak niezatwierdzonych zmian w plikach śledzonych)",
    ]
    return "\n".join(parts) + "\n"


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "--mode",
        required=True,
        choices=[
            "builder", "builder-installer", "engine-pl",
            "engine-en", "builder-pl", "builder-tree", "diff",
            "builder-newchat", "builder-translate-en",
        ],
    )
    parser.add_argument("--compact", action="store_true")
    parser.add_argument("--full-headers", action="store_true")
    parser.add_argument("--clip", action="store_true")
    args = parser.parse_args()

    root = Path.cwd()
    snap_dir = root / "dump-txt" / "snapshots"
    snap_dir.mkdir(parents=True, exist_ok=True)

    names = {
        "builder": "dump-builder.txt",
        "builder-installer": "dump-builder-installer.txt",
        "engine-pl": "dump-engine-pl.txt",
        "engine-en": "dump-engine-en.txt",
        "builder-pl": "dump-builder-pl.txt",
        "builder-tree": "dump-builder-tree.txt",
        "diff": "dump-diff.txt",
        "builder-newchat": "dump-builder-newchat.txt",
        "builder-translate-en": "dump-builder-translate-en.txt",
    }
    out_file = snap_dir / names[args.mode]
    if out_file.exists():
        out_file.unlink()

    if args.mode == "diff":
        content = build_diff(root)
        out_file.write_text(content, encoding="utf-8")
        print_stats(out_file, 0)
        if args.clip:
            copy_to_clipboard(content)
        return 0

    if args.mode == "builder-tree":
        files = collect_files(root, "builder")
        content = build_tree(root, files)
        out_file.write_text(content, encoding="utf-8")
        print_stats(out_file, len(files))
        if args.clip:
            copy_to_clipboard(content)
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

    header_note = ""
    if args.mode == "builder-newchat":
        header_note = (
            "=== ZRZUT DLA NOWEGO CZATU AMU BUILDER (ROZWÓJ I REFAKTORYZACJA) ===\n"
            "Cel: Rozwój kodu Buildera oraz wzorcowego silnika PL bez marnowania tokenów na tłumaczenia.\n"
            "Zawiera: Pełne drzewo wszystkich plików repozytorium + treść amu-builder/, amu-engine/pl/, docs/pl/, tests-amu/.\n"
            "Pominięto w treści: amu-engine/en/ (tłumaczenie 1:1), docs/en/, README_EN.md, CHANGELOG/, licencje.\n"
            "Wskazówka: Po zakończeniu zmian w PL zaktualizuj wersję EN poleceniem make dump-builder-translate-en.\n\n"
        )
    elif args.mode == "builder-translate-en":
        parity_summary = ""
        parity_sh = root / "amu-builder" / "amu-check-parity.sh"
        if parity_sh.is_file():
            res_p = subprocess.run(["bash", str(parity_sh)], capture_output=True, text=True)
            parity_summary = "\n--- STAN PARZYSTOŚCI (amu-check-parity.sh) ---\n" + res_p.stdout.strip() + "\n\n"
        header_note = (
            "=== ZRZUT DLA CZATU TŁUMACZENIOWEGO EN (AMU BUILDER) ===\n"
            "Cel: Translacja i synchronizacja wersji angielskiej względem zmian wprowadzonych w języku polskim.\n"
            "Zawiera: Raport parzystości oraz wyłącznie sparowane pliki wymagające tłumaczenia (README, ROADMAP, docs, tools, scripts, szablony).\n"
            "Pominięto: amu-builder/, tests-amu/, uniwersalne dotfiles, historię CHANGELOG i licencje.\n"
            + parity_summary
        )

    all_repo_tree = ""
    if args.mode == "builder-newchat":
        all_files_raw = collect_files(root, "builder")
        all_repo_tree = f"=== PEŁNE DRZEWO PLIKÓW REPOZYTORIUM ({len(all_files_raw)} plików) ===\n" + "\n".join(str(f.relative_to(root)) for f in all_files_raw) + "\n\n"

    rendered = header_note + all_repo_tree + "\n".join(chunks) + "\n"
    out_file.write_text(rendered, encoding="utf-8")
    print_stats(out_file, len(files))

    # Dla nowych zrzutów domyślnie kopiujemy do schowka
    should_clip = args.clip or (args.mode in ("builder-newchat", "builder-translate-en"))
    if should_clip:
        copy_to_clipboard(rendered)
        print("  [36m[INFO] Zawartość skopiowana do schowka systemowego — wklej (Cmd+V / Ctrl+V) w oknie nowego czatu.[0m")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
