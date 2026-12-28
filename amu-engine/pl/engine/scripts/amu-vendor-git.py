#!/usr/bin/env python3
#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Pobieranie bibliotek z GitHuba z paskiem postępu i sprawdzanie aktualizacji.
#  -----------------------------------------------------------------------------
#  PATH:             amu-engine/pl/engine/scripts/amu-vendor-git.py
#  CREATED:          2026-12-23
#  =============================================================================

"""Operacje Git/curl na bibliotekach vendor/: pobieranie, usuwanie .git, sprawdzanie tagów."""

from __future__ import annotations

import re
import shutil
import subprocess
import tarfile
import tempfile
from pathlib import Path


def normalize_repo_url(raw: str) -> str:
    txt = raw.strip()
    if txt.startswith(("file://", "/", "./", "../")):
        return txt
    m_gh = re.match(r"^([A-Za-z0-9_.-]+)/([A-Za-z0-9_.-]+)$", txt)
    if m_gh:
        return f"https://github.com/{m_gh.group(1)}/{m_gh.group(2)}.git"
    if txt.startswith("https://github.com/"):
        cleaned = txt.rstrip("/")
        return cleaned if cleaned.endswith(".git") else cleaned + ".git"
    return txt


def github_owner_repo(repo_url: str) -> tuple[str, str] | None:
    m = re.match(r"^https://github\.com/([^/]+)/([^/]+?)(?:\.git)?/?$", repo_url.strip())
    if not m:
        return None
    return m.group(1), m.group(2)


def releases_url_for(repo_url: str) -> str:
    gh = github_owner_repo(repo_url)
    if gh is None:
        return repo_url
    return f"https://github.com/{gh[0]}/{gh[1]}/releases"


def parse_semver_tag(tag: str) -> tuple[int, int, int] | None:
    clean = tag.strip().removeprefix("refs/tags/").removesuffix("^{}")
    m = re.match(r"^v?(\d+)\.(\d+)(?:\.(\d+))?$", clean)
    if not m:
        return None
    return (int(m.group(1)), int(m.group(2)), int(m.group(3) or 0))


def _strip_git_dir(repo_dir: Path) -> None:
    git_dir = repo_dir / ".git"
    if git_dir.exists():
        shutil.rmtree(git_dir, ignore_errors=True)


def _read_git_head(repo_dir: Path) -> str:
    try:
        r = subprocess.run(
            ["git", "-C", str(repo_dir), "rev-parse", "--short=10", "HEAD"],
            capture_output=True,
            text=True,
            timeout=10.0,
        )
        return r.stdout.strip() if r.returncode == 0 else ""
    except Exception:
        return ""


def _fetch_tarball(repo_url: str, dest_dir: Path, ref: str) -> tuple[str, str, str]:
    gh = github_owner_repo(repo_url)
    if gh is None:
        raise RuntimeError("Fallback curl obsługuje tylko adresy https://github.com/<owner>/<repo>.")
    owner, repo = gh
    branch = ref or "main"
    tar_url = f"https://github.com/{owner}/{repo}/archive/refs/heads/{branch}.tar.gz"
    with tempfile.TemporaryDirectory(prefix="amu-vtar-") as tmp:
        archive = Path(tmp) / "src.tar.gz"
        r = subprocess.run(["curl", "-#", "-fL", "-o", str(archive), tar_url], check=False)
        if r.returncode != 0:
            raise RuntimeError(f"Nie udało się pobrać archiwum: {tar_url}")
        ext_dir = Path(tmp) / "ext"
        ext_dir.mkdir()
        with tarfile.open(archive, "r:gz") as tf:
            tf.extractall(ext_dir)
        roots = [p for p in ext_dir.iterdir() if p.is_dir()]
        if not roots:
            raise RuntimeError("Pobrane archiwum nie zawiera katalogu źródłowego.")
        dest_dir.parent.mkdir(parents=True, exist_ok=True)
        if dest_dir.exists():
            shutil.rmtree(dest_dir)
        shutil.copytree(roots[0], dest_dir, symlinks=True)
    return "", branch, "curl"


