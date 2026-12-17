# @PROJECT@

[![Ada 2022](https://img.shields.io/badge/Ada-2022-blue.svg?style=for-the-badge&logo=ada)](https://learn.adacore.com/)
[![SPARK](https://img.shields.io/badge/SPARK-Formally_Proven-green.svg?style=for-the-badge)](https://www.adacore.com/about-spark)
[![Alire](https://img.shields.io/badge/Package_Manager-Alire_Ready-teal.svg?style=for-the-badge)](https://alire.ada.dev/)
[![License](https://img.shields.io/badge/License-Apache_2.0-orange.svg?style=for-the-badge)](LICENSE)
[![Platform](https://img.shields.io/badge/Platform-macOS_%7C_Linux_%7C_Windows-lightgrey.svg?style=for-the-badge)](#)
[![Version](https://img.shields.io/badge/Version-0.1.0-brightgreen.svg?style=for-the-badge)](VERSION)

> Projekt @PROJECT@ utworzony w standardzie Ada 2022 ze SPARK i testami AUnit przy użyciu **Ada Makefile Utils Framework (AMU, @YEAR@)**.

---

## 📑 Opis

<!-- Jeden akapit: co robi projekt, dla kogo i po co. -->

## 🛠 Wymagania

- GNAT + GNATprove (SPARK) oraz Alire (`alr`)
- opcjonalnie: GNATcov (pokrycie kodu), `gh` (GitHub CLI), `fzf` (podgląd TUI)

## 🚀 Szybki start

```bash
make help         # kokpit poleceń pogrupowany tematycznie (AMU Engine)
make help-all     # pełny alfabetyczny spis wszystkich celów
make wf           # przewodnik po 4 etapach cyklu życia projektu
make wft          # 4-poziomowa procedura testowania i weryfikacji
make check        # diagnostyka + składnia + kontrola stylu Read-Only
make build        # kompilacja deweloperska (debug: -O0, asercje, symbole)
make run          # uruchomienie aplikacji przez Alire (lub make run-bin)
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
| `amu/` | Wbudowany silnik automatyzacji AMU Engine |

## 🛡 Konwencje i dyscyplina

- **Commity i wersjonowanie:** zgodnie z [CONTRIBUTING.md](CONTRIBUTING.md) (format `prefiks: opis po polsku`).
- **Plan rozwoju:** kamienie milowe w [ROADMAP.md](ROADMAP.md).
- **Nowy moduł:** `make new-module NAME=nazwa DIR=core` (tworzy pakiety nadrzędne `Pure`).
- **Nowy test:** `make new-test NAME=nazwa` (szkielet testu AUnit w `tests/`).
- **Wydanie wersji:** `make release LEVEL=patch|minor|major`.

---

## 📄 Licencja i autor

- **Projekt:** @PROJECT@ (@PROJECT_LOWER@)
- **Autor:** @AUTHOR@
- **E-mail:** `@EMAIL@`
- **GitHub:** [@GITHUB@/@PROJECT_LOWER@](@GITHUB@/@PROJECT_LOWER@)
- **Licencja:** Apache License 2.0 — szczegóły w pliku [LICENSE](LICENSE) oraz [NOTICE](NOTICE).
