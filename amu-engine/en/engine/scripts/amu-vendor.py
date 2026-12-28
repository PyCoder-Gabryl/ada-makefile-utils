#!/usr/bin/env python3
#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Main external vendor/ library manager (add/list/check/update/rollback).
#  -----------------------------------------------------------------------------
#  PATH:             amu-engine/en/engine/scripts/amu-vendor.py
#  CREATED:          2026-12-23
#  =============================================================================

"""Main AMU CLI for managing local vendor/ libraries and dependencies."""

from __future__ import annotations

import argparse
import datetime
import importlib.util
import shutil
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent


def _load(mod_name: str, filename: str):
    spec = importlib.util.spec_from_file_location(mod_name, HERE / filename)
    assert spec is not None and spec.loader is not None
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


vcat = _load("amu_vendor_catalog", "amu-vendor-catalog.py")
vpre = _load("amu_vendor_preflight", "amu-vendor-preflight.py")
vbkp = _load("amu_vendor_backup", "amu-vendor-backup.py")
vgit = _load("amu_vendor_git", "amu-vendor-git.py")
vlck = _load("amu_vendor_lock", "amu-vendor-lock.py")


def _use_color() -> bool:
    import os
    return sys.stdout.isatty() and not os.environ.get("NO_COLOR")


def _c(code: str, text: str) -> str:
    return f"\033[{code}m{text}\033[0m" if _use_color() else text


def _ask_yes(prompt: str, default_yes: bool = False) -> bool:
    if not sys.stdin.isatty():
        return default_yes
    while True:
        try:
            ans = input(_c("36;1", prompt)).strip().lower()
        except EOFError:
            if sys.stdin.isatty():
                print("\n" + _c("33", "Przerwano / Aborted (Ctrl+D)."))
                raise SystemExit(130)
            return False
        if not ans:
            return default_yes
        if ans in ("t", "tak", "y", "yes"):
            return True
        if ans in ("n", "nie", "no"):
            return False
        print(_c("33", "  Enter y/yes/t/tak or n/no/nie."))


def _print_summary(entry: dict, total_files: int, ada_files: int, alire_ok: bool, gpr_name: str, gpr_ok: bool) -> None:
    print("\n" + _c("36;1", "======================================================================"))
    print(_c("36;1", f"  LIBRARY INTEGRATION SUMMARY: {entry['name']} ({entry['crate_name']})"))
    print(_c("36;1", "======================================================================"))
    if entry["mode"] in ("vendor", "submodule"):
        note = "git submodule" if entry["mode"] == "submodule" else "inner .git removed, safe to push to GitHub"
        print(f"  {'Location':<17}: vendor/{entry['crate_name']}/ ({note})")
        print(f"  {'Size':<17}: {vbkp.human_size(int(entry['size_bytes']))} ({total_files} files, {ada_files} .ads/.adb)")
    else:
        print(f"  {'Location':<17}: Alire index (not copied into vendor/)")
    ver_lbl = entry["version"] or entry["tag"] or entry["commit"] or "-"
    print(f"  {'Version/commit':<17}: {ver_lbl} | License: {entry['license'] or '-'}")
    print(f"  {'Platforms':<17}: {entry['platforms'] or '-'}")
    print(f"  alire.toml       : {_c('32;1', '[WIRED]') if alire_ok else '[unchanged]'}")
    print(f"  {gpr_name or '*.gpr':<16} : {_c('32;1', '[WIRED]') if gpr_ok else '[unchanged]'}")
    print("  vendor-lock.toml : " + _c("32;1", "[UPDATED]"))
    print(f"  {'Next step':<17}: make check && make build")
    print(_c("36;1", "======================================================================") + "\n")


