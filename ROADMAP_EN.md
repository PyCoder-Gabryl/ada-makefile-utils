<p align="right"><a href="ROADMAP.md">🇵🇱 Polski</a> &nbsp;|&nbsp; 🇬🇧 <strong>English</strong></p>

# Development Roadmap — Ada Makefile Utils Framework (AMU Builder)

<p align="center">
  <a href="VERSION"><img src="https://img.shields.io/badge/Version-3.7.0-brightgreen.svg?style=for-the-badge" alt="Version 3.7.0"></a>
  <a href="https://learn.adacore.com/"><img src="https://img.shields.io/badge/Ada-2022-blue.svg?style=for-the-badge&logo=ada" alt="Ada 2022"></a><br>
  <a href="https://www.adacore.com/about-spark"><img src="https://img.shields.io/badge/SPARK-Formally_Proven-green.svg?style=for-the-badge" alt="SPARK"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-Apache_2.0-orange.svg?style=for-the-badge" alt="Apache 2.0"></a>
</p>

> This document lists **only open development tracks** after `v3.7.0`.
> Completed milestones (`v1.0.0` – `v3.7.0`) are archived in [`CHANGELOG/`](CHANGELOG/).

---

## 🧭 Remaining R&D Exploration Tracks

* **Track D (`make bench`):** performance microbenchmarks powered by `Ada.Real_Time`.
* **Track F (Full Windows support — WIP):** PowerShell / MSYS2, `.exe`, `sha256sum`, linker flags, and `windows-latest` CI *(macOS & Linux are currently prioritized)*.
* **Track G (`vendor/` v2 & live GUI tests):** optional `git submodule` mode (`--mode submodule`) plus live `tests-amu/` compile tests for **GUI** libraries (`ada_gui`, `gnoga`, `sdlada`).
* **Track J (Embedded / Bare-Metal — long-term):** lightweight profile for ARM Cortex-M / RP2040 / ESP32-C3 (`light` / `light-tasking`, no `Ada.Text_IO`, pure `spark` core).

* **Track L (Finish `v3.8.0` Audit — Script Sync & Prompt Validation):**
  * sync `amu-install.sh` / `amu-clone.sh` between `amu-builder/` and `amu-engine/{pl,en}/engine/scripts/` (drop stale copies carrying `ssl.CERT_NONE`),
  * strict prompt validation loops, consistent spacing/colors, `[7]` (`check_vendor_updates`) toggle in `amu-config-update.py`, localized prompts in `update-project-meta.py`, and remove stale `3.0.0` fallbacks,
  * expand `tests-amu/` for `amu-clone.sh`, negative prompt validation, and `make test-live` (`en`), then release `v3.8.0`.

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
| **Project** | **Ada Makefile Utils Framework (AMU Builder)** · `v3.7.0` |
| **Author** | PyCoder Gabryl *(PyCoder Labs)* |
| **E-mail** | `pycoder.gabryl@gmail.com` |
| **GitHub** | [github.com/PyCoder-Gabryl/ada-makefile-utils](https://github.com/PyCoder-Gabryl/ada-makefile-utils) |
| **License** | [Apache License 2.0](LICENSE) · [Polish Info Translation](LICENSE_PL.md) · [NOTICE](NOTICE) |
| **OS Support** | macOS (Apple Silicon / Intel) · Linux *(Windows: WIP)* |
