#!/usr/bin/env python3
#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Obsługa vendor-lock.toml, pinow alire.toml, with w *.gpr i skanera bibliotek.
#  -----------------------------------------------------------------------------
#  PATH:             amu-engine/pl/engine/scripts/amu-vendor-lock.py
#  CREATED:          2026-12-23
#  =============================================================================

"""Zarządzanie vendor-lock.toml, podpięciami alire.toml / *.gpr i skanerem vendor/."""

from __future__ import annotations

import re
from pathlib import Path

VENDOR_DIR_NAME = "vendor"
LOCK_FILE_NAME = "vendor-lock.toml"

STRING_FIELDS = (
    "name",
    "crate_name",
    "gpr_name",
    "mode",
    "repo_url",
    "branch",
    "tag",
    "commit",
    "version",
    "license",
    "platforms",
    "installed_date",
    "updated_date",
    "last_backup",
    "tree_sha256",
)


def lock_path(project_dir: Path) -> Path:
    return project_dir / VENDOR_DIR_NAME / LOCK_FILE_NAME


def _toml_escape(val: str) -> str:
    return str(val).replace("\\", "\\\\").replace('"', '\\"')


def read_lock(project_dir: Path) -> list[dict]:
    lp = lock_path(project_dir)
    if not lp.is_file():
        return []
    entries: list[dict] = []
    current: dict | None = None
    for raw in lp.read_text(encoding="utf-8", errors="replace").splitlines():
        line = raw.strip()
        if not line or line.startswith("#"):
            continue
        if line == "[[libraries]]":
            if current is not None:
                entries.append(current)
            current = {k: "" for k in STRING_FIELDS}
            current["size_bytes"] = 0
            continue
        if current is None or "=" not in line:
            continue
        k, v = line.split("=", 1)
        k = k.strip()
        v = v.strip()
        if v.startswith('"') and v.endswith('"'):
            current[k] = v[1:-1].replace('\\"', '"').replace("\\\\", "\\")
        else:
            try:
                current[k] = int(v)
            except ValueError:
                current[k] = v
    if current is not None:
        entries.append(current)
    return entries


def write_lock(project_dir: Path, entries: list[dict]) -> Path:
    lp = lock_path(project_dir)
    lp.parent.mkdir(parents=True, exist_ok=True)
    lines = [
        "# =============================================================================",
        "# Rejestr bibliotek lokalnych AMU (zarządzany przez make vendor-*)",
        "# =============================================================================",
        "",
    ]
    for item in entries:
        lines.append("[[libraries]]")
        for key in STRING_FIELDS:
            val = _toml_escape(str(item.get(key, "")))
            lines.append(f'{key} = "{val}"')
        lines.append(f'size_bytes = {int(item.get("size_bytes", 0))}')
        lines.append("")
    lp.write_text("\n".join(lines), encoding="utf-8")
    return lp


def upsert_lock_entry(project_dir: Path, entry: dict) -> Path:
    entries = read_lock(project_dir)
    key = str(entry.get("crate_name", "")).strip()
    replaced = False
    for idx, existing in enumerate(entries):
        if existing.get("crate_name") == key:
            entries[idx] = entry
            replaced = True
            break
    if not replaced:
        entries.append(entry)
    return write_lock(project_dir, entries)


def ensure_vendor_readme(project_dir: Path) -> Path:
    vdir = project_dir / VENDOR_DIR_NAME
    vdir.mkdir(parents=True, exist_ok=True)
    rp = vdir / "README.md"
    if not rp.is_file():
        rp.write_text(
            "# Biblioteki zewnętrzne projektu (vendor/)\n\n"
            "Katalog przechowuje lokalne kopie bibliotek podpiętych przez Alire [[pins]]. Jest śledzony w Git (bez wewnętrznych katalogów .git).\n\n"
            "- `make vendor-list` — lista bibliotek, rozmiar i status\n"
            "- `make vendor-add` — dodanie biblioteki z katalogu lub URL GitHub\n"
            "- `make vendor-check` — sprawdzenie aktualizacji w sieci\n"
            "- `make vendor-update` — aktualizacja z kopią zapasową w dump-txt/backup/vendor/\n"
            "- `make vendor-rollback` — przywrócenie poprzedniej wersji\n"
            "- `make vendor-backup-clean` — czyszczenie starych kopii zapasowych\n",
            encoding="utf-8",
        )
    return rp