def cmd_list(project_dir: Path) -> int:
    scan = vlck.scan_project_libs(project_dir)
    if not scan["locked"] and not scan["untracked_dirs"] and not scan["alire_extra"]:
        print("No libraries registered in vendor/.")
        return 0
    print("======================================================================")
    print("  PROJECT EXTERNAL LIBRARIES (vendor/ + Alire)")
    print("======================================================================")
    for item in scan["locked"]:
        e = item["entry"]
        sz = vbkp.human_size(int(e.get("size_bytes", 0))) if e.get("mode") == "vendor" else "alire"
        ver = e.get("version") or e.get("tag") or e.get("commit") or "-"
        bkps = len(vbkp.list_backups(project_dir, item["name"]))
        issues = list(item["issues"])
        if e.get("mode") in ("vendor", "submodule") and e.get("tree_sha256"):
            _ld = project_dir / vlck.VENDOR_DIR_NAME / item["name"]
            if _ld.is_dir() and vbkp.tree_sha256(_ld) != e["tree_sha256"]:
                issues.append("modified")
        flag = "OK" if not issues else ",".join(issues)
        print(f"  • {item['name']:<16} [{e.get('mode','vendor'):<6}] v={ver:<10} {sz:<9} bkp={bkps} [{flag}]")
    if scan["untracked_dirs"]:
        print(f"  ! Untracked directories in vendor/ (run make vendor-scan): {', '.join(scan['untracked_dirs'])}")
    if scan["alire_extra"]:
        print(f"  i Extra dependencies from Alire index: {', '.join(scan['alire_extra'])}")
    all_bkps = vbkp.list_backups(project_dir)
    total_bkp = sum(int(b["size_bytes"]) for b in all_bkps)
    print(f"  Backups  : {len(all_bkps)} ({vbkp.human_size(total_bkp)})")
    print("======================================================================")
    return 0


def cmd_scan(project_dir: Path, auto_yes: bool) -> int:
    scan = vlck.scan_project_libs(project_dir)
    cmd_list(project_dir)
    for dirname in scan["untracked_dirs"]:
        ldir = project_dir / vlck.VENDOR_DIR_NAME / dirname
        if auto_yes or _ask_yes(f"Register directory in vendor-lock.toml '{dirname}'? [t/N]: "):
            meta = vgit.detect_repo_meta(ldir, dirname)
            today = datetime.date.today().isoformat()
            entry = {
                "name": meta["crate_name"] or dirname,
                "crate_name": dirname,
                "gpr_name": meta["gpr_name"] or dirname,
                "mode": "vendor",
                "repo_url": "",
                "branch": "",
                "tag": "",
                "commit": "",
                "version": meta["version"],
                "license": meta["license"],
                "platforms": "",
                "installed_date": today,
                "updated_date": today,
                "last_backup": "",
                "size_bytes": vbkp.dir_size_bytes(ldir),
                "tree_sha256": vbkp.tree_sha256(ldir),
            }
            vlck.upsert_lock_entry(project_dir, entry)
            print(f"  [OK] Registered: {dirname}")
    return 0


def _choose_interactive_lib() -> tuple[dict | None, str]:
    items = list(vcat.CATALOG.values())
    print("\nSelect a library from the AMU catalog or enter a GitHub URL:")
    for idx, item in enumerate(items, 1):
        tags = vcat.format_tags(item["platforms"])
        mode_lbl = "alire" if item["default_mode"] == "alire" else "vendor"
        print(f"  [{idx}] {item['display_name']:<14} {tags} ({mode_lbl}) — {item['desc']}")
    print("  [u] Custom GitHub URL")
    print("  [0] Cancel")
    while True:
        try:
            raw = input("Choice: ").strip()
        except EOFError:
            if sys.stdin.isatty():
                print("\n" + _c("33", "Przerwano / Aborted (Ctrl+D)."))
                raise SystemExit(130)
            return None, ""
        if raw in ("0", "q", "Q"):
            return None, ""
        if raw.lower() == "u":
            try:
                url = input("GitHub URL (e.g. https://github.com/owner/repo): ").strip()
            except EOFError:
                if sys.stdin.isatty():
                    print("\n" + _c("33", "Przerwano / Aborted (Ctrl+D)."))
                    raise SystemExit(130)
                return None, ""
            if url:
                return None, url
            print(_c("33", "  Enter a URL — please try again.")) ; continue
        if raw.isdigit() and 1 <= int(raw) <= len(items):
            return dict(items[int(raw) - 1]), ""
        found = vcat.get_entry(raw) if raw else None
        if found is not None:
            return found, ""
        print(_c("33", f"  Invalid choice '{raw}' — please try again."))


