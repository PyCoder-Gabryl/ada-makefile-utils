<!--
================================================================================
PROJECT:          Ada Makefile Utils Framework (AMU Builder)
AUTHOR:           PyCoder Gabryl
EMAIL:            pycoder.gabryl@gmail.com
GITHUB:           https://github.com/PyCoder-Gabryl/ada-makefile-utils
LICENSE:          Apache License 2.0
--------------------------------------------------------------------------------
DESCRIPTION:      Główna dokumentacja frameworka AMU Builder (PL).
--------------------------------------------------------------------------------
PATH:             README.md
CREATED:          2026-12-14
================================================================================
-->

<p align="right">🇵🇱 <strong>Polski</strong> &nbsp;|&nbsp; <a href="README_EN.md">🇬🇧 English</a></p>

# Ada Makefile Utils Framework (AMU)

<p align="center">
  <a href="https://learn.adacore.com/"><img src="https://img.shields.io/badge/Ada-2022-blue.svg?style=for-the-badge&logo=ada" alt="Ada 2022"></a>
  <a href="https://www.adacore.com/about-spark"><img src="https://img.shields.io/badge/SPARK-Formally_Proven-green.svg?style=for-the-badge" alt="SPARK"></a><br>
  <a href="https://alire.ada.dev/"><img src="https://img.shields.io/badge/Package_Manager-Alire_Ready-teal.svg?style=for-the-badge" alt="Alire"></a>
  <a href="VERSION"><img src="https://img.shields.io/badge/Version-3.0.5-brightgreen.svg?style=for-the-badge" alt="Version 2.4.0"></a><br>
  <a href="#-wymagania-i-platformy"><img src="https://img.shields.io/badge/Platform-macOS_%7C_Linux_(Win_WIP)-lightgrey.svg?style=for-the-badge" alt="Platform"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-Apache_2.0-orange.svg?style=for-the-badge" alt="Apache 2.0"></a>
</p>

> **Ada Makefile Utils Framework (AMU)** to modułowy system inżynierski, generator szablonów oraz centrum automatyzacji budowania i weryfikacji jakości kodu dla języka **Ada 2022** i **SPARK**.
> Zaprojektowany z myślą o najwyższym rygorze technicznym, formalnym dowodzeniu braku błędów czasu wykonania (AoRTE), pełnej dyscyplinie Git oraz bezpiecznej pracy wielostanowiskowej.

---

## 📑 Spis treści

