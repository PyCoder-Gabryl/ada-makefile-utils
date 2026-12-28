#!/usr/bin/env python3
"""Główny runner systemu testów tests-amu/ dla AMU Builder i Engine."""

from __future__ import annotations

import argparse
import sys
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import test_builder
import test_engine
import test_init
import test_installer
import test_live_libs
import test_migrate

SUITES = {
    "builder": test_builder.run_suite,
    "installer": test_installer.run_suite,
    "init": test_init.run_suite,
    "engine": test_engine.run_suite,
    "live": test_live_libs.run_suite,
    "live-gui": test_live_libs.run_gui_suite,
    "migrate": test_migrate.run_suite,
}


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--suite", default="all", choices=["all", "builder", "installer", "init", "engine", "migrate", "live", "live-gui"])
    parser.add_argument("--lang", default="both", choices=["pl", "en", "both"])
    parser.add_argument("--keep-on-fail", action="store_true")
    args = parser.parse_args()

    chosen = ["builder", "installer", "init", "engine", "migrate"] if args.suite == "all" else [args.suite]
    t0 = time.monotonic()
    total_checks: list[str] = []

    print("======================================================================")
    print(f"  AMU SELF-TEST SYSTEM (suite={args.suite} | lang={args.lang})")
    print("======================================================================")

    for name in chosen:
        st = time.monotonic()
        print(f"-> [{name}] running...")
        checks = SUITES[name](lang=args.lang, keep_on_fail=args.keep_on_fail)
        total_checks.extend(checks)
        print(f"   [{name}] OK ({len(checks)} checks, {time.monotonic() - st:.1f}s)")

    print("----------------------------------------------------------------------")
    print(f"SUKCES: {len(total_checks)} checks passed in {time.monotonic() - t0:.1f}s")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