def cmd_add(project_dir: Path, args: argparse.Namespace) -> int:
    cat_entry = vcat.get_entry(args.lib) if args.lib else None
    custom_url = args.url.strip() if args.url else ""
    if not cat_entry and not custom_url:
        if args.yes:
            print("ERROR: --lib or --url required with --yes.")
            return 1
        cat_entry, custom_url = _choose_interactive_lib()
        if not cat_entry and not custom_url:
            print("Canceled.")
            return 0

    if cat_entry:
        repo_url = cat_entry["repo_url"]
        branch = cat_entry["branch"]
        mode = args.mode or cat_entry["default_mode"]
        reqs = cat_entry["requires"]
        plats = cat_entry["platforms"]
        display_name = cat_entry["display_name"]
        fallback_crate = cat_entry["crate_name"]
    else:
        repo_url = vgit.normalize_repo_url(custom_url)
        branch = args.branch or ""
        mode = args.mode or "vendor"
        reqs = ["git", "alr", "gnat"]
        plats = []
        gh = vgit.github_owner_repo(repo_url)
        fallback_crate = (gh[1].replace("-", "_").lower() if gh else Path(repo_url).stem.replace("-", "_").lower())
        display_name = fallback_crate

    if cat_entry and cat_entry.get("size_warning") and mode == "vendor" and not args.yes:
        print(f"WARNING: Large library in vendor/ mode: {display_name} ({cat_entry['note']})")
        if not _ask_yes("Continue anyway? [t/N]: "):
            print("Canceled.")
            return 0

    info = vpre.detect_environment()
    errors, warnings = vpre.check_requirements(reqs, plats, info)
    print(f"  [preflight] {vpre.format_env_line(info)}")
    for w in warnings:
        print(f"  [!] {w}")
    for e in errors:
        print(f"  [X] {e}")
    if (errors or warnings) and not args.yes and not args.offline_src:
        if not _ask_yes("Continue anyway? [t/N]: ", default_yes=not bool(errors)):
            print("Canceled.")
            return 1 if errors else 0

    today = datetime.date.today().isoformat()
    commit = ""
    tag = branch
    size_bytes = 0
    total_files = 0
    ada_files = 0
    meta = {
        "crate_name": fallback_crate,
        "version": "",
        "license": cat_entry["license"] if cat_entry else "",
        "gpr_name": cat_entry["gpr_name"] if cat_entry else fallback_crate,
    }

    if mode == "submodule":
        vlck.ensure_vendor_readme(project_dir)
        src_ref = str(Path(args.offline_src).resolve()) if args.offline_src else repo_url
        commit, tag = vgit.add_submodule(src_ref, f"{vlck.VENDOR_DIR_NAME}/{fallback_crate}", project_dir, branch=branch)
        dest = project_dir / vlck.VENDOR_DIR_NAME / fallback_crate
        detected = vgit.detect_repo_meta(dest, fallback_crate)
        meta["crate_name"] = fallback_crate
        meta["version"] = detected["version"]
        meta["license"] = detected["license"] or meta["license"]
        meta["gpr_name"] = detected["gpr_name"] or meta["gpr_name"]
        size_bytes = vbkp.dir_size_bytes(dest)
        total_files, ada_files = vbkp.count_files(dest)
    elif mode == "vendor":
        vlck.ensure_vendor_readme(project_dir)
        dest = project_dir / vlck.VENDOR_DIR_NAME / fallback_crate
        if dest.exists():
            vbkp.create_backup(project_dir, fallback_crate, dest)
        local_src = Path(args.offline_src) if args.offline_src else None
        commit, tag, _ = vgit.fetch_repo(repo_url, dest, branch=branch, show_progress=not args.quiet, local_override=local_src)
        detected = vgit.detect_repo_meta(dest, fallback_crate)
        meta["crate_name"] = detected["crate_name"] or fallback_crate
        meta["version"] = detected["version"]
        meta["license"] = detected["license"] or meta["license"]
        meta["gpr_name"] = detected["gpr_name"] or meta["gpr_name"]
        if meta["crate_name"] != fallback_crate:
            renamed = project_dir / vlck.VENDOR_DIR_NAME / meta["crate_name"]
            if renamed.exists():
                shutil.rmtree(renamed)
            dest.rename(renamed)
            dest = renamed
        size_bytes = vbkp.dir_size_bytes(dest)
        total_files, ada_files = vbkp.count_files(dest)

    crate_name = meta["crate_name"]
    alire_ok = vlck.patch_alire_toml(project_dir / "alire.toml", crate_name, f"{vlck.VENDOR_DIR_NAME}/{crate_name}", mode)
    gpr_path = vlck.find_root_gpr(project_dir)
    gpr_ok = False
    tests_gpr = project_dir / "tests" / "tests.gpr"
    if gpr_path is not None and not args.skip_with:
        gpr_ok = vlck.patch_gpr_with(gpr_path, meta["gpr_name"])
        if tests_gpr.is_file():
            vlck.patch_gpr_with(tests_gpr, meta["gpr_name"])
        if cat_entry and (cat_entry.get("linker_macos") or cat_entry.get("linker_other")):
            vlck.patch_gpr_linker(gpr_path, crate_name, cat_entry.get("linker_macos", []), cat_entry.get("linker_other", []), cat_entry.get("linker_note", []))

    entry = {
        "name": display_name,
        "crate_name": crate_name,
        "gpr_name": meta["gpr_name"],
        "mode": mode,
        "repo_url": repo_url,
        "branch": branch,
        "tag": tag,
        "commit": commit,
        "version": meta["version"],
        "license": meta["license"],
        "platforms": vcat.format_tags(plats) if plats else "",
        "installed_date": today,
        "updated_date": today,
        "last_backup": "",
        "size_bytes": size_bytes,
        "tree_sha256": vbkp.tree_sha256(project_dir / vlck.VENDOR_DIR_NAME / crate_name) if mode in ("vendor", "submodule") else "",
    }
    vlck.upsert_lock_entry(project_dir, entry)
    if mode in ("vendor", "submodule") and not args.offline_src and shutil.which("alr") and (project_dir / "alire.toml").is_file():
        import subprocess as _sp
        _sp.run(["alr", "-n", "update"], cwd=project_dir, stdout=_sp.DEVNULL, stderr=_sp.DEVNULL, check=False)
    _print_summary(entry, total_files, ada_files, alire_ok, gpr_path.name if gpr_path else "", gpr_ok)
    return 0


