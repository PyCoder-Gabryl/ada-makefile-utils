<!--
================================================================================
PROJECT:          Ada Makefile Utils Framework (AMU Builder)
AUTHOR:           PyCoder Gabryl
EMAIL:            pycoder.gabryl@gmail.com
GITHUB:           https://github.com/PyCoder-Gabryl/ada-makefile-utils
LICENSE:          Apache License 2.0
--------------------------------------------------------------------------------
DESCRIPTION:      Plan rozwoju i ścieżki badawczo-rozwojowe AMU Framework (PL).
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

> Dokument przedstawia zrealizowane etapy oraz potencjalne ścieżki badawczo-rozwojowe frameworka.
> Przyszłe punkty stanowią otwarte propozycje architektoniczne, a nie sztywne zobowiązania terminowe.

---

## 🏁 Kamienie milowe zrealizowane

- [x] **m0 (v1.0.0) — Geneza modularnego Makefile (projekt Teneb):**
  Rozbicie monolitu na moduły `01..05.mk`, standard stylu 3-spacjowego, uprząż AUnit,
  podstawowe dowodzenie SPARK L1–L3, pomiar pokrycia GNATcov i Git workflow.
- [x] **m1 (v2.0.0) — Architektura dystrybucyjna i dwujęzyczność:**
  Wydzielenie niezależnego repozytorium, podział na AMU Builder i AMU Engine,
  pełna parzystość `pl/` i `en/`, obsługa profili Program vs Biblioteka,
  kwartet pragm `.adc`, modularny system zrzutów kontekstu dla AI (14 wariantów).
- [x] **m2 (v2.1.0) — Inteligentne aktualizacje i ekosystem:**
  Konfiguracja `amu-config.toml`, nieblokujący check aktualizacji w tle,
  obsługa plików `CHANGELOG/`, ochrona przed niekompatybilnym skokiem `MAJOR`,
  szablon CI/CD GitHub Actions (`.github/workflows/ci.yml`) oraz globalne CLI `amu`.
- [x] **m3 (v2.2.0–2.2.1) — Autotesty, audyt modyfikacji i ujednolicenie:**
  Cel `make amu-self-test` w Engine z detekcją zmian lokalnych programisty,
  kompleksowy `amu-self-test.sh` Buildera (Program + Biblioteka), przewodnik `amu-workhelp`.
- [x] **m4 (v2.2.2) — Szlify jakościowe, spójność Builder/Engine i pełne EN:**
  Naprawa `@MAIN_PROCEDURE@` i `amu-config.toml`, blokady trybu Biblioteki (`run`, `run-bin`,
  `coverage-app`), pełna translacja `en/`, ujednolicone 80-znakowe nagłówki `(AMU Builder)` /
  `(AMU Engine)`, audyt szerokości linii (< 100/120), `LICENSE_PL.md` oraz dwujęzyczny `NOTICE`.

---

- [x] **m5 (v2.3.0) — Diagnostyka kontekstowa (`amu-info` i `amu-doctor`):**
  Kontekstowy raport `make amu-info` (Builder / Engine / globalne `amu info`) z automatycznym
  zapisem do `dump-txt/reports/amu-info.txt` oraz `make amu-doctor` / `amu doctor` do
  diagnostyki samego frameworka AMU (rozdzielone od `make doctor` dla kodu Ada).

- [x] **m6 (v2.4.0) — Zrzuty Buildera (`dump-builder*`), `.editorconfig` Buildera i grunt pod `v3.0.0`:**
  Dodano dedykowany silnik `scripts/amu-dump.py` i cele `make dump`, `dump-builder`,
  `dump-builder-installer`, `dump-engine-pl`, `dump-engine-en`, `dump-builder-pl`,
  `dump-builder-tree`, `dump-clean` (z wycinaniem powtarzanych nagłówków przy jednym
  wzorcowym na górze i opcją `COMPACT=1`). Dodano `.editorconfig` dla JetBrains w
  korzeniu Buildera oraz wstępną obsługę przyszłej struktury `v3.0.0` w `amu-update.sh`
  i `amu.sh`.

---

## 🚀 Zaplanowane etapy krótkoterminowe

- [ ] **Wydanie `v3.0.0` — Pełna reorganizacja architektury i zestawów konfiguracji IDE:**
  * **Podział główny repozytorium:** przeniesienie `scripts/` -> `amu-builder/` oraz
    `pl/`, `en/` -> `amu-engine/{pl,en}/` (z zachowaniem ochrony skoku `MAJOR` przy
    aktualizacji z `2.x` -> `3.0.0` i symetryczną strukturą w `~/.amu/`).
  * **Segregacja warstw wewnątrz `amu-engine/{pl,en}/`:**
    1. `engine/` — czysty silnik Make (`tools/`), skrypty silnika, hooki Git, `misc/`.
    2. `ada-init/` — szablony inicjalizacji projektów Ada 2022 (`*.gpr.tpl`, `*.adc.tpl`,
       `alire.toml.tpl`, `src/`, `tests/` AUnit).
    3. `ide/` — oddzielenie konfiguracji ogólnych (`.gitignore`, `.editorconfig`, `.cz.toml`)
       od dedykowanych zestawów konfiguracyjnych pod różne edytory: **JetBrains** (`.idea/`),
       **VS Code** (`.vscode/settings.json`, `tasks.json`, `launch.json`, `extensions.json`),
       **Zed** (`.zed/settings.json`, `tasks.json`) oraz **GNAT Studio** (`.gpr` `Ide`) + CI/CD.
  * **Rozszerzenia narzędzi Buildera:** `make dump-diff` (zrzut `git diff` pod szybkie
    review AI), opcja `CLIP=1` (`pbcopy` na macOS) oraz przeglądy `teneb-makefile`.
