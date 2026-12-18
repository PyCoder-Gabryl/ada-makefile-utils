<!--
================================================================================
PROJECT:          Ada Makefile Utils Framework (AMU Builder)
AUTHOR:           PyCoder Gabryl
EMAIL:            pycoder.gabryl@gmail.com
GITHUB:           https://github.com/PyCoder-Gabryl/ada-makefile-utils
LICENSE:          Apache License 2.0
--------------------------------------------------------------------------------
DESCRIPTION:      Development roadmap and R&D exploration tracks for AMU Framework (EN).
--------------------------------------------------------------------------------
PATH:             ROADMAP_EN.md
CREATED:          2026-12-14
================================================================================
-->

<p align="right"><a href="ROADMAP.md">🇵🇱 Polski</a> &nbsp;|&nbsp; 🇬🇧 <strong>English</strong></p>

# Development Roadmap — Ada Makefile Utils Framework (AMU Builder)

<p align="center">
  <a href="VERSION"><img src="https://img.shields.io/badge/Version-2.4.0-brightgreen.svg?style=for-the-badge" alt="Version 2.4.0"></a>
  <a href="https://learn.adacore.com/"><img src="https://img.shields.io/badge/Ada-2022-blue.svg?style=for-the-badge&logo=ada" alt="Ada 2022"></a><br>
  <a href="https://www.adacore.com/about-spark"><img src="https://img.shields.io/badge/SPARK-Formally_Proven-green.svg?style=for-the-badge" alt="SPARK"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-Apache_2.0-orange.svg?style=for-the-badge" alt="Apache 2.0"></a>
</p>

> This document outlines completed milestones and potential R&D exploration tracks for the framework.
> Future points represent open architectural proposals rather than strict delivery commitments.

---

## 🏁 Completed Milestones

- [x] **m0 (v1.0.0) — Genesis of modular Makefile (Teneb project):**
  Monolith split into `01..05.mk`, 3-space indentation standard, AUnit harness,
  basic SPARK L1–L3 proofs, GNATcov coverage, and Git workflow.
- [x] **m1 (v2.0.0) — Distribution architecture and bilingualism:**
  Standalone repository, AMU Builder vs AMU Engine split, 100% `pl/` and `en/` parity,
  Program vs Library profiles, GNAT `.adc` pragma quartet, AI context dump subsystem.
- [x] **m2 (v2.1.0) — Smart updates and ecosystem:**
  `amu-config.toml`, non-blocking background update check, `CHANGELOG/` support,
  `MAJOR` jump protection, GitHub Actions CI template, and global `amu` CLI.
- [x] **m3 (v2.2.0–2.2.1) — Self-tests, local customization audit, and unification:**
  `make amu-self-test` in Engine with local diff detection, `amu-self-test.sh` in Builder,
  `amu-workhelp` guide.
- [x] **m4 (v2.2.2) — Quality polish, Builder/Engine headers, and full EN parity:**
  Fixed `@MAIN_PROCEDURE@` and `amu-config.toml`, Library guards (`run`, `run-bin`,
  `coverage-app`), full `en/` translation, unified 80-col `(AMU Builder)` / `(AMU Engine)`
  headers, line-width audit (< 100/120), `LICENSE_PL.md`, and bilingual `NOTICE`.

---

- [x] **m5 (v2.3.0) — Context-aware diagnostics (`amu-info` & `amu-doctor`):**
  Context-aware `make amu-info` (Builder / Engine / global `amu info`) with automatic
  report export to `dump-txt/reports/amu-info.txt`, plus `make amu-doctor` / `amu doctor`
  for diagnosing AMU itself (separated from Ada project `make doctor`).

- [x] **m6 (v2.4.0) — Builder Context Dumps (`dump-builder*`), Builder `.editorconfig`, and `v3.0.0` Prep:**
  Added `scripts/amu-dump.py` with `make dump`, `dump-builder`, `dump-builder-installer`,
  `dump-engine-pl`, `dump-engine-en`, `dump-builder-pl`, `dump-builder-tree`, `dump-clean`
  (keeping one reference 80-col header at the top and supporting `COMPACT=1`). Added
  `.editorconfig` for JetBrains in Builder root and forward-compatible `v3.0.0` path
  resolution in `amu-update.sh` and `amu.sh`.

---

## 🚀 Short-Term Planned Stages