def cmd_check(project_dir: Path, lib: str, passive: bool) -> int:
    entries = vlck.read_lock(project_dir)
    if lib:
        entries = [e for e in entries if e.get("crate_name") == lib or e.get("name") == lib]
    if not entries:
        if not passive:
            print("No libraries registered in vendor/.")
        return 0
    updates = 0
    for e in entries:
        if e.get("mode") != "vendor" or not e.get("repo_url"):
            continue
        res = vgit.check_upstream_latest(
            e["repo_url"],
            branch=e.get("branch", ""),
            current_commit=e.get("commit", ""),
            current_tag=e.get("version", "") or e.get("tag", ""),
            timeout=2.0 if passive else 5.0,
        )
        if res["status"] == "update":
            updates += 1
            nxt = res["latest_tag"] or res["latest_commit"]
            if passive:
                print(f"[AMU vendor] {e['crate_name']}: update available ({nxt}) -> make vendor-update LIB={e['crate_name']}")
            else:
                print(f"  [UPDATE] {e['crate_name']}: {e.get('version') or e.get('commit') or '-'} -> {nxt} ({res['releases_url']})")
        elif not passive:
            print(f"  [{res['status'].upper()}] {e['crate_name']}")
    if not passive and updates == 0:
        print("All vendor/ libraries are up to date.")
    return 0


def _pick_locked(project_dir: Path, lib: str) -> dict | None:
    entries = vlck.read_lock(project_dir)
    if not entries:
        print("No libraries registered in vendor/.")
        return None
    if lib:
        for e in entries:
            if e.get("crate_name") == lib or e.get("name") == lib:
                return e
        print(f"Library not found: {lib}")
        return None
    if len(entries) == 1:
        return entries[0]
    for i, e in enumerate(entries, 1):
        print(f"  [{i}] {e['crate_name']} ({e.get('mode','vendor')})")
    print("  [0] Cancel")
    while True:
        try:
            raw = input("Choice: ").strip()
        except EOFError:
            if sys.stdin.isatty():
                print("\n" + _c("33", "Przerwano / Aborted (Ctrl+D)."))
                raise SystemExit(130)
            return None
        if raw in ("0", "q", "Q"):
            return None
        if raw.isdigit() and 1 <= int(raw) <= len(entries):
            return entries[int(raw) - 1]
        for e in entries:
            if raw and (e.get("crate_name") == raw or e.get("name") == raw):
                return e
        print(_c("33", f"  Invalid choice '{raw}' — please try again."))