def fetch_repo(
    repo_url: str,
    dest_dir: Path,
    branch: str = "",
    show_progress: bool = True,
    local_override: Path | None = None,
) -> tuple[str, str, str]:
    if dest_dir.exists():
        shutil.rmtree(dest_dir)
    dest_dir.parent.mkdir(parents=True, exist_ok=True)

    if local_override is not None:
        src = local_override.resolve()
        if not src.is_dir():
            raise FileNotFoundError(f"Brak lokalnego katalogu źródłowego: {src}")
        commit = _read_git_head(src)
        shutil.copytree(src, dest_dir, symlinks=True)
        _strip_git_dir(dest_dir)
        return commit, branch or "local", "local"

    norm_url = normalize_repo_url(repo_url)
    if norm_url.startswith(("/", "./", "../")):
        src = Path(norm_url).resolve()
        commit = _read_git_head(src)
        shutil.copytree(src, dest_dir, symlinks=True)
        _strip_git_dir(dest_dir)
        return commit, branch or "local", "local"

    if shutil.which("git"):
        cmd = ["git", "clone", "--depth", "1"]
        if show_progress:
            cmd.append("--progress")
        if branch:
            cmd.extend(["--branch", branch])
        cmd.extend([norm_url, str(dest_dir)])
        r = subprocess.run(cmd, check=False)
        if r.returncode != 0 and branch:
            shutil.rmtree(dest_dir, ignore_errors=True)
            retry = ["git", "clone", "--depth", "1"]
            if show_progress:
                retry.append("--progress")
            retry.extend([norm_url, str(dest_dir)])
            r = subprocess.run(retry, check=False)
        if r.returncode == 0 and dest_dir.is_dir():
            commit = _read_git_head(dest_dir)
            _strip_git_dir(dest_dir)
            return commit, branch or "HEAD", "git"

    if shutil.which("curl"):
        return _fetch_tarball(norm_url, dest_dir, branch)

    raise RuntimeError("Brak narzędzi git i curl do pobrania biblioteki.")


def _extract_toml_str(text: str, key: str) -> str:
    m = re.search(rf'(?m)^{re.escape(key)}\s*=\s*"([^"]*)"', text)
    return m.group(1).strip() if m else ""


def detect_repo_meta(repo_dir: Path, fallback_name: str = "") -> dict:
    meta = {
        "crate_name": fallback_name,
        "version": "",
        "license": "",
        "description": "",
        "gpr_name": "",
        "gpr_file": "",
    }
    alire_p = repo_dir / "alire.toml"
    if alire_p.is_file():
        txt = alire_p.read_text(encoding="utf-8", errors="replace")
        meta["crate_name"] = _extract_toml_str(txt, "name") or fallback_name
        meta["version"] = _extract_toml_str(txt, "version")
        meta["license"] = _extract_toml_str(txt, "licenses")
        meta["description"] = _extract_toml_str(txt, "description")
    gprs = sorted(p for p in repo_dir.glob("*.gpr") if p.name != "gnatcov_rts.gpr")
    if gprs:
        meta["gpr_file"] = gprs[0].name
        meta["gpr_name"] = gprs[0].stem
    return meta


def check_upstream_latest(
    repo_url: str,
    branch: str = "",
    current_commit: str = "",
    current_tag: str = "",
    timeout: float = 5.0,
) -> dict:
    norm = normalize_repo_url(repo_url)
    result = {
        "status": "offline",
        "latest_tag": "",
        "latest_commit": "",
        "releases_url": releases_url_for(norm),
    }
    if not shutil.which("git"):
        return result
    try:
        r = subprocess.run(
            ["git", "ls-remote", "--tags", "--heads", norm],
            capture_output=True,
            text=True,
            timeout=timeout,
        )
    except Exception:
        return result
    if r.returncode != 0 or not r.stdout.strip():
        return result

    tags: list[tuple[tuple[int, int, int], str, str]] = []
    heads: dict[str, str] = {}
    for line in r.stdout.splitlines():
        parts = line.split("\t")
        if len(parts) != 2:
            continue
        sha, ref = parts[0].strip(), parts[1].strip()
        if ref.startswith("refs/tags/") and not ref.endswith("^{}"):
            sv = parse_semver_tag(ref)
            if sv is not None:
                tags.append((sv, ref.removeprefix("refs/tags/"), sha[:10]))
        elif ref.startswith("refs/heads/"):
            heads[ref.removeprefix("refs/heads/")] = sha[:10]

    if tags:
        tags.sort(key=lambda item: item[0], reverse=True)
        _, top_tag, top_sha = tags[0]
        result["latest_tag"] = top_tag
        result["latest_commit"] = top_sha
        cur_sv = parse_semver_tag(current_tag) if current_tag else None
        if cur_sv is not None and tags[0][0] > cur_sv:
            result["status"] = "update"
        elif current_commit and top_sha.startswith(current_commit[:7]):
            result["status"] = "up_to_date"
        elif current_tag and top_tag == current_tag:
            result["status"] = "up_to_date"
        elif current_tag:
            result["status"] = "update"
        else:
            result["status"] = "up_to_date" if not current_commit else "update"
        return result

    target_branch = branch if branch in heads else ("main" if "main" in heads else ("master" if "master" in heads else next(iter(heads), "")))
    if target_branch and target_branch in heads:
        rem_sha = heads[target_branch]
        result["latest_commit"] = rem_sha
        if current_commit and rem_sha.startswith(current_commit[:7]):
            result["status"] = "up_to_date"
        elif current_commit:
            result["status"] = "update"
        else:
            result["status"] = "up_to_date"
    return result


