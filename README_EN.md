<!--
================================================================================
PROJECT:          Ada Makefile Utils Framework (AMU Builder)
AUTHOR:           PyCoder Gabryl
EMAIL:            pycoder.gabryl@gmail.com
GITHUB:           https://github.com/PyCoder-Gabryl/ada-makefile-utils
LICENSE:          Apache License 2.0
--------------------------------------------------------------------------------
DESCRIPTION:      Main documentation for AMU Builder framework (EN).
--------------------------------------------------------------------------------
PATH:             README_EN.md
CREATED:          2026-12-14
================================================================================
-->

<p align="right"><a href="README.md">🇵🇱 Polski</a> &nbsp;|&nbsp; 🇬🇧 <strong>English</strong></p>

# Ada Makefile Utils Framework (AMU)

<p align="center">
  <a href="https://learn.adacore.com/"><img src="https://img.shields.io/badge/Ada-2022-blue.svg?style=for-the-badge&logo=ada" alt="Ada 2022"></a>
  <a href="https://www.adacore.com/about-spark"><img src="https://img.shields.io/badge/SPARK-Formally_Proven-green.svg?style=for-the-badge" alt="SPARK"></a><br>
  <a href="https://alire.ada.dev/"><img src="https://img.shields.io/badge/Package_Manager-Alire_Ready-teal.svg?style=for-the-badge" alt="Alire"></a>
  <a href="VERSION"><img src="https://img.shields.io/badge/Version-3.1.0-brightgreen.svg?style=for-the-badge" alt="Version 2.4.0"></a><br>
  <a href="#-requirements--platforms"><img src="https://img.shields.io/badge/Platform-macOS_%7C_Linux_(Win_WIP)-lightgrey.svg?style=for-the-badge" alt="Platform"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-Apache_2.0-orange.svg?style=for-the-badge" alt="Apache 2.0"></a>
</p>

> **Ada Makefile Utils Framework (AMU)** is a modular engineering system, project scaffolder, and build/quality automation hub for **Ada 2022** and **SPARK**.
> Designed for maximum technical rigor, formal Absence of Run-Time Errors (AoRTE) proofs, strict Git discipline, and safe multi-machine workflows.

---

## 📑 Table of Contents

