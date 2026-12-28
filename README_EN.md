<!--
================================================================================
PROJECT:          Ada Makefile Utils Framework (AMU Builder)
AUTHOR:           PyCoder Gabryl
EMAIL:            pycoder.gabryl@gmail.com
GITHUB:           https://github.com/PyCoder-Gabryl/ada-makefile-utils
LICENSE:          Apache License 2.0
--------------------------------------------------------------------------------
DESCRIPTION:      Main documentation and tutorial for AMU v3.9.1 (EN).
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
  <a href="VERSION"><img src="https://img.shields.io/badge/Version-3.9.1-brightgreen.svg?style=for-the-badge" alt="Version 3.9.1"></a><br>
  <a href="#-requirements--platforms"><img src="https://img.shields.io/badge/Platform-macOS_%7C_Linux_(Win_WIP)-lightgrey.svg?style=for-the-badge" alt="Platform"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-Apache_2.0-orange.svg?style=for-the-badge" alt="Apache 2.0"></a>
</p>

> **AMU** is a complete engineering kit for **Ada 2022** and **SPARK**: it combines **Builder** (source framework and installer), a **5-profile project wizard** (`CLI`, `TUI`, `GUI`, `SPARK`, `Library`), **Engine** (**111 Make targets** across `00..10.mk`), and a **local `vendor/` library manager** with backups and rollback.

---

## How It All Fits Together (Big Picture)

The same thin `Makefile` automatically detects whether you are inside the **AMU Builder** repo (`.amu-repo` exists) or inside an **installed Ada project** (**AMU Engine**):

```mermaid
flowchart LR
    B["AMU Builder<br/>(source repo with .amu-repo)"] --> I["Installer / amu CLI<br/>(amu-install.sh, amu-clone.sh, amu-migrate.py, amu-attach.py)"]
    I --> E["Ada Project + AMU Engine<br/>(Makefile + amu/tools/00..10.mk)"]
    I --> M["Offline guides<br/>(docs/en/* -> amu/misc/)"]
    E --> S["amu-setup.py Wizard<br/>(CLI / TUI / GUI / SPARK / Library)"]
    S --> V["vendor/ Manager<br/>(amu-vendor*.py + vendor-lock.toml)"]
```

* **AMU Builder** (`amu-builder/` + `amu-engine/`): develop, self-test (`make test-pl`, `make test-en`, `make check-parity`), and install the framework.
* **Installer & Initializer**: installs `amu/` (with SHA-256 checksums) and copies only the chosen language guides from `docs/en/` (or `docs/pl/`) **into `amu/misc/`** — never polluting your Ada project's `doc/` directory.
* **AMU Engine**: lives under `amu/` inside your project; provides daily builds, AUnit tests, SPARK proofs (`gnatprove`), `GNATcov`, IDE setup, AI dumps (`dump-txt/`), Git hooks, and `make vendor-*`.

---

## Quick Start (3 Paths)

### Path A — Global `amu` CLI (Recommended)
```bash
# Once per machine (inside AMU repo):
make amu-global-install

# Then from anywhere on disk:
amu config                  # default author, email, GitHub in ~/.amu/user-config.toml
amu new ../my-project       # fetches AMU, runs installer and 5-profile wizard
amu install ../my-project   # installs or integrates AMU into an existing project
amu update ../my-project    # updates or migrates v0-v2 -> v3 (--dry-run)
amu migrate ../my-project   # alias for update on incompatible migrations
```

### Path B — Clone from the AMU Repo
```bash
make amu-clone DEST=../my-project
```

### Path C — Attach to an Existing Ada Project
```bash
bash amu-builder/amu-install.sh /path/to/existing/project
# Or quiet install via TOML preset (template: amu-builder/amu-install.toml.example):
bash amu-builder/amu-install.sh ../my-project --quiet --config preset.toml
```
*(Runs `amu-attach.py`: backs up legacy `Makefile`/`*.mk` and safely merges `.gitignore`.)*

### First Daily Loop
```bash
cd ../my-project
make check        # doctor + syntax + format-check (Read-Only)
make build        # debug build (-O0, -g, -gnata, -gnato)
make test-aunit   # AUnit unit tests
make prove-l1     # SPARK data-flow analysis
make run          # run application (run TUI apps in an interactive terminal)
```

---

## Installer & 5-Profile Wizard (`make setup-project`)

