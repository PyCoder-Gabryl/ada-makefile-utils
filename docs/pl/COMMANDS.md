# Katalog poleceń Make — AMU Engine (`00..10.mk`, 113 celów)

> Pełna referencja wszystkich **113 celów** (`109` w projektach typu Program + `4` cele podprojektu `example/` w Bibliotece).
> W projekcie zainstalowanym ten plik trafia automatycznie do `amu/misc/COMMANDS.md`.

## [01-init] Inicjalizacja projektu i profili (8)
| Polecenie | Opis |
| :--- | :--- |
| `make setup-project` | Kreator 5 profili (`PROFILE=cli\|tui\|gui\|spark\|library`, `TUI_ENGINE=`, `GUI_ENGINE=`, `TERMICAP=`, `VENDOR_URL=`, `VENDOR_MODE=`, `OFFLINE_VENDOR=1`, `AUTO=1`) |
| `make init-all` | Pełna inicjalizacja: `setup-project` + `git-init` |
| `make git-init` | Inicjalizuje Git (`main`), instaluje hooki `commit-msg` i `pre-push`, pyta o GitHub |
| `make gh-repo` | Tworzy repozytorium na GitHubie przez `gh` (SSH) i wypycha kod |
| `make ide-setup` | Konfiguruje profile IDE (JetBrains, VS Code (i forki), Zed, GNAT Studio, Helix, Kate, Sublime Text, Vim/Neovim, Emacs, Pulsar) i `post-install.txt` |
| `make update-headers` | Aktualizuje nagłówki projektu (pomija `amu/` i `vendor/`) |
| `make header-ada` | Dodaje 80-znakowy nagłówek do pliku Ada (`FILE=sciezka`) |
| `make git-reset` | Usuwa `.git` i cofa `VERSION` do `0.1.0` (`CONFIRM=1`) |

## [02-build] Budowanie, uruchamianie i czyszczenie (10)
| Polecenie | Opis |
| :--- | :--- |
| `make build` | Kompilacja deweloperska (`-O0`, `-g`, `-gnata`, `-gnato`) |
| `make build-release` | Kompilacja produkcyjna (`-O2`, `-gnatn`, `-gnatwe`) |
| `make build-sanitized` | Kompilacja diagnostyczna z sanitizerami (ASan + UBSan, `-O1 -g`) |
| `make rebuild` | Czysta rekompilacja (`clean` + `build`) |
| `make run` | Uruchomienie przez `alr run` |
| `make run-bin` | Bezpośrednie uruchomienie binarki z `bin/` |
| `make clean` | Usuwa `obj/`, `bin/`, `lib/` i artefakty testów |
| `make clean-logs` | Usuwa pliki `logs/*.log` |
| `make clean-reports` | Czyści raporty w `dump-txt/reports/` |
| `make clean-all` | Gruntowne czyszczenie wraz ze zrzutami i cache Alire |

## [03-test] Testy AUnit, SPARK i pokrycie kodu (13)
| Polecenie | Opis |
| :--- | :--- |
| `make verify` | Bramka jakości: `syntax` -> `rebuild` -> `build-release` -> `test-aunit` -> `prove-l2` |
| `make test-all` | Szybka weryfikacja: `test-aunit` -> `prove-l1` |
| `make test-aunit` | Kompilacja i wykonanie testów AUnit (`tests/`) |
| `make test` | Skrót testów jednostkowych |
| `make test-sanitized` | Testy AUnit z ASan + UBSan (`BUILD_MODE=sanitized`) |
| `make bench` | Mikrobenchmarki `Ada.Real_Time` (`-O2`, `bench/`) |
| `make prove-l1` | SPARK Poziom 1 (Data Flow) |
| `make prove-l2` | SPARK Poziom 2 (dowód AoRTE) |
| `make prove-l3` | SPARK Poziom 3 (pełne kontrakty `Pre`/`Post`) |
| `make coverage` | Pokrycie kodu testami AUnit (`GNATcov`, `stmt+decision`) |
| `make coverage-app` | Pokrycie kodu przy ręcznym uruchomieniu aplikacji |
| `make coverage-summary` | Podsumowanie procentowe pokrycia |
| `make show-coverage` | Przeglądarka TUI raportów `.xcov` (`fzf`) |

