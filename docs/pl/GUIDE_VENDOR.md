# Poradnik: podsystem bibliotek zewnętrznych `vendor/`

AMU pozwala bezpiecznie dołączać biblioteki Ada zarówno z katalogu proponowanych bibliotek (CLI, TUI, GUI), jak i z dowolnego adresu GitHub — **także po inicjalizacji projektu**, jeśli na starcie wybrałeś `[0] Bez zewnętrznych bibliotek`.

## 1. Trzy tryby podpinania: `vendor/` vs indeks `alire` vs `submodule`

### Biblioteki CLI / TUI
| Biblioteka | Domyślny tryb | Plik GPR | Licencja | Platformy | Uwagi |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `flyology_tui` | **`vendor/`** | `flyology_tui` | MIT OR Apache-2.0 | macOS, Linux | Brak w indeksie Alire; czysta Ada 2022 (Elm + mysz) |
| `ansiada` | **`vendor/`** | `ansiada` | MIT | macOS, Linux, Windows | Lekki pakiet ANSI (~25 KB); brak detekcji TTY |
| `termicap` | **`vendor/`** | `termicap` | Apache-2.0 WITH LLVM-exception | macOS, Linux, Windows | Detekcja TTY/kolorów/Unicode; wymaga **`GNAT >= 16`** (`sparklib`) |
| `ncursesada` | **`alire`** *(opcjonalnie `vendor/`)* | `lib_adacurses` | X11 OR MIT | macOS, Linux | Duży mirror C (`Blady-Com/ncurses`), wymaga `m4` i `cc` |

### Biblioteki GUI
| Biblioteka | Domyślny tryb | Plik GPR | Licencja | Platformy | Wymagania systemowe |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `ada_gui` | **`alire`** *(opcjonalnie `vendor/`)* | `ada_gui` | BSD-3-Clause | macOS, Linux, Windows | Brak (wewnętrzna zaadaptowana Gnoga) |
| `gnoga` | **`alire`** *(opcjonalnie `vendor/`)* | `lib_gnoga` | GPL-3.0-only WITH GCC-exception-3.1 | macOS, Linux, Windows | Brak |
| `sdlada` | **`alire`** *(opcjonalnie `vendor/`)* | `sdlada` | Zlib | macOS, Linux, Windows | `pkg:sdl2` (`pkg-config`) |
| `asfml` | **`alire`** *(opcjonalnie `vendor/`)* | `asfml` | custom-zlib-acknowledgement | macOS, Linux, Windows | `pkg:sfml-graphics` (`pkg-config`) |
| `aicwl` | **`alire`** *(opcjonalnie `vendor/`)* | `aicwl` | GPL-2.0-or-later WITH GCC-exception-3.1 | macOS, Linux, Windows | `pkg:gtk+-3.0` (`pkg-config`) |
| `gwindows` | **`alire`** | `gwindows` | GPL-3.0-or-later WITH GCC-exception-3.1 | Windows | Tylko Windows |

## 2. Jak AMU podpina, kontroluje i odpina bibliotekę?

1. **Preflight:** sprawdza `git`, `curl`, `alr`, `gnat` (w tym >= 16 dla `termicap`), `gprbuild`, `m4`, `cc`, system OS oraz biblioteki C przez **`pkg-config`** (`pkg:sdl2`, `pkg:sfml-graphics`, `pkg:gtk+-3.0`).
2. **Pobieranie:** `git clone --depth 1 --progress` (z fallbackiem `curl -#`) i natychmiastowe **usunięcie wewnętrznego `.git/`**, żeby kod w `vendor/<crate>/` wypychał się na Twój GitHub bez pustych gitlinków.
3. **Podpięcie Alire + GPRbuild:**
   - w `alire.toml` dopisuje **obie** sekcje: `[[depends-on]]` oraz `[[pins]]` (`path = "vendor/<crate>"` w trybie `vendor`),
   - dopisuje `with "<gpr_name>";` zarówno do **głównego `*.gpr`**, jak i do **`tests/tests.gpr`** (żeby `make test-aunit` i pokrycie działały bez błędów),
   - zapisuje wpis w `vendor/vendor-lock.toml` wraz z sumą integralności **`tree_sha256`** oraz tworzy `vendor/README.md`.
4. **Higiena i `make doctor`:** `.gitignore` wyklucza wyłącznie artefakty builda (`vendor/*/obj/`, `lib/`, `bin/`, `alire/`, `config/`), `update-project-meta.py`/`amu-dump.py`/`amu-info.py` pomijają `vendor/`, a `make doctor` weryfikuje spójność podpięć i ewentualne modyfikacje plików (`modified` wg `tree_sha256`).

## 3. Codzienne operacje

```bash
make vendor-list                                      # Stan bibliotek, rozmiar, kopie, integralność
make vendor-add                                       # Interaktywny wybór lub własny URL GitHub
make vendor-add LIB=flyology_tui                      # Konkretna biblioteka z katalogu
make vendor-add URL=https://github.com/owner/repo     # Dowolne repozytorium GitHub
make vendor-scan                                      # Rejestracja katalogów wrzuconych ręcznie
make vendor-check                                     # Sprawdzenie aktualizacji (fail-safe)
make vendor-update LIB=ansiada                        # Diff + Release Notes -> backup -> update
make vendor-rollback LIB=ansiada                      # Przywrócenie wersji sprzed aktualizacji
make vendor-remove LIB=ansiada                        # Backup *-removed + odpięcie z alire.toml i *.gpr
make vendor-backup-list                               # Podgląd kopii w dump-txt/backup/vendor/
make vendor-backup-clean KEEP=1                       # Zostawia tylko najnowszą kopię
make vendor-backup-clean ALL=1                        # Czyści wszystkie kopie (zwolnienie miejsca)
```

## 4. Kopie zapasowe i praca na dwóch komputerach

* `make vendor-update` zawsze zapisuje starą wersję w `dump-txt/backup/vendor/<crate>/<timestamp>/`, a przed potwierdzeniem wyświetla podgląd Release Notes z GitHub API (gdy dostępny).
* `make vendor-rollback` przenosi wadliwą wersję do `*-broken/`, więc nawet rollback jest odwracalny.
* `make vendor-remove` zachowuje kopię w `*-removed/` i sprząta `vendor-lock.toml`, `alire.toml`, root `*.gpr` oraz `tests/tests.gpr`.
* Ponieważ `dump-txt/` nie jest w Git, na **drugim komputerze** zawsze cofniesz aktualizację `vendor/` przez standardowe `git revert` / `git checkout`.
* Pasywny check `check_vendor_updates = true` w `amu/config-amu/amu-config.toml` działa co `check_interval_days` dni, tylko w terminalu interaktywnym i nigdy nie blokuje pracy offline.

## 5. Tryb `submodule` i wsparcie C/SDL2 na macOS

* **`MODE=submodule`:** `make vendor-add LIB=ansiada MODE=submodule` podpina bibliotekę jako submoduł Git w `vendor/<crate>/` (wymaga zainicjalizowanego `.git`; wspiera `vendor-update`, `vendor-rollback` po commicie oraz `vendor-remove`).
* **macOS SDK + C (`Ada_GUI`, `SDLAda`):** `alire.toml.tpl` ustawia `C_INCLUDE_PATH` i `LIBRARY_PATH` (aktywny SDK z `xcrun` + `/opt/homebrew`), a `SDLAda` automatycznie dopisuje flagi linkera w `*.gpr` (usuwane przy `vendor-remove`).
