<!--
================================================================================
PROJECT:          Ada Makefile Utils Framework (AMU Builder)
AUTHOR:           PyCoder Gabryl
EMAIL:            pycoder.gabryl@gmail.com
GITHUB:           https://github.com/PyCoder-Gabryl/ada-makefile-utils
LICENSE:          Apache License 2.0
--------------------------------------------------------------------------------
DESCRIPTION:      Plan rozwoju i przyszłe kierunki prac AMU Framework (PL).
--------------------------------------------------------------------------------
PATH:             ROADMAP.md
CREATED:          2026-12-14
================================================================================
-->

<p align="right">🇵🇱 <strong>Polski</strong> &nbsp;|&nbsp; <a href="ROADMAP_EN.md">🇬🇧 English</a></p>

# Roadmapa rozwoju — Ada Makefile Utils Framework (AMU Builder)

<p align="center">
  <a href="VERSION"><img src="https://img.shields.io/badge/Version-2.4.0-brightgreen.svg?style=for-the-badge" alt="Version 2.4.0"></a>
  <a href="https://learn.adacore.com/"><img src="https://img.shields.io/badge/Ada-2022-blue.svg?style=for-the-badge&logo=ada" alt="Ada 2022"></a><br>
  <a href="https://www.adacore.com/about-spark"><img src="https://img.shields.io/badge/SPARK-Formally_Proven-green.svg?style=for-the-badge" alt="SPARK"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-Apache_2.0-orange.svg?style=for-the-badge" alt="Apache 2.0"></a>
</p>


> Dokument zawiera wyłącznie **planowane prace i otwarte kierunki rozwoju** AMU Framework.
> Historia zrealizowanych kamieni milowych (`v1.0.0` – `v2.4.0`) znajduje się w katalogu [`CHANGELOG/`](CHANGELOG/).

---

## 🚀 Wydanie `v3.0.0` — Reorganizacja architektury i konfiguracje wielo-IDE

1. **Podział głównych katalogów repozytorium (i cache `~/.amu/`):**
   * `scripts/` -> `amu-builder/` (narzędzia Buildera, instalatora, CLI i testów)
   * `pl/`, `en/` -> `amu-engine/pl/` oraz `amu-engine/en/` (z wykorzystaniem ochrony skoku `MAJOR` przy migracji z `2.x`)
2. **Segregacja warstw wewnątrz `amu-engine/{pl,en}/`:**
   * `engine/` — czysty silnik automatyzacji Make (`tools/`), skrypty silnika, hooki Git, `misc/`
   * `ada-init/` — szablony inicjalizacji projektów Ada 2022 (`*.gpr.tpl`, `*.adc.tpl`, `alire.toml.tpl`, `src/`, `tests/` AUnit)
   * `ide/` — oddzielenie plików ogólnych (`.gitignore`, `.editorconfig`, `.cz.toml`, CI/CD) od profili konkretnych edytorów
3. **Wieloprofilowe wsparcie IDE + weryfikacja/instalacja wtyczek (macOS i Linux):**
   * Wybór docelowych IDE przy instalacji (zaraz po wyborze języka) oraz przez nowy cel **`make ide-setup`** w Engine (szczegółowo opisany w `make help` / `make help-init`):
     * **JetBrains** (IntelliJ IDEA / CLion): `.editorconfig` + `.idea/runConfigurations/*.xml` (także w samym AMU Builderze)
     * **VS Code i forki** (`code`, **Cursor**, **Antigravity IDE**, `windsurf`, `codium`): `.vscode/` + wykrywanie CLI i opcjonalna instalacja wtyczki `AdaCore.ada`
     * **Zed**: `.zed/` + sprawdzanie wtyczki `ada` i propozycja wpisu w `~/.config/zed/settings.json`
     * **GNAT Studio**: konfiguracja `package Ide` w `*.gpr`
     * **Helix** (`.helix/languages.toml`), **Kate** (`.kateproject` + LSP w `postinstall.txt`), **Sublime Text** (`*.sublime-project`)
     * **Vim / Neovim** (`.editorconfig` + LSP), **Emacs** (`.dir-locals.el`) oraz **Pulsar**
   * **Raport poinstalacyjny `dump-txt/reports/postinstall.txt`:** gdy czegoś nie da się automatycznie zainstalować, instalator informuje co zrobić ręcznie i zapisuje pełną instrukcję w `dump-txt/reports/postinstall.txt`.
4. **Rozszerzenia zrzutów Buildera:** `make dump-diff` (zrzut `git diff`) oraz opcja `CLIP=1` (`pbcopy` na macOS).

---

## 🧭 Ścieżki badawczo-rozwojowe (Eksploracja)

* **Ścieżka A (`sanitized`):** czwarty profil kompilacji GPRbuild z `AddressSanitizer` / `UBSan`.
* **Ścieżka B (Podtypy Programu i archetypy):** wybór przy inicjalizacji między **Terminal CLI**, **Terminal TUI ANSI**, **GUI** (opcjonalna instalacja biblioteki przez Alire) oraz **Czysta domena SPARK**.
* **Ścieżka C (`make doc`):** automatyczna dokumentacja API ze specyfikacji `.ads` do HTML/Markdown.
* **Ścieżka D (`make bench`):** mikrobenchmarki oparte o `Ada.Real_Time`.
* **Ścieżka E (`make alr-check`):** walidacja skrzynki przed publikacją w Alire (`alr publish --dry-run`).
* **Ścieżka F (Pełne wsparcie Windows — WIP):** dopracowanie PowerShell / MSYS2, `.exe`, `sha256sum`, linkera i CI na `windows-latest` *(obecnie priorytetem są macOS i Linux)*.
* **Ścieżka G (Biblioteka + wbudowane `example/` z `SCOPE=example`):** wspólne repozytorium dla pakietu Ada i aplikacji konsumenta w `example/` obsługiwane jednym parametrem kontekstu w `make` bez duplikacji celów.

---

## 🏁 Etap końcowy (po `v3.0.0`) — Audyt historyczny `teneb-makefile`

* Porównanie finalnych modułów AMU z oryginalnym systemem `make/` i `make-tools/` z projektu Teneb w celu upewnienia się, że żadna użyteczna funkcja nie została pominięta ani przekłamana.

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
| **Projekt** | **Ada Makefile Utils Framework (AMU Builder)** · `v2.4.0` |
| **Autor** | PyCoder Gabryl *(PyCoder Labs)* |
| **E-mail** | `pycoder.gabryl@gmail.com` |
| **GitHub** | [github.com/PyCoder-Gabryl/ada-makefile-utils](https://github.com/PyCoder-Gabryl/ada-makefile-utils) |
| **Licencja** | [Apache License 2.0](LICENSE) · [Tłumaczenie PL (informacyjne)](LICENSE_PL.md) · [NOTICE](NOTICE) |
| **Wsparcie OS** | macOS (Apple Silicon / Intel) · Linux *(Windows: w fazie rozwojowej / WIP)* |