## [04-utils] Diagnostyka, styl, metryki i SemVer (17)
| Polecenie | Opis |
| :--- | :--- |
| `make check` | Kontrola Read-Only: `syntax` -> `format-check` |
| `make doctor` | Diagnostyka narzędzi systemowych, Alire, GNAT i SDK |
| `make syntax` | Szybka kontrola semantyczna Ada 2022 (`gnatc`) |
| `make format` | Automatyczne formatowanie `gnatpp` (3 spacje, UTF-8) |
| `make format-check` | Kontrola stylu bez zmian w plikach (`-gnatyM120`) |
| `make metrics` | Metryki kodu i złożoność McCabe'a (`gnatmetric`) |
| `make stats` | Łączne statystyki kodu Ada i zasobów `data/` |
| `make stats-ada` | Szczegółowe statystyki linii, komentarzy i SPARK |
| `make stats-data` | Statystyki plików w `data/` |
| `make todos` | Skanuje `src/` i `tests/` pod kątem `TODO`/`FIXME` |
| `make bump` | Podbicie wersji SemVer (`LEVEL=patch\|minor\|major`) |
| `make index-update` | Aktualizacja indeksów Alire (`alr index --update-all`) |
| `make gpr-info` | Lista jednostek Ada i zależności z `gprls` |
| `make alr-check` | Walidacja manifestu Alire przed publikacją (`alr publish --skip-submit`) |
| `make doc` | Dokumentacja API ze specyfikacji `.ads` (`gnatdoc`, fail-safe) |
| `make package` | Paczka ZIP projektu w `dist/` |
| `make release` | Pełne wydanie: `verify` -> `bump` -> `commit` -> `tag` |

## [05-git] Praca z Git i dwoma komputerami (8)
| Polecenie | Opis |
| :--- | :--- |
| `make git-fetch` | Podgląd nowych commitów na GitHubie |
| `make git-getsync` | Bezpieczna synchronizacja (`pull --rebase`) |
| `make git-branch` | Utworzenie i przełączenie na gałąź roboczą (`NAME=x`) |
| `make git-push-inprogress` | Push WIP z `--no-verify` (zablokowane na `main`) |
| `make git-status` (`gs`) | Zwięzły status Git z legendą |
| `make git-log` (`gl`) | Graf ostatnich 15 commitów |
| `make git-clean-submodules` | Czyszczenie submodułów Git |
| `make git-workhelp` | Poradnik pracy wielomaszynowej |

## [06-dump] Zrzuty kontekstu dla AI (18)
| Polecenie | Opis |
| :--- | :--- |
| `make dump` | Interaktywne menu zrzutów |
| `make dump-full` | Pełny zrzut `src/`, konfiguracji i pragm (`COMPACT=1`) |
| `make dump-list` | Zrzut podanej listy plików |
| `make dump-src` | Zrzut kodu (`KIND=all\|ads\|adb`) |
| `make dump-ads` / `make dump-adb` | Tylko specyfikacje `.ads` lub ciała `.adb` |
| `make dump-dir` | Zrzut wybranego podkatalogu w `src/` (`DIR=core`) |
| `make dump-src-data` | Łączony zrzut `src/` + `data/` |
| `make dump-tests` | Zrzut testów AUnit (`tests/`) |
| `make dump-data` | Zrzut plików z `data/` |
| `make dump-editor` | Zrzut konfiguracji edytora i `.gitignore` |
| `make dump-tree` / `make dump-tree-dir` | Drzewo plików lub samych katalogów |
| `make dump-makefile` | Zrzut `Makefile` i `amu/tools/` |
| `make dump-project` | Zrzut `README`, `ROADMAP`, `VERSION`, `alire.toml` |
| `make dump-env` | Raport środowiska OS i toolchainu |
| `make dump-headers` | Ekstrakcja nagłówków Ada |
| `make dump-clean` | Usunięcie tymczasowych zrzutów (`backup/` i `reports/` zachowane) |

## [07-help] Pomoc i przewodniki (13)
| Polecenie | Opis |
| :--- | :--- |
| `make help` | Kolorowy kokpit główny |
| `make help-all` | Pełna alfabetyczna lista wszystkich celów |
| `make help-tui` | Przeglądarka `fzf` z podglądem |
| `make help-all-paged` | Wydruk przez pager `less -RFX` |
| `make help-init` / `build` / `test` / `utils` / `dump` / `git` / `amu` | Ekrany pomocy modułów |
| `make workflow` (`wf`) | Przewodnik 4 etapów cyklu życia projektu |
| `make workflow-test` (`wft`) | Przewodnik 4 poziomów testów (L1–L4) |

