<!--
================================================================================
PROJECT:          @PROJECT@
AUTHOR:           @AUTHOR@
EMAIL:            @EMAIL@
GITHUB:           @GITHUB@/@PROJECT_LOWER@
LICENSE:          Apache License 2.0
--------------------------------------------------------------------------------
DESCRIPTION:      Główna dokumentacja projektu @PROJECT@ (wygenerowana przez AMU Engine).
--------------------------------------------------------------------------------
PATH:             README.md
CREATED:          @DATE@
================================================================================
-->

# @PROJECT@

<p align="center">
  <a href="https://learn.adacore.com/"><img src="https://img.shields.io/badge/Ada-2022-blue.svg?style=for-the-badge&logo=ada" alt="Ada 2022"></a>
  <a href="https://www.adacore.com/about-spark"><img src="https://img.shields.io/badge/SPARK-Formally_Proven-green.svg?style=for-the-badge" alt="SPARK"></a><br>
  <a href="https://alire.ada.dev/"><img src="https://img.shields.io/badge/Package_Manager-Alire_Ready-teal.svg?style=for-the-badge" alt="Alire"></a>
  <a href="VERSION"><img src="https://img.shields.io/badge/Version-0.1.0-brightgreen.svg?style=for-the-badge" alt="Version"></a><br>
  <a href="#"><img src="https://img.shields.io/badge/Platform-macOS_%7C_Linux_(Win_WIP)-lightgrey.svg?style=for-the-badge" alt="Platform"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-Apache_2.0-orange.svg?style=for-the-badge" alt="Apache 2.0"></a>
</p>

> Projekt **@PROJECT@** utworzony w standardzie Ada 2022 ze SPARK i testami AUnit przy użyciu **Ada Makefile Utils Framework (AMU Engine, @YEAR@)**.

---

## 📑 Opis

<!-- Jeden akapit: co robi projekt, dla kogo i po co. -->

## 🛠 Wymagania i platformy

- **Wspierane systemy:** macOS (Apple Silicon / Intel) oraz Linux *(Windows: wsparcie WIP w AMU)*
- **Toolchain:** GNAT + GNATprove (SPARK) oraz Alire (`alr`)
- **Opcjonalnie:** GNATcov (pokrycie kodu), `gh` (GitHub CLI), `fzf` (podgląd TUI)

## 🚀 Szybki start

```bash
make help         # kokpit poleceń pogrupowany tematycznie (AMU Engine)
make help-all     # pełny alfabetyczny spis wszystkich celów
make wf           # przewodnik po 4 etapach cyklu życia projektu
make wft          # 4-poziomowa procedura testowania i weryfikacji
make check        # diagnostyka + składnia + kontrola stylu Read-Only
make build        # kompilacja deweloperska (debug)
make run          # uruchomienie aplikacji przez Alire (dla Programu)
make test-aunit   # kompilacja i uruchomienie testów jednostkowych AUnit
make prove-l1     # SPARK L1: analiza przepływu danych (Data Flow)
make verify       # pełna 5-etapowa bramka jakości przed scaleniem na main
```

## 📁 Struktura katalogów

| Katalog | Rola w projekcie |
| :--- | :--- |
| `src/app/` | Orkiestracja procesów i punkt wejścia logiki |
| `src/configs/` | Konfiguracja aplikacji (TOML + bezpieczny fallback w kodzie) |
| `src/core/` | Czysta logika dziedzinowa (`SPARK_Mode On`, zero I/O) |
| `src/dbase/` | Repozytoria i warstwa dostępu do danych |
| `src/driver/` | Sterowniki systemowe i integracje zewnętrzne |
| `src/example/` | Wzorcowy moduł startowy ze SPARK (można usunąć) |
| `src/i18n/` | Warstwa tekstów i komunikatów (bez diakrytyki w UI) |
| `data/` | Pragmy kompilatora `.adc`, konfiguracje TOML/JSON, zasoby |
| `tests/` | Niezależna uprząż testów jednostkowych AUnit |
| `doc/` | Dokumentacja techniczna projektu |
| `amu/` | Wbudowany silnik automatyzacji **AMU Engine** |

## 🛡 Konwencje i dyscyplina

- **Commity i wersjonowanie:** zgodnie z [CONTRIBUTING.md](CONTRIBUTING.md) (format `prefiks: opis po polsku`).
- **Plan rozwoju:** kamienie milowe w [ROADMAP.md](ROADMAP.md).
- **Biblioteki zewnętrzne:** `make vendor-add` (katalog AMU lub własny adres GitHub).
- **Nowy test:** dodaj przypadek AUnit w `tests/` i zarejestruj w `test_runner.adb`.
- **Wydanie wersji:** `make release LEVEL=patch|minor|major`.

---

## 📄 Licencja i autor

| Atrybut | Szczegóły |
| :--- | :--- |
| **Projekt** | **@PROJECT@** (`@PROJECT_LOWER@`) |
| **Autor** | @AUTHOR@ |
| **E-mail** | `@EMAIL@` |
| **GitHub** | [@GITHUB@/@PROJECT_LOWER@](@GITHUB@/@PROJECT_LOWER@) |
| **Licencja** | [Apache License 2.0](LICENSE) · [NOTICE](NOTICE) |
| **Narzędzia** | Ada Makefile Utils Framework (AMU Engine) |