1. [What is AMU Framework?](#-what-is-amu-framework)
   - [Philosophy and Engineering Standard](#philosophy-and-engineering-standard)
   - [Dual-Mode Architecture](#dual-mode-architecture)
2. [Installation, Cloning, and Updating](#-installation-cloning-and-updating)
   - [Cloning the Framework (amu-clone)](#1-cloning-the-framework-amu-clone)
   - [Installing the Framework (amu-install)](#2-installing-the-framework-amu-install)
   - [Version and Integrity Audit (amu-status)](#3-version-and-integrity-audit-amu-status)
   - [Updating from GitHub (amu-update)](#4-updating-from-github-amu-update)
   - [Reinstallation and Language Switching (amu-reinstall)](#5-reinstallation-and-language-switching-amu-reinstall)
3. [What Is Inside the AMU Repository?](#-what-is-inside-the-amu-repository)
4. [Directory State After AMU Tooling Installation (Stage 1)](#-directory-state-after-amu-tooling-installation-stage-1)
5. [Project State After Ada Project Initialization (Stage 2)](#-project-state-after-ada-project-initialization-stage-2)
   - [Generated Project Tree](#generated-project-tree)
   - [Project Type: Program (CLI) vs Library](#project-type-program-cli-vs-library)
   - [Quartet of GNAT Configuration Pragmas (.adc)](#quartet-of-gnat-configuration-pragmas-adc)
6. [Multi-Level Help and Education System](#-multi-level-help-and-education-system)
   - [Main Cockpit and Navigation](#main-cockpit-and-navigation)
   - [Lifecycle Guides (workflow)](#lifecycle-guides-workflow)
7. [Make Targets Catalog (87 Targets (+ `example/` in Libraries))](#-make-targets-catalog-86-targets)
8. [Git Discipline and Multi-Machine Workflow](#-git-discipline-and-multi-machine-workflow)
9. [AI Context Dump Subsystem (dump-txt/)](#-ai-context-dump-subsystem-dump-txt)
10. [License and Author](#-license-and-author)

---

## 🖥 Requirements & Platforms

- **Fully supported:** **macOS** (ARM64 / Intel) and **Linux**.
- **Work In Progress (WIP):** **Windows** (native PowerShell/MSYS2, `.exe` handling, checksums, and linker flags need refinement — see [ROADMAP_EN.md](ROADMAP_EN.md)).
- **Core toolchain:** `alr` (Alire), `gprbuild`, `gnatprove`, `git`, `python3`, `make`; optional: `gnatcov`, `gnatpp`, `gnatmetric`, `gh`, `fzf`, `tree`.

---

## 💡 What is AMU Framework?

AMU Framework was created to bring battle-tested, strict software engineering patterns into a standalone, reusable package that can be attached to any new or existing Ada project.

### Philosophy and Engineering Standard

- **Language Base:** Ada 2022 with **SPARK** formal verification (`gnatprove`).
- **Style and Formatting:** Strict 3-space indentation (`-gnaty3`), no tabs (`-gnatyh`), 120-character line limit (`-gnatyM120`), clean UTF-8 (`-gnatW8`).
- **Compiler Discipline:** Warnings treated as errors (`-gnatwe`), full validity checks (`-gnatVa`), stack checking (`-fstack-check`).
- **Separation of Concerns:** Strict split between public specifications (`.ads`) and bodies (`.adb`), zero I/O in pure domain modules (`src/core/`).
- **Cross-Platform:** Native, tested support for **macOS** (Apple Silicon ARM64 / Intel, LLDB, CommandLineTools SDK) and **Linux** (GDB, GNU ld). ***Windows** support is currently experimental (WIP) and needs further work (see [ROADMAP_EN.md](ROADMAP_EN.md)).*

### Dual-Mode Architecture

The thin `Makefile` automatically detects the execution context:

```text
               ┌────────────────────────────────────────────────────────┐
               │               Running 'make' command                   │
               └───────────────────────────┬────────────────────────────┘
                                           │
                        Does .amu-repo file exist?
                                           │
                         ┌─────────────────┴─────────────────┐
                         ▼                                   ▼
                      [YES]                                 [NO]
       ┌─────────────────────────────────┐   ┌─────────────────────────────────┐
       │      AMU DEVELOPMENT MODE       │   │        INSTALLED PROJECT        │
       │                                 │   │                                 │
       │  Loads: amu-builder/amu-dev.mk      │   │  Loads: amu/tools/00..08.mk     │
       │  Targets: amu-install,          │   │  Targets: 87 build, test,       │
       │           amu-clone, amu-status │   │           quality, SPARK,       │
       │           test-pl/en,           │   │           dump, and help        │
       │           check-parity          │   │           targets               │
       └─────────────────────────────────┘   └─────────────────────────────────┘
```

---

## 🚀 Installation, Cloning, and Updating

### Operations Matrix (When, Where, and Effect)

| Command | Where to Run | Behavior & Effect |
| :--- | :--- | :--- |
| `make amu-new` | Creates/clones new project with AMU (alias: `amu-clone`) |
| `make amu-global-install` | Installs global `amu` CLI and `~/.amu/` cache |
| `make amu-global-uninstall` | Removes global `amu` CLI and `~/.amu/` cache |
| `make amu-clone` | AMU repo (or outside) | Inside repo: checks GitHub for newer version (2s timeout) and offers to pull first. Outside repo: clones from GitHub to `/tmp`, copies to target, cleans `/tmp`, launches installer. |
| `make amu-install` | Target directory | Installs modules into `amu/`, creates `amu/config-amu/amu-config.toml`, SHA-256 checksums, and `~/.amu/` cache; step `[5/5]` optionally scaffolds the Ada project. |
| `make amu-status` | Installed project | Audits SHA-256 checksums, displays `amu-config.toml` settings, checks GitHub version, shows `CHANGELOG`, and asks whether to update. |
| `make amu-info` | Builder / Engine | Prints a context-aware environment, project, and OS summary and saves it to `dump-txt/reports/amu-info.txt` (or `OUT=`). |
| `make amu-doctor` | Builder / Engine | Diagnoses AMU tooling and consistency itself (distinct from Ada `make doctor`). |
| `make amu-update` | Installed project | Compares local vs GitHub version; if newer (same `MAJOR`), updates **only `amu/`** without touching `src/`, `tests/`, or `data/`. |
| `make amu-config-update` | Installed project | Interactively changes auto-check interval (7 / 14 / 30 days or disabled) in `amu/config-amu/amu-config.toml`. |
| `make amu-reinstall` | Installed project | Repairs tooling or switches framework language (`pl` ⟷ `en`). |
| `amu new <dir>` | Anywhere on system | Global CLI (via `make amu-global-install`): fetches latest AMU from GitHub (or `~/.amu` offline), validates path, and initializes a new Ada project. |

### 1. Cloning (`amu-clone`) and Global CLI (`amu`)

```bash
# Inside AMU repo (checks GH updates first, then clones):
make amu-clone
make amu-clone DEST=../my-new-project

# Install global system command 'amu' once (into ~/.local/bin/amu):
make amu-global-install

# Then from anywhere on disk:
amu new ../another-project       # fetches from GH (or cache) and runs installer
amu config                       # configures default author/email in ~/.amu/user-config.toml
amu info                         # context-aware environment summary (Builder / Engine / CLI)
amu doctor                       # diagnostics for AMU tooling and cache
amu self-update                  # updates global 'amu' CLI and ~/.amu cache
```

### 2. Installing Framework (`amu-install`)

```bash
make amu-install
```

1. **Language selection (`[1] pl`, `[2] en`, `[0] Abort`)**, IDE selection (JetBrains, VS Code/forks, Zed, GNAT Studio) with plugin checks and `dump-txt/reports/post-install.txt`, then plan confirmation. When attaching to an **existing Ada project**, `amu-attach.py` runs (legacy `Makefile` / `*.mk` dir backups, bidirectional `.gitignore` merge).
2. **Step [1/5]:** Updates local template cache in `~/.amu/`.
3. **Step [2/5]:** Installs tooling modules into `amu/tools/`, `hooks/`, `scripts/`, `misc/`.
4. **Step [3/5]:** Writes `.amu-meta`, `amu/config-amu/amu-config.toml`, and SHA-256 checksums.
5. **Step [4/5]:** Configures thin `Makefile` and removes AMU source repo files.
6. **Step [5/5]:** Prompts to scaffold Ada project (uses `~/.amu/user-config.toml` defaults if set).

### 3. Smart Updates, `CHANGELOG/`, and `MAJOR` Protection

- **Passive non-blocking check:** On the first interactive `make` command of the day (when `auto_check = true` and `check_interval_days` has elapsed, default 7), AMU performs a 1.5s check. If offline or system clock is behind `last_check_date`, it safely skips without blocking work.
- **When an update exists:** The current command completes first, then AMU notifies you, offers to display `CHANGELOG/changelog-x.y.z.txt`, and asks whether to run `make amu-update`.
- **Major version protection:** If `MAJOR` increments (e.g. `2.x.x` -> `3.0.0`), automatic overwrite is blocked as a migration requiring review (`FORCE=1` / typing `MIGRUJ`).

## 📦 What Is Inside the AMU Repository?

```text
ada-makefile-utils/
├── Makefile                 # Thin wrapper detecting execution mode
├── .amu-repo                # AMU source repository marker
├── .editorconfig            # Editor rules (JetBrains) for AMU Builder itself
├── VERSION                  # Framework version (2.2.1)
├── CHANGELOG/               # Release changelogs (changelog-1.0.0.txt .. 2.2.1.txt)
├── LICENSE / NOTICE         # Apache 2.0 license and legal notice
├── amu-engine/              # Bilingual engine, Ada templates, and IDE profiles
│   ├── pl/                  # Polish framework baseline (100% parity with en/)
│   └── en/                  # English framework version
│       ├── engine/          # tools/ (00..09.mk), hooks/, scripts/, misc/
│       ├── ada-init/        # Ada 2022 templates (*.gpr, *.adc, alire.toml, tests/, example-app/)
│       └── ide/             # universal/ (.gitignore, .editorconfig) + profiles/ (JetBrains, VS Code, Zed, GNAT Studio)
└── amu-builder/             # AMU repository development & installer tools
    ├── amu-dev.mk           # Source repository Makefile
    ├── amu-ide.py           # IDE configurator, plugin checks, diff/backup, post-install.txt
    ├── amu-attach.py        # Safe AMU attach/migration for existing Ada repos
    ├── amu-dump.py          # Builder dumps to dump-txt/snapshots/ + dump-diff/CLIP=1
    ├── amu-doctor.sh        # Diagnostics for Builder, Alire, ALS, and detected IDEs
    ├── amu-info.py          # Environment summary (dump-txt/reports/amu-info.txt)
    ├── amu-clone.sh         # Smart cloner
    ├── amu-install.sh       # Universal installer
    ├── amu-update.sh        # GitHub updater
    ├── amu-reinstall.sh     # Reinstaller / language switcher
    ├── amu.sh               # Global system CLI (amu new, clone, self-update)
    ├── amu-status.sh        # SHA-256 auditor
    ├── amu-check-update.py  # Passive update & CHANGELOG checker
    ├── amu-config-update.py # Configurator for amu-config.toml & user-config.toml
    ├── amu-self-test.sh     # Automated tests in /tmp
    └── amu-check-parity.sh  # pl/ <-> en/ parity checker
```

---

### AMU Builder Context Dumps (`make dump-builder*`, AMU repo only)

| Command | Output File | Scope |
| :--- | :--- | :--- |
| `make dump` | *(TUI menu)* | Interactive Builder dump menu (`fzf` / numbered) |
| `make dump-builder` (`dump-all`) | `dump-txt/snapshots/dump-builder.txt` | 100% of Builder repository files (single header sample on top) |
| `make dump-builder-installer` | `dump-txt/snapshots/dump-builder-installer.txt` | Installer/Builder only (`scripts/` + root configs, without `pl/`/`en/`) |
| `make dump-engine-pl` / `en` | `dump-txt/snapshots/dump-engine-pl.txt` / `en.txt` | Only `pl/` or `en/` directory |
| `make dump-builder-pl` | `dump-txt/snapshots/dump-builder-pl.txt` | Builder + `pl/` (excludes `en/`, `LICENSE*`, `NOTICE`, `CHANGELOG/`) |
| `make dump-builder-tree` | `dump-txt/snapshots/dump-builder-tree.txt` | File tree plus per-directory line and KB statistics |
| `make dump-diff` | `dump-txt/snapshots/dump-diff.txt` | Dumps current `git diff` and `git status -s` |
| `make dump-clean` | — | Removes `snapshots/` and `build/` (`ALL=1` wipes entire `dump-txt/`, options: `COMPACT=1`, `FULL_HEADERS=1`, `CLIP=1`) |

---

## 🛠 Directory State After AMU Tooling Installation (Stage 1)

If you answer `n` at Step `[5/5]` (skipping immediate Ada project generation), the directory contains only the clean tooling environment:

```text
project-directory/
├── Makefile                 # Main automation entry point (loads amu/tools/*.mk)
└── amu/                     # Isolated AMU framework subsystem
    ├── config-amu/
    │   └── amu-config.toml  # Update policy (auto_check, interval, last check)
    ├── .amu-meta            # Metadata (LANG=en, VERSION=2.2.1, UPSTREAM)
    ├── .amu-checksums       # SHA-256 checksums for tooling files
    ├── VERSION              # Installed tooling version
    ├── tools/               # 9 Makefile modules (00-core.mk .. 08-amu.mk)
    ├── hooks/               # commit-msg, pre-push (ready for make git-init)
    ├── scripts/             # amu-update, amu-reinstall, amu-status, stats
    └── misc/                # INSTRUKCJA-ADA.md, commit.md conventions
```

Template backups remain safely cached in `~/.amu/amu-engine/en/ada-init/`. Whenever you are ready to scaffold the Ada project later, simply run:

```bash
make setup-project
```

---

## 🚀 Project State After Ada Project Initialization (Stage 2)

When you confirm Ada project creation at Step `[5/5]` (`[Y/n]`), AMU prompts for the project type and author metadata, then generates the complete structure.

### Generated Project Tree

```text
.
├── Makefile                    # Entry point (make help, make check, make verify)
├── alire.toml                  # Alire manifest: ada_toml, aunit, gnatprove, gnatcov
├── my_project.gpr              # Main GPRbuild project (Ada 2022, 3 spaces, SPARK)
├── VERSION                     # Project SemVer (0.1.0)
├── README.md                   # Project documentation and quick start
├── ROADMAP.md                  # Milestones plan (m0..mN)
├── CONTRIBUTING.md             # Commit conventions and workflow
├── LICENSE / NOTICE            # Apache 2.0 license and legal notice
├── .github/workflows/ci.yml    # Automated GitHub Actions CI/CD workflow
├── .cz.toml                    # Commitizen versioning config
├── .editorconfig / .clang-fmt  # Editor rules (3 spaces, LF, UTF-8)
├── .gitignore / .gitmodules    # Compiler, Alire, and IDE ignore rules
├── amu/                        # AMU engine (tools, hooks, updater)
├── data/                       # Configs and static assets
│   ├── configs/                # Quartet of GNAT pragmas (.adc)
│   │   ├── my_project.adc      # Base pragmas (all build modes)
│   │   ├── debug.adc           # Initialize_Scalars, Debug_Policy Check
│   │   ├── release.adc         # Debug_Policy Ignore for release
│   │   └── spark.adc           # Unevaluated_Use_Of_Old (Allow)
│   ├── toml/                   # Application TOML config files
│   ├── json/ dbase/ i18n/      # JSON data, SQLite databases, i18n dictionaries
│   ├── text/md/                # Markdown texts loaded by the application
│   └── assets/                 # images/, audio/, fonts/
├── doc/                        # Documentation indexed by Language Server
├── dump-txt/reports/           # AUnit, SPARK, coverage, and metrics reports
├── src/                        # Ada 2022 source code
│   ├── main.adb                # Entry point (Program mode only)
│   ├── app/                    # Process orchestration and main loop
│   ├── configs/                # TOML loading with safe in-code fallback
│   ├── core/                   # Pure domain logic (SPARK On, zero I/O)
│   ├── dbase/                  # Repositories and data access layer
│   ├── driver/                 # Terminal / OS drivers
│   ├── example/                # Ada 2022 starter with formal SPARK contract
│   └── i18n/                   # Text presentation and localization layer
└── tests/                      # Standalone AUnit test harness
    ├── tests.gpr               # Dedicated GNAT project for unit tests
    ├── test_runner.adb         # Runner returning Unix exit status (CI/CD)
    ├── test_sample.ads         # Sample test case specification
    └── test_sample.adb         # Starter sanity-check test implementation
```

### Project Type: Program (CLI) vs Library

During initialization, AMU asks for the project type:

| Feature | Program (CLI Application) | Library |
|:---|:---|:---|
| **`.gpr` declaration** | `project My_Project is` | `library project My_Project is` |
| **Library attributes** | None | `for Library_Name`, `Library_Dir`, `Library_Kind` |
| **`src/` entry point** | `src/main.adb` (`procedure Main`) | **No `main.adb`** (library packages only) |
| **`alire.toml` manifest** | Includes `executables = ["..."]` | No `executables` (pure library) |
| **`make run` command** | Runs the app via `alr run` | Automatically runs `example/` subproject (or points to `make test-aunit`) |

### Quartet of GNAT Configuration Pragmas (`.adc`)

AMU deploys cleanly separated pragma files in `data/configs/`:

1. **`project.adc` (Always active):**
   - `pragma Assertion_Policy (Check);` — enforces assertions and `Pre`/`Post` contracts.
   - `pragma Restrictions (No_Obsolescent_Features);` — blocks obsolete language features.
   - `pragma Restrictions (No_Entry_Calls_In_Elaboration_Code);` — secures elaboration.
   - `pragma Overflow_Mode (General => Minimized, Assertions => Eliminated);` — prevents false arithmetic overflows.
2. **`debug.adc` (debug / validation modes):**
   - `pragma Initialize_Scalars;` — initializes scalars with invalid/trap values to catch uninitialized reads.
   - `pragma Debug_Policy (Check);` — enables `pragma Debug (...)` statements.
3. **`release.adc` (release mode):**
   - `pragma Debug_Policy (Ignore);` — strips diagnostic debug statements in production builds.
4. **`spark.adc` (SPARK formal analysis):**
   - `pragma Unevaluated_Use_Of_Old (Allow);` — allows advanced `'Old` attributes in `Post` contracts.

---

## 🧭 Multi-Level Help and Education System

AMU provides 4 complementary documentation layers directly in your terminal:

```bash
make help             # [1] Grouped, color-coded command cockpit across sections [1]..[7]
make help-all         # [2] Complete alphabetical list of ALL 87 targets
make help-tui         # [3] Interactive fzf TUI browser with live preview
make help-all-paged   # [4] Continuous paged printout via less -RFX
```

Detailed per-module help is also available with parameter descriptions (`NAME=`, `DIR=`, `LEVEL=`, `FILE=`):
```bash
make help-init    # Initialization, modules, headers
make help-build   # Build profiles, cleanup, execution
make help-test    # AUnit, SPARK L1-L3, GNATcov
make help-utils   # Diagnostics (doctor), formatting, McCabe
make help-dump    # AI context dump subsystem
make help-git     # Sync and working branches
make help-amu     # Framework updates and status
```

### Lifecycle Guides (`workflow`)

AMU teaches good engineering habits through built-in workflow guides:

- **`make workflow` (alias: `make wf`)** — 4 main project lifecycle stages:
  1. *Start & Sync* (`git-getsync` -> `git-branch` -> `doctor`)
  3. *Quality Verification* (`test-aunit` -> `prove-l1` -> `verify` -> `coverage`)
  4. *Diagnostics & Release* (`dump-full` -> `metrics` -> `bump` -> `release`)
- **`make workflow-test` (alias: `make wft`)** — 4-level testing procedure:
  - *Level 1 (every few minutes):* `make syntax && make build && make test-aunit`
  - *Level 2 (before commit):* `make format-check && make build && make test-all`
  - *Level 3 (gate before merging to main):* `make verify`
  - *Level 4 (release audit):* `make verify && make prove-l3 && make coverage && make metrics && make stats`

---

## 📋 Make Targets Catalog (87 Targets (+ `example/` in Libraries))

### 🔹 [01-init] Project Initialization & Modules
| Command | Description |
|:---|:---|
| `make init-all` | Compound full setup: `setup-project` + `git-init` |
| `make setup-project` | Scaffolds project structure, `alire.toml`, `.gpr`, and templates |
| `make git-init` | Initializes Git (`main` branch) and installs `commit-msg` and `pre-push` hooks |
| `make gh-repo` | Creates remote GitHub repository via `gh` CLI (SSH) and pushes code |
| `make ide-setup` | Configures IDE profiles (JetBrains, VS Code/forks, Zed, GNAT Studio), plugins, and `post-install.txt` |
| `make update-headers` | Updates project author/email/GitHub/license (skips `amu/` and IDE) |
| `make header-ada` | Prepends standard 80-col project header to file (`FILE=path`) |
| `make git-reset` | Removes `.git` and resets version to 0.1.0 (`CONFIRM=1`) |

### 🔹 [02-build] Build, Execution & Cleanup
| Command | Description |
|:---|:---|
| `make build` | Development build (debug: `-O0`, symbols `-g`, assertions `-gnata`) |
| `make build-release` | Production build (`-O2`, inlining `-gnatn`, warnings as errors `-gnatwe`) |
| `make rebuild` | Clean rebuild from scratch: `clean` -> `build` |
| `make run` | Runs application via Alire (`alr run`) |
| `make run-bin` | Runs compiled binary directly from `bin/` |
| `make clean` | Removes `obj/`, `bin/`, `lib/`, `tests/obj/`, traces, and `.npp` files |
| `make clean-logs` | Removes log files `logs/*.log` |
| `make clean-reports` | Cleans generated reports in `dump-txt/reports/` |
| `make clean-all` | Deep cleanup including dumps and Alire `config/` |

### 🔹 [03-test] Unit Tests, SPARK Proofs & Coverage
| Command | Description |
|:---|:---|
| `make verify` | **Main quality gate:** `syntax` -> `rebuild` -> `build-release` -> `test-aunit` -> `prove-l2` |
| `make test-all` | Fast automated verification: `test-aunit` -> `prove-l1` |
| `make test-aunit` | Compiles and runs AUnit unit test harness (`tests/`) |
| `make test` | Runs AUnit unit tests (shortcut for `make test-aunit`) |
| `make prove-l1` | **SPARK Level 1:** Data Flow analysis (uninitialized reads, `Global`) |
| `make prove-l2` | **SPARK Level 2:** Mathematical proof of Absence of Run-Time Errors (*AoRTE*) |
| `make prove-l3` | **SPARK Level 3:** Full verification of functional `Pre`/`Post` contracts |
| `make coverage` | Code coverage analysis with AUnit (`GNATcov`, `stmt+decision`) |
| `make coverage-app` | Code coverage via manual application execution |
| `make coverage-summary`| Percentage coverage summary table |
| `make show-coverage` | Full-screen `fzf` TUI browser for `.xcov` coverage reports |

### 🔹 [04-utils] Diagnostics, Style, Metrics & SemVer
| Command | Description |
|:---|:---|
| `make check` | Safe Read-Only review: `doctor` -> `syntax` -> `format-check` |
| `make doctor` | Diagnoses system tools, Alire, GNAT toolchain, and platform SDK |
| `make syntax` | Fast Ada 2022 semantic and type check (`gnatc`) |
| `make format` | Automatic code formatting in `src/` and `tests/` via `gnatpp` (3 spaces, UTF-8) |
| `make format-check` | Read-Only style check (`-gnatyM120`, style warnings treated as errors) |
| `make metrics` | Code metrics and McCabe cyclomatic complexity (`gnatmetric`) |
| `make stats` | Combined Ada source and `data/` resource statistics |
| `make stats-ada` | Detailed line, comment, and SPARK unit statistics |
| `make stats-data` | File count and size statistics for `data/` |
| `make todos` | Scans `src/` and `tests/` for `TODO` and `FIXME` markers |
| `make package` | Archives project into a ZIP package in `dist/` |
| `make index-update` | Updates local Alire indexes (`alr index --update-all`) |
| `make gpr-info` | Prints Ada project units and dependencies via `gprls` |
| `make bump` | Bumps SemVer version in `VERSION`, `alire.toml`, `.cz.toml` (`LEVEL=patch|minor|major`) |
| `make release` | Full release: `verify` -> `bump` -> `git commit` -> `git tag` (`LEVEL=patch|minor|major`) |

### 🔹 [05-git] Daily Git Workflow
| Command | Description |
|:---|:---|
| `make git-fetch` | Previews new GitHub commits (read-only) |
| `make git-getsync` | Safe sync with GitHub on current branch (`pull --rebase`) |
| `make git-branch` | Creates and switches to a new working branch (`NAME=branch`) |
| `make git-push-inprogress` | Emergency WIP push skipping hooks (`--no-verify`; **blocked on main**) |
| `make git-status` (`gs`) | Compact Git status with color legend (`??`, `M `, ` M`, ` D`) |
| `make git-log` (`gl`) | Colorized graph of last 15 commits with authors and dates |
| `make git-clean-submodules`| Recursively resets and cleans all Git submodules |
| `make git-workhelp` | Educational multi-machine Git workflow guide |

### 🔹 [06-dump] AI Context Dump Subsystem
| Command | Description |
|:---|:---|
| `make dump` | Interactive menu for selecting project context dump (14 options) |
| `make dump-full` | Complete dump of `src/`, configs, and pragmas (`COMPACT=1` strips comments) |
| `make dump-list` | Dumps a custom list of paths pasted in terminal |
| `make dump-src` | Dumps application source (`KIND=all|ads|adb`) |
| `make dump-ads` / `adb` | Quick dump of `.ads` specs or `.adb` bodies only |
| `make dump-dir` | Dumps selected subdirectory in `src/` (`DIR=core`) |
| `make dump-tests` | Dumps AUnit test harness and test cases (`tests/`) |
| `make dump-src-data` | Combined dump of `src/` and `data/` |
| `make dump-data` | Dumps TOML, JSON, SQL, and Markdown files from `data/` |
| `make dump-editor` | Dumps editor configs (`.editorconfig`, `.clang-format`, `.cz.toml`, `.gitignore`) |
| `make dump-tree` / `tree-dir` | Dumps project file tree or directory layout |
| `make dump-makefile` | Dumps `Makefile` and all `amu/tools/*.mk` modules |
| `make dump-project` | Dumps docs and metadata (`README`, `ROADMAP`, `VERSION`, `alire.toml`) |
| `make dump-env` | Reports OS, hardware, shell, and toolchain versions |
| `make dump-headers` | Extracts Ada file headers for consistency audit |
| `make dump-clean` | Removes generated `dump-txt/` directory |

### 🔹 [07-help] Guides & Help
| Command | Description |
|:---|:---|
| `make help` | Main command cockpit grouped by topic |
| `make help-all` | Full alphabetical list of all Makefile targets |
| `make help-tui` | Full-screen interactive `fzf` documentation browser |
| `make help-all-paged` | Paged documentation printout via `less -RFX` |
| `make help-<module>` | Dedicated module help (`init`, `build`, `test`, `utils`, `dump`, `git`, `amu`) |
| `make workflow` (`wf`) | Guide to the 4 main project lifecycle stages |
| `make workflow-test` (`wft`)| Guide to the 4-level testing and verification procedure |

### 🔹 [08-amu] Framework Management Inside Project
| Command | Description |
|:---|:---|
| `make amu-info` | Context-aware summary of AMU, project, and OS (saved to `dump-txt/reports/`) |
| `make amu-doctor` | Diagnostics for AMU Engine itself (distinct from Ada `make doctor`) |
| `make amu-status` | Version, language, and SHA-256 checksum integrity audit |
| `make amu-update` | Updates AMU modules from GitHub (alias: `amu-upgrade`) |
| `make amu-reinstall` | Reinstalls tooling or switches language (`pl` ⟷ `en`) |
| `make amu-self-test` | Health self-test of AMU Engine and local customization audit |
| `make amu-workhelp` | Guide to the 3 AMU modes (`copy/clone`, `install`, `update`) |
| `make amu-new` | Creates/clones new project with AMU (alias: `amu-clone`) |
| `make amu-global-install` | Installs global `amu` CLI and `~/.amu/` cache |
| `make amu-global-uninstall` | Removes global `amu` CLI and `~/.amu/` cache |
| `make amu-clone` | Clones AMU to a new project from within Engine (`DEST=path`) |
| `make amu-config-update` | Configures update check interval (7/14/30 days or off) |

---

## 🛡 Git Discipline and Multi-Machine Workflow

AMU enforces high Git standards to protect project stability:

1. **Sanctity of `main`:** Code on `main` must always compile without warnings, pass all AUnit tests, and pass at least SPARK Level 1 proofs.
2. **`commit-msg` Hook (Conventional Commits):**
   Enforces commit format `prefix: description`. Allowed prefixes:
   `add`, `fix`, `docs`, `test`, `refactor`, `style`, `perf`, `build`, `ci`, `chore`, `revert`, `release`, `bump`.
3. **`pre-push` Hook (Read-Only Quality Gate):**
   Automatically runs `make check && make test-all` before pushing to `origin/main`. Pushes with semantic errors or failing tests are blocked.
4. **Safe Working Branches (`make git-branch`):**
   All risky refactorings and new features are developed on `feat/*` or `fix/*` branches.
5. **Multi-Machine Sync (`make git-getsync`):**
   Before starting work on a second machine, sync cleanly using `make git-getsync` (`git pull --rebase`).
6. **Emergency WIP Transfer (`make git-push-inprogress`):**
   Pushes unfinished work with `--no-verify`. Works **only on working branches** — `main` is strictly protected.

---

## 🤖 AI Context Dump Subsystem (`dump-txt/`)

AMU includes a dedicated subsystem for preparing clean, noise-free context for Large Language Models (LLMs / AI):

- **Zero compiler noise:** Automatically excludes `obj/`, `bin/`, `alire/`, `lib/`, `.git`, and IDE files.
- **Size & token audit:** Immediately reports line count, size, and estimated AI tokens:
```text
    Output file   : dump-txt/snapshots/full.txt
    Line count    : 842 | Size: 34.2 KB | Est. AI tokens: ~5894
```
- **Header template included:** Prepends the project's 80-char Ada header template so AI generates files with matching metadata.
- **Compact mode (`COMPACT=1`):** Strips comments and blank lines, reducing token usage by 30–40%:
```bash
make dump-full COMPACT=1
```

---

## 📄 License & Author

| Attribute | Details |
| :--- | :--- |
| **Project** | **Ada Makefile Utils Framework (AMU Builder)** · `v3.1.0` |
| **Author** | PyCoder Gabryl *(PyCoder Labs)* |
| **E-mail** | `pycoder.gabryl@gmail.com` |
| **GitHub** | [github.com/PyCoder-Gabryl/ada-makefile-utils](https://github.com/PyCoder-Gabryl/ada-makefile-utils) |
| **License** | [Apache License 2.0](LICENSE) · [Polish Info Translation](LICENSE_PL.md) · [NOTICE](NOTICE) |
| **OS Support** | macOS (Apple Silicon / Intel) · Linux *(Windows: Work In Progress)* |