## [08-amu] Zarządzanie silnikiem AMU (12)
| Polecenie | Opis |
| :--- | :--- |
| `make amu-status` | Audyt wersji, języka i sum SHA-256 |
| `make amu-update` | Aktualizacja/migracja `amu/` (`DRY=1`, `FORCE=1`; preferuje globalne `amu`) |
| `make amu-reinstall` | Naprawa lub przełączenie języka (`pl` <-> `en`) |
| `make amu-config-update` | Interwał auto-checku w `amu-config.toml` |
| `make amu-workhelp` | Przewodnik 3 trybów pracy AMU |
| `make amu-self-test` | Autotest zdrowia silnika AMU |
| `make amu-info` | Raport środowiska i projektu (`dump-txt/reports/`) |
| `make amu-doctor` | Diagnostyka samego AMU Engine |
| `make amu-global-install` | Instalacja globalnego CLI `amu` i `~/.amu/` |
| `make amu-global-uninstall` | Usunięcie globalnego CLI `amu` i `~/.amu/` |
| `make amu-clone` (`amu-new`) | Klonuje AMU do nowego projektu z poziomu Engine (`DEST=sciezka`) |
| `make amu-docs` (`amu-guides`) | Przegląda w terminalu poradniki z `amu/misc/` (`FILE=nazwa`) |

## [09-example] Podprojekt `example/` — tylko Biblioteka (4 + `example-%`)
| Polecenie | Opis |
| :--- | :--- |
| `make init-example` | Tworzy lub odtwarza `example/` |
| `make help-example` | Pomoc dla podprojektu `example/` |
| `make workflow-library` (`wfl`) | Cykl życia Biblioteki + `example/` |
| `make workflow-library-test` (`wflt`) | 4 poziomy testów Biblioteki + `example/` |
| `make example-<cel>` | Uruchamia dozwolony cel wewnątrz `example/` (np. `example-build`, `example-run`) |

## [10-vendor] Biblioteki zewnętrzne `vendor/` (10)
| Polecenie | Opis |
| :--- | :--- |
| `make vendor-list` (`vendor-status`) | Lista bibliotek z `vendor-lock.toml`, rozmiar, liczba kopii i spójność |
| `make vendor-scan` | Skanuje `vendor/`, `alire.toml` i `*.gpr` (rejestruje ręcznie wrzucone katalogi) |
| `make vendor-add` | Dodaje bibliotekę z katalogu AMU lub własnego URL (`LIB=x`, `URL=x`, `MODE=vendor\|alire\|submodule`, `AUTO=1`) |
| `make vendor-check` | Sprawdza w sieci dostępność nowszych tagów/commitów (fail-safe offline) |
| `make vendor-update` | Staging + diff + potwierdzenie + kopia do `dump-txt/backup/vendor/` + aktualizacja |
| `make vendor-remove` | Odpina i usuwa bibliotekę (backup + czyszczenie `alire.toml` / `*.gpr`) |
| `make vendor-rollback` | Cofnięcie do ostatniej kopii zapasowej (uszkodzoną zachowuje jako `*-broken`) |
| `make vendor-backup-list` | Lista kopii zapasowych z datami i rozmiarem na dysku |
| `make vendor-backup-clean` | Usuwa stare kopie (`LIB=x`, `KEEP=1`, `ALL=1`, `CONFIRM=1`) |
| `make help-vendor` | Pomoc modułu `10-vendor.mk` |

## Aliasy poleceń Make
| Alias | Cel główny | Alias | Cel główny |
| :--- | :--- | :--- | :--- |
| `build-prod` | `build-release` | `wf` / `wft` | `workflow` / `workflow-test` |
| `prove` | `prove-l2` | `wfl` / `wflt` | `workflow-library` / `workflow-library-test` |
| `cov` / `cov-sum` / `cov-view` | `coverage` / `coverage-summary` / `show-coverage` | `amu-upgrade` | `amu-update` |
| `mt` | `metrics` | `amu-how` / `amu-test` | `amu-workhelp` / `amu-self-test` |
| `gs` / `gl` | `git-status` / `git-log` | `amu-new` | `amu-clone` |
| `dump-all` / `dump-make` / `clean-dump` | `dump-full` / `dump-makefile` / `dump-clean` | `vendor-status` | `vendor-list` |