def remove_lock_entry(project_dir: Path, crate_name: str) -> dict | None:
    entries = read_lock(project_dir)
    kept: list[dict] = []
    removed: dict | None = None
    for item in entries:
        if removed is None and (item.get("crate_name") == crate_name or item.get("name") == crate_name):
            removed = item
        else:
            kept.append(item)
    if removed is not None:
        write_lock(project_dir, kept)
    return removed


def find_root_gpr(project_dir: Path) -> Path | None:
    gprs = sorted(p for p in project_dir.glob("*.gpr") if p.name != "gnatcov_rts.gpr")
    return gprs[0] if gprs else None


def _insert_in_toml_section(lines: list[str], section: str, key: str, assignment: str) -> list[str]:
    sec_hdr = f"[[{section}]]"
    key_re = re.compile(rf"^\s*{re.escape(key)}\s*=")
    sec_idx = -1
    for i, ln in enumerate(lines):
        if ln.strip() == sec_hdr:
            sec_idx = i
            break
    if sec_idx == -1:
        out = list(lines)
        if out and out[-1].strip() != "":
            out.append("")
        out.append(sec_hdr)
        out.append(assignment)
        return out

    end_idx = len(lines)
    for i in range(sec_idx + 1, len(lines)):
        if re.match(r"^\s*\[", lines[i]):
            end_idx = i
            break

    for i in range(sec_idx + 1, end_idx):
        if key_re.match(lines[i]):
            out = list(lines)
            out[i] = assignment
            return out

    insert_at = end_idx
    while insert_at > sec_idx + 1 and lines[insert_at - 1].strip() == "":
        insert_at -= 1
    out = list(lines)
    out.insert(insert_at, assignment)
    return out


def _remove_from_toml_section(lines: list[str], section: str, key: str) -> list[str]:
    sec_hdr = f"[[{section}]]"
    key_re = re.compile(rf"^\s*{re.escape(key)}\s*=")
    sec_idx = -1
    for i, ln in enumerate(lines):
        if ln.strip() == sec_hdr:
            sec_idx = i
            break
    if sec_idx == -1:
        return lines
    end_idx = len(lines)
    for i in range(sec_idx + 1, len(lines)):
        if re.match(r"^\s*\[", lines[i]):
            end_idx = i
            break
    return [ln for i, ln in enumerate(lines) if not (sec_idx < i < end_idx and key_re.match(ln))]


def patch_alire_toml(alire_path: Path, crate_name: str, vendor_rel: str, mode: str) -> bool:
    if not alire_path.is_file():
        return False
    orig = alire_path.read_text(encoding="utf-8", errors="replace")
    lines = orig.splitlines()
    lines = _insert_in_toml_section(lines, "depends-on", crate_name, f'{crate_name} = "*"')
    if mode in ("vendor", "submodule"):
        lines = _insert_in_toml_section(lines, "pins", crate_name, f'{crate_name} = {{ path = "{vendor_rel}" }}')
    else:
        lines = _remove_from_toml_section(lines, "pins", crate_name)
    updated = "\n".join(lines) + "\n"
    if updated != orig:
        alire_path.write_text(updated, encoding="utf-8")
        return True
    return False