def fetch_release_notes(repo_url: str, tag: str = "", timeout: float = 3.0) -> str:
    import json
    import ssl
    import urllib.request

    gh = github_owner_repo(normalize_repo_url(repo_url))
    if gh is None:
        return ""
    owner, repo = gh
    endpoint = (
        f"https://api.github.com/repos/{owner}/{repo}/releases/tags/{tag}"
        if tag
        else f"https://api.github.com/repos/{owner}/{repo}/releases/latest"
    )
    try:
        ctx = ssl.create_default_context()
        req = urllib.request.Request(
            endpoint,
            headers={
                "User-Agent": "AMU-Vendor/3.4",
                "Accept": "application/vnd.github+json",
            },
        )
        with urllib.request.urlopen(req, timeout=timeout, context=ctx) as resp:
            if resp.status != 200:
                return ""
            data = json.loads(resp.read().decode("utf-8", errors="replace"))
    except Exception:
        return ""

    tname = str(data.get("tag_name") or "").strip()
    title = str(data.get("name") or "").strip()
    pub = str(data.get("published_at") or "")[:10]
    body = str(data.get("body") or "").strip()
    header = " | ".join(x for x in (tname, title if title != tname else "", pub) if x)
    lines = [header] if header else []
    if body:
        body_lines = [ln.rstrip() for ln in body.splitlines() if ln.strip()]
        lines.extend(body_lines[:10])
        if len(body_lines) > 10:
            lines.append("...")
    text = "\n".join(lines)
    return text[:900]


def add_submodule(repo_url: str, rel_dest: str, project_dir: Path, branch: str = "") -> tuple[str, str]:
    if not (project_dir / ".git").exists():
        raise RuntimeError("MODE=submodule requires a Git repository (.git).")
    if not shutil.which("git"):
        raise RuntimeError("git is required for submodule mode.")
    norm_url = normalize_repo_url(repo_url)
    dest = project_dir / rel_dest
    if dest.exists():
        shutil.rmtree(dest)
    cmd = ["git", "-c", "protocol.file.allow=always", "submodule", "add", "--force"]
    if branch:
        cmd.extend(["-b", branch])
    cmd.extend([norm_url, rel_dest])
    r = subprocess.run(cmd, cwd=project_dir, capture_output=True, text=True, check=False)
    if r.returncode != 0 and branch:
        remove_submodule(rel_dest, project_dir)
        r = subprocess.run(["git", "-c", "protocol.file.allow=always", "submodule", "add", "--force", norm_url, rel_dest],
                           cwd=project_dir, capture_output=True, text=True, check=False)
    if r.returncode != 0:
        raise RuntimeError(r.stderr.strip() or "git submodule add failed")
    return _read_git_head(dest), branch or "HEAD"


def update_submodule(rel_dest: str, project_dir: Path, branch: str = "") -> str:
    dest = project_dir / rel_dest
    if not dest.is_dir():
        raise FileNotFoundError(f"Submodule directory not found: {rel_dest}")
    subprocess.run(["git", "-c", "protocol.file.allow=always", "submodule", "update", "--remote", "--merge", rel_dest],
                   cwd=project_dir, capture_output=True, text=True, check=False)
    return _read_git_head(dest)


def remove_submodule(rel_dest: str, project_dir: Path) -> None:
    subprocess.run(["git", "submodule", "deinit", "-f", rel_dest], cwd=project_dir, capture_output=True, check=False)
    subprocess.run(["git", "rm", "-f", rel_dest], cwd=project_dir, capture_output=True, check=False)
    mod_dir = project_dir / ".git" / "modules" / rel_dest
    if mod_dir.exists():
        shutil.rmtree(mod_dir, ignore_errors=True)
    leftover = project_dir / rel_dest
    if leftover.exists():
        shutil.rmtree(leftover, ignore_errors=True)
