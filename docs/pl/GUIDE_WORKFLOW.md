# Poradnik pracy w AMU Engine (profile, testy, Git, IDE, AI)

## 1. Pięć profili projektu w `make setup-project`

| Profil | Układ `src/` | Zależność `ada_toml` | Typowe zastosowanie |
| :--- | :--- | :--- | :--- |
| **`[1] Program CLI`** | `main.adb` + `app/ configs/ core/ dbase/ driver/ example/ i18n/` *(opcjonalnie `ui/`)* | Tak | Narzędzia konsolowe (domyślnie zero dodatkowych bibliotek; opcjonalnie `ansiada` / `termicap`) |
| **`[2] Program TUI`** | `main.adb` + `app/ configs/ core/ driver/ example/ i18n/ ui/` | Tak | Aplikacje pełnoekranowe i gry (`flyology_tui`, `ncursesada`, `ansiada` + opcjonalny `termicap`, lub czysty ANSI) |
| **`[3] Program GUI`** | `main.adb` + `app/ configs/ core/ driver/ example/ i18n/ ui/` | Tak | Aplikacje okienkowe i webowe (`ada_gui`, `gnoga`, `sdlada`, `asfml`, `aicwl`, `gwindows`) |
| **`[4] Czysta domena SPARK`** | `main.adb` + `core/` *(zero I/O)* | **Nie** | Rdzenie algorytmiczne i weryfikacja formalna AoRTE (`gnatprove`) |
| **`[5] Biblioteka Ada`** | Bez `main.adb` + podprojekt `example/` | Tak | Biblioteki wielomodułowe (`make example-build`, `make example-run`) |

## 2. Kwartet pragm GNAT (`data/configs/*.adc`)
* `<projekt>.adc` — zawsze aktywne: `Assertion_Policy (Check)`, `No_Obsolescent_Features`, `Overflow_Mode (Minimized/Eliminated)`.
* `debug.adc` — tryb debug/validation: `Initialize_Scalars`, `Debug_Policy (Check)`.
* `release.adc` — tryb release: `Debug_Policy (Ignore)`.
* `spark.adc` — dowody SPARK: `Unevaluated_Use_Of_Old (Allow)`.

## 3. Cztery poziomy testów (`make wft`)
* **L1 (co kilka minut):** `make syntax && make build && make test-aunit`
* **L2 (przed commitem):** `make format-check && make build && make test-all`
* **L3 (przed merge na `main`):** `make verify`
* **L4 (audyt wydania):** `make verify && make prove-l3 && make coverage && make metrics && make stats`

## 4. Dyscyplina Git i dwa komputery
1. Hook `commit-msg` wymusza Conventional Commits (`add:`, `fix:`, `docs:`, `test:`, `refactor:`, `build:`, `chore:`...).
2. Hook `pre-push` uruchamia `make check && make test-all` przed wysłaniem na `origin/main`.
3. Pracuj na gałęziach (`make git-branch NAME=feat/xyz`), synchronizuj przez `make git-getsync`.
4. `make git-push-inprogress` działa wyłącznie na gałęziach roboczych (twarda blokada na `main`).

## 5. IDE i zrzuty kontekstu AI (`dump-txt/`)
* `make ide-setup` konfiguruje JetBrains, VS Code (i forki), Zed, GNAT Studio, Helix, Kate, Sublime Text, Vim/Neovim, Emacs, Pulsar, robiąc backup przed nadpisaniem i generując `dump-txt/reports/post-install.txt`.
* `make dump-full COMPACT=1` generuje czysty kontekst kodu do rozmowy z AI (z pominięciem `obj/`, `bin/`, `alire/`, `.git/` i `vendor/`).

## 6. Własne profile użytkownika (`~/.amu/custom-profiles/`)
Możesz dodać własny szablon projektu bez ruszania kodu AMU:
* Utwórz katalog `~/.amu/custom-profiles/<nazwa>/` z opcjonalnym `profile.toml` (`description`, `subdirs`, `strip_ada_toml`, `extra_gpr_withs`), `main.adb.tpl` oraz plikami w `src/`.
* Wybierz profil z listy w `make setup-project` lub podaj `PROFILE=custom:<nazwa>`.

## 7. Cicha instalacja i tabela podsumowania SPARK
* `amu-install.sh --quiet --config preset.toml` zbiera parametry z góry lub z pliku TOML (wzorzec: `amu-builder/amu-install.toml.example`), zapisuje przebieg do `dump-txt/reports/install.log` i wyświetla ścieżki raportów.
* Polecenia `make prove-l1..l3` automatycznie drukują tabelę `Proved | Flow | Unproved | Timeout` i dopisują ją do raportu.

## 8. Benchmarki, sanitizery i bezpieczna migracja

* **`make bench`:** tworzy starter `bench/` (`Ada.Real_Time`) i uruchamia testy wydajności w trybie `-O2` (raport w `dump-txt/reports/bench.txt`).
* **`make test-sanitized`:** kompiluje i uruchamia testy AUnit z `ASan + UBSan` (`BUILD_MODE=sanitized`).
* **Aktualizacja i migracja (`amu update` / `amu migrate`):** obsługuje `--dry-run`, 2 osobne listingi, punkt bezpieczeństwa Git, backup `amu-migrate-*` i raport `dump-txt/reports/amu-update-report.txt`. Skrót `Ctrl+D` przerywa bezpiecznie każde menu.