```mermaid
flowchart TD
    A["make amu-install / amu new"] --> B["1. Language (pl / en) + IDE profile (amu-ide.py)"]
    B --> C["2. Copy amu/ + docs/pl or docs/en to amu/misc/ + SHA-256"]
    C --> D["3. Makefile + optional setup-project (amu-setup.py)"]
    D --> P1["[1] CLI Program<br/>optional: AnsiAda / Termicap"]
    D --> P2["[2] TUI Program<br/>Flyology TUI / Ncursesada / AnsiAda / ANSI"]
    D --> P3["[3] GUI Program<br/>Ada_GUI / Gnoga / SDLAda / ASFML / AICWL"]
    D --> P4["[4] Pure SPARK Domain<br/>src/main.adb + src/core/ (zero I/O, no ada_toml)"]
    D --> P5["[5] Ada Library<br/>library project + example/"]
    P2 --> V["Two-step picker: add Termicap?<br/>vendor/ or Alire index or custom GitHub URL"]
```

* **`CLI` profile:** lightweight console app, zero extra libs by default; optional `ansiada`, `termicap`, or custom GitHub URL.
* **`TUI` profile:** two-step picker — primary engine (`flyology_tui` recommended for games, `ncursesada` defaulting to Alire index, `ansiada`, or raw Ada `none`), then optional `termicap`. Auto `make run` at installer step `[5/5]` is skipped safely for `PROFILE=tui`.
* **`SPARK` profile:** always `src/main.adb` + `src/core/` with `pragma SPARK_Mode (On);`, zero I/O, and no `ada_toml` — ready for `make prove-l1..l3`.
* **`Library` profile:** `library project` without `main.adb`, paired with `example/` (`09-example.mk`).
* **Custom profiles (`~/.amu/custom-profiles/<name>/`):** drop optional `profile.toml` + `src/*.tpl` and select via `PROFILE=custom:<name>`.
* **Non-interactive mode (CI/tests):** `PROFILE=cli|tui|gui|spark|library`, `TUI_ENGINE=`, `TERMICAP=`, `VENDOR_URL=`, `VENDOR_MODE=vendor|alire`, `OFFLINE_VENDOR=1`, `AUTO=1`.

---

## External Library Manager (`vendor/`)

```mermaid
flowchart LR
    ADD["make vendor-add<br/>(catalog or GitHub URL)"] --> PRE["Preflight<br/>(alr, gnat, m4, cc, OS)"]
    PRE --> VEN["vendor/&lt;crate&gt;/ (no .git)<br/>+ vendor-lock.toml + [[pins]] + with"]
    VEN --> CHK["make vendor-check<br/>(or passive every N days)"]
    CHK --> UPD["make vendor-update<br/>(staging + diff + confirm)"]
    UPD --> BKP["dump-txt/backup/vendor/<br/>(safe snapshot of previous version)"]
    UPD --> TEST["make check && make build"]
    TEST -->|broken| RB["make vendor-rollback"]
    TEST -->|OK| CLN["make vendor-backup-clean"]
```

* **Why `vendor/`?** Sources live locally in `vendor/<crate>/` **with inner `.git/` stripped**, so pushing to your own GitHub works cleanly and GitHub Linguist won't skew your repo's language stats.
* **Why is `flyology_tui` vendored while `ncursesada` defaults to `alire`?** `flyology_tui` is not in the Alire index yet, while `Blady-Com/ncurses` is a large C mirror requiring `m4` and `cc` — Alire index is lighter by default (full `vendor/` remains optional).
* **Periodic checks:** `check_vendor_updates = true` in `amu/config-amu/amu-config.toml` runs fail-safe checks alongside `amu-check-update.py` (TTY only, zero traffic when no `vendor-lock.toml` exists).

---

## Top 15 Daily Commands (full 109-target catalog in `docs/en/COMMANDS.md`)

| Command | Description |
| :--- | :--- |
| `make help` / `make help-tui` | Command cockpit / `fzf` browser |
| `make wf` / `make wft` | Lifecycle and 4-level testing guides |
| `make check` | `doctor` + `syntax` + `format-check` (Read-Only) |
| `make build` / `make build-release` | Debug / release build (`-O2 -gnatwe`) |
| `make test-aunit` / `make test-all` | AUnit tests / AUnit + SPARK L1 |
| `make prove-l1` / `prove-l2` / `prove-l3` | SPARK proofs + `Proved/Flow/Unproved/Timeout` summary table |
| `make verify` | Quality gate before `main` |
| `make coverage` / `make show-coverage` | `GNATcov` coverage and `.xcov` viewer |
| `make ide-setup` | JetBrains, VS Code (and forks), Zed, GNAT Studio, Helix, Kate, Sublime Text, Vim/Neovim, Emacs, Pulsar profiles |
| `make git-branch` / `make git-getsync` | Feature branches and `pull --rebase` sync |
| `make dump-full COMPACT=1` | AI context dump (skips `obj/`, `bin/`, `vendor/`) |
| `make vendor-add` / `make vendor-list` | Add libraries (catalog/URL) and inspect status |
| `make vendor-check` / `make vendor-update` | Check upstream and update `vendor/` safely |
| `make vendor-rollback` / `vendor-backup-clean` | Restore previous version and prune old backups |
| `make amu-status` / `make amu-update` | SHA-256 audit and self-update `amu/` |

