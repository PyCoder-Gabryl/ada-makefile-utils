#!/usr/bin/env python3
"""Pomocnicze środowiska tymczasowe w /tmp dla tests-amu/."""

from __future__ import annotations

import os
import shutil
import subprocess
import tempfile
from contextlib import contextmanager
from pathlib import Path

AMU_ROOT = Path(__file__).resolve().parent.parent


@contextmanager
def sandbox_dir(prefix: str = "amu-tests-", keep_on_fail: bool = False):
    tmp = Path(tempfile.mkdtemp(prefix=prefix))
    failed = False
    try:
        yield tmp
    except Exception:
        failed = True
        if keep_on_fail:
            print(f"  [KEEP] Zachowano katalog diagnostyczny: {tmp}")
        raise
    finally:
        if not (failed and keep_on_fail):
            shutil.rmtree(tmp, ignore_errors=True)


def copy_amu_repo(dst: Path) -> Path:
    dst.mkdir(parents=True, exist_ok=True)
    for item in ("Makefile", "VERSION", ".amu-repo", "amu-builder", "amu-engine", "docs"):
        src = AMU_ROOT / item
        if src.is_dir():
            shutil.copytree(src, dst / item)
        elif src.is_file():
            shutil.copy2(src, dst / item)
    return dst


def run_cmd(cmd: list[str], cwd: Path | None = None, env: dict | None = None, timeout: int = 180) -> subprocess.CompletedProcess:
    merged_env = dict(os.environ)
    if env:
        merged_env.update(env)
    r = subprocess.run(cmd, cwd=cwd, env=merged_env, capture_output=True, text=True, timeout=timeout, check=False)
    if r.returncode != 0:
        tail = "\n".join((r.stdout + "\n" + r.stderr).splitlines()[-30:])
        raise AssertionError(f"Command failed (rc={r.returncode}): {' '.join(cmd)}\n{tail}")
    return r
