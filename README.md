<!--
================================================================================
PROJECT:          Ada Makefile Utils Framework (AMU Builder)
AUTHOR:           PyCoder Gabryl
EMAIL:            pycoder.gabryl@gmail.com
GITHUB:           https://github.com/PyCoder-Gabryl/ada-makefile-utils
LICENSE:          Apache License 2.0
--------------------------------------------------------------------------------
DESCRIPTION:      Główna dokumentacja i samouczek frameworka AMU v3.9.1 (PL).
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
  <a href="VERSION"><img src="https://img.shields.io/badge/Version-3.9.1-brightgreen.svg?style=for-the-badge" alt="Version 3.9.1"></a><br>
  <a href="#-wymagania-i-platformy"><img src="https://img.shields.io/badge/Platform-macOS_%7C_Linux_(Win_WIP)-lightgrey.svg?style=for-the-badge" alt="Platform"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-Apache_2.0-orange.svg?style=for-the-badge" alt="Apache 2.0"></a>
</p>

> **AMU** to kompletny zestaw inżynierski dla **Ada 2022** i **SPARK**: łączy **Builder** (źródłowy framework i instalator), **kreator 5 profili projektu** (`CLI`, `TUI`, `GUI`, `SPARK`, `Library`), **Engine** (**111 celów Make** w `00..10.mk`) oraz **menedżer bibliotek lokalnych `vendor/`** z bezpiecznymi kopiami zapasowymi i rollbackiem.

---

## Jak to wszystko działa? (duży obrazek)

Ten sam cienki `Makefile` automatycznie wykrywa, czy jesteś w repozytorium **AMU Builder** (istnieje `.amu-repo`), czy w **zainstalowanym projekcie Ada** (**AMU Engine**):

```mermaid
flowchart LR
    B["AMU Builder<br/>(repozytorium źródłowe .amu-repo)"] --> I["Instalator / CLI amu<br/>(amu-install.sh, amu-clone.sh, amu-migrate.py, amu-attach.py)"]
    I --> E["Projekt Ada + AMU Engine<br/>(Makefile + amu/tools/00..10.mk)"]
    I --> M["Dokumentacja offline<br/>(docs/pl/* -> amu/misc/)"]
    E --> S["Kreator amu-setup.py<br/>(CLI / TUI / GUI / SPARK / Library)"]
    S --> V["Zarządca vendor/<br/>(amu-vendor*.py + vendor-lock.toml)"]
```

* **AMU Builder** (`amu-builder/` + `amu-engine/`): rozwijasz, testujesz (`make test-pl`, `make test-en`, `make check-parity`) i instalujesz framework.
* **Instalator i inicjator**: w 5 krokach kopiuje `amu/` (z sumami SHA-256) oraz odpowiednią wersję językową poradników z `docs/pl/` (albo `docs/en/`) **do `amu/misc/`** — nigdy nie zaśmieca katalogu `doc/` Twojego projektu Ada.
* **AMU Engine**: żyje w `amu/` w środku Twojego projektu; daje codzienne budowanie, testy AUnit, dowody SPARK (`gnatprove`), `GNATcov`, konfigurator IDE, zrzuty AI (`dump-txt/`), Git hooks oraz `make vendor-*`.

---

## Szybki start (3 ścieżki)

### Ścieżka A — Globalne CLI `amu` (najwygodniejsza)
```bash
# Raz na komputerze (w repozytorium AMU):
make amu-global-install

# Potem z dowolnego miejsca na dysku:
amu config                  # domyślny autor, e-mail, GitHub w ~/.amu/user-config.toml
amu new ../moj-projekt      # pobiera AMU, odpala instalator i kreator 5 profili
amu install ../moj-projekt  # instalacja lub integracja z istniejącym projektem
amu update ../moj-projekt   # aktualizacja lub migracja v0-v2 -> v3 (--dry-run)
amu migrate ../moj-projekt  # alias dla update przy migracji niekompatybilnej
```

### Ścieżka B — Klonowanie z repozytorium AMU
```bash
make amu-clone DEST=../moj-projekt
```