def patch_gpr_with(gpr_path: Path, gpr_name: str) -> bool:
    if not gpr_path.is_file() or not gpr_name:
        return False
    orig = gpr_path.read_text(encoding="utf-8", errors="replace")
    if re.search(rf'(?im)^\s*with\s+"{re.escape(gpr_name)}"\s*;', orig):
        return False
    lines = orig.splitlines()
    last_with = -1
    proj_idx = -1
    for i, ln in enumerate(lines):
        if re.match(r'(?i)^\s*with\s+"[^"]+"\s*;', ln):
            last_with = i
        if proj_idx == -1 and re.match(r"(?i)^\s*(?:library\s+)?project\s+", ln):
            proj_idx = i
    stmt = f'with "{gpr_name}";'
    if last_with != -1:
        lines.insert(last_with + 1, stmt)
    elif proj_idx != -1:
        lines.insert(proj_idx, stmt)
        lines.insert(proj_idx + 1, "")
    else:
        lines.append(stmt)
    gpr_path.write_text("\n".join(lines) + "\n", encoding="utf-8")
    return True


def unpatch_alire_toml(alire_path: Path, crate_name: str) -> bool:
    if not alire_path.is_file():
        return False
    orig = alire_path.read_text(encoding="utf-8", errors="replace")
    lines = orig.splitlines()
    lines = _remove_from_toml_section(lines, "depends-on", crate_name)
    lines = _remove_from_toml_section(lines, "pins", crate_name)
    updated = "\n".join(lines) + "\n"
    if updated != orig:
        alire_path.write_text(updated, encoding="utf-8")
        return True
    return False


def unpatch_gpr_with(gpr_path: Path, gpr_name: str) -> bool:
    if not gpr_path.is_file() or not gpr_name:
        return False
    orig = gpr_path.read_text(encoding="utf-8", errors="replace")
    pat = re.compile(rf'(?i)^\s*with\s+"{re.escape(gpr_name)}"\s*;\s*$')
    lines = orig.splitlines()
    kept = [ln for ln in lines if not pat.match(ln)]
    if len(kept) == len(lines):
        return False
    gpr_path.write_text("\n".join(kept) + "\n", encoding="utf-8")
    return True


def _parse_alire_deps_and_pins(alire_path: Path) -> tuple[set[str], dict[str, str]]:
    deps: set[str] = set()
    pins: dict[str, str] = {}
    if not alire_path.is_file():
        return deps, pins
    section = ""
    for raw in alire_path.read_text(encoding="utf-8", errors="replace").splitlines():
        line = raw.strip()
        if not line or line.startswith("#"):
            continue
        if line.startswith("["):
            section = line
            continue
        if "=" not in line:
            continue
        k, v = line.split("=", 1)
        k = k.strip()
        v = v.strip()
        if section == "[[depends-on]]":
            deps.add(k)
        elif section == "[[pins]]":
            m = re.search(r'path\s*=\s*"([^"]+)"', v)
            pins[k] = m.group(1) if m else v
    return deps, pins


def _parse_gpr_withs(gpr_path: Path | None) -> set[str]:
    if gpr_path is None or not gpr_path.is_file():
        return set()
    txt = gpr_path.read_text(encoding="utf-8", errors="replace")
    return {m.group(1).lower() for m in re.finditer(r'(?im)^\s*with\s+"([^"]+)"\s*;', txt)}


