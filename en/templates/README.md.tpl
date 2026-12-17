# @PROJECT@

[![Ada 2022](https://img.shields.io/badge/Ada-2022-blue.svg?style=for-the-badge&logo=ada)](https://learn.adacore.com/)
[![SPARK](https://img.shields.io/badge/SPARK-Formally_Proven-green.svg?style=for-the-badge)](https://www.adacore.com/about-spark)
[![Alire](https://img.shields.io/badge/Package_Manager-Alire_Ready-teal.svg?style=for-the-badge)](https://alire.ada.dev/)
[![License](https://img.shields.io/badge/License-Apache_2.0-orange.svg?style=for-the-badge)](LICENSE)
[![Platform](https://img.shields.io/badge/Platform-macOS_%7C_Linux_%7C_Windows-lightgrey.svg?style=for-the-badge)](#)
[![Version](https://img.shields.io/badge/Version-0.1.0-brightgreen.svg?style=for-the-badge)](VERSION)

> Project @PROJECT@ created in Ada 2022 with SPARK and AUnit tests via **Ada Makefile Utils Framework (AMU, @YEAR@)**.

---

## 📑 Description

<!-- One paragraph: what this project does, for whom, and why. -->

## 🛠 Requirements

- GNAT + GNATprove (SPARK) and Alire (`alr`)
- optional: GNATcov (coverage), `gh` (GitHub CLI), `fzf` (TUI viewer)

## 🚀 Quick Start

```bash
make help         # categorized command cockpit (AMU Engine)
make help-all     # full alphabetical list of all targets
make wf           # guide to the 4 project lifecycle stages
make wft          # 4-level testing and verification procedure
make check        # diagnostics + syntax + Read-Only style check
make build        # development build (debug: -O0, assertions, symbols)
make run          # launch application through Alire (or make run-bin)
make test-aunit   # compile and execute AUnit unit tests
make prove-l1     # SPARK L1: data flow analysis
make verify       # full 5-stage quality gate before merging to main
```

## 📁 Directory Layout

| Directory | Role in project |
| :--- | :--- |
| `src/app/` | Application orchestration and process entry point |
| `src/configs/` | Configuration loading (TOML + in-code safe fallback) |
| `src/core/` | Pure domain logic (`SPARK_Mode On`, zero I/O) |
| `src/dbase/` | Repositories and data access layer |
| `src/driver/` | System drivers and external integrations |
| `src/example/` | Sample starter package with SPARK (safe to remove) |
| `src/i18n/` | Localization and UI text presentation layer |
| `data/` | GNAT `.adc` pragmas, TOML/JSON configs, assets |
| `tests/` | Standalone AUnit unit test harness |
| `doc/` | Technical project documentation |
| `amu/` | Embedded AMU Engine automation system |

## 🛡 Conventions & Workflow

- **Commits & versioning:** see [CONTRIBUTING.md](CONTRIBUTING.md).
- **Roadmap:** milestones plan in [ROADMAP.md](ROADMAP.md).
- **New module:** `make new-module NAME=name DIR=core` (generates `Pure` parent packages).
- **New test:** `make new-test NAME=name` (AUnit test skeleton in `tests/`).
- **Release tag:** `make release LEVEL=patch|minor|major`.

---

## 📄 License and Author

- **Project:** @PROJECT@ (@PROJECT_LOWER@)
- **Author:** @AUTHOR@
- **E-mail:** `@EMAIL@`
- **GitHub:** [@GITHUB@/@PROJECT_LOWER@](@GITHUB@/@PROJECT_LOWER@)
- **License:** Apache License 2.0 — see [LICENSE](LICENSE) and [NOTICE](NOTICE).