### Ścieżka C — Wpięcie w istniejący projekt Ada
```bash
bash amu-builder/amu-install.sh /sciezka/do/starego/projektu
# Lub cicha instalacja z presetem TOML (wzorzec: amu-builder/amu-install.toml.example):
bash amu-builder/amu-install.sh ../moj-projekt --quiet --config preset.toml
```
*(Uruchamia `amu-attach.py`: archiwizuje stare pliki `Makefile`/`*.mk` i bezpiecznie scala `.gitignore`.)*

### Pierwsza pętla pracy po utworzeniu projektu
```bash
cd ../moj-projekt
make check        # doctor + syntax + format-check (Read-Only)
make build        # kompilacja debug (-O0, -g, -gnata, -gnato)
make test-aunit   # testy jednostkowe AUnit
make prove-l1     # dowód przepływu danych SPARK
make run          # uruchomienie aplikacji (w TUI uruchamiaj w terminalu)
```

---

## Jak działa instalator i kreator 5 profili (`make setup-project`)

```mermaid
flowchart TD
    A["make amu-install / amu new"] --> B["1. Język (pl / en) + profil IDE (amu-ide.py)"]
    B --> C["2. Kopia amu/ + docs/pl lub docs/en do amu/misc/ + SHA-256"]
    C --> D["3. Makefile + opcjonalny setup-project (amu-setup.py)"]
    D --> P1["[1] Program CLI<br/>opcja: AnsiAda / Termicap"]
    D --> P2["[2] Program TUI<br/>Flyology TUI / Ncursesada / AnsiAda / ANSI"]
    D --> P3["[3] Program GUI<br/>Ada_GUI / Gnoga / SDLAda / ASFML / AICWL"]
    D --> P4["[4] Czysta domena SPARK<br/>src/main.adb + src/core/ (zero I/O, bez ada_toml)"]
    D --> P5["[5] Biblioteka Ada<br/>library project + example/"]
    P2 --> V["Dwukrok bibliotek: dodać Termicap?<br/>vendor/ lub indeks Alire lub własny URL GitHub"]
```

* **Profil `CLI`:** lekka aplikacja konsolowa, domyślnie zero dodatkowych bibliotek; opcjonalnie `ansiada`, `termicap` lub własny URL GitHub.
* **Profil `TUI`:** dwustopniowy wybór — najpierw silnik (`flyology_tui` rekomendowany do gier, `ncursesada` domyślnie przez indeks Alire, `ansiada` albo `none` w czystej Adzie), potem opcjonalny dodatek `termicap`. W kroku `[5/5]` instalatora automatyczne `make run` jest dla `PROFILE=tui` bezpiecznie pomijane.
* **Profil `SPARK`:** zawsze `src/main.adb` + `src/core/` z `pragma SPARK_Mode (On);`, bez zależności `ada_toml` i bez I/O — gotowe pod `make prove-l1..l3`.
* **Profil `Library`:** projekt `library project` bez `main.adb`, z dedykowanym podprojektem `example/` (`09-example.mk`).
* **Własne profile (`~/.amu/custom-profiles/<nazwa>/`):** wrzucasz opcjonalny `profile.toml` + `src/*.tpl` i wybierasz je w kreatorze (`PROFILE=custom:<nazwa>`).
* **Tryb nieinteraktywny (CI/testy):** `PROFILE=cli|tui|gui|spark|library`, `TUI_ENGINE=`, `TERMICAP=`, `VENDOR_URL=`, `VENDOR_MODE=vendor|alire`, `OFFLINE_VENDOR=1`, `AUTO=1`.

---

## Zarządzanie bibliotekami zewnętrznymi (`vendor/`)

```mermaid
flowchart LR
    ADD["make vendor-add<br/>(katalog AMU lub URL GitHub)"] --> PRE["Preflight<br/>(alr, gnat, m4, cc, OS)"]
    PRE --> VEN["vendor/&lt;crate&gt;/ (bez .git)<br/>+ vendor-lock.toml + [[pins]] + with"]
    VEN --> CHK["make vendor-check<br/>(lub pasywnie co N dni)"]
    CHK --> UPD["make vendor-update<br/>(staging + diff + potwierdzenie)"]
    UPD --> BKP["dump-txt/backup/vendor/<br/>(bezpieczna kopia starej wersji)"]
    UPD --> TEST["make check && make build"]
    TEST -->|problem| RB["make vendor-rollback"]
    TEST -->|OK| CLN["make vendor-backup-clean"]
```