---

## FAQ

1. **I picked `[0]` (no libraries) at init — can I add one later?**
   Yes: run `make vendor-add` (catalog menu) or `make vendor-add URL=https://github.com/owner/repo`.
2. **Where do AMU docs from `docs/` go inside an Ada project?**
   Into **`amu/misc/`** (only your selected language: `docs/en/*` or `docs/pl/*`). Your project's `doc/` directory stays untouched.
3. **Does `termicap` have special requirements?**
   Yes — it depends on `sparklib`, which requires **`GNAT >= 16`**. Preflight verifies this before downloading.
4. **What if `make vendor-update` breaks compilation?**
   On the same machine run `make vendor-rollback` (restores from `dump-txt/backup/vendor/`). On another machine use `git revert` / `git checkout`.
5. **Why can't Dock-launched IDEs on macOS find `alr`?**
   GUI apps don't inherit shell `PATH` — add `~/.alire/bin` to `PATH` / `launchctl`. `dump-txt/reports/post-install.txt` notes this automatically.
6. **How do I switch AMU language between `en` and `pl`?**
   Run `make amu-reinstall` inside your project — `src/`, `tests/`, `data/`, and `vendor/` stay untouched.
7. **How do I safely upgrade a legacy `v0.x`/`v1.x`/`v2.x` project to `v3.9.1`?**
   Run `amu update /path/to/project --dry-run`, review both listings, then run `amu update /path/to/project` (full backup + Git safety checkpoint).

---

## Repository Layout & Deep Guides

```text
ada-makefile-utils/
├── Makefile                  # Thin entry point (Builder vs Engine)
├── VERSION                   # 3.9.1
├── CHANGELOG/                # Release history (changelog-1.0.0.txt .. 3.9.1.txt)
├── docs/
│   ├── pl/                   # Polish guides (COMMANDS.md, GUIDE_VENDOR.md, GUIDE_WORKFLOW.md)
│   └── en/                   # English 1:1 equivalents
├── amu-builder/              # Source tools, installer (--quiet/--config), IDE, attach, dump
├── tests-amu/                # Modular self-test suite (make test-suite / make test-live)
└── amu-engine/
    ├── pl/                   # Polish engine (00..10.mk, amu-setup.py, amu-vendor*.py, profiles/, ide/)
    └── en/                   # 100% AST and Make-target parity with pl/
```

* **Full 109-target catalog:** [docs/en/COMMANDS.md](docs/en/COMMANDS.md)
* **`vendor/` guide:** [docs/en/GUIDE_VENDOR.md](docs/en/GUIDE_VENDOR.md)
* **Engine workflow guide (profiles, tests, Git, IDE, AI):** [docs/en/GUIDE_WORKFLOW.md](docs/en/GUIDE_WORKFLOW.md)
* **Upcoming roadmap (open R&D tracks):** [ROADMAP_EN.md](ROADMAP_EN.md)

---

## 🖥 Requirements & Platforms

* **Fully supported:** **macOS** (ARM64 / Intel) and **Linux**.
* **WIP:** **Windows** (see [ROADMAP_EN.md](ROADMAP_EN.md)).
* **Toolchain:** `alr` (2.1+), `gnat` (13–16; `16+` for `termicap`), `gprbuild`, `git`, `python3` (3.10+), `make`; optional: `gnatprove`, `gnatcov`, `gnatpp`, `gnatmetric`, `m4`, `cc`, `gh`, `fzf`.

---

## 📄 License & Author

| Attribute | Details |
| :--- | :--- |
| **Project** | **Ada Makefile Utils Framework (AMU Builder)** · `v3.9.1` |
| **Author** | PyCoder Gabryl *(PyCoder Labs)* |
| **E-mail** | `pycoder.gabryl@gmail.com` |
| **GitHub** | [github.com/PyCoder-Gabryl/ada-makefile-utils](https://github.com/PyCoder-Gabryl/ada-makefile-utils) |
| **License** | [Apache License 2.0](LICENSE) · [Polish Info Translation](LICENSE_PL.md) · [NOTICE](NOTICE) |
| **OS Support** | macOS (Apple Silicon / Intel) · Linux *(Windows: WIP)* |