def cmd_update(project_dir: Path, lib: str, offline_src: str, auto_yes: bool) -> int:
    entry = _pick_locked(project_dir, lib)
    if entry is None:
        return 1
    name = entry["crate_name"]
    if entry.get("mode") == "submodule":
        prev_c = entry.get("commit", "")
        new_c = vgit.update_submodule(f"{vlck.VENDOR_DIR_NAME}/{name}", project_dir, branch=entry.get("branch", ""))
        target = project_dir / vlck.VENDOR_DIR_NAME / name
        meta = vgit.detect_repo_meta(target, name)
        entry["last_backup"] = prev_c
        entry["commit"] = new_c or prev_c
        entry["version"] = meta["version"] or entry.get("version", "")
        entry["updated_date"] = datetime.date.today().isoformat()
        entry["size_bytes"] = vbkp.dir_size_bytes(target)
        entry["tree_sha256"] = vbkp.tree_sha256(target)
        vlck.upsert_lock_entry(project_dir, entry)
        print(f"[OK] Submodule {name}: {prev_c} -> {entry['commit']}")
        return 0
    if entry.get("mode") != "vendor":
        print(f"Library is from Alire index — update with: alr update {name}")
        return 0
    target = project_dir / vlck.VENDOR_DIR_NAME / name
    stage = project_dir / "dump-txt" / "build" / "vendor-stage" / name
    local_src = Path(offline_src) if offline_src else None
    commit, tag, _ = vgit.fetch_repo(entry["repo_url"], stage, branch=entry.get("branch", ""), show_progress=True, local_override=local_src)
    diff = vbkp.summarize_dir_diff(target, stage)
    print(
        f"  Changes: +{diff['added']} ~{diff['modified']} -{diff['removed']} "
        f"(= {diff['unchanged']}) | {vgit.releases_url_for(entry['repo_url'])}"
    )
    if not offline_src:
        _rn_tag = tag if tag not in ("HEAD", "main", "master", "local") else ""
        _notes = vgit.fetch_release_notes(entry["repo_url"], tag=_rn_tag)
        if _notes:
            print("  --- Release Notes ---")
            for _nl in _notes.splitlines():
                print(f"    {_nl}")
    if not auto_yes and not _ask_yes(f"Update (backup saved to dump-txt/backup/vendor/) '{name}'? [t/N]: "):
        shutil.rmtree(stage, ignore_errors=True)
        print("Canceled.")
        return 0
    bkp_path = vbkp.create_backup(project_dir, name, target) if target.exists() else None
    if target.exists():
        shutil.rmtree(target)
    shutil.move(str(stage), str(target))
    meta = vgit.detect_repo_meta(target, name)
    entry["commit"] = commit or entry.get("commit", "")
    entry["tag"] = tag or entry.get("tag", "")
    entry["version"] = meta["version"] or entry.get("version", "")
    entry["updated_date"] = datetime.date.today().isoformat()
    entry["last_backup"] = str(bkp_path.relative_to(project_dir)) if bkp_path else ""
    entry["size_bytes"] = vbkp.dir_size_bytes(target)
    entry["tree_sha256"] = vbkp.tree_sha256(target)
    vlck.upsert_lock_entry(project_dir, entry)
    print(f"[OK] Updated '{name}'. Verify with: make check && make build (if broken: make vendor-rollback).")
    return 0


