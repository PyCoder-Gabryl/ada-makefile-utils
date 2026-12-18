<!--
================================================================================
PROJECT:          Ada Makefile Utils Framework (AMU Builder)
AUTHOR:           PyCoder Gabryl
EMAIL:            pycoder.gabryl@gmail.com
GITHUB:           https://github.com/PyCoder-Gabryl/ada-makefile-utils
LICENSE:          Apache License 2.0
--------------------------------------------------------------------------------
DESCRIPTION:      Planned work and R&D roadmap for AMU Framework (EN).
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


> This document lists **planned work and upcoming exploration tracks** for AMU Framework.
> Completed release history (`v1.0.0` – `v2.4.0`) is archived in [`CHANGELOG/`](CHANGELOG/).

---

## 🚀 Release `v3.0.0` — Architecture Reorganization & Multi-IDE Configuration Sets

1. **Top-level repository split (and aligned `~/.amu/` cache):**
   * `scripts/` -> `amu-builder/` (Builder tooling, installer, CLI, and self-tests)
   * `pl/`, `en/` -> `amu-engine/pl/` and `amu-engine/en/` (leveraging `MAJOR` jump protection for `2.x` upgrades)
2. **Layered separation inside `amu-engine/{pl,en}/`:**
   * `engine/` — pure Make automation (`tools/`), engine scripts, Git hooks, `misc/`
   * `ada-init/` — Ada 2022 project scaffolding templates (`*.gpr.tpl`, `*.adc.tpl`, `alire.toml.tpl`, `src/`, AUnit `tests/`)
   * `ide/` — clean split between universal configs (`.gitignore`, `.editorconfig`, `.cz.toml`, CI/CD) and dedicated editor/IDE profiles
3. **Multi-IDE support + extension check/installation (macOS and Linux):**
   * Interactive IDE selection during install (after language choice) plus a dedicated **`make ide-setup`** target in Engine (fully documented in `make help`):
     * **JetBrains** (IntelliJ IDEA / CLion): `.editorconfig` + `.idea/runConfigurations/*.xml` (also in AMU Builder itself)
     * **VS Code & forks** (`code`, **Cursor**, **Antigravity IDE**, `windsurf`, `codium`): `.vscode/` + CLI detection and optional `AdaCore.ada` extension install
     * **Zed**: `.zed/` + `ada` extension check and optional `~/.config/zed/settings.json` entry
     * **GNAT Studio**: `package Ide` configuration inside `*.gpr`
     * **Helix** (`.helix/languages.toml`), **Kate** (`.kateproject` + LSP in `postinstall.txt`), **Sublime Text** (`*.sublime-project`)
     * **Vim / Neovim** (`.editorconfig` + LSP), **Emacs** (`.dir-locals.el`), and **Pulsar**
   * **Post-install report `dump-txt/reports/postinstall.txt`:** whenever an automatic step cannot run, inform the user clearly and write full manual setup steps to `dump-txt/reports/postinstall.txt`.
4. **Builder dump extensions:** `make dump-diff` (`git diff` dump) and `CLIP=1` (`pbcopy` on macOS).

---

## 🧭 R&D Exploration Tracks

* **Track A (`sanitized`):** fourth GPRbuild profile with `AddressSanitizer` / `UBSan`.
* **Track B (Program subtypes & archetypes):** choose **Terminal CLI**, **Terminal ANSI TUI**, **GUI** (optional Alire library install), or **Pure SPARK Domain** on init.
* **Track C (`make doc`):** automatic API documentation generator from `.ads` specs to HTML/Markdown.
* **Track D (`make bench`):** microbenchmarks powered by `Ada.Real_Time`.
* **Track E (`make alr-check`):** crate audit before Alire Community Index publication (`alr publish --dry-run`).
* **Track F (Full Windows support — WIP):** PowerShell / MSYS2, `.exe`, `sha256sum`, linker flags, and `windows-latest` CI *(currently macOS & Linux are prioritized and tested)*.
* **Track G (Library + embedded `example/` with `SCOPE=example`):** single-repo library + consumer app in `example/` driven via one `make` context parameter without target duplication.

---

## 🏁 Final Stage (after `v3.0.0`) — Historical `teneb-makefile` Audit

* Side-by-side comparison against the original Teneb `make/` and `make-tools/` to ensure no useful target or behavior was lost or altered.

---

## ⚖️ Feature Qualification Rules

1. **Zero build-time overhead** — utility tooling never slows down `make build` / `make test`.
2. **Portability** — macOS and Linux first, Windows as a target milestone.
3. **Full PL / EN parity** — verified by `make check-parity`.
4. **Fail-safe principle** — missing optional tools never block compilation or tests.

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
