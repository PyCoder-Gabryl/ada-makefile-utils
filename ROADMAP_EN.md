<p align="right"><a href="ROADMAP.md">🇵🇱 Polski</a> &nbsp;|&nbsp; 🇬🇧 <strong>English</strong></p>

# Development Roadmap — Ada Makefile Utils Framework (AMU Builder)

<p align="center">
  <a href="VERSION"><img src="https://img.shields.io/badge/Version-3.0.3-brightgreen.svg?style=for-the-badge" alt="Version 3.0.0"></a>
  <a href="https://learn.adacore.com/"><img src="https://img.shields.io/badge/Ada-2022-blue.svg?style=for-the-badge&logo=ada" alt="Ada 2022"></a><br>
  <a href="https://www.adacore.com/about-spark"><img src="https://img.shields.io/badge/SPARK-Formally_Proven-green.svg?style=for-the-badge" alt="SPARK"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-Apache_2.0-orange.svg?style=for-the-badge" alt="Apache 2.0"></a>
</p>

> This document lists **planned work and upcoming exploration tracks** after `v3.0.3`.
> Completed release history (`v1.0.0` – `v3.0.3`) is archived in [`CHANGELOG/`](CHANGELOG/).

---

## 🚀 Release `v3.1.0` — CLI/TUI/GUI Wizard & Local `vendor/` Library Manager

* Application profile selection on init (**Terminal CLI**, **Terminal ANSI TUI**, **GUI**, **Pure SPARK Domain**) + `[0] No external libraries` or curated library picker with OS tags `[macOS | Linux | Windows]` (`flyology_tui`, `ncursesada`, `Ada_GUI`, `Gnoga`, `GtkAda`, `AICWL`, `SDLAda`, `ASFML`, `GWindows`/`JEWL`).
* Local cloning and wiring into `vendor/` (`[[pins]]` in `alire.toml`, safe pushing to your own GitHub without touching upstream).
* Local library update manager (`make vendor-check` / `vendor-update` / `vendor-rollback`): shows project page and release notes, saves backup in `dump-txt/backup/`, supports instant rollback on breakage, and integrates optionally with AMU update checks.

---

## 🚀 Upcoming `v3.x` Releases — Additional IDE Profiles

* Extend `amu-ide.py` and `ide/profiles/` with additional editors:
  * **Helix** (`.helix/languages.toml` + `ada_language_server`)
  * **Kate** (`.kateproject` + LSP snippet in `post-install.txt`)
  * **Sublime Text** (`*.sublime-project` + `LSP`)
  * **Vim / Neovim**, **Emacs** (`.dir-locals.el`), and **Pulsar**

---

## 🧭 R&D Exploration Tracks

* **Track A (`sanitized`):** fourth GPRbuild profile with `AddressSanitizer` / `UBSan`.
* **Track B1 (Terminal CLI):** lightweight console application profile (default).
* **Track B2 (Terminal ANSI TUI):** full-screen terminal UI template with optional locally vendored/submoduled TUI libraries.
* **Track B3 (GUI):** desktop GUI template with optional locally vendored/submoduled GUI libraries.
* **Track B4 (Pure SPARK Domain):** minimal I/O-free domain project focused on `gnatprove` formal verification.
* **Track C (`make doc`):** automatic API documentation generator from `.ads` specs to HTML/Markdown.
* **Track D (`make bench`):** microbenchmarks powered by `Ada.Real_Time`.
* **Track E (`make alr-check`):** crate audit before Alire Community Index publication (`alr publish --dry-run`).
* **Track F (Full Windows support — WIP):** PowerShell / MSYS2, `.exe`, `sha256sum`, linker flags, and `windows-latest` CI *(currently macOS & Linux are prioritized)*.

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
| **Project** | **Ada Makefile Utils Framework (AMU Builder)** · `v3.0.3` |
| **Author** | PyCoder Gabryl *(PyCoder Labs)* |
| **E-mail** | `pycoder.gabryl@gmail.com` |
| **GitHub** | [github.com/PyCoder-Gabryl/ada-makefile-utils](https://github.com/PyCoder-Gabryl/ada-makefile-utils) |
| **License** | [Apache License 2.0](LICENSE) · [Polish Info Translation](LICENSE_PL.md) · [NOTICE](NOTICE) |
| **OS Support** | macOS (Apple Silicon / Intel) · Linux *(Windows: Work In Progress)* |