def cmd_rollback(project_dir: Path, lib: str, auto_yes: bool) -> int:
    entry = _pick_locked(project_dir, lib)
    if entry is None:
        return 1
    name = entry["crate_name"]
    if entry.get("mode") == "submodule":
        prev_c = entry.get("last_backup", "")
        if not prev_c:
            print(f"No previous submodule commit recorded for {name}")
            return 1
        target = project_dir / vlck.VENDOR_DIR_NAME / name
        import subprocess as _sp
        _sp.run(["git", "-C", str(target), "checkout", prev_c], check=True)
        entry["commit"] = prev_c
        entry["tree_sha256"] = vbkp.tree_sha256(target)
        vlck.upsert_lock_entry(project_dir, entry)
        print(f"[OK] Submodule {name} -> {prev_c}")
        return 0
    chosen = vbkp.latest_valid_backup(project_dir, name)
    if chosen is None:
        print(f"No backup found for '{name}'")
        return 1
    if not auto_yes and not _ask_yes(f"Restore previous version '{name}' <- {chosen['stamp']}? [t/N]: "):
        print("Canceled.")
        return 0
    target = project_dir / vlck.VENDOR_DIR_NAME / name
    restored, broken = vbkp.restore_backup(project_dir, name, target, backup_entry=chosen, keep_broken=True)
    meta = vgit.detect_repo_meta(target, name)
    entry["version"] = meta["version"] or entry.get("version", "")
    entry["updated_date"] = datetime.date.today().isoformat()
    entry["size_bytes"] = vbkp.dir_size_bytes(target)
    entry["tree_sha256"] = vbkp.tree_sha256(target)
    vlck.upsert_lock_entry(project_dir, entry)
    print(f"[OK] Restored from backup: {restored.name}" + (f" (broken: {broken.name})" if broken else ""))
    return 0


def cmd_remove(project_dir: Path, lib: str, auto_yes: bool) -> int:
    entry = _pick_locked(project_dir, lib)
    if entry is None:
        return 1
    name = entry["crate_name"]
    if not auto_yes and not _ask_yes(f"Remove and detach library (backup saved to dump-txt/backup/vendor/) '{name}'? [t/N]: "):
        print("Canceled.")
        return 0
    bkp_path: Path | None = None
    target = project_dir / vlck.VENDOR_DIR_NAME / name
    if entry.get("mode") == "submodule" and target.exists():
        bkp_path = vbkp.create_backup(project_dir, name, target, suffix="removed")
        vgit.remove_submodule(f"{vlck.VENDOR_DIR_NAME}/{name}", project_dir)
    elif entry.get("mode") == "vendor" and target.exists():
        bkp_path = vbkp.create_backup(project_dir, name, target, suffix="removed")
        shutil.rmtree(target)
    alire_ok = vlck.unpatch_alire_toml(project_dir / "alire.toml", name)
    gpr_p = vlck.find_root_gpr(project_dir)
    gpr_ok = vlck.unpatch_gpr_with(gpr_p, str(entry.get("gpr_name", ""))) if gpr_p else False
    if gpr_p:
        vlck.unpatch_gpr_linker(gpr_p, name)
    tests_gpr = project_dir / "tests" / "tests.gpr"
    if tests_gpr.is_file():
        vlck.unpatch_gpr_with(tests_gpr, str(entry.get("gpr_name", "")))
    vlck.remove_lock_entry(project_dir, name)
    bkp_lbl = f" (backup: {bkp_path.relative_to(project_dir)})" if bkp_path else ""
    print(f"[OK] Detached library '{name}'{bkp_lbl} | alire={alire_ok} | gpr={gpr_ok}")
    return 0


def cmd_doctor(project_dir: Path) -> int:
    scan = vlck.scan_project_libs(project_dir)
    if not scan["locked"] and not scan["untracked_dirs"]:
        return 0
    bad = 0
    for item in scan["locked"]:
        e = item["entry"]
        issues = list(item["issues"])
        if e.get("mode") in ("vendor", "submodule") and e.get("tree_sha256"):
            ldir = project_dir / vlck.VENDOR_DIR_NAME / item["name"]
            if ldir.is_dir() and vbkp.tree_sha256(ldir) != e["tree_sha256"]:
                issues.append("modified")
        if issues:
            bad += 1
            print(f"  [!] vendor/{item['name']:<14}: {','.join(issues)}")
    if scan["untracked_dirs"]:
        bad += len(scan["untracked_dirs"])
        print(f"  [!] Untracked directories in vendor/ (run make vendor-scan): {', '.join(scan['untracked_dirs'])}")
    if bad == 0:
        print(f"  [OK]   vendor/       ({len(scan['locked'])} lib)  integrity and wiring OK")
    return 0


