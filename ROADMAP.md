<p align="right">🇵🇱 <strong>Polski</strong> &nbsp;|&nbsp; <a href="ROADMAP_EN.md">🇬🇧 English</a></p>

# Roadmapa rozwoju — Ada Makefile Utils Framework (AMU Builder)

<p align="center">
  <a href="VERSION"><img src="https://img.shields.io/badge/Version-3.1.0-brightgreen.svg?style=for-the-badge" alt="Version 3.1.0"></a>
  <a href="https://learn.adacore.com/"><img src="https://img.shields.io/badge/Ada-2022-blue.svg?style=for-the-badge&logo=ada" alt="Ada 2022"></a><br>
  <a href="https://www.adacore.com/about-spark"><img src="https://img.shields.io/badge/SPARK-Formally_Proven-green.svg?style=for-the-badge" alt="SPARK"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-Apache_2.0-orange.svg?style=for-the-badge" alt="Apache 2.0"></a>
</p>

> Dokument zawiera wyłącznie **planowane prace i otwarte kierunki rozwoju** po wydaniu `v3.1.0`.
> Zrealizowane kamienie milowe (`v1.0.0` – `v3.1.0`, w tym kreator CLI/TUI/SPARK i podsystem `vendor/`) znajdują się w katalogu [`CHANGELOG/`](CHANGELOG/).

---

## 🚀 Wydanie `v3.2.0` — Profil GUI, profil kompilacji `sanitized` i nowe IDE

* **Profil GUI (dawna ścieżka B3):** szablon aplikacji okienkowej z podziałem na `vendor/` (lekkie biblioteki Ada) oraz indeks **Alire** (cięższe wiązania C + preflight `pkg-config`, `sdl2`, `gtk3`), plus blokada automatycznego `make run` w kroku `[5/5]`.
  * Zweryfikowane w indeksie Alire: `ada_gui`, `gnoga`, `aicwl`, `sdlada`, `asfml`, `gwindows` *(Windows)*.
  * Brak samodzielnych skrzynek w indeksie Alire (obsługa alternatywna/systemowa): `GtkAda`, `JEWL`.
* **Czwarty profil kompilacji `sanitized` (dawna ścieżka A):** GPRbuild z `-fsanitize=address` / `-fsanitize=undefined` (zweryfikowane jako działające na macOS ARM64 + `GNAT 16.1.0`).
* **Nowe profile IDE** w `amu-ide.py` i `ide/profiles/`:
  * **Helix** (`.helix/languages.toml` + `ada_language_server`)
  * **Kate** (`.kateproject` + gotowa konfiguracja LSP w `post-install.txt`)
  * **Sublime Text** (`*.sublime-project` + `LSP`)
  * **Vim / Neovim**, **Emacs** (`.dir-locals.el`) oraz **Pulsar**

---

## 🧭 Ścieżki badawczo-rozwojowe

* **Ścieżka C (`make doc`):** automatyczna dokumentacja API ze specyfikacji `.ads` (`gnatdoc`) do HTML/Markdown.
* **Ścieżka D (`make bench`):** mikrobenchmarki oparte o `Ada.Real_Time`.
* **Ścieżka E (`make alr-check`):** walidacja skrzynki przed publikacją w Alire (`alr publish --dry-run`).
* **Ścieżka F (Pełne wsparcie Windows — WIP):** PowerShell / MSYS2, `.exe`, `sha256sum`, flagi linkera i CI `windows-latest` *(priorytet: macOS i Linux)*.
* **Ścieżka G (`vendor/` v2):**
  * `make vendor-remove LIB=x` (bezpieczne odpięcie biblioteki z backupem i czyszczeniem `alire.toml` / `*.gpr`),
  * sumy kontrolne `tree_sha256` w `vendor-lock.toml` weryfikowane przez `make amu-status` i `make doctor`,
  * podgląd prawdziwych Release Notes z GitHub API w `make vendor-update`,
  * opcjonalny tryb `git submodule` (`--mode submodule`) obok `vendor/` i `alire`.
* **Ścieżka H (Macierz CI i testy profili):** automatyczne testy kompilacji `cli`, `tui`, `spark` (z `gnatprove --level=1`), `library` i mock `vendor/` w PL i EN.
* **Ścieżka I (Higiena i jakość wewnętrzna):**
  * profilowanie komentarza nagłówkowego `alire.toml` (bez wzmianki o `ada_toml` w profilu `spark`) i tabela podsumowania `gnatprove`,
  * integracja diagnostyki `vendor/` w `make doctor`,
  * usunięcie `ssl.CERT_NONE` w `amu-check-update.py` (systemowe CA + fallback `curl`),
  * automatyczna weryfikacja zgodności liczby celów Make (`00..10.mk`) z dokumentacją w `amu-check-parity.sh`.
* **Ścieżka J (Embedded / Bare-Metal — długofalowa):** lekki profil dla ARM Cortex-M / RP2040 / ESP32-C3 (`light` / `light-tasking`, bez `Ada.Text_IO`, czysty rdzeń `spark`).
* **Ścieżka K (Własne profile użytkownika — długofalowa):** wsparcie dla `~/.amu/custom-profiles/` bez modyfikowania rdzenia AMU.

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
| **Projekt** | **Ada Makefile Utils Framework (AMU Builder)** · `v3.1.0` |
| **Autor** | PyCoder Gabryl *(PyCoder Labs)* |
| **E-mail** | `pycoder.gabryl@gmail.com` |
| **GitHub** | [github.com/PyCoder-Gabryl/ada-makefile-utils](https://github.com/PyCoder-Gabryl/ada-makefile-utils) |
| **Licencja** | [Apache License 2.0](LICENSE) · [Tłumaczenie PL](LICENSE_PL.md) · [NOTICE](NOTICE) |
| **Wsparcie OS** | macOS (Apple Silicon / Intel) · Linux *(Windows: WIP)* |
