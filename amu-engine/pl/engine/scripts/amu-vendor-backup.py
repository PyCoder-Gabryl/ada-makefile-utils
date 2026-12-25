#!/usr/bin/env python3
#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Zarządzanie kopiami zapasowymi, rollbackiem i czyszczeniem dump-txt/backup/vendor/.
#  -----------------------------------------------------------------------------
#  PATH:             amu-engine/pl/engine/scripts/amu-vendor-backup.py
#  CREATED:          2026-12-23
#  =============================================================================

"""Kopie zapasowe, diff, przywracanie (rollback) i czyszczenie bibliotek vendor/."""

from __future__ import annotations

import datetime
import hashlib
import shutil
from pathlib import Path

BACKUP_ROOT_REL = Path("dump-txt") / "backup" / "vendor"


def dir_size_bytes(path: Path) -> int:
    if not path.exists():
        return 0
    if path.is_file():
        return path.stat().st_size
    total = 0
    for item in path.rglob("*"):
        if item.is_file() and not item.is_symlink():
            try:
                total += item.stat().st_size
            except OSError:
                pass
    return total


def human_size(num_bytes: int) -> str:
    val = float(max(0, num_bytes))
    for unit in ("B", "KB", "MB", "GB"):
        if val < 1024.0 or unit == "GB":
            return f"{int(val)} {unit}" if unit == "B" else f"{val:.1f} {unit}"
        val /= 1024.0
    return f"{num_bytes} B"


def count_files(path: Path) -> tuple[int, int]:
    total = 0
    ada_files = 0
    if not path.is_dir():
        return 0, 0
    for item in path.rglob("*"):
        if item.is_file() and ".git" not in item.parts:
            total += 1
            if item.suffix.lower() in (".ads", ".adb"):
                ada_files += 1
    return total, ada_files


def backup_dir_for(project_dir: Path, name: str) -> Path:
    return project_dir / BACKUP_ROOT_REL / name


def create_backup(project_dir: Path, name: str, src_dir: Path, suffix: str = "") -> Path:
    stamp = datetime.datetime.now().strftime("%Y%m%d-%H%M%S")
    folder = f"{stamp}-{suffix}" if suffix else stamp
    dst = backup_dir_for(project_dir, name) / folder
    counter = 1
    while dst.exists():
        dst = backup_dir_for(project_dir, name) / f"{folder}-{counter}"
        counter += 1
    dst.parent.mkdir(parents=True, exist_ok=True)
    shutil.copytree(src_dir, dst, symlinks=True)
    return dst


def list_backups(project_dir: Path, name: str = "") -> list[dict]:
    root = project_dir / BACKUP_ROOT_REL
    if not root.is_dir():
        return []
    libs = [root / name] if name else sorted(p for p in root.iterdir() if p.is_dir())
    entries: list[dict] = []
    for lib_dir in libs:
        if not lib_dir.is_dir():
            continue
        for snap in sorted((p for p in lib_dir.iterdir() if p.is_dir()), reverse=True):
            entries.append(
                {
                    "lib": lib_dir.name,
                    "stamp": snap.name,
                    "path": snap,
                    "rel_path": str(snap.relative_to(project_dir)),
                    "size_bytes": dir_size_bytes(snap),
                    "is_broken": snap.name.endswith("-broken"),
                }
            )
    return entries


def latest_valid_backup(project_dir: Path, name: str) -> dict | None:
    for item in list_backups(project_dir, name):
        if not item["is_broken"]:
            return item
    return None


def restore_backup(
    project_dir: Path,
    name: str,
    target_dir: Path,
    backup_entry: dict | None = None,
    keep_broken: bool = True,
) -> tuple[Path, Path | None]:
    chosen = backup_entry if backup_entry is not None else latest_valid_backup(project_dir, name)
    if chosen is None:
        raise FileNotFoundError(f"Brak poprawnej kopii zapasowej dla biblioteki '{name}'")
    broken_path: Path | None = None
    if target_dir.exists():
        if keep_broken:
            broken_path = create_backup(project_dir, name, target_dir, suffix="broken")
        shutil.rmtree(target_dir)
    target_dir.parent.mkdir(parents=True, exist_ok=True)
    shutil.copytree(chosen["path"], target_dir, symlinks=True)
    return chosen["path"], broken_path


def clean_backups(
    project_dir: Path,
    name: str = "",
    keep: int = 0,
    remove_all: bool = False,
) -> tuple[int, int]:
    entries = list_backups(project_dir, name)
    if not entries:
        return 0, 0
    by_lib: dict[str, list[dict]] = {}
    for item in entries:
        by_lib.setdefault(item["lib"], []).append(item)
    removed = 0
    freed = 0
    for lib_name, items in by_lib.items():
        to_delete = items if remove_all else items[max(0, keep):]
        for snap in to_delete:
            freed += int(snap["size_bytes"])
            shutil.rmtree(snap["path"], ignore_errors=True)
            removed += 1
        lib_dir = backup_dir_for(project_dir, lib_name)
        if lib_dir.is_dir() and not any(lib_dir.iterdir()):
            lib_dir.rmdir()
    return removed, freed


def _hash_tree(root: Path) -> dict[str, str]:
    out: dict[str, str] = {}
    if not root.is_dir():
        return out
    for item in sorted(root.rglob("*")):
        if not item.is_file() or ".git" in item.parts:
            continue
        rel = str(item.relative_to(root))
        h = hashlib.sha256()
        h.update(item.read_bytes())
        out[rel] = h.hexdigest()
    return out


def summarize_dir_diff(old_dir: Path, new_dir: Path) -> dict:
    old_map = _hash_tree(old_dir)
    new_map = _hash_tree(new_dir)
    old_keys = set(old_map)
    new_keys = set(new_map)
    added = sorted(new_keys - old_keys)
    removed = sorted(old_keys - new_keys)
    modified = sorted(k for k in (old_keys & new_keys) if old_map[k] != new_map[k])
    unchanged = len((old_keys & new_keys)) - len(modified)
    return {
        "added": len(added),
        "removed": len(removed),
        "modified": len(modified),
        "unchanged": unchanged,
        "sample": (added[:3] + modified[:3] + removed[:2]),
    }


def tree_sha256(root: Path) -> str:
    if not root.is_dir():
        return ""
    file_map = _hash_tree(root)
    h = hashlib.sha256()
    for rel, digest in file_map.items():
        h.update(f"{rel}:{digest}\n".encode("utf-8"))
    return h.hexdigest()[:16]
