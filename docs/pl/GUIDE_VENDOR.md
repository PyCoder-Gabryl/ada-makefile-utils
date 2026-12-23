# Poradnik: podsystem bibliotek zewnętrznych `vendor/`

AMU pozwala bezpiecznie dołączać biblioteki Ada zarówno z katalogu proponowanych bibliotek, jak i z dowolnego adresu GitHub — **także po inicjalizacji projektu**, jeśli na starcie wybrałeś `[0] Bez zewnętrznych bibliotek`.

## 1. Dwa tryby podpinania: `vendor/` vs indeks `alire`

| Biblioteka | Domyślny tryb | Licencja | Platformy | Uwagi |
| :--- | :--- | :--- | :--- | :--- |
| `flyology_tui` | **`vendor/`** | MIT OR Apache-2.0 | macOS, Linux | Brak w indeksie Alire; czysta Ada 2022 (Elm-like) |
| `ansiada` | **`vendor/`** | MIT | macOS, Linux, Windows | Lekki pakiet ANSI (~25 KB); brak detekcji TTY |
| `termicap` | **`vendor/`** | Apache-2.0 WITH LLVM-exception | macOS, Linux, Windows | Detekcja TTY/kolorów/Unicode; wymaga **`GNAT >= 16`** (`sparklib`) |
| `ncursesada` | **`alire`** *(opcjonalnie `vendor/`)* | X11 OR MIT | macOS, Linux | Duży mirror C (`Blady-Com/ncurses`), wymaga `m4` i `cc` |

## 2. Jak AMU podpina bibliotekę?

1. **Preflight:** sprawdza `git`, `curl`, `alr`, `gnat` (w tym wersję >= 16 dla `termicap`), `gprbuild`, `m4`, `cc` i system OS.
2. **Pobieranie:** `git clone --depth 1 --progress` (z fallbackiem `curl -#`) i natychmiastowe **usunięcie wewnętrznego `.git/`**, żeby kod w `vendor/<crate>/` wypychał się normalnie na Twój GitHub (bez pustych gitlinków!).
3. **Podpięcie Alire + GPRbuild:**
   - w `alire.toml` dopisuje **obie** sekcje: `[[depends-on]]` oraz `[[pins]]` (`path = "vendor/<crate>"`),
   - w głównym `*.gpr` dopisuje czyste `with "<gpr_name>";` (bez kolizji z `GPR_PROJECT_PATH` Alire),
   - zapisuje wpis w `vendor/vendor-lock.toml` i tworzy `vendor/README.md`.
4. **Higiena projektu:** `.gitignore` wyklucza wyłącznie artefakty builda (`vendor/*/obj/`, `lib/`, `bin/`, `alire/`, `config/`), a `update-project-meta.py`, `amu-dump.py` i `amu-info.py` automatycznie omijają `vendor/`.

## 3. Codzienne operacje

```bash
make vendor-list                                      # Stan bibliotek, rozmiar, kopie
make vendor-add                                       # Interaktywny wybór lub własny URL
make vendor-add LIB=flyology_tui                      # Konkretna biblioteka z katalogu
make vendor-add URL=https://github.com/owner/repo     # Dowolne repozytorium GitHub
make vendor-scan                                      # Rejestracja katalogów wrzuconych ręcznie
make vendor-check                                     # Sprawdzenie aktualizacji (fail-safe)
make vendor-update LIB=ansiada                        # Diff -> potwierdzenie -> backup -> update
make vendor-rollback LIB=ansiada                      # Przywrócenie wersji sprzed aktualizacji
make vendor-backup-list                               # Podgląd kopii w dump-txt/backup/vendor/
make vendor-backup-clean KEEP=1                       # Zostawia tylko najnowszą kopię
make vendor-backup-clean ALL=1                        # Czyści wszystkie kopie (zwolnienie miejsca)
```

## 4. Kopie zapasowe i praca na dwóch komputerach

* `make vendor-update` zawsze zapisuje starą wersję w `dump-txt/backup/vendor/<crate>/<timestamp>/`.
* `make vendor-rollback` przenosi wadliwą wersję do `*-broken/`, więc nawet rollback jest odwracalny.
* Ponieważ `dump-txt/` nie jest w Git, na **drugim komputerze** zawsze możesz cofnąć aktualizację `vendor/` przez standardowe `git revert` / `git checkout`.
* Pasywny check `check_vendor_updates = true` w `amu/config-amu/amu-config.toml` sprawdza aktualizacje tylko raz na `check_interval_days` dni, wyłącznie w terminalu interaktywnym i nigdy nie blokuje pracy offline.
