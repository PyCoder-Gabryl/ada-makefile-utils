<p align="right"><a href="ROADMAP.md">🇵🇱 Polski</a> &nbsp;|&nbsp; 🇬🇧 <strong>English</strong></p>

# Development Roadmap — Ada Makefile Utils Framework (AMU Builder)

<p align="center">
  <a href="VERSION"><img src="https://img.shields.io/badge/Version-3.9.1-brightgreen.svg?style=for-the-badge" alt="Version 3.9.1"></a>
  <a href="https://learn.adacore.com/"><img src="https://img.shields.io/badge/Ada-2022-blue.svg?style=for-the-badge&logo=ada" alt="Ada 2022"></a><br>
  <a href="https://www.adacore.com/about-spark"><img src="https://img.shields.io/badge/SPARK-Formally_Proven-green.svg?style=for-the-badge" alt="SPARK"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-Apache_2.0-orange.svg?style=for-the-badge" alt="Apache 2.0"></a>
</p>

> This document lists **only open development tracks** after `v3.9.1`.
> Completed milestones (`v1.0.0` – `v3.9.1`) are archived in [`CHANGELOG/`](CHANGELOG/).

---

## 🧭 Remaining R&D Exploration Tracks

* **Track A (Full Windows support — WIP):** PowerShell / MSYS2, `.exe`, `sha256sum`, linker flags, and `windows-latest` CI *(targeted via GitHub Actions `windows-latest` runner)*.
* **Track B (AUnit 28+ API migration):** once `AUnit.Test_Info` (`Package_Name`, `Location`, `Suffix`) stabilizes in the Alire index, migrate `tests/` templates and drop the `/=27.0.0 & <28.0.0` constraint.
* **Track C (`amu-spark-summary.py`):** fix `gnatprove.out` parser reporting `0 | 0 | 0 | 0` despite proved checks on some `gnatprove` versions (caught on `chron-ada`: 42 checks proved).
* **Track D (`make alr-tree`):** new `04-utils.mk` target wrapping `alr show --tree` to inspect dependencies, pins, and Alire environment settings.
* **Track E (Agent-friendly concise mode — `QUIET=1`):** optional quiet output mode across all AMU Engine targets (suppressing `Compile [Ada] ...` noise, printing errors/warnings only plus optional `errors_only.txt`).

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
| **Project** | **Ada Makefile Utils Framework (AMU Builder)** · `v3.9.1` |
| **Author** | PyCoder Gabryl *(PyCoder Labs)* |
| **E-mail** | `pycoder.gabryl@gmail.com` |
| **GitHub** | [github.com/PyCoder-Gabryl/ada-makefile-utils](https://github.com/PyCoder-Gabryl/ada-makefile-utils) |
| **License** | [Apache License 2.0](LICENSE) · [Polish Info Translation](LICENSE_PL.md) · [NOTICE](NOTICE) |
| **OS Support** | macOS (Apple Silicon / Intel) · Linux *(Windows: WIP)* |