* **Dlaczego `vendor/`?** Kod trafia lokalnie do `vendor/<crate>/` **bez wewnętrznego `.git/`**, więc bez kolizji wypychasz go na własny GitHub, a GitHub Linguist nie zawyża statystyk obcych języków.
* **Dlaczego `flyology_tui` jest w `vendor/`, a `ncursesada` domyślnie w `alire`?** `flyology_tui` nie ma jeszcze w indeksie Alire, natomiast `Blady-Com/ncurses` to duży mirror C wymagający `m4` i `cc` — domyślnie lżej brać go z indeksu Alire (pełny `vendor/` nadal dostępny jako opcja).
* **Okresowy check:** flaga `check_vendor_updates = true` w `amu/config-amu/amu-config.toml` sprawdza aktualizacje w trybie *fail-safe* razem z `amu-check-update.py` (tylko w TTY, zero ruchu gdy brak `vendor-lock.toml`).

---

## Top 15 poleceń na co dzień (pełna lista 111 celów w `docs/pl/COMMANDS.md`)

| Polecenie | Co robi |
| :--- | :--- |
| `make help` / `make help-tui` | Kokpit pomocy / przeglądarka `fzf` |
| `make wf` / `make wft` | Przewodniki cyklu życia i 4 poziomów testów |
| `make check` | `doctor` + `syntax` + `format-check` (Read-Only) |
| `make build` / `make build-release` | Kompilacja debug / produkcja (`-O2 -gnatwe`) |
| `make test-aunit` / `make test-all` | Testy AUnit / AUnit + SPARK L1 |
| `make prove-l1` / `prove-l2` / `prove-l3` | Dowody SPARK + tabela `Proved/Flow/Unproved/Timeout` |
| `make verify` | Główna bramka jakości przed `main` |
| `make coverage` / `make show-coverage` | Pokrycie kodu `GNATcov` i podgląd `.xcov` |
| `make ide-setup` | Profile JetBrains, VS Code (i forki), Zed, GNAT Studio, Helix, Kate, Sublime Text, Vim/Neovim, Emacs, Pulsar |
| `make git-branch` / `make git-getsync` | Gałęzie robocze i synchronizacja `pull --rebase` |
| `make dump-full COMPACT=1` | Zrzut kontekstu AI (omija `obj/`, `bin/`, `vendor/`) |
| `make vendor-add` / `make vendor-list` | Dodawanie bibliotek (katalog/URL) i podgląd stanu |
| `make vendor-check` / `make vendor-update` | Sprawdzanie i bezpieczna aktualizacja `vendor/` |
| `make vendor-rollback` / `vendor-backup-clean` | Cofnięcie aktualizacji i czyszczenie starych kopii |
| `make amu-status` / `make amu-update` | Audyt sum SHA-256 i aktualizacja samego `amu/` |

---

## FAQ — częste pytania

1. **Wybrałem `[0]` (bez bibliotek) przy tworzeniu projektu — czy mogę dodać bibliotekę później?**
   Tak: uruchom `make vendor-add` (wybór z listy) albo `make vendor-add URL=https://github.com/owner/repo`.
2. **Gdzie w projekcie Ada trafia dokumentacja AMU z `docs/`?**
   Do **`amu/misc/`** (tylko wybrany język: `docs/pl/*` albo `docs/en/*`). Katalog `doc/` Twojego projektu Ada pozostaje nietknięty.
3. **Czy `termicap` ma specjalne wymagania?**
   Tak — zależy od `sparklib`, który wymaga **`GNAT >= 16`**. Preflight sprawdza to jeszcze przed pobraniem.
