<!--
================================================================================
PROJECT:          @PROJECT@
AUTHOR:           @AUTHOR@
EMAIL:            @EMAIL@
GITHUB:           @GITHUB@/@PROJECT_LOWER@
LICENSE:          Apache License 2.0
--------------------------------------------------------------------------------
DESCRIPTION:      Main documentation for @PROJECT@ (scaffolded by AMU Engine).
--------------------------------------------------------------------------------
PATH:             README.md
CREATED:          @DATE@
================================================================================
-->

# @PROJECT@

<p align="center">
  <a href="https://learn.adacore.com/"><img src="https://img.shields.io/badge/Ada-2022-blue.svg?style=for-the-badge&logo=ada" alt="Ada 2022"></a>
  <a href="https://www.adacore.com/about-spark"><img src="https://img.shields.io/badge/SPARK-Formally_Proven-green.svg?style=for-the-badge" alt="SPARK"></a><br>
  <a href="https://alire.ada.dev/"><img src="https://img.shields.io/badge/Package_Manager-Alire_Ready-teal.svg?style=for-the-badge" alt="Alire"></a>
  <a href="VERSION"><img src="https://img.shields.io/badge/Version-0.1.0-brightgreen.svg?style=for-the-badge" alt="Version"></a><br>
  <a href="#"><img src="https://img.shields.io/badge/Platform-macOS_%7C_Linux_(Win_WIP)-lightgrey.svg?style=for-the-badge" alt="Platform"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-Apache_2.0-orange.svg?style=for-the-badge" alt="Apache 2.0"></a>
</p>

> Project **@PROJECT@** built with Ada 2022, SPARK, and AUnit tests via **Ada Makefile Utils Framework (AMU Engine, @YEAR@)**.

---

## 📑 Description

<!-- One paragraph: what this project does, for whom, and why. -->

## 🛠 Requirements & Platforms

- **Supported OS:** macOS (Apple Silicon / Intel) and Linux *(Windows: WIP in AMU)*
- **Toolchain:** GNAT + GNATprove (SPARK) and Alire (`alr`)
- **Optional:** GNATcov (code coverage), `gh` (GitHub CLI), `fzf` (TUI browser)

## 🚀 Quick Start

```bash
make help         # categorized command cockpit (AMU Engine)
make help-all     # complete alphabetical list of all targets
make wf           # 4-stage project lifecycle guide
make wft          # 4-level testing and verification procedure
make check        # diagnostics + syntax + Read-Only style check
make build        # development build (debug)
make run          # run application via Alire (for Program projects)
make test-aunit   # compile and execute AUnit unit tests
make prove-l1     # SPARK L1: data flow analysis
make verify       # full 5-stage quality gate before merging to main
```

## 📁 Directory Layout

| Directory | Role in project |
| :--- | :--- |
| `src/app/` | Application orchestration and entry point |
| `src/configs/` | Configuration loading (TOML + safe in-code fallback) |
| `src/core/` | Pure domain logic (`SPARK_Mode On`, zero I/O) |
| `src/dbase/` | Repositories and data access layer |
| `src/driver/` | System drivers and external integrations |
| `src/example/` | Starter package with SPARK (safe to remove) |
| `src/i18n/` | Localization and UI text layer |
| `data/` | GNAT `.adc` pragmas, TOML/JSON configs, assets |
| `tests/` | Standalone AUnit unit test harness |
| `doc/` | Technical project documentation |
| `amu/` | Embedded **AMU Engine** automation subsystem |

## 🛡 Conventions & Workflow

- **Commits & versioning:** see [CONTRIBUTING.md](CONTRIBUTING.md).
- **Roadmap:** milestones plan in [ROADMAP.md](ROADMAP.md).
- **New module:** `make new-module NAME=name DIR=core` (creates `Pure` parent packages).
- **New test:** `make new-test NAME=name` (AUnit test case in `tests/`).
- **Release tag:** `make release LEVEL=patch|minor|major`.

---

## 📄 License & Author

| Attribute | Details |
| :--- | :--- |
| **Project** | **@PROJECT@** (`@PROJECT_LOWER@`) |
| **Author** | @AUTHOR@ |
| **E-mail** | `@EMAIL@` |
| **GitHub** | [@GITHUB@/@PROJECT_LOWER@](@GITHUB@/@PROJECT_LOWER@) |
| **License** | [Apache License 2.0](LICENSE) · [NOTICE](NOTICE) |
| **Tooling** | Ada Makefile Utils Framework (AMU Engine) |