1. [Czym jest AMU Framework?](#-czym-jest-amu-framework)
   - [Filozofia i standard inżynierski](#filozofia-i-standard-inżynierski)
   - [Architektura dwutrybowa](#architektura-dwutrybowa)
2. [Instalacja, klonowanie i aktualizacja](#-instalacja-klonowanie-i-aktualizacja)
   - [Klonowanie do nowego katalogu (amu-clone)](#1-klonowanie-frameworka-amu-clone)
   - [Uniwersalny instalator (amu-install)](#2-instalacja-frameworka-amu-install)
   - [Audyt integralności i wersji (amu-status)](#3-audyt-wersji-i-integralności-amu-status)
   - [Aktualizacja z GitHuba (amu-update)](#4-aktualizacja-frameworka-z-githuba-amu-update)
   - [Reinstalacja i zmiana języka (amu-reinstall)](#5-reinstalacja-i-zmiana-języka-amu-reinstall)
3. [Co znajduje się w repozytorium AMU?](#-co-znajduje-się-w-repozytorium-amu)
4. [Stan katalogu po instalacji narzędzi AMU (Etap 1)](#-stan-katalogu-po-instalacji-narzędzi-amu-etap-1)
5. [Stan projektu po inicjalizacji projektu Ada (Etap 2)](#-stan-projektu-po-inicjalizacji-projektu-ada-etap-2)
   - [Drzewo wygenerowanego projektu](#drzewo-wygenerowanego-projektu)
   - [Typ projektu: Program (CLI) vs Biblioteka (Library)](#typ-projektu-program-cli-vs-biblioteka-library)
   - [Kwartet pragm konfiguracyjnych GNAT (.adc)](#kwartet-pragm-konfiguracyjnych-gnat-adc)
6. [Wielopoziomowy system pomocy i edukacji](#-wielopoziomowy-system-pomocy-i-edukacji)
   - [Kokpit główny i nawigacja](#kokpit-główny-i-nawigacja)
   - [Przewodniki cyklu życia (workflow)](#przewodniki-cyklu-życia-workflow)
7. [Katalog poleceń Make (87 celów (+ `example/` w Bibliotece))](#-katalog-poleceń-make-86-celów)
8. [Dyscyplina Git i workflow wielomaszynowy](#-dyscyplina-git-i-workflow-wielomaszynowy)
9. [Podsystem zrzutów kontekstu dla AI (dump-txt/)](#-podsystem-zrzutów-kontekstu-dla-ai-dump-txt)
10. [Licencja i autor](#-licencja-i-autor)

---

## 🖥 Wymagania i platformy

- **W pełni wspierane:** **macOS** (ARM64 / Intel) oraz **Linux**.
- **W trakcie prac (WIP):** **Windows** (obsługa PowerShell/MSYS2, `.exe`, sum kontrolnych i flag linkera wymaga dopracowania — szczegóły w [ROADMAP.md](ROADMAP.md)).
- **Narzędzia podstawowe:** `alr` (Alire), `gprbuild`, `gnatprove`, `git`, `python3`, `make`; opcjonalnie: `gnatcov`, `gnatpp`, `gnatmetric`, `gh`, `fzf`, `tree`.

---

## 💡 Czym jest AMU Framework?

AMU Framework powstał z potrzeby przeniesienia sprawdzonych, rygorystycznych wzorców inżynierii oprogramowania (znanych m.in. z projektu *Teneb*) do postaci uniwersalnego, samodzielnego pakietu, który można wpiąć do dowolnego nowego lub istniejącego projektu w języku Ada.

### Filozofia i standard inżynierski

- **Baza językowa:** Ada 2022 ze standardem **SPARK** (dowodzenie matematyczne `gnatprove`).
- **Styl i formatowanie:** Rygorystyczny standard 3 spacji wcięcia (`-gnaty3`), zakaz tabulacji (`-gnatyh`), limit linii 120 znaków (`-gnatyM120`), czysty UTF-8 (`-gnatW8`).
- **Dyscyplina kompilatora:** Traktowanie ostrzeżeń jako błędów krytycznych (`-gnatwe`), pełna walidacja zmiennych (`-gnatVa`), sprawdzanie stosu (`-fstack-check`).
- **Separacja odpowiedzialności:** Ścisły podział na publiczne specyfikacje (`.ads`) i implementacje (`.adb`), zero I/O w modułach czystej domeny (`src/core/`).
- **Wieloplatformowość:** Natywna i w pełni przetestowana obsługa **macOS** (Apple Silicon ARM64 / Intel, LLDB, flagi CommandLineTools SDK) oraz **Linuxa** (GDB, GNU ld). *Wsparcie **Windowsa** jest obecnie eksperymentalne (WIP) i wymaga dalszego dopracowania (patrz [ROADMAP.md](ROADMAP.md)).*

### Architektura dwutrybowa

Cienki plik `Makefile` automatycznie wykrywa kontekst uruchomienia:

```text
               ┌────────────────────────────────────────────────────────┐
               │             Uruchomienie polecenia 'make'              │
               └───────────────────────────┬────────────────────────────┘
                                           │
                        Czy plik .amu-repo istnieje?
                                           │
                         ┌─────────────────┴─────────────────┐
                         ▼                                   ▼
                      [TAK]                               [NIE]
       ┌─────────────────────────────────┐   ┌─────────────────────────────────┐
       │     TRYB ROZWOJOWY AMU          │   │      ZAINSTALOWANY PROJEKT      │
       │                                 │   │                                 │
       │  Ładuje: amu-builder/amu-dev.mk     │   │  Ładuje: amu/tools/00..08.mk    │
       │  Cele: amu-install, amu-clone,  │   │  Cele: 87 celów (+ `example/` w Bibliotece) wytwórczych,       │
       │        amu-status, test-pl/en,  │   │        testowe, jakościowe,     │
       │        check-parity             │   │        SPARK, zrzuty i pomoc    │
       └─────────────────────────────────┘   └─────────────────────────────────┘
```

---

## 🚀 Instalacja, klonowanie i aktualizacja

### Porównanie operacji (co, kiedy i z jakim efektem?)

| Polecenie | Gdzie uruchamiać | Co robi i jaki jest efekt |
| :--- | :--- | :--- |
| `make amu-new` | Tworzy/klonuje nowy projekt z AMU (alias: `amu-clone`) |
| `make amu-global-install` | Instaluje globalne CLI `amu` i cache `~/.amu/` |
| `make amu-global-uninstall` | Usuwa globalne CLI `amu` i cache `~/.amu/` |
| `make amu-clone` | Repo AMU (lub z zewnątrz) | W repo sprawdza wersję na GitHubie (timeout 2s) i proponuje update przed kopią; z zewnątrz pobiera z GH do `/tmp`, kopiuje do nowego katalogu, sprząta `/tmp` i odpala instalator. |
| `make amu-install` | Katalog docelowy | Instaluje moduły w `amu/`, zapisuje `amu/config-amu/amu-config.toml`, sumy SHA-256 i cache `~/.amu/`, a w kroku `[5/5]` opcjonalnie inicjuje nowy projekt Ada. |
| `make amu-status` | Zainstalowany projekt | Audytuje sumy SHA-256, pokazuje ustawienia `amu-config.toml`, porównuje wersję z GitHubem, wyświetla `CHANGELOG` i pyta czy aktualizować. |
| `make amu-info` | Builder / Engine | Wypisuje kontekstowy raport środowiska, projektu i OS oraz zapisuje czysty zrzut w `dump-txt/reports/amu-info.txt` (lub `OUT=`). |
| `make amu-doctor` | Builder / Engine | Diagnozuje narzędzia i spójność samego frameworka AMU (oddzielnie od `make doctor` dla kodu Ada). |
| `make amu-update` | Zainstalowany projekt | Porównuje wersję lokalną z GitHubem; jeśli jest nowsza (i ten sam `MAJOR`), aktualizuje **wyłącznie `amu/`**, nie dotykając `src/`, `tests/` ani `data/`. |
| `make amu-config-update` | Zainstalowany projekt | Interaktywnie zmienia częstotliwość auto-sprawdzania (co 7 / 14 / 30 dni lub wyłącza całkowicie) w `amu/config-amu/amu-config.toml`. |
| `make amu-reinstall` | Zainstalowany projekt | Naprawia pliki narzędziowe lub przełącza język frameworka (`pl` ⟷ `en`). |
| `amu new <katalog>` | Dowolne miejsce na dysku | Globalne CLI (po `make amu-global-install`): pobiera świeże AMU z GitHuba (lub `~/.amu` offline), weryfikuje ścieżkę i tworzy nowy projekt Ada. |

### 1. Klonowanie frameworka (`amu-clone`) i globalne CLI (`amu`)

```bash
# W repozytorium AMU (sprawdzi najpierw aktualizacje na GH i sklonuje):
make amu-clone
make amu-clone DEST=../moj-nowy-projekt

# Instalacja globalnego polecenia systemowego 'amu' (raz na komputerze w ~/.local/bin/amu):
make amu-global-install

# Następnie z dowolnego miejsca na dysku:
amu new ../moj-kolejny-projekt   # pobiera z GH (lub cache) i uruchamia instalator
amu config                       # zapisuje domyślnego autora/e-mail w ~/.amu/user-config.toml
amu info                         # raport środowiska (Builder / Engine / poza projektem)
amu doctor                       # diagnostyka samego frameworka AMU i cache
amu self-update                  # aktualizuje globalne CLI 'amu' i cache ~/.amu
```

### 2. Instalacja frameworka (`amu-install`)

```bash
make amu-install
```

Instalator przeprowadza proces w 5 czytelnych krokach:
1. **Wybór języka (`[1] pl`, `[2] en`, `[0] Przerwij`)**, wybór IDE (JetBrains, VS Code/klony, Zed, GNAT Studio) z weryfikacją wtyczek i raportem `dump-txt/reports/post-install.txt`, a następnie zatwierdzenie planu. Przy wpięciu w **istniejący projekt Ada** uruchamia się `amu-attach.py` (backup starych `Makefile` i katalogów `*.mk`, dwukierunkowe scalanie `.gitignore`).
2. **Krok [1/5]:** Odświeżenie lokalnego cache szablonów w `~/.amu/`.
3. **Krok [2/5]:** Instalacja modułów do `amu/tools/`, `hooks/`, `scripts/`, `misc/`.
4. **Krok [3/5]:** Zapis `.amu-meta`, `amu/config-amu/amu-config.toml` oraz sum SHA-256.
5. **Krok [4/5]:** Konfiguracja cienkiego `Makefile` i usunięcie plików repo AMU.
6. **Krok [5/5]:** Pytanie o inicjalizację projektu Ada (korzysta też z `~/.amu/user-config.toml`).

### 3. Inteligentne aktualizacje, `CHANGELOG/` i ochrona `MAJOR`

- **Pasywny check w tle:** Przy pierwszym interaktywnym poleceniu `make` danego dnia (jeśli `auto_check = true` i minęło co najmniej `check_interval_days` dni, domyślnie 7), AMU wykonuje szybki check (timeout 1.5s). Gdy zegar systemowy jest cofnięty względem `last_check_date` albo brak sieci — **nic nie blokuje i bezpiecznie pomija sprawdzenie**.
- **Po wykryciu nowej wersji:** Aktualne zadanie kończy się normalnie, a pod nim AMU informuje o aktualizacji, proponuje wyświetlenie `CHANGELOG/changelog-x.y.z.txt` oraz uruchomienie `make amu-update`.
- **Ochrona przed zmianą `MAJOR`:** Gdy rośnie główny numer wersji (np. `2.x.x` -> `3.0.0`), automatyczna podmiana jest blokowana jako migracja wymagająca uwagi (wyświetla changelog i wymaga `FORCE=1` / wpisania `MIGRUJ`).

## 📦 Co znajduje się w repozytorium AMU?

```text
ada-makefile-utils/
├── Makefile                 # Cienki wrapper wykrywający tryb pracy
├── .amu-repo                # Znacznik repozytorium źródłowego frameworka
├── .editorconfig            # Reguły edytora (JetBrains) dla samego Buildera
├── VERSION                  # Wersja frameworka (2.2.1)
├── CHANGELOG/               # Dzienniki zmian dla wersji (changelog-1.0.0.txt .. 2.2.1.txt)
├── LICENSE / NOTICE         # Licencja Apache 2.0 i nota prawna
├── amu-engine/              # Dwujęzyczny silnik, szablony Ada i profile IDE
│   ├── pl/                  # Polska baza frameworka
│   │   ├── engine/          # tools/ (00..09.mk), hooks/, scripts/, misc/
│   │   ├── ada-init/        # Szablony Ada 2022 (*.gpr, *.adc, alire.toml, tests/, example-app/)
│   │   └── ide/             # universal/ (.gitignore, .editorconfig) + profiles/ (JetBrains, VS Code, Zed, GNAT Studio)
│   └── en/                  # Angielska wersja językowa (100% parzystości z pl/)
└── amu-builder/             # Narzędzia developerskie i instalacyjne repozytorium AMU
    ├── amu-dev.mk           # Makefile trybu źródłowego
    ├── amu-ide.py           # Konfigurator IDE, wtyczek, diff/backup i post-install.txt
    ├── amu-attach.py        # Bezpieczne wpinanie AMU w istniejące projekty Ada
    ├── amu-dump.py          # Zrzuty Buildera do dump-txt/snapshots/ + dump-diff/CLIP=1
    ├── amu-doctor.sh        # Diagnostyka Buildera, Alire, ALS i wykrytych IDE
    ├── amu-info.py          # Raport środowiska (dump-txt/reports/amu-info.txt)
    ├── amu-clone.sh         # Inteligentny kloner
    ├── amu-install.sh       # Uniwersalny instalator
    ├── amu-update.sh        # Aktualizator z GitHuba
    ├── amu-reinstall.sh     # Reinstalator / przełącznik języka
    ├── amu.sh               # Globalne CLI systemowe (amu new, clone, self-update)
    ├── amu-status.sh        # Audytor sum SHA-256
    ├── amu-check-update.py  # Pasywny check aktualizacji i CHANGELOG
    ├── amu-config-update.py # Konfigurator amu-config.toml i ~/.amu/user-config.toml
    ├── amu-self-test.sh     # Autotesty w /tmp
    └── amu-check-parity.sh  # Weryfikator parzystości pl/ <-> en/
```

---

### Zrzuty kodu samego Buildera (`make dump-builder*`, tylko w repozytorium AMU)

| Polecenie | Plik wynikowy | Zakres zrzutu |
| :--- | :--- | :--- |
| `make dump` | *(menu TUI)* | Interaktywne menu wyboru zrzutu Buildera (`fzf` / numerki) |
| `make dump-builder` (`dump-all`) | `dump-txt/snapshots/dump-builder.txt` | 100% plików repozytorium Buildera (jeden wzorzec nagłówka na górze) |
| `make dump-builder-installer` | `dump-txt/snapshots/dump-builder-installer.txt` | Sam instalator/Builder (`scripts/` + pliki główne, bez `pl/` i `en/`) |
| `make dump-engine-pl` / `en` | `dump-txt/snapshots/dump-engine-pl.txt` / `en.txt` | Wyłącznie katalog `pl/` albo `en/` |
| `make dump-builder-pl` | `dump-txt/snapshots/dump-builder-pl.txt` | Builder + `pl/` (bez `en/`, `LICENSE*`, `NOTICE` i `CHANGELOG/`) |
| `make dump-builder-tree` | `dump-txt/snapshots/dump-builder-tree.txt` | Drzewo plików oraz statystyka linii i KB per katalog |
| `make dump-diff` | `dump-txt/snapshots/dump-diff.txt` | Zrzut bieżących zmian `git diff` oraz `git status -s` |
| `make dump-clean` | — | Czyści `snapshots/` i `build/` (`ALL=1` usuwa cały `dump-txt/`, opcje: `COMPACT=1`, `FULL_HEADERS=1`, `CLIP=1`) |

---

## 🛠 Stan katalogu po instalacji narzędzi AMU (Etap 1)

Gdy w kroku `[5/5]` instalatora wybierzesz `n` (rezygnacja z natychmiastowego generowania kodu Ady), katalog zawiera wyłącznie czyste środowisko narzędziowe:

```text
katalog-projektu/
├── Makefile                 # Główny plik automatyzacji (ładuje amu/tools/*.mk)
└── amu/                     # Izolowany podsystem frameworka AMU
    ├── config-amu/
    │   └── amu-config.toml  # Polityka aktualizacji (auto_check, interwał, data)
    ├── .amu-meta            # Metadane (LANG=pl, VERSION=2.2.1, UPSTREAM)
    ├── .amu-checksums       # Sumy SHA-256 modułów narzędziowych
    ├── VERSION              # Wersja zainstalowanych narzędzi
    ├── tools/               # 9 modułów Makefile (00-core.mk .. 08-amu.mk)
    ├── hooks/               # commit-msg, pre-push (gotowe do make git-init)
    ├── scripts/             # amu-update, amu-reinstall, amu-status, stats
    └── misc/                # INSTRUKCJA-ADA.md, konwencje commit.md
```

Kopie szablonów pozostają bezpiecznie zachowane w `~/.amu/amu-engine/pl/ada-init/`. Gdy zechcesz utworzyć projekt Ady w dowolnym późniejszym momencie, wystarczy wpisać:

```bash
make setup-project
```

---

## 🚀 Stan projektu po inicjalizacji projektu Ada (Etap 2)

Gdy w kroku `[5/5]` potwierdzisz chęć utworzenia projektu Ady (`[T/n]`), AMU zapyta Cię o profil projektu i metadane autora, a następnie wygeneruje kompletną strukturę.

### Drzewo wygenerowanego projektu

```text
.
├── Makefile                    # Punkt wejścia (make help, make check, make verify)
├── alire.toml                  # Manifest Alire: ada_toml, aunit, gnatprove, gnatcov
├── moj_projekt.gpr             # Główny projekt GPRbuild (Ada 2022, 3 spacje, SPARK)
├── VERSION                     # SemVer projektu (0.1.0)
├── README.md                   # Dokumentacja projektu i szybki start
├── ROADMAP.md                  # Plan kamieni milowych (m0..mN)
├── CONTRIBUTING.md             # Standard commitów i workflow
├── LICENSE / NOTICE            # Licencja Apache 2.0 i nota prawna
├── .github/workflows/ci.yml    # Automatyczne testy CI/CD na GitHub Actions
├── .cz.toml                    # Wersjonowanie Commitizen
├── .editorconfig / .clang-fmt  # Reguły edytora (3 spacje, LF, UTF-8)
├── .gitignore / .gitmodules    # Wykluczenia kompilatora, Alire i IDE
├── amu/                        # Silnik AMU (narzędzia, hooki, aktualizator)
├── data/                       # Konfiguracje i zasoby statyczne
│   ├── configs/                # Kwartet pragm GNAT (.adc)
│   │   ├── moj_projekt.adc     # Pragmy bazowe (wszystkie tryby)
│   │   ├── debug.adc           # Initialize_Scalars, Debug_Policy Check
│   │   ├── release.adc         # Debug_Policy Ignore na produkcji
│   │   └── spark.adc           # Unevaluated_Use_Of_Old (Allow)
│   ├── toml/                   # Pliki konfiguracyjne aplikacji
│   ├── json/ dbase/ i18n/      # Dane JSON, bazy SQLite, słowniki i18n
│   ├── text/md/                # Teksty Markdown wczytywane przez aplikację
│   └── assets/                 # images/, audio/, fonts/
├── doc/                        # Dokumentacja indeksowana przez Language Server
├── dump-txt/reports/           # Raporty testów AUnit, SPARK, pokrycia i metryk
├── src/                        # Kod źródłowy Ada 2022
│   ├── main.adb                # Punkt wejścia (wyłącznie w trybie Program)
│   ├── app/                    # Orkiestracja procesów i pętla główna
│   ├── configs/                # Odczyt TOML z bezpiecznym fallbackiem w kodzie
│   ├── core/                   # Czysta domena biznesowa (SPARK On, zero I/O)
│   ├── dbase/                  # Repozytoria i warstwa dostępu do danych
│   ├── driver/                 # Sterowniki terminala / OS
│   ├── example/                # Starter Ada 2022 z formalnym kontraktem SPARK
│   └── i18n/                   # Warstwa prezentacji tekstów (bez diakrytyki w UI)
└── tests/                      # Niezależna uprzęż testowa AUnit
    ├── tests.gpr               # Projekt GNAT dedykowany testom jednostkowym
    ├── test_runner.adb         # Runner zwracający uniksowy kod wyjścia (CI/CD)
    ├── test_sample.ads         # Specyfikacja przypadku testowego
    └── test_sample.adb         # Implementacja testu startowego (Sanity Check)
```

### Typ projektu: Program (CLI) vs Biblioteka (Library)

Podczas inicjalizacji AMU pyta o charakter projektu:

| Cecha | Program (Aplikacja CLI) | Biblioteka (Library) |
|:---|:---|:---|
| **Deklaracja w `.gpr`** | `project Moj_Projekt is` | `library project Moj_Projekt is` |
| **Atrybuty biblioteczne** | Brak | `for Library_Name`, `Library_Dir`, `Library_Kind` |
| **Punkt wejścia `src/`** | `src/main.adb` (`procedure Main`) | **Brak `main.adb`** (tylko moduły biblioteczne) |
| **Manifest `alire.toml`** | Zawiera wpis `executables = ["..."]` | Brak `executables` (czysta biblioteka) |
| **Polecenie `make run`** | Uruchamia program przez `alr run` | Automatycznie uruchamia podprojekt `example/` (lub kieruje do `make test-aunit`) |

### Kwartet pragm konfiguracyjnych GNAT (`.adc`)

AMU wdraża precyzyjnie podzielone pliki pragm w `data/configs/`:

1. **`projekt.adc` (Zawsze aktywne):**
   - `pragma Assertion_Policy (Check);` — wymusza sprawdzanie asercji i kontraktów `Pre`/`Post`.
   - `pragma Restrictions (No_Obsolescent_Features);` — blokuje przestarzałe elementy składni.
   - `pragma Restrictions (No_Entry_Calls_In_Elaboration_Code);` — zabezpiecza etap elaboracji.
   - `pragma Overflow_Mode (General => Minimized, Assertions => Eliminated);` — eliminuje fałszywe przepełnienia arytmetyczne.
2. **`debug.adc` (Tryby debug / validation):**
   - `pragma Initialize_Scalars;` — wypełnia niezainicjalizowane zmienne wartościami sygnalizującymi błąd.
   - `pragma Debug_Policy (Check);` — aktywuje instrukcje `pragma Debug (...)`.
3. **`release.adc` (Tryb release):**
   - `pragma Debug_Policy (Ignore);` — całkowicie wycina instrukcje diagnostyczne w kompilacji produkcyjnej.
4. **`spark.adc` (Formalna analiza SPARK):**
   - `pragma Unevaluated_Use_Of_Old (Allow);` — zezwala na zaawansowane atrybuty `'Old` w kontraktach `Post`.

---

## 🧭 Wielopoziomowy system pomocy i edukacji

AMU posiada 4 uzupełniające się warstwy dokumentacji wbudowane bezpośrednio w terminal:

```bash
make help             # [1] Zgrupowany, kolorowy kokpit poleceń z sekcjami [1]..[7]
make help-all         # [2] Pełna alfabetyczna lista WSZYSTKICH 87 poleceń
make help-tui         # [3] Interaktywna wyszukiwarka TUI oparta o fzf z podglądem na żywo
make help-all-paged   # [4] Ciągły wydruk całej dokumentacji przez pager (less -RFX)
```

Dostępna jest również pomoc szczegółowa dla każdego modułu z opisem parametrów (`NAME=`, `DIR=`, `LEVEL=`, `FILE=`):
```bash
make help-init    # Inicjalizacja, moduły, nagłówki
make help-build   # Profile kompilacji, czyszczenie, uruchamianie
make help-test    # AUnit, poziomy SPARK L1-L3, GNATcov
make help-utils   # Diagnostyka doctor, formatowanie, McCabe
make help-dump    # System zrzutów kontekstu AI
make help-git     # Synchronizacja i gałęzie robocze
make help-amu     # Aktualizacje i status frameworka
```

### Przewodniki cyklu życia (workflow)

AMU uczy dobrych nawyków programistycznych poprzez interaktywne przewodniki:

- **`make workflow` (alias: `make wf`)** — 4 główne etapy życia projektu:
  1. *Start i synchronizacja* (`git-getsync` -> `git-branch` -> `doctor`)
  3. *Weryfikacja jakości* (`test-aunit` -> `prove-l1` -> `verify` -> `coverage`)
  4. *Diagnostyka i wydanie* (`dump-full` -> `metrics` -> `bump` -> `release`)
- **`make workflow-test` (alias: `make wft`)** — 4 poziomy procedury testowej:
  - *Poziom 1 (co kilka minut):* `make syntax && make build && make test-aunit`
  - *Poziom 2 (przed commitem):* `make format-check && make build && make test-all`
  - *Poziom 3 (bramka przed merge na main):* `make verify`
  - *Poziom 4 (audyt wydania):* `make verify && make prove-l3 && make coverage && make metrics && make stats`

---

## 📋 Katalog poleceń Make (87 celów (+ `example/` w Bibliotece))

### 🔹 [01-init] Inicjacja projektu i modułów
| Polecenie | Opis |
|:---|:---|
| `make init-all` | Zbiorczy pełny setup: `setup-project` + `git-init` |
| `make setup-project` | Tworzy strukturę projektu, manifest `alire.toml`, `.gpr` i szablony |
| `make git-init` | Inicjalizuje Git (gałąź `main`) i instaluje hooki `commit-msg` oraz `pre-push` |
| `make gh-repo` | Tworzy repozytorium zdalne na GitHubie przez GitHub CLI (`gh`) po SSH |
| `make ide-setup` | Konfiguruje profile IDE (JetBrains, VS Code/klony, Zed, GNAT Studio), wtyczki i `post-install.txt` |
| `make update-headers` | Aktualizuje autora/e-mail/GitHub/licencję projektu (pomija `amu/` i IDE) |
| `make header-ada` | Dodaje standardowy 80-znakowy nagłówek do pliku (`FILE=sciezka`) |
| `make git-reset` | Awaryjnie usuwa repozytorium `.git` i cofa wersję do 0.1.0 (`CONFIRM=1`) |

### 🔹 [02-build] Budowanie, uruchamianie i czyszczenie
| Polecenie | Opis |
|:---|:---|
| `make build` | Kompilacja deweloperska (debug: `-O0`, symbole `-g`, asercje `-gnata`) |
| `make build-release` | Kompilacja produkcyjna (`-O2`, inlining `-gnatn`, ostrzeżenia jako błędy `-gnatwe`) |
| `make rebuild` | Czysta rekompilacja od zera: `clean` -> `build` |
| `make run` | Uruchomienie programu przez środowisko Alire (`alr run`) |
| `make run-bin` | Bezpośrednie uruchomienie skompilowanej binarki z `bin/` |
| `make clean` | Usunięcie obiektów `obj/`, binariów `bin/`, bibliotek `lib/` i śladów testowych |
| `make clean-logs` | Usunięcie plików dziennika `logs/*.log` |
| `make clean-reports` | Czyszczenie wygenerowanych raportów w `dump-txt/reports/` |
| `make clean-all` | Gruntowne czyszczenie deweloperskie wraz ze zrzutami i konfiguracją Alire |

### 🔹 [03-test] Testy jednostkowe, SPARK i pokrycie kodu
| Polecenie | Opis |
|:---|:---|
| `make verify` | **Główna bramka jakości:** `syntax` -> `rebuild` -> `build-release` -> `test-aunit` -> `prove-l2` |
| `make test-all` | Szybka weryfikacja automatyczna: `test-aunit` -> `prove-l1` |
| `make test-aunit` | Kompilacja i wykonanie testów jednostkowych w uprzęży AUnit (`tests/`) |
| `make test` | Uruchomienie testów zdefiniowanych bezpośrednio w manifeście Alire |
| `make prove-l1` | **SPARK Poziom 1:** analiza przepływu danych (*Data Flow*, brak śmieciowych odczytów) |
| `make prove-l2` | **SPARK Poziom 2:** matematyczny dowód braku błędów czasu wykonania (*AoRTE*) |
| `make prove-l3` | **SPARK Poziom 3:** pełna weryfikacja kontraktów funkcyjnych `Pre`/`Post` |
| `make coverage` | Pomiar pokrycia kodu testami jednostkowymi AUnit (`GNATcov`, `stmt+decision`) |
| `make coverage-app` | Pomiar pokrycia kodu poprzez manualne przejście ścieżek w aplikacji |
| `make coverage-summary`| Tabela podsumowująca procentowe pokrycie kodu źródłowego |
| `make show-coverage` | Pełnoekranowa przeglądarka TUI raportów pokrycia `.xcov` w `fzf` |

### 🔹 [04-utils] Diagnostyka, styl, metryki i SemVer
| Polecenie | Opis |
|:---|:---|
| `make check` | Szybki przegląd jakości w trybie Read-Only: `doctor` -> `syntax` -> `format-check` |
| `make doctor` | Diagnostyka obecności narzędzi systemowych, Alire, toolchainu GNAT i SDK |
| `make syntax` | Szybka kontrola poprawności semantycznej i typowania Ada 2022 (`gnatc`) |
| `make format` | Automatyczne formatowanie kodu w `src/` i `tests/` przez `gnatpp` (3 spacje, UTF-8) |
| `make format-check` | Kontrola stylu bez modyfikacji plików (`-gnatyM120`, traktuje błędy stylu jako błędy) |
| `make metrics` | Analiza metryk kodu i złożoności cyklomatycznej McCabe'a (`gnatmetric`) |
| `make stats` | Łączne statystyki linii kodu Ada oraz zasobów katalogu `data/` |
| `make stats-ada` | Szczegółowe statystyki linii kodu, komentarzy i pakietów SPARK |
| `make stats-data` | Statystyka rozmiaru i liczby plików w `data/` |
| `make todos` | Skanowanie kodu źródłowego i testów pod kątem znaczników `TODO` oraz `FIXME` |
| `make package` | Pakuje projekt do archiwum ZIP w `dist/` |
| `make index-update` | Aktualizuje lokalne indeksy Alire (`alr index --update-all`) |
| `make gpr-info` | Wypisuje jednostki Ada i zależności projektu z `gprls` |
| `make bump` | Podbicie numeru wersji SemVer w `VERSION`, `alire.toml` i `.cz.toml` (`LEVEL=patch|minor|major`) |
| `make release` | Pełne wydanie: `verify` -> `bump` -> `git commit` -> `git tag` (`LEVEL=patch|minor|major`) |

### 🔹 [05-git] Codzienny przepływ pracy z Git
| Polecenie | Opis |
|:---|:---|
| `make git-fetch` | Podgląd nowych commitów na GitHubie (bez zmian w plikach) |
| `make git-getsync` | Bezpieczna synchronizacja z GitHubem na gałęzi roboczej (`pull --rebase`) |
| `make git-branch` | Utworzenie nowej gałęzi roboczej i przełączenie na nią (`NAME=nazwa`) |
| `make git-push-inprogress` | Awaryjne wypchnięcie WIP z pominięciem testów (`--no-verify`; **zablokowane na main**) |
| `make git-status` (`gs`) | Zwięzły status Git z objaśnieniem oznaczeń (`??`, `M `, ` M`, ` D`) |
| `make git-log` (`gl`) | Kolorowe drzewo ostatnich 15 commitów w terminalu z autorami i datami |
| `make git-clean-submodules`| Rekurencyjne przywrócenie czystego stanu we wszystkich submodułach |
| `make git-workhelp` | Obszerny poradnik dobrych praktyk Git przy pracy na dwóch komputerach |

### 🔹 [06-dump] Podsystem zrzutów kontekstu dla AI
| Polecenie | Opis |
|:---|:---|
| `make dump` | Interaktywne menu wyboru zrzutu kontekstu projektu (14 wariantów) |
| `make dump-full` | Kompletny zrzut kodu `src/`, konfiguracji i pragm (`COMPACT=1` usuwa komentarze) |
| `make dump-list` | Precyzyjny zrzut listy plików wklejonej z terminala |
| `make dump-src` | Zrzut kodu aplikacji (`KIND=all|ads|adb`) |
| `make dump-ads` / `adb` | Szybki zrzut wyłącznie specyfikacji `.ads` lub implementacji `.adb` |
| `make dump-dir` | Zrzut wybranego podkatalogu z `src/` (`DIR=core`) |
| `make dump-tests` | Zrzut uprzęży testowej i przypadków testowych AUnit (`tests/`) |
| `make dump-src-data` | Łączony zrzut `src/` oraz `data/` |
| `make dump-data` | Zrzut konfiguracji TOML, JSON, schematów baz i tekstów z `data/` |
| `make dump-editor` | Zrzut reguł edytora (`.editorconfig`, `.clang-format`, `.cz.toml`, `.gitignore`) |
| `make dump-tree` / `tree-dir` | Zrzut drzewa plików projektu lub samej struktury katalogów |
| `make dump-makefile` | Zrzut pliku `Makefile` oraz wszystkich modułów narzędziowych `amu/tools/` |
| `make dump-project` | Zrzut dokumentacji i metadanych (`README`, `ROADMAP`, `VERSION`, `alire.toml`) |
| `make dump-env` | Raport o systemie operacyjnym, procesorze, powłoce i wersjach narzędzi |
| `make dump-headers` | Ekstrakcja samych nagłówków plików Ada do audytu spójności metadanych |
| `make dump-clean` | Usunięcie wygenerowanego katalogu `dump-txt/` |

### 🔹 [07-help] Przewodniki i pomoc
| Polecenie | Opis |
|:---|:---|
| `make help` | Główny kokpit pomocy podzielony na sekcje tematyczne |
| `make help-all` | Pełny spis alfabetyczny wszystkich celów Makefile |
| `make help-tui` | Pełnoekranowa interaktywna przeglądarka dokumentacji w `fzf` |
| `make help-all-paged` | Stronicowany wydruk dokumentacji przez pager `less -RFX` |
| `make help-<moduł>` | Dedykowane ekrany pomocy (`init`, `build`, `test`, `utils`, `dump`, `git`, `amu`) |
| `make workflow` (`wf`) | Przewodnik po 4 głównych fazach cyklu życia projektu |
| `make workflow-test` (`wft`)| Przewodnik po 4-poziomowej procedurze weryfikacji i testowania |

### 🔹 [08-amu] Zarządzanie frameworkiem w projekcie
| Polecenie | Opis |
|:---|:---|
| `make amu-info` | Kontekstowy raport o AMU, projekcie i OS (zapis w `dump-txt/reports/`) |
| `make amu-doctor` | Diagnostyka samego silnika AMU Engine (oddzielna od `make doctor`) |
| `make amu-status` | Audyt wersji, języka i weryfikacja sum kontrolnych SHA-256 narzędzi |
| `make amu-update` | Aktualizacja modułów AMU z GitHuba (alias: `amu-upgrade`) |
| `make amu-reinstall` | Reinstalacja narzędzi lub zmiana języka frameworka (`pl` ⟷ `en`) |
| `make amu-self-test` | Autotest zdrowia silnika AMU Engine i wykrywanie modyfikacji lokalnych |
| `make amu-workhelp` | Przewodnik po 3 trybach pracy AMU (`copy/clone`, `install`, `update`) |
| `make amu-new` | Tworzy/klonuje nowy projekt z AMU (alias: `amu-clone`) |
| `make amu-global-install` | Instaluje globalne CLI `amu` i cache `~/.amu/` |
| `make amu-global-uninstall` | Usuwa globalne CLI `amu` i cache `~/.amu/` |
| `make amu-clone` | Klonowanie AMU do nowego projektu z poziomu Engine (`DEST=ścieżka`) |
| `make amu-config-update` | Zmiana interwału sprawdzania aktualizacji (7/14/30 dni lub off) |

---

## 🛡 Dyscyplina Git i workflow wielomaszynowy

AMU wymusza wysokie standardy pracy z systemem Git, chroniąc stabilność projektu:

1. **Świętość gałęzi głównej (`main`):** Kod trafiający na `main` musi kompilować się bez ostrzeżeń, przechodzić testy AUnit oraz dowód SPARK co najmniej na Poziomie 1.
2. **Hook `commit-msg` (Conventional Commits):**
   Wymusza format wiadomości commitu: `prefiks: opis po polsku`. Dozwolone prefiksy:
   `add`, `fix`, `docs`, `test`, `refactor`, `style`, `perf`, `build`, `ci`, `chore`, `revert`, `release`, `bump`.
3. **Hook `pre-push` (Read-Only Quality Gate):**
   Przed wysłaniem na `origin/main` automatycznie odpala `make check && make test-all`. Push z błędami semantycznymi lub czerwonymi testami jest blokowany.
4. **Złota zasada gałęzi roboczych (`make git-branch`):**
   Wszelkie ryzykowne refaktoryzacje i nowe funkcjonalności piszemy na gałęziach `feat/*` lub `fix/*`.
5. **Praca na dwóch komputerach (`make git-getsync`):**
   Przed rozpoczęciem sesji na drugiej maszynie synchronizujemy stan poleceniem `make git-getsync`, które wykonuje bezpieczny `git pull --rebase`.
6. **Awaryjny transfer WIP (`make git-push-inprogress`):**
   Pozwala wysłać niedokończony stan prac z flagą `--no-verify`. Działa **wyłącznie na gałęziach roboczych** — gałąź `main` posiada twardą blokadę.

---

## 🤖 Podsystem zrzutów kontekstu dla AI (`dump-txt/`)

AMU posiada zaawansowany podsystem przygotowywania czystego, pozbawionego szumów kontekstu dla modeli językowych (LLM / AI):

- **Brak śmieci kompilatora:** Automatycznie pomija katalogi `obj/`, `bin/`, `alire/`, `lib/`, historię `.git` i pliki IDE.
- **Audyt rozmiaru i tokenów:** Po wygenerowaniu zrzutu AMU natychmiast raportuje:
```text
    Plik docelowy : dump-txt/snapshots/full.txt
    Liczba linii  : 842 | Rozmiar: 34.2 KB | Szacowane tokeny AI: ~5894
```
- **Wzorzec nagłówka w zrzucie:** Na początku zrzutu dokleja ramkę wzorcową nagłówka projektu, dzięki czemu AI generuje kod z właściwymi metadanymi.
- **Opcja kompaktowa (`COMPACT=1`):** Wycina komentarze sekcyjne i puste linie, zmniejszając zużycie tokenów o 30–40%:
```bash
make dump-full COMPACT=1
```

---

## 📄 Licencja i autor

| Atrybut | Szczegóły |
| :--- | :--- |
| **Projekt** | **Ada Makefile Utils Framework (AMU Builder)** · `v3.0.5` |
| **Autor** | PyCoder Gabryl *(PyCoder Labs)* |
| **E-mail** | `pycoder.gabryl@gmail.com` |
| **GitHub** | [github.com/PyCoder-Gabryl/ada-makefile-utils](https://github.com/PyCoder-Gabryl/ada-makefile-utils) |
| **Licencja** | [Apache License 2.0](LICENSE) · [Tłumaczenie PL (informacyjne)](LICENSE_PL.md) · [NOTICE](NOTICE) |
| **Wsparcie OS** | macOS (Apple Silicon / Intel) · Linux *(Windows: w fazie rozwojowej / WIP)* |