4. **Co jeśli `make vendor-update` zepsuł kompilację?**
   Na tej samej maszynie uruchom `make vendor-rollback` (stara wersja wraca z `dump-txt/backup/vendor/`). Na drugim komputerze użyj `git revert` / `git checkout`.
5. **Dlaczego IDE uruchamiane z Docka na macOS nie widzi `alr`?**
   Aplikacje GUI nie dziedziczą pełnego `PATH` z powłoki — dodaj `~/.alire/bin` do `PATH` / `launchctl`. Raport `dump-txt/reports/post-install.txt` przypomina o tym automatycznie.
6. **Jak przełączyć język AMU z `pl` na `en` (lub odwrotnie)?**
   Uruchom `make amu-reinstall` w katalogu projektu — kod `src/`, `tests/`, `data/` i `vendor/` pozostaną nietknięte.
7. **Jak bezpiecznie zaktualizować stary projekt `v0.x`/`v1.x`/`v2.x` do `v3.9.1`?**
   Uruchom `amu update /sciezka/do/projektu --dry-run`, a po sprawdzeniu listingu właściwe `amu update /sciezka/do/projektu` (pełny backup w `dump-txt/backup/` + punkt Git).

---

## Struktura repozytorium i głębsza dokumentacja

```text
ada-makefile-utils/
├── Makefile                  # Cienki punkt wejścia (Builder vs Engine)
├── VERSION                   # 3.9.1
├── CHANGELOG/                # Historia zmian (changelog-1.0.0.txt .. 3.9.1.txt)
├── docs/
│   ├── pl/                   # COMMANDS.md, GUIDE_VENDOR.md, GUIDE_WORKFLOW.md
│   └── en/                   # Angielskie odpowiedniki 1:1
├── amu-builder/              # Narzędzia źródłowe, instalator (--quiet/--config), IDE, attach, dump
├── tests-amu/                # Modułowy system self-testów (make test-suite / make test-live)
└── amu-engine/
    ├── pl/                   # engine/tools/ (00..10.mk), scripts/ (amu-setup.py, amu-vendor*.py), ada-init/profiles/, ide/
    └── en/                   # 100% parzystości AST i celów Make z pl/
```

* **Pełny katalog 111 celów Make:** [docs/pl/COMMANDS.md](docs/pl/COMMANDS.md)
* **Poradnik `vendor/`:** [docs/pl/GUIDE_VENDOR.md](docs/pl/GUIDE_VENDOR.md)
* **Poradnik pracy w Engine (profile, testy, Git, IDE, AI):** [docs/pl/GUIDE_WORKFLOW.md](docs/pl/GUIDE_WORKFLOW.md)
* **Plany rozwoju (dalsze ścieżki badawczo-rozwojowe):** [ROADMAP.md](ROADMAP.md)

---

## 🖥 Wymagania i platformy

* **W pełni wspierane:** **macOS** (ARM64 / Intel) oraz **Linux**.
* **WIP:** **Windows** (patrz [ROADMAP.md](ROADMAP.md)).
* **Narzędzia:** `alr` (2.1+), `gnat` (13–16; `16+` dla `termicap`), `gprbuild`, `git`, `python3` (3.10+), `make`; opcjonalnie: `gnatprove`, `gnatcov`, `gnatpp`, `gnatmetric`, `m4`, `cc`, `gh`, `fzf`.

---

## 📄 Licencja i autor

| Atrybut | Szczegóły |
| :--- | :--- |
| **Projekt** | **Ada Makefile Utils Framework (AMU Builder)** · `v3.9.1` |
| **Autor** | PyCoder Gabryl *(PyCoder Labs)* |
| **E-mail** | `pycoder.gabryl@gmail.com` |
| **GitHub** | [github.com/PyCoder-Gabryl/ada-makefile-utils](https://github.com/PyCoder-Gabryl/ada-makefile-utils) |
| **Licencja** | [Apache License 2.0](LICENSE) · [Tłumaczenie PL](LICENSE_PL.md) · [NOTICE](NOTICE) |
| **Wsparcie OS** | macOS (Apple Silicon / Intel) · Linux *(Windows: WIP)* |