def scan_project_libs(project_dir: Path) -> dict:
    vdir = project_dir / VENDOR_DIR_NAME
    locked = read_lock(project_dir)
    locked_map = {str(e.get("crate_name", "")): e for e in locked}
    actual_dirs = sorted(p.name for p in vdir.iterdir() if p.is_dir()) if vdir.is_dir() else []
    deps, pins = _parse_alire_deps_and_pins(project_dir / "alire.toml")
    gpr_p = find_root_gpr(project_dir)
    withs = _parse_gpr_withs(gpr_p)

    items: list[dict] = []
    for name, entry in locked_map.items():
        mode = entry.get("mode", "vendor")
        gpr_name = str(entry.get("gpr_name", "")).lower()
        issues: list[str] = []
        if mode in ("vendor", "submodule") and name not in actual_dirs:
            issues.append("missing_dir")
        if name not in deps:
            issues.append("missing_dep")
        if mode in ("vendor", "submodule") and name not in pins:
            issues.append("missing_pin")
        if gpr_name and gpr_name not in withs:
            issues.append("missing_with")
        items.append({"name": name, "entry": entry, "issues": issues, "status": "ok" if not issues else "warn"})

    untracked = [d for d in actual_dirs if d not in locked_map]
    base_tools = {"aunit", "gnatprove", "gnatcov", "ada_toml"}
    alire_extra = sorted(d for d in deps if d not in locked_map and d not in base_tools)
    return {
        "locked": items,
        "untracked_dirs": untracked,
        "alire_extra": alire_extra,
        "gpr_file": gpr_p.name if gpr_p else "",
    }


def patch_gpr_linker(
    gpr_path: Path,
    crate_name: str,
    macos_flags: list[str],
    other_flags: list[str],
    comment_lines: list[str],
) -> bool:
    if not gpr_path.is_file() or (not macos_flags and not other_flags):
        return False
    orig = gpr_path.read_text(encoding="utf-8", errors="replace")
    b_tag = f"--  [AMU-LINKER:{crate_name}:begin]"
    e_tag = f"--  [AMU-LINKER:{crate_name}:end]"
    if b_tag in orig:
        return False
    m_lnk = re.search(r"(?is)\bpackage\s+Linker\s+is\b(.*?)\bend\s+Linker\s*;", orig)
    if not m_lnk or "Sanitizer_Switches" not in m_lnk.group(1):
        return False
    var_name = re.sub(r"[^A-Za-z0-9_]", "_", crate_name).title() + "_Linker"
    m_str = ", ".join(f'"{x}"' for x in macos_flags)
    o_str = ", ".join(f'"{x}"' for x in other_flags)
    block = [f"      {b_tag}"]
    for cl in comment_lines:
        block.append(f"      --  {cl}")
    block.extend([
        f"      {var_name} := ();",
        "      case Host_OS is",
        '         when "macos" =>',
        f"            {var_name} := ({m_str});" if m_str else f"            {var_name} := ();",
        "         when others =>",
        f"            {var_name} := ({o_str});" if o_str else f"            {var_name} := ();",
        "      end case;",
        f"      {e_tag}",
        "",
    ])
    lnk_body = m_lnk.group(1)
    lnk_body = lnk_body.replace("Sanitizer_Switches := ();", "\n".join(block) + "      Sanitizer_Switches := ();", 1)
    lnk_body = re.sub(r"\)\s*&\s*Sanitizer_Switches(\b[^;]*;)", f") & Sanitizer_Switches & {var_name}\\1", lnk_body)
    updated = orig[:m_lnk.start(1)] + lnk_body + orig[m_lnk.end(1):]
    if updated != orig:
        gpr_path.write_text(updated, encoding="utf-8")
        return True
    return False


def unpatch_gpr_linker(gpr_path: Path, crate_name: str) -> bool:
    if not gpr_path.is_file():
        return False
    orig = gpr_path.read_text(encoding="utf-8", errors="replace")
    b_tag = f"--  [AMU-LINKER:{crate_name}:begin]"
    e_tag = f"--  [AMU-LINKER:{crate_name}:end]"
    if b_tag not in orig:
        return False
    var_name = re.sub(r"[^A-Za-z0-9_]", "_", crate_name).title() + "_Linker"
    updated = re.sub(
        rf"\n?[ \t]*{re.escape(b_tag)}.*?{re.escape(e_tag)}\n?",
        "\n",
        orig,
        flags=re.DOTALL,
    )
    updated = updated.replace(f" & {var_name}", "")
    if updated != orig:
        gpr_path.write_text(updated, encoding="utf-8")
        return True
    return False