- [ ] **Release `v3.0.0` — Full Architecture Reorganization & Multi-IDE Configuration Sets:**
  * **Top-level repository split:** move `scripts/` -> `amu-builder/` and `pl/`, `en/` ->
    `amu-engine/{pl,en}/` (leveraging `MAJOR` jump protection for `2.x` -> `3.0.0`
    migrations and aligning `~/.amu/` layout).
  * **Layered separation inside `amu-engine/{pl,en}/`:**
    1. `engine/` — pure Make automation (`tools/`), engine scripts, Git hooks, `misc/`.
    2. `ada-init/` — Ada 2022 project scaffolding templates (`*.gpr.tpl`, `*.adc.tpl`,
       `alire.toml.tpl`, `src/`, AUnit `tests/`).
    3. `ide/` — clean split between universal configs (`.gitignore`, `.editorconfig`,
       `.cz.toml`) and dedicated editor configuration sets for **JetBrains** (`.idea/`),
       **VS Code** (`.vscode/settings.json`, `tasks.json`, `launch.json`, `extensions.json`),
       **Zed** (`.zed/settings.json`, `tasks.json`), **GNAT Studio** (`.gpr` `Ide`) + CI/CD.
  * **Builder tooling extensions:** `make dump-diff` (`git diff` AI review dump),
    `CLIP=1` (`pbcopy` on macOS), and `teneb-makefile` historical audit.
- [ ] **Stage 3 — Historical audit (`teneb-makefile`):**
  Side-by-side comparison against the original Teneb `make/` and `make-tools/`
  to verify no useful target or behavior was lost or altered.

---

## 🧭 Potential R&D Exploration Tracks

### Track A: IDE Environment Integration (`make ide-setup`)
- **Goal:** Generate ready-to-use run configuration XMLs for JetBrains (IntelliJ IDEA)
  and `launch.json` for VS Code (LLDB on macOS ARM64 / GDB on Linux).

### Track B: `sanitized` Build Profile (AddressSanitizer / UBSan)
- **Goal:** Fourth GPRbuild profile alongside `debug`, `release`, and `validation`.

### Track C: Program Subtypes (CLI / TUI / GUI) & Domain Flavors
- **Goal:** When initializing a **Program** project, allow selecting the application kind:
  1. **Terminal CLI** (argument parser starter)
  2. **Terminal ANSI TUI** (escape sequences driver, screen buffer)
  3. **Graphical GUI Application** (optional installation of a recommended GUI library via Alire, e.g., GtkAda / Gnoga / SDL)
  4. **Pure SPARK Domain** (mathematical algorithms, zero I/O)

### Track D: Technical Documentation Generator (`make doc`)
- **Goal:** Automatic extraction of package specification comments (`.ads`) into HTML/Markdown.

### Track E: Performance Benchmarking Tools (`make bench`)
- **Goal:** Dedicated `bench/` subdirectory using high-resolution `Ada.Real_Time` clocks.

### Track F: Alire Ecosystem Publication Audit (`make alr-check`)
- **Goal:** Crate completeness audit before publishing (`alr publish --dry-run`).

### Track G: Full Windows Support (WIP)
- **Goal:** Complete Windows compatibility (native PowerShell and MSYS2 / Git Bash),
  `.exe` binary handling, Windows/MinGW linker flags, checksums, and `windows-latest` CI tests.
- **Current status:** **macOS and Linux** are currently tested and prioritized; Windows support needs further refinement.

### Track H: Ada Library / Package + Embedded `example/` Consumer App (`SCOPE=example`)
- **Problem:** Developing an Ada library/package requires a consumer executable that exercises the package in real usage (currently requiring two separate repositories).
- **Concept:** Inside the library repository alongside `src/`, maintain an `example/` directory (with its own `.gpr`, `alire.toml` pinned via `[[pins]]` to `..`, `src/`, and `tests/`).
- **Zero-duplication Make parameterization:** Instead of duplicating targets (`build-example`, `run-example`), standard targets (`make build`, `make run`, `make test-aunit`, `make verify`) accept an optional scope parameter, e.g., `SCOPE=example` (delegating via `$(MAKE) -C example` or switching GPR context). At library root, `make run` informs the developer it's a package and points to tests and `SCOPE=example`.

---

## ⚖️ Feature Qualification Rules

1. **Zero build-time overhead** — utility tooling must never slow down `make build` / `make test`.
2. **Portability** — macOS and Linux first, full Windows support as a target milestone.
3. **Full PL / EN parity** — symmetrical support verified by `make check-parity`.
4. **Fail-safe principle** — missing optional tools (`fzf`, `zip`, `gnatcov`) never block builds.

---

## 📄 License & Author

| Attribute | Details |
| :--- | :--- |
| **Project** | **Ada Makefile Utils Framework (AMU Builder)** · `v2.4.0` |
| **Author** | PyCoder Gabryl *(PyCoder Labs)* |
| **E-mail** | `pycoder.gabryl@gmail.com` |
| **GitHub** | [github.com/PyCoder-Gabryl/ada-makefile-utils](https://github.com/PyCoder-Gabryl/ada-makefile-utils) |
| **License** | [Apache License 2.0](LICENSE) · [Polish Info Translation](LICENSE_PL.md) · [NOTICE](NOTICE) |
| **OS Support** | macOS (Apple Silicon / Intel) · Linux *(Windows: Work In Progress)* |