- [ ] **Etap 3 — Audyt historyczny (`teneb-makefile`):**
  Porównanie obecnych modułów AMU z oryginalnym `make/` i `make-tools/` z projektu Teneb
  w celu upewnienia się, że żadna użyteczna funkcja nie została pominięta ani przekłamana.

---

## 🧭 Potencjalne ścieżki badawczo-rozwojowe (Eksploracja)

### Ścieżka A: Integracja ze środowiskami IDE (`make ide-setup`)
- **Cel:** Generowanie gotowych konfiguracji uruchomieniowych XML dla JetBrains (IntelliJ IDEA)
  oraz `launch.json` dla VS Code.
- **Wartość:** Natychmiastowe debugowanie przez LLDB na macOS ARM64 / GDB na Linuxie.

### Ścieżka B: Profil kompilacji `sanitized` (AddressSanitizer / UBSan)
- **Cel:** Czwarty profil budowania obok `debug`, `release` i `validation` w GPRbuild.
- **Wartość:** Automatyczne wykrywanie wycieków pamięci i błędów wskaźnikowych poza SPARK.

### Ścieżka C: Podtypy Programu (CLI / TUI / GUI) oraz archetypy dziedzinowe
- **Cel:** Podczas inicjalizacji projektu typu **Program** możliwość wyboru charakteru aplikacji:
  1. **Terminal CLI** (opcjonalny parser argumentów)
  2. **Terminal TUI ANSI** (sterownik escape ANSI, bufor ekranu, kolory)
  3. **Aplikacja graficzna GUI** (opcjonalna instalacja rekomendowanej biblioteki GUI przez Alire, np. GtkAda / Gnoga / SDL)
  4. **Czysta domena SPARK** (rygorystyczne algorytmy matematyczne, zero I/O)

### Ścieżka D: Generator dokumentacji technicznej (`make doc`)
- **Cel:** Automatyczna ekstrakcja komentarzy ze specyfikacji pakietów (`.ads`) do HTML/Markdown.

### Ścieżka E: Narzędzia pomiaru wydajności i mikrobenchmarki (`make bench`)
- **Cel:** Dedykowany podkatalog `bench/` oparty o zegar wysokiej rozdzielczości `Ada.Real_Time`.

### Ścieżka F: Weryfikacja publikacji w ekosystemie Alire (`make alr-check`)
- **Cel:** Audyt kompletności skrzynki przed udostępnieniem w Alire Community Index (`alr publish --dry-run`).

### Ścieżka G: Pełne wsparcie systemu Windows (WIP)
- **Cel:** Dopracowanie działania frameworka AMU na Windowsie (natywny PowerShell i MSYS2 / Git Bash),
  obsługa rozszerzeń `.exe`, flag linkera Windows/MinGW, sum SHA-256 i testów CI na `windows-latest`.
- **Status obecny:** Priorytetowo rozwijane i w pełni przetestowane są **macOS i Linux**; Windows wymaga osobnego dopracowania.

### Ścieżka H: Biblioteka / Pakiet Ada + wbudowana aplikacja testowa `example/` (`SCOPE=example`)
- **Problem:** Praca nad biblioteką/pakietem Ady wymaga aplikacji konsumenta, która używa tego pakietu w praktyce (obecnie wymaga to utrzymywania dwóch osobnych projektów).
- **Koncepcja:** Wewnątrz repozytorium biblioteki, na równi z `src/`, utrzymujemy katalog `example/` (z własnym `.gpr`, `alire.toml` przypiętym przez `[[pins]]` do `..`, `src/` oraz `tests/`).
- **Parametryzacja bez duplikowania celów `make`:** Zamiast mnożyć `build-example`, `run-example`, `test-example`, zwykłe cele (`make build`, `make run`, `make test-aunit`, `make verify`) przyjmują opcjonalny parametr kontekstu, np. `SCOPE=example` (delegacja `$(MAKE) -C example` lub przełączenie zmiennych GPR). W trybie bazowym biblioteki `make run` informuje o charakterze pakietu i wskazuje zarówno testy, jak i użycie `SCOPE=example`.

---

## ⚖️ Zasady kwalifikacji nowych funkcji

1. **Zero narzutu na czas codziennego budowania** — narzędzia nie mogą spowalniać `make build` / `make test`.
2. **Przenośność** — priorytet macOS i Linux, docelowo pełna obsługa Windowsa.
3. **Pełna parzystość PL / EN** — symetryczne wsparcie i testy `make check-parity`.
4. **Zasada fail-safe** — brak narzędzia opcjonalnego (`fzf`, `zip`, `gnatcov`) nie blokuje kompilacji.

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
