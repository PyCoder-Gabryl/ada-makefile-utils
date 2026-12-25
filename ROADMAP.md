<p align="right">🇵🇱 <strong>Polski</strong> &nbsp;|&nbsp; <a href="ROADMAP_EN.md">🇬🇧 English</a></p>

# Roadmapa rozwoju — Ada Makefile Utils Framework (AMU Builder)

<p align="center">
  <a href="VERSION"><img src="https://img.shields.io/badge/Version-3.7.0-brightgreen.svg?style=for-the-badge" alt="Version 3.7.0"></a>
  <a href="https://learn.adacore.com/"><img src="https://img.shields.io/badge/Ada-2022-blue.svg?style=for-the-badge&logo=ada" alt="Ada 2022"></a><br>
  <a href="https://www.adacore.com/about-spark"><img src="https://img.shields.io/badge/SPARK-Formally_Proven-green.svg?style=for-the-badge" alt="SPARK"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-Apache_2.0-orange.svg?style=for-the-badge" alt="Apache 2.0"></a>
</p>

> Dokument zawiera wyłącznie **otwarte kierunki rozwoju** po wydaniu `v3.7.0`.
> Zrealizowane kamienie milowe (`v1.0.0` – `v3.7.0`) znajdują się w katalogu [`CHANGELOG/`](CHANGELOG/).

---

## 🧭 Pozostałe ścieżki badawczo-rozwojowe

* **Ścieżka D (`make bench`):** mikrobenchmarki wydajnościowe oparte o `Ada.Real_Time`.
* **Ścieżka F (Pełne wsparcie Windows — WIP):** PowerShell / MSYS2, `.exe`, `sha256sum`, flagi linkera i CI na `windows-latest` *(obecnie priorytetem są macOS i Linux)*.
* **Ścieżka G (`vendor/` v2 & testy live GUI):** opcjonalny tryb `git submodule` (`--mode submodule`) oraz testy kompilacji live w `tests-amu/` dla bibliotek **GUI** (`ada_gui`, `gnoga`, `sdlada`).
* **Ścieżka J (Embedded / Bare-Metal — długofalowa):** lekki profil dla mikrokontrolerów ARM Cortex-M / RP2040 / ESP32-C3 (`light` / `light-tasking`, bez `Ada.Text_IO`, czysty rdzeń `spark`).

* **Ścieżka L (Dokończenie audytu `v3.8.0` — synchronizacja i walidacja):**
  * synchronizacja `amu-install.sh` / `amu-clone.sh` między `amu-builder/` a `amu-engine/{pl,en}/engine/scripts/` (usunięcie starych kopii z `ssl.CERT_NONE`),
  * ścisłe pętle walidacji promptów, spójne odstępy/kolory, opcja `[7]` (`check_vendor_updates`) w `amu-config-update.py`, polskie prompty w `update-project-meta.py` oraz usunięcie fallbacków `3.0.0`,
  * testy w `tests-amu/` dla `amu-clone.sh`, negatywnej walidacji promptów i `make test-live` (`en`), następnie wydanie `v3.8.0`.

---

## ⚖️ Zasady kwalifikacji nowych funkcji

1. **Zero narzutu na czas codziennego budowania** — narzędzia nie spowalniają `make build` / `make test`.
2. **Przenośność** — priorytet macOS i Linux, docelowo Windows.
3. **Pełna parzystość PL / EN** — weryfikowana przez `make check-parity`.
4. **Zasada *fail-safe*** — brak narzędzia opcjonalnego nie blokuje kompilacji ani testów.

---

## 📄 Licencja i autor

| Atrybut | Szczegóły |
| :--- | :--- |
| **Projekt** | **Ada Makefile Utils Framework (AMU Builder)** · `v3.7.0` |
| **Autor** | PyCoder Gabryl *(PyCoder Labs)* |
| **E-mail** | `pycoder.gabryl@gmail.com` |
| **GitHub** | [github.com/PyCoder-Gabryl/ada-makefile-utils](https://github.com/PyCoder-Gabryl/ada-makefile-utils) |
| **Licencja** | [Apache License 2.0](LICENSE) · [Tłumaczenie PL](LICENSE_PL.md) · [NOTICE](NOTICE) |
| **Wsparcie OS** | macOS (Apple Silicon / Intel) · Linux *(Windows: WIP)* |