def cmd_backup_list(project_dir: Path, lib: str) -> int:
    items = vbkp.list_backups(project_dir, lib)
    if not items:
        print("No backups stored in dump-txt/backup/vendor/.")
        return 0
    total = 0
    for it in items:
        total += int(it["size_bytes"])
        tag = " [broken]" if it["is_broken"] else ""
        print(f"  • {it['lib']:<16} {it['stamp']}  {vbkp.human_size(int(it['size_bytes'])):<9}{tag}")
    print(f"  Backups  : {len(items)} ({vbkp.human_size(total)})")
    return 0


def cmd_backup_clean(project_dir: Path, lib: str, keep: int, remove_all: bool, auto_yes: bool) -> int:
    items = vbkp.list_backups(project_dir, lib)
    if not items:
        print("No backups stored in dump-txt/backup/vendor/.")
        return 0
    if not auto_yes and not _ask_yes("Delete selected backups from dump-txt/backup/vendor/? [t/N]: "):
        print("Canceled.")
        return 0
    removed, freed = vbkp.clean_backups(project_dir, lib, keep=keep, remove_all=remove_all)
    print(f"[OK] Removed backups: {removed} ({vbkp.human_size(freed)})")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--project-dir", default=".")
    sub = parser.add_subparsers(dest="cmd", required=True)
    sub.add_parser("list")
    p_scan = sub.add_parser("scan")
    p_scan.add_argument("--yes", action="store_true")
    p_add = sub.add_parser("add")
    p_add.add_argument("--lib", default="")
    p_add.add_argument("--url", default="")
    p_add.add_argument("--branch", default="")
    p_add.add_argument("--mode", choices=["vendor", "alire", "submodule"], default="")
    p_add.add_argument("--offline-src", default="")
    p_add.add_argument("--skip-with", action="store_true")
    p_add.add_argument("--quiet", action="store_true")
    p_add.add_argument("--yes", action="store_true")
    p_chk = sub.add_parser("check")
    p_chk.add_argument("--lib", default="")
    p_chk.add_argument("--passive", action="store_true")
    p_upd = sub.add_parser("update")
    p_upd.add_argument("--lib", default="")
    p_upd.add_argument("--offline-src", default="")
    p_upd.add_argument("--yes", action="store_true")
    p_rb = sub.add_parser("rollback")
    p_rb.add_argument("--lib", default="")
    p_rb.add_argument("--yes", action="store_true")
    p_rm = sub.add_parser("remove")
    p_rm.add_argument("--lib", default="")
    p_rm.add_argument("--yes", action="store_true")
    sub.add_parser("doctor")
    p_bl = sub.add_parser("backup-list")
    p_bl.add_argument("--lib", default="")
    p_bc = sub.add_parser("backup-clean")
    p_bc.add_argument("--lib", default="")
    p_bc.add_argument("--keep", type=int, default=1)
    p_bc.add_argument("--all", action="store_true")
    p_bc.add_argument("--yes", action="store_true")
    args = parser.parse_args()
    proj = Path(args.project_dir).resolve()

    if args.cmd == "list":
        return cmd_list(proj)
    if args.cmd == "scan":
        return cmd_scan(proj, args.yes)
    if args.cmd == "add":
        return cmd_add(proj, args)
    if args.cmd == "check":
        return cmd_check(proj, args.lib, args.passive)
    if args.cmd == "update":
        return cmd_update(proj, args.lib, args.offline_src, args.yes)
    if args.cmd == "rollback":
        return cmd_rollback(proj, args.lib, args.yes)
    if args.cmd == "remove":
        return cmd_remove(proj, args.lib, args.yes)
    if args.cmd == "doctor":
        return cmd_doctor(proj)
    if args.cmd == "backup-list":
        return cmd_backup_list(proj, args.lib)
    if args.cmd == "backup-clean":
        return cmd_backup_clean(proj, args.lib, args.keep, args.all, args.yes)
    return 1


if __name__ == "__main__":
    raise SystemExit(main())
