<p align="right"><a href="ROADMAP.md">🇵🇱 Polski</a> &nbsp;|&nbsp; 🇬🇧 <strong>English</strong></p>

# Development Roadmap — Ada Makefile Utils Framework (AMU Builder)

<p align="center">
  <a href="VERSION"><img src="https://img.shields.io/badge/Version-3.1.0-brightgreen.svg?style=for-the-badge" alt="Version 3.1.0"></a>
  <a href="https://learn.adacore.com/"><img src="https://img.shields.io/badge/Ada-2022-blue.svg?style=for-the-badge&logo=ada" alt="Ada 2022"></a><br>
  <a href="https://www.adacore.com/about-spark"><img src="https://img.shields.io/badge/SPARK-Formally_Proven-green.svg?style=for-the-badge" alt="SPARK"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-Apache_2.0-orange.svg?style=for-the-badge" alt="Apache 2.0"></a>
</p>

> This document lists **planned work and upcoming exploration tracks** after `v3.1.0`.
> Completed milestones (`v1.0.0` – `v3.1.0`, including CLI/TUI/SPARK wizard and `vendor/` subsystem) are archived in [`CHANGELOG/`](CHANGELOG/).

---

## 🚀 Release `v3.2.0` — GUI Profile, `sanitized` Build Mode & New IDE Profiles

* **GUI Profile (formerly Track B3):** desktop GUI starter template using `vendor/` (lightweight Ada libs) vs **Alire** index (heavier C bindings + `pkg-config`, `sdl2`, `gtk3` preflight), plus skipping auto `make run` at step `[5/5]`.
  * Verified in Alire index: `ada_gui`, `gnoga`, `aicwl`, `sdlada`, `asfml`, `gwindows` *(Windows)*.
  * Not standalone Alire crates (system/alternative handling): `GtkAda`, `JEWL`.
* **Fourth GPRbuild profile `sanitized` (formerly Track A):** `-fsanitize=address` / `-fsanitize=undefined` (verified supported on macOS ARM64 + `GNAT 16.1.0`).
* **New IDE Profiles** in `amu-ide.py` and `ide/profiles/`:
  * **Helix** (`.helix/languages.toml` + `ada_language_server`)
  * **Kate** (`.kateproject` + LSP snippet in `post-install.txt`)
  * **Sublime Text** (`*.sublime-project` + `LSP`)
  * **Vim / Neovim**, **Emacs** (`.dir-locals.el`), and **Pulsar**

---

## 🧭 R&D Exploration Tracks

* **Track C (`make doc`):** automatic API documentation from `.ads` specs (`gnatdoc`) to HTML/Markdown.
* **Track D (`make bench`):** microbenchmarks powered by `Ada.Real_Time`.
* **Track E (`make alr-check`):** pre-publish crate validation (`alr publish --dry-run`).
* **Track F (Full Windows support — WIP):** PowerShell / MSYS2, `.exe`, `sha256sum`, linker flags, and `windows-latest` CI *(macOS & Linux prioritized)*.
* **Track G (`vendor/` v2):**
  * `make vendor-remove LIB=x` (safe detach with backup and cleanup of `alire.toml` / `*.gpr`),
  * `tree_sha256` integrity hashes in `vendor-lock.toml` verified by `make amu-status` and `make doctor`,
  * live GitHub API Release Notes preview inside `make vendor-update`,
  * optional `git submodule` mode (`--mode submodule`) alongside `vendor/` and `alire`.
* **Track H (CI Matrix & Profile Tests):** automated compile checks for `cli`, `tui`, `spark` (with `gnatprove --level=1`), `library`, and offline `vendor/` mocks in PL and EN.
* **Track I (Internal Hygiene & Quality):**
  * profile-aware `alire.toml` header comment (omit `ada_toml` mention in `spark`) and `gnatprove` summary table,
  * `vendor/` health checks integrated into `make doctor`,
  * remove `ssl.CERT_NONE` workaround in `amu-check-update.py` (system CA + `curl` fallback),
  * automated Make-target-count verification (`00..10.mk`) vs docs inside `amu-check-parity.sh`.
* **Track J (Embedded / Bare-Metal — long-term):** lightweight profile for ARM Cortex-M / RP2040 / ESP32-C3 (`light` / `light-tasking`, no `Ada.Text_IO`, pure `spark` core).
* **Track K (Custom User Profiles — long-term):** `~/.amu/custom-profiles/` without modifying AMU core.

---

## ⚖️ Feature Qualification Rules

1. **Zero build-time overhead** — utility tooling never slows down `make build` / `make test`.
2. **Portability** — macOS and Linux first, Windows as target milestone.
3. **Full PL / EN parity** — verified by `make check-parity`.
4. **Fail-safe principle** — missing optional tools never block compilation or tests.

---

## 📄 License & Author

| Attribute | Details |
| :--- | :--- |
| **Project** | **Ada Makefile Utils Framework (AMU Builder)** · `v3.1.0` |
| **Author** | PyCoder Gabryl *(PyCoder Labs)* |
| **E-mail** | `pycoder.gabryl@gmail.com` |
| **GitHub** | [github.com/PyCoder-Gabryl/ada-makefile-utils](https://github.com/PyCoder-Gabryl/ada-makefile-utils) |
| **License** | [Apache License 2.0](LICENSE) · [Polish Info Translation](LICENSE_PL.md) · [NOTICE](NOTICE) |
| **OS Support** | macOS (Apple Silicon / Intel) · Linux *(Windows: WIP)* |
