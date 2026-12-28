#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Moduł pomocy głównej, modułowej, alfabetycznej i TUI.
#  -----------------------------------------------------------------------------
#  PATH:             pl/amu/tools/07-help.mk
#  CREATED:          2026-12-14
#  =============================================================================

## help: Zgrupowany kokpit główny poleceń projektu z podziałem na 8 sekcji
help:
	$(call print_banner,make help)
	@printf "$(C_CYAN)==============================================================================$(C_RESET)\n"
	@printf "$(C_BLUE)  $(PROJECT_NAME) — CENTRUM AUTOMATYZACJI PROJEKTU ADA (AMU v$(AMU_VERSION))$(C_RESET)\n"
	@printf "$(C_GRAY)  Skróty podglądu: make help-tui (fzf) | make help-all-paged (less) | help-all$(C_RESET)\n"
	@printf "$(C_CYAN)==============================================================================$(C_RESET)\n\n"
	@printf "$(C_YELLOW)--- [1] INICJACJA PROJEKTU I MODUŁY ---$(C_RESET)\n"
	@printf "  $(C_GREEN)%-32s$(C_RESET) - Pełna inicjalizacja $(C_GRAY)(projekt -> git)$(C_RESET)\n" "make init-all"
	@printf "    $(C_CYAN)%-30s$(C_RESET) - Generuje strukturę src/, data/, tests/ i szablony\n" "├─ setup-project"
	@printf "    $(C_CYAN)%-30s$(C_RESET) - Tworzy repo Git $(C_GRAY)(main)$(C_RESET) + hooki commit-msg i pre-push\n" "├─ git-init"
	@printf "    $(C_CYAN)%-30s$(C_RESET) - Tworzy repozytorium na GitHubie $(C_GRAY)(SSH)$(C_RESET) i wysyła kod\n" "└─ gh-repo"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Konfiguruje wybrane IDE $(C_GRAY)(.idea/.vscode/.zed i in.)$(C_RESET)\n" "make ide-setup"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Dodaje nagłówek projektu do pliku $(C_GRAY)(FILE=sciezka)$(C_RESET)\n" "make header-ada"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Aktualizuje autora/licencję projektu $(C_GRAY)(pomija amu/)$(C_RESET)\n" "make update-headers"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Usuwa .git i cofa wersję do 0.1.0 $(C_GRAY)(CONFIRM=1)$(C_RESET)\n\n" "make git-reset"
	@printf "$(C_YELLOW)--- [2] BUDOWANIE, CZYSZCZENIE I URUCHAMIANIE ---$(C_RESET)\n"
	@printf "  $(C_GREEN)%-32s$(C_RESET) - Czysta rekompilacja projektu $(C_GRAY)(clean -> build)$(C_RESET)\n" "make rebuild"
	@printf "    $(C_CYAN)%-30s$(C_RESET) - Usuwa obj/, bin/, lib/, tests/obj/, ślady i .npp\n" "├─ clean"
	@printf "    $(C_CYAN)%-30s$(C_RESET) - Kompilacja deweloperska $(C_GRAY)(-O0, -g, asercje -gnata)$(C_RESET)\n" "└─ build"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Kompilacja produkcyjna $(C_GRAY)(-O2, -gnatn, -gnatwe)$(C_RESET)\n" "make build-release"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Kompilacja diagnostyczna $(C_GRAY)(ASan + UBSan, -O1 -g)$(C_RESET)\n" "make build-sanitized"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Uruchomienie programu przez Alire / z bin/\n" "make run / run-bin"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Gruntowne czyszczenie $(C_GRAY)(clean + logs + reports + dump)$(C_RESET)\n\n" "make clean-all"
	@printf "$(C_YELLOW)--- [3] TESTY, DOWODY SPARK I POKRYCIE KODU ---$(C_RESET)\n"
	@printf "  $(C_GREEN)%-32s$(C_RESET) - Bramka przed main $(C_GRAY)(syntax -> rebuild -> release -> aunit -> l2)$(C_RESET)\n" "make verify"
	@printf "  $(C_GREEN)%-32s$(C_RESET) - Szybka weryfikacja automatyczna $(C_GRAY)(test-aunit -> prove-l1)$(C_RESET)\n" "make test-all"
	@printf "    $(C_CYAN)%-30s$(C_RESET) - Kompiluje i uruchamia testy jednostkowe $(C_GRAY)(tests/)$(C_RESET)\n" "├─ test-aunit"
	@printf "    $(C_CYAN)%-30s$(C_RESET) - SPARK L1: analiza przepływu danych $(C_GRAY)(Data Flow)$(C_RESET)\n" "└─ prove-l1"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - SPARK L2 $(C_GRAY)(AoRTE)$(C_RESET) / L3 $(C_GRAY)(kontrakty Pre/Post)$(C_RESET)\n" "make prove-l2 / l3"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Testy AUnit z ASan + UBSan $(C_GRAY)(BUILD_MODE=sanitized)$(C_RESET)\n" "make test-sanitized"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Mikrobenchmarki Ada.Real_Time $(C_GRAY)(-O2, bench/)$(C_RESET)\n" "make bench"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Analiza pokrycia kodu testami AUnit $(C_GRAY)(GNATcov)$(C_RESET)\n" "make coverage"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Przeglądarka TUI $(C_GRAY)(.xcov)$(C_RESET) / tabela procentowa pokrycia\n\n" "make cov-view / cov-sum"
	@printf "$(C_YELLOW)--- [4] DIAGNOSTYKA, STYL, METRYKI I WERSJA ---$(C_RESET)\n"
	@printf "  $(C_GREEN)%-32s$(C_RESET) - Bezpieczny przegląd Read-Only $(C_GRAY)(syntax -> format-check)$(C_RESET)\n" "make check"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Diagnostyka narzędzi, Alire, SDK i vendor/\n" "make doctor"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Formatowanie kodu $(C_GRAY)(gnatpp)$(C_RESET) / kontrola stylu $(C_GRAY)(-gnaty)$(C_RESET)\n" "make format / format-check"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Złożoność McCabe'a i kontrakty $(C_GRAY)(gnatmetric)$(C_RESET)\n" "make metrics (mt)"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Statystyki kodu i zasobów / znaczniki TODO/FIXME\n" "make stats / todos"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Jednostki GPR $(C_GRAY)(gprls)$(C_RESET) / aktualizacja indeksów Alire\n" "make gpr-info / index-update"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Walidacja manifestu Alire / dokumentacja gnatdoc\n" "make alr-check / doc"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Archiwum wydania ZIP w dist/\n" "make package"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Podbicie wersji / pełne wydanie $(C_GRAY)(LEVEL=patch|minor|major)$(C_RESET)\n\n" "make bump / release"
	@printf "$(C_YELLOW)--- [5] ZRZUTY KONTEKSTU DLA AI (dump-txt/) ---$(C_RESET)\n"
	@printf "  $(C_GREEN)%-32s$(C_RESET) - Interaktywne menu zrzutu projektu\n" "make dump"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Kod src/ + alire.toml + *.gpr + *.adc $(C_GRAY)(COMPACT=1)$(C_RESET)\n" "make dump-full"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Własna lista plików / wybrany podkatalog z src/\n" "make dump-list / dump-dir"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Całe src/ / tylko specyfikacje .ads\n" "make dump-src / dump-ads"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Testy tests/ / drzewo plików projektu\n\n" "make dump-tests / dump-tree"
	@printf "$(C_YELLOW)--- [6] CODZIENNY PRZEPŁYW PRACY Z GIT ---$(C_RESET)\n"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Bezpieczny podgląd nowych commitów na GH\n" "make git-fetch"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Synchronizacja z GitHubem $(C_GRAY)(pull --rebase)$(C_RESET)\n" "make git-getsync"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Utworzenie i przełączenie na gałąź roboczą $(C_GRAY)(NAME=x)$(C_RESET)\n" "make git-branch"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Wypchnięcie WIP $(C_GRAY)(--no-verify; blokada na main)$(C_RESET)\n" "make git-push-inprogress"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Kompaktowy status Git / drzewo 15 ostatnich commitów\n" "make gs / gl"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Przewodnik dobrych praktyk Git w projekcie\n\n" "make git-workhelp"
	@printf "$(C_YELLOW)--- [7] ZARZĄDZANIE FRAMEWORKIEM AMU ---$(C_RESET)\n"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Raport projektu, AMU i OS $(C_GRAY)(zapis w dump-txt/)$(C_RESET)\n" "make amu-info [OUT=x]"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Diagnostyka samego silnika AMU Engine\n" "make amu-doctor"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Wersja, język i weryfikacja sum SHA-256 narzędzi AMU\n" "make amu-status"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Autotest zdrowia silnika i audyt modyfikacji $(C_GRAY)(amu-test)$(C_RESET)\n" "make amu-self-test"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Tworzy/klonuje nowy projekt z AMU $(C_GRAY)(alias: amu-clone)$(C_RESET)\n" "make amu-new [DEST=x]"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Instaluje globalne CLI 'amu' i cache ~/.amu/\n" "make amu-global-install"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Usuwa globalne CLI 'amu' i cache ~/.amu/\n" "make amu-global-uninstall"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Aktualizacja AMU z GitHuba $(C_GRAY)(alias: amu-upgrade)$(C_RESET)\n" "make amu-update"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Reinstalacja lub zmiana języka AMU $(C_GRAY)(pl <-> en)$(C_RESET)\n" "make amu-reinstall"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Interwał sprawdzania aktualizacji $(C_GRAY)(7/14/30 dni lub off)$(C_RESET)\n" "make amu-config-update"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Jak działają tryby copy, install i update $(C_GRAY)(alias: amu-how)$(C_RESET)\n\n" "make amu-workhelp"
	@printf "$(C_YELLOW)--- [8] BIBLIOTEKI ZEWNĘTRZNE (vendor/) ---$(C_RESET)\n"
	@printf "  $(C_GREEN)%-32s$(C_RESET) - Dodaj bibliotekę $(C_GRAY)(katalog AMU lub URL GitHub)$(C_RESET)\n" "make vendor-add"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Status + integralność / adopcja ręcznych katalogów\n" "make vendor-list / scan"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Sprawdź aktualizacje w sieci $(C_GRAY)(fail-safe)$(C_RESET)\n" "make vendor-check"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Release Notes + diff + backup + aktualizacja\n" "make vendor-update"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Cofnięcie / odpięcie biblioteki z backupem\n" "make vendor-rollback / remove"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Przegląd i czyszczenie kopii zapasowych\n" "make vendor-backup-list / clean"
ifeq ($(IS_LIBRARY),1)
	@printf "\n$(C_YELLOW)--- [EXAMPLE] PROGRAM DEMONSTRACYJNY UŻYCIA BIBLIOTEKI ---$(C_RESET)\n"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Tworzy/odtwarza program w example/\n" "make init-example"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Przekierowuje cel Ada na example/ $(C_GRAY)(np. example-build)$(C_RESET)\n" "make example-<cel>"
	@printf "  $(C_CYAN)%-32s$(C_RESET) - Lista celów obsługiwanych z prefiksem example-\n" "make help-example"
endif
	@printf "\n$(C_CYAN)==============================================================================$(C_RESET)\n"
	@printf "$(C_YELLOW)--- [ALIASY] SKRÓTY POLECEŃ ---$(C_RESET)\n"
	@printf "  $(C_CYAN)%-13s$(C_RESET) $(C_GRAY)->$(C_RESET) %-20s  $(C_CYAN)%-13s$(C_RESET) $(C_GRAY)->$(C_RESET) %s\n" "build-prod" "build-release" "wf" "workflow"
	@printf "  $(C_CYAN)%-13s$(C_RESET) $(C_GRAY)->$(C_RESET) %-20s  $(C_CYAN)%-13s$(C_RESET) $(C_GRAY)->$(C_RESET) %s\n" "prove" "prove-l2" "wft" "workflow-test"
	@printf "  $(C_CYAN)%-13s$(C_RESET) $(C_GRAY)->$(C_RESET) %-20s  $(C_CYAN)%-13s$(C_RESET) $(C_GRAY)->$(C_RESET) %s\n" "cov" "coverage" "wfl" "workflow-library"
	@printf "  $(C_CYAN)%-13s$(C_RESET) $(C_GRAY)->$(C_RESET) %-20s  $(C_CYAN)%-13s$(C_RESET) $(C_GRAY)->$(C_RESET) %s\n" "cov-sum" "coverage-summary" "wflt" "workflow-library-test"
	@printf "  $(C_CYAN)%-13s$(C_RESET) $(C_GRAY)->$(C_RESET) %-20s  $(C_CYAN)%-13s$(C_RESET) $(C_GRAY)->$(C_RESET) %s\n" "cov-view" "show-coverage" "amu-upgrade" "amu-update"
	@printf "  $(C_CYAN)%-13s$(C_RESET) $(C_GRAY)->$(C_RESET) %-20s  $(C_CYAN)%-13s$(C_RESET) $(C_GRAY)->$(C_RESET) %s\n" "mt" "metrics" "amu-how" "amu-workhelp"
	@printf "  $(C_CYAN)%-13s$(C_RESET) $(C_GRAY)->$(C_RESET) %-20s  $(C_CYAN)%-13s$(C_RESET) $(C_GRAY)->$(C_RESET) %s\n" "gs" "git-status" "amu-test" "amu-self-test"
	@printf "  $(C_CYAN)%-13s$(C_RESET) $(C_GRAY)->$(C_RESET) %-20s  $(C_CYAN)%-13s$(C_RESET) $(C_GRAY)->$(C_RESET) %s\n" "gl" "git-log" "amu-new" "amu-clone"
	@printf "  $(C_CYAN)%-13s$(C_RESET) $(C_GRAY)->$(C_RESET) %-20s  $(C_CYAN)%-13s$(C_RESET) $(C_GRAY)->$(C_RESET) %s\n" "dump-all" "dump-full" "vendor-status" "vendor-list"
	@printf "  $(C_CYAN)%-13s$(C_RESET) $(C_GRAY)->$(C_RESET) %-20s\n" "dump-make" "dump-makefile"
	@printf "  $(C_CYAN)%-13s$(C_RESET) $(C_GRAY)->$(C_RESET) %-20s\n\n" "clean-dump" "dump-clean"
	@printf "$(C_YELLOW)--- [dump-txt/] STRUKTURA KATALOGU ZRZUTÓW I RAPORTÓW ---$(C_RESET)\n"
	@printf "  $(C_CYAN)%-13s$(C_RESET) - Zrzuty kodu i konfiguracji dla AI $(C_GRAY)(make dump-*)$(C_RESET)\n" "snapshots/"
	@printf "  $(C_CYAN)%-13s$(C_RESET) - Raporty AUnit, SPARK, bench, metryk, GNATcov, migracji AMU\n" "reports/"
	@printf "  $(C_CYAN)%-13s$(C_RESET) - Kopie zapasowe $(C_GRAY)(migracje AMU, vendor/, IDE, Makefile/.gitignore)$(C_RESET)\n" "backup/"
	@printf "  $(C_CYAN)%-13s$(C_RESET) - Artefakty robocze aktualizacji $(C_GRAY)(np. vendor-stage)$(C_RESET)\n" "build/"
	@printf "  $(C_CYAN)%-13s$(C_RESET) - Pliki pomocnicze testów $(C_GRAY)(ignorowane w .gitignore)$(C_RESET)\n" "tests/"
	@printf "  $(C_GRAY)(Czyszczenie tymczasowych: make dump-clean; wszystko: make dump-clean ALL=1)$(C_RESET)\n\n"
	@printf "$(C_CYAN)  SZCZEGÓŁOWA POMOC I PRZEWODNIKI:$(C_RESET)\n"
	@printf "  • %-36s : $(C_GREEN)make help-all$(C_RESET)\n" "Spis alfabetyczny WSZYSTKICH poleceń"
	@printf "  • %-36s : $(C_GREEN)make help-tui$(C_RESET) | $(C_GREEN)make help-all-paged$(C_RESET)\n" "Przeglądarka TUI (fzf) / Pager (less)"
	@printf "  • %-36s : $(C_GREEN)make workflow (wf)$(C_RESET) | $(C_GREEN)make workflow-test (wft)$(C_RESET)\n" "Przewodnik pracy i testów"
	@printf "  • Pomoc szczegółowa modułów:\n"
	@printf "      - $(C_CYAN)%-18s$(C_RESET) $(C_GRAY)(inicjalizacja, Git, IDE, nagłówki)$(C_RESET)\n" "make help-init"
	@printf "      - $(C_CYAN)%-18s$(C_RESET) $(C_GRAY)(kompilacja, uruchamianie, czyszczenie)$(C_RESET)\n" "make help-build"
	@printf "      - $(C_CYAN)%-18s$(C_RESET) $(C_GRAY)(AUnit, SPARK L1-L3, sanitizery, bench, GNATcov)$(C_RESET)\n" "make help-test"
	@printf "      - $(C_CYAN)%-18s$(C_RESET) $(C_GRAY)(diagnostyka, styl, metryki, wersje, wydania)$(C_RESET)\n" "make help-utils"
	@printf "      - $(C_CYAN)%-18s$(C_RESET) $(C_GRAY)(zrzuty kontekstu dla AI)$(C_RESET)\n" "make help-dump"
	@printf "      - $(C_CYAN)%-18s$(C_RESET) $(C_GRAY)(codzienna praca z Git i GitHubem)$(C_RESET)\n" "make help-git"
	@printf "      - $(C_CYAN)%-18s$(C_RESET) $(C_GRAY)(status, aktualizacja i konfiguracja AMU)$(C_RESET)\n" "make help-amu"
	@printf "      - $(C_CYAN)%-18s$(C_RESET) $(C_GRAY)(biblioteki zewnętrzne: vendor / alire / submodule)$(C_RESET)\n" "make help-vendor"
ifeq ($(IS_LIBRARY),1)
	@printf "      - $(C_CYAN)%-18s$(C_RESET) $(C_GRAY)(program demonstracyjny w example/)$(C_RESET)\n" "make help-example"
endif
	@printf "$(C_CYAN)==============================================================================$(C_RESET)\n"

	$(call check_amu_updates)

## help-all: Pełny alfabetyczny spis absolutnie wszystkich poleceń make w projekcie
help-all:
	$(call print_banner,make help-all)
	@printf "$(C_BLUE)======================================================================$(C_RESET)\n"
	@printf "$(C_BLUE)        PEŁNY ALFABETYCZNY SPIS WSZYSTKICH POLECEŃ MAKE               "; \
	printf "$(C_RESET)\n"
	@printf "$(C_BLUE)======================================================================$(C_RESET)\n"
	@grep -h '^## ' $(MAKEFILE_LIST) 2>/dev/null | sed 's/^## //' | sort -u | while IFS= read -r line; do \
		target=$$(printf '%s' "$$line" | cut -d: -f1); \
		desc=$$(printf '%s' "$$line" | cut -d: -f2-); \
		printf "  $(C_CYAN)%-22s$(C_RESET)%s\n" "$$target" "$$desc"; \
	done
	@printf "$(C_GRAY)%s$(C_RESET)\n" "----------------------------------------------------------------------"
	@printf "  $(C_GRAY)Skróty aliasów: build-prod | mt | gs | gl | wf | wft | prove | cov | "; \
	printf "cov-sum | cov-view | amu-upgrade | amu-how | amu-test | amu-new | dump-make | dump-all | clean-dump | vendor-status | wfl | wflt$(C_RESET)\n"
	@printf "  $(C_YELLOW)Szczegółowy opis wybranego modułu: make help-init | help-build | "; \
	printf "help-test | help-utils | help-dump | help-git | help-amu$(C_RESET)\n"

## help-init: Szczegółowa pomoc dla modułu inicjalizacji i tworzenia modułów (01-init.mk)
help-init:
	$(call print_banner,make help-init)
	@printf "$(C_BLUE)=== MODUŁ 01-init.mk: INICJACJA PROJEKTU I MODUŁÓW ADA ===$(C_RESET)\n\n"
	@printf "  $(C_GREEN)make init-all$(C_RESET)\n"
	@printf "    $(C_GRAY)Polecenie zbiorcze: uruchamia po kolei setup-project -> "; \
	printf "git-init.$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make setup-project$(C_RESET) [PROFILE=cli|tui|gui|spark|library] [NAME=x] [GPR_NAME=X]\n"
	@printf "    $(C_GRAY)Tworzy strukturę src/, data/, tests/, doc/, konfiguruje "; \
	printf "alire.toml,$(C_RESET)\n"
	@printf "    $(C_GRAY)plik .gpr (program lub biblioteka), 4 pliki pragm .adc oraz uprząż "; \
	printf "AUnit.$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make git-init$(C_RESET)\n"
	@printf "    $(C_GRAY)Inicjalizuje repozytorium Git (gałąź main), instaluje hooki "; \
	printf "commit-msg$(C_RESET)\n"
	@printf "    $(C_GRAY)oraz pre-push, tworzy commit startowy i opcjonalnie pyta o "; \
	printf "GitHub.$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make gh-repo$(C_RESET) [REPO_NAME=x] [REPO_VISIBILITY=private|public]\n"
	@printf "    $(C_GRAY)Tworzy zdalne repozytorium na GitHubie przez CLI 'gh' (SSH) i wypycha "; \
	printf "kod.$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make ide-setup$(C_RESET) [IDE=jetbrains,vscode,zed] [AUTO=1]\n"
	@printf "    $(C_GRAY)Tworzy/scala pliki IDE (.idea/, .vscode/, .zed/, package Ide), sprawdza wtyczki,\n"
	@printf "    $(C_GRAY)robi diff + backup w dump-txt/backup/ i raport post-install.txt.$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make header-ada FILE=src/sciezka/plik.ads$(C_RESET)\n"
	@printf "    $(C_GRAY)Dodaje standardowy 80-znakowy nagłówek projektu do wskazanego pliku "; \
	printf "Ada.$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make git-reset CONFIRM=1$(C_RESET)\n"
	@printf "    $(C_GRAY)Awaryjnie usuwa .git i przywraca VERSION=0.1.0 (wymaga "; \
	printf "CONFIRM=1).$(C_RESET)\n"

## help-build: Szczegółowa pomoc dla modułu budowania, uruchamiania i sprzątania (02-build.mk)
help-build:
	$(call print_banner,make help-build)
	@printf "$(C_BLUE)=== MODUŁ 02-build.mk: BUDOWANIE, URUCHAMIANIE I CZYSZCZENIE ===$(C_RESET)\n\n"
	@printf "  $(C_GREEN)make rebuild$(C_RESET)\n"
	@printf "    $(C_GRAY)Polecenie zbiorcze: clean -> build (gwarantuje kompilację od "; \
	printf "zera).$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make build$(C_RESET)\n"
	@printf "    $(C_GRAY)Kompilacja deweloperska: debug (-g), asercje (-gnata), przepełnienia "; \
	printf "(-gnato), -O0.$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make build-release$(C_RESET) (Alias: build-prod)\n"
	@printf "    $(C_GRAY)Kompilacja produkcyjna: optymalizacja (-O2), inlining (-gnatn), ostrzeżenia jako błędy (-gnatwe).$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make build-sanitized$(C_RESET)\n"
	@printf "    $(C_GRAY)Kompilacja diagnostyczna z ASan + UBSan (-O1, -g, -fno-omit-frame-pointer).$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make run$(C_RESET) / $(C_CYAN)make run-bin$(C_RESET)\n"
	@printf "    $(C_GRAY)Uruchamia program przez 'alr run' albo bezpośrednio z "; \
	printf "bin/$(EXE_NAME).$(C_RESET)\n"
	@printf "    $(C_GRAY)(Dla projektu typu Biblioteka wyświetla informację o uruchomieniu "; \
	printf "testów).$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make clean$(C_RESET) / $(C_CYAN)clean-logs$(C_RESET) / "; \
	printf "$(C_CYAN)clean-reports$(C_RESET)\n"
	@printf "    $(C_GRAY)Usuwa odpowiednio: artefakty obj/bin/lib, logi logs/*.log lub raporty "; \
	printf "dump-txt/reports/.$(C_RESET)\n\n"
	@printf "  $(C_GREEN)make clean-all$(C_RESET)\n"
	@printf "    $(C_GRAY)Gruntowne czyszczenie: clean + clean-logs + clean-reports + "; \
	printf "dump-txt/config/share.$(C_RESET)\n"

## help-test: Szczegółowa pomoc dla modułu testów AUnit, SPARK i GNATcov (03-test.mk)
help-test:
	$(call print_banner,make help-test)
	@printf "$(C_BLUE)=== MODUŁ 03-test.mk: TESTY AUNIT, DOWODY SPARK I POKRYCIE GNATcov "; \
	printf "===$(C_RESET)\n\n"
	@printf "  $(C_GREEN)make verify$(C_RESET)\n"
	@printf "    $(C_GRAY)Główna bramka jakości przed scaleniem na main (5 kroków):$(C_RESET)\n"
	@printf "    $(C_GRAY)syntax -> rebuild -> build-release (-gnatwe) -> test-aunit -> "; \
	printf "prove-l2.$(C_RESET)\n\n"
	@printf "  $(C_GREEN)make test-all$(C_RESET)\n"
	@printf "    $(C_GRAY)Szybki zestaw automatyczny: test-aunit -> prove-l1.$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make test-aunit$(C_RESET) / $(C_CYAN)make test$(C_RESET)\n"
	@printf "    $(C_GRAY)Uruchamia własną uprząż tests/tests.gpr (raport "; \
	printf "dump-txt/reports/aunit.txt) lub alr test.$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make prove-l1$(C_RESET)\n"
	@printf "    $(C_GRAY)SPARK Poziom 1: analiza przepływu danych (brak nieprzypisanych "; \
	printf "odczytów, Global).$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make prove-l2$(C_RESET) (Alias: prove)\n"
	@printf "    $(C_GRAY)SPARK Poziom 2: dowód matematyczny braku błędów wykonania "; \
	printf "(AoRTE).$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make prove-l3$(C_RESET)\n"
	@printf "    $(C_GRAY)SPARK Poziom 3: formalna weryfikacja kontraktów funkcyjnych "; \
	printf "Pre/Post.$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make coverage$(C_RESET) (cov) / $(C_CYAN)coverage-app$(C_RESET) / "; \
	printf "$(C_CYAN)coverage-summary$(C_RESET) (cov-sum) / $(C_CYAN)show-coverage$(C_RESET) "; \
	printf "(cov-view)\n"
	@printf "    $(C_GRAY)Instrumentuje kod GNATcov, zbiera pokrycie (stmt+decision), wypisuje "; \
	printf "tabelę i otwiera podgląd TUI.$(C_RESET)\n"

## help-utils: Szczegółowa pomoc dla modułu diagnostyki, stylu i metryk (04-utils.mk)
help-utils:
	$(call print_banner,make help-utils)
	@printf "$(C_BLUE)=== MODUŁ 04-utils.mk: DIAGNOSTYKA, STYL, METRYKI I WERSJA ===$(C_RESET)\n\n"
	@printf "  $(C_GREEN)make check$(C_RESET)\n"
	@printf "    $(C_GRAY)Bezpieczny przegląd Read-Only: syntax -> format-check.$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make doctor$(C_RESET)\n"
	@printf "    $(C_GRAY)Weryfikuje narzędzia systemowe, toolchain GNAT/Alire, hooki Git i "; \
	printf "macOS SDK.$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make syntax$(C_RESET)\n"
	@printf "    $(C_GRAY)Szybkie sprawdzenie semantyki i typów Ada 2022 (gnatc) bez pełnej "; \
	printf "kompilacji.$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make format$(C_RESET) / $(C_CYAN)make format-check$(C_RESET)\n"
	@printf "    $(C_GRAY)Automatyczne formatowanie src/ przez gnatpp (3 spacje, 120 znaków) lub "; \
	printf "kontrola stylu (-gnaty).$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make metrics$(C_RESET) (mt) / $(C_CYAN)make stats$(C_RESET) / "; \
	printf "$(C_CYAN)make todos$(C_RESET)\n"
	@printf "    $(C_GRAY)Złożoność cyklomatyczna McCabe'a (gnatmetric), statystyki src/ i data/ "; \
	printf "oraz lista TODO/FIXME.$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make bump LEVEL=patch|minor|major$(C_RESET) / $(C_CYAN)make release "; \
	printf "LEVEL=...$(C_RESET)\n"
	@printf "    $(C_GRAY)Podbija numer SemVer lub robi pełne wydanie (verify -> bump -> commit "; \
	printf -- "-> tag).$(C_RESET)\n"

## help-dump: Szczegółowa pomoc dla podsystemu zrzutów kontekstu (06-dump.mk)
help-dump:
	$(call print_banner,make help-dump)
	@printf "$(C_BLUE)=== MODUŁ 06-dump.mk: SYSTEM ZRZUTÓW KONTEKSTU DLA AI (dump-txt/) "; \
	printf "===$(C_RESET)\n\n"
	@printf "  $(C_GREEN)make dump$(C_RESET)\n"
	@printf "    $(C_GRAY)Interaktywne menu wyboru zrzutu (fzf lub wybór numeru 1-14).$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make dump-full$(C_RESET) [COMPACT=1]  - Kod src/ + alire.toml + *.gpr + "; \
	printf "*.adc do dump-txt/snapshots/full.txt\n"
	@printf "  $(C_CYAN)make dump-list$(C_RESET)              - Zrzut własnej listy ścieżek "; \
	printf "wklejonych w terminalu\n"
	@printf "  $(C_CYAN)make dump-src$(C_RESET) [KIND=ads|adb] - Zrzut całego src/ (skróty: "; \
	printf "dump-ads, dump-adb)\n"
	@printf "  $(C_CYAN)make dump-dir$(C_RESET) [DIR=core]    - Zrzut wybranego podkatalogu z src/\n"
	@printf "  $(C_CYAN)make dump-tests$(C_RESET)             - Uprząż testowa AUnit (tests/)\n"
	@printf "  $(C_CYAN)make dump-data$(C_RESET)              - Konfiguracja i teksty z data/ "; \
	printf "(.adc, .toml, .json, .md)\n"
	@printf "  $(C_CYAN)make dump-tree$(C_RESET) / $(C_CYAN)tree-dir$(C_RESET)   - Drzewo "; \
	printf "istotnych plików / struktura katalogów projektu\n"
	@printf "  $(C_CYAN)make dump-makefile$(C_RESET)          - Makefile + wszystkie moduły "; \
	printf "amu/tools/*.mk\n"
	@printf "  $(C_CYAN)make dump-project$(C_RESET) / $(C_CYAN)editor$(C_RESET)  - Dokumentacja "; \
	printf "i metadane / pliki .editorconfig i .gitignore\n"
	@printf "  $(C_CYAN)make dump-env$(C_RESET) / $(C_CYAN)headers$(C_RESET)     - Diagnostyka "; \
	printf "sprzętu/OS/toolchainu / audyt nagłówków Ada\n"
	@printf "  $(C_CYAN)make dump-clean$(C_RESET)             - Usuwa katalog dump-txt/\n"

## help-git: Szczegółowa pomoc dla modułu pracy z Git (05-git.mk)
help-git:
	$(call print_banner,make help-git)
	@printf "$(C_BLUE)=== MODUŁ 05-git.mk: CODZIENNY PRZEPŁYW PRACY Z GIT ===$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make git-fetch$(C_RESET)              - Podgląd nowych zmian na GH (przed pracą na 2. maszynie; bez zmian w plikach)\n"
	@printf "  $(C_CYAN)make git-getsync$(C_RESET)            - Pobiera zmiany z GitHuba dla "; \
	printf "bieżącej gałęzi (pull --rebase)\n"
	@printf "  $(C_CYAN)make git-branch$(C_RESET) [NAME=x]    - Tworzy i przełącza na bezpieczną "; \
	printf "gałąź roboczą\n"
	@printf "  $(C_CYAN)make git-push-inprogress$(C_RESET)    - Wypycha WIP z --no-verify "; \
	printf "(zablokowane na main!)\n"
	@printf "  $(C_CYAN)make git-status$(C_RESET) (gs)        - Zwięzły stan repozytorium z "; \
	printf "kolorową legendą\n"
	@printf "  $(C_CYAN)make git-log$(C_RESET) (gl)           - Graf ostatnich 15 commitów w "; \
	printf "terminalu\n"
	@printf "  $(C_CYAN)make git-clean-submodules$(C_RESET)   - Reset i czyszczenie wszystkich "; \
	printf "submodułów Git\n"
	@printf "  $(C_CYAN)make git-workhelp$(C_RESET)           - Edukacyjny przewodnik pracy z "; \
	printf "Git na 2 maszynach\n"

## help-amu: Szczegółowa pomoc dla zarządzania samym frameworkiem AMU (08-amu.mk)
help-amu:
	$(call print_banner,make help-amu)
	@printf "$(C_BLUE)=== MODUŁ 08-amu.mk: ZARZĄDZANIE FRAMEWORKIEM AMU W PROJEKCIE "; \
	printf "===$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make amu-info$(C_RESET) [OUT=sciezka]\n"
	@printf "    $(C_GRAY)Raport o AMU, projekcie i OS "; \
	printf "(zapis w dump-txt/reports/amu-info.txt).$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make amu-doctor$(C_RESET)\n"
	@printf "    $(C_GRAY)Diagnostyka samego silnika AMU "; \
	printf "(niezależnie od 'make doctor').$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make amu-status$(C_RESET)\n"
	@printf "    $(C_GRAY)Pokazuje wersję AMU, język (.amu-meta) oraz sprawdza sumy SHA-256 "; \
	printf "plików narzędziowych.$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make amu-self-test$(C_RESET) (Alias: amu-test)\n"
	@printf "    $(C_GRAY)Autotest modułów, skryptów, uprawnień i audyt Twoich modyfikacji "; \
	printf "lokalnych.$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make amu-update$(C_RESET) (Alias: amu-upgrade) [SRC=/lokalna/sciezka]\n"
	@printf "    $(C_GRAY)Aktualizuje moduły amu/ z GitHuba (zachowując wybrany język i bez "; \
	printf "nadpisywania src/; najpierw używa globalnego amu jeśli jest).$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make amu-reinstall$(C_RESET)\n"
	@printf "    $(C_GRAY)Reinstaluje narzędzia AMU lub przełącza język frameworka (pl <-> "; \
	printf "en).$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make amu-config-update$(C_RESET)\n"
	@printf "    $(C_GRAY)Zarządza polityką auto-sprawdzania w "; \
	printf "amu/config-amu/amu-config.toml.$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make amu-workhelp$(C_RESET) (Alias: amu-how)\n"
	@printf "    $(C_GRAY)Przewodnik po 3 trybach pracy AMU: copy/clone, install i update.$(C_RESET)\n\n"
	@printf "  $(C_CYAN)make amu-clone / amu-global-install / amu-global-uninstall$(C_RESET)\n"
	@printf "    $(C_GRAY)Klonowanie do nowego projektu oraz instalacja/usunięcie globalnego CLI amu.$(C_RESET)\n"

## help-tui: Interaktywna przeglądarka całej dokumentacji pomocy w fzf
help-tui:
	$(call print_banner,make help-tui)
	@if command -v fzf >/dev/null 2>&1; then \
		printf "%s\n" \
			"1.  Kokpit główny poleceń  (make help)" \
			"2.  Spis alfabetyczny      (make help-all)" \
			"3.  Inicjalizacja projektu (make help-init)" \
			"4.  Budowanie i sprzątanie (make help-build)" \
			"5.  Testy i SPARK          (make help-test)" \
			"6.  Narzędzia i jakość     (make help-utils)" \
			"7.  Zrzuty kontekstu       (make help-dump)" \
			"8.  Przepływ pracy Git     (make help-git)" \
			"9.  Zarządzanie AMU        (make help-amu)" \
			"10. Cykl życia projektu    (make workflow)" \
			"11. Procedury testowania   (make workflow-test)" \
			"12. Przewodnik Git         (make git-workhelp)" \
			"13. Biblioteki vendor/     (make help-vendor)" \
		| fzf --ansi --prompt="Wybierz sekcję pomocy > " \
			--height=100% --reverse --preview-window=right:70%:wrap \
			--preview 'case {} in \
				*1.*)  $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help ;; \
				*2.*)  $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help-all ;; \
				*3.*)  $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help-init ;; \
				*4.*)  $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help-build ;; \
				*5.*)  $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help-test ;; \
				*6.*)  $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help-utils ;; \
				*7.*)  $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help-dump ;; \
				*8.*)  $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help-git ;; \
				*9.*)  $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help-amu ;; \
				*10.*) $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 workflow ;; \
				*11.*) $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 workflow-test ;; \
				*12.*) $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 git-workhelp ;; \
				*13.*) $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help-vendor ;; \
			esac' || true; \
	else \
		$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help-all-paged; \
	fi

## help-all-paged: Ciągły, stronicowany wydruk wszystkich pomocy przez pager (less -RFX)
help-all-paged:
	@PAGER_CMD="cat"; \
	if [ -t 1 ] && command -v less >/dev/null 2>&1; then PAGER_CMD="less -RFX"; fi; \
	( \
		$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help; printf "\n"; \
		$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help-init; printf "\n"; \
		$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help-build; printf "\n"; \
		$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help-test; printf "\n"; \
		$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help-utils; printf "\n"; \
		$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help-dump; printf "\n"; \
		$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help-git; printf "\n"; \
		$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help-amu; printf "\n"; \
		$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help-vendor; printf "\n"; \
		$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 workflow; printf "\n"; \
		$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 workflow-test; printf "\n"; \
		$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 help-all; \
	) | $$PAGER_CMD

## workflow: Przewodnik po 4 głównych etapach cyklu życia projektu (Alias: wf)
workflow wf:
	$(call print_banner,make workflow)
	@printf "$(C_BLUE)======================================================================$(C_RESET)\n"
	@printf "$(C_BLUE)         PRZEWODNIK PO CYKLU ŻYCIA PROJEKTU (4 GŁÓWNE ETAPY)          "; \
	printf "$(C_RESET)\n"
	@printf "$(C_BLUE)======================================================================$(C_RESET)\n"
	@printf "$(C_GREEN)[1/4] START I SYNCHRONIZACJA PRACY:$(C_RESET)\n"
	@printf "  make git-getsync             - pobranie zmian z GitHuba (pull --rebase)\n"
	@printf "  make git-branch NAME=x       - utworzenie bezpiecznej gałęzi roboczej\n"
	@printf "  make doctor                  - kontrola toolchainu GNAT, Alire i SDK\n\n"
	@printf "$(C_GREEN)[2/4] CODZIENNE WYTWARZANIE KODU:$(C_RESET)\n"
	@printf "  make build / rebuild         - kompilacja przyrostowa lub czysta (-O0, asercje)\n"
	@printf "  make run / run-bin           - uruchomienie programu (dla aplikacji CLI)\n"
	@printf "  make format / format-check   - formatowanie gnatpp / kontrola stylu Read-Only\n"
	@printf "  make git-push-inprogress     - zapis WIP między maszynami (tylko gałęzie robocze)\n\n"
	@printf "$(C_GREEN)[3/4] WERYFIKACJA JAKOŚCI I SCALANIE NA MAIN:$(C_RESET)\n"
	@printf "  make test-aunit              - bieg testów jednostkowych AUnit\n"
	@printf "  make prove-l1 / prove-l2     - dowody formalne SPARK (Data Flow / AoRTE)\n"
	@printf "  make verify                  - pełna bramka 5-etapowa przed merge na main\n"
	@printf "  make coverage / cov-view     - pomiar pokrycia kodu GNATcov i podgląd TUI\n\n"
	@printf "$(C_GREEN)[4/4] DIAGNOSTYKA, ZRZUTY DLA AI I WYDANIE:$(C_RESET)\n"
	@printf "  make dump / dump-full        - przygotowanie czystego kontekstu dla AI\n"
	@printf "  make metrics / stats         - złożoność McCabe'a i statystyki kodu\n"
	@printf "  make bump LEVEL=patch|minor  - podbicie wersji przed tagiem vX.Y.Z\n"
	@printf "$(C_GRAY)%s$(C_RESET)\n" "======================================================================"

## workflow-test: Przewodnik po 4 scenariuszach procedury testowania (Alias: wft)
workflow-test wft:
	$(call print_banner,make workflow-test)
	@printf "$(C_BLUE)======================================================================$(C_RESET)\n"
	@printf "$(C_BLUE)         CZTEROPOZIOMOWA PROCEDURA TESTOWANIA I WERYFIKACJI           "; \
	printf "$(C_RESET)\n"
	@printf "$(C_BLUE)======================================================================$(C_RESET)\n"
	@printf "$(C_CYAN)POZIOM 1 — Szybka pętla deweloperska (co kilka minut):$(C_RESET)\n"
	@printf "  $(C_GREEN)make syntax && make build && make test-aunit$(C_RESET)\n"
	@printf "  $(C_GRAY)Szybka kontrola semantyki, asercji i testów jednostkowych bez "; \
	printf "clean.$(C_RESET)\n\n"
	@printf "$(C_CYAN)POZIOM 2 — Przed zatwierdzeniem commitu roboczego:$(C_RESET)\n"
	@printf "  $(C_GREEN)make format-check && make build && make test-all$(C_RESET)  "; \
	printf "$(C_GRAY)(test-aunit -> prove-l1)$(C_RESET)\n"
	@printf "  $(C_GRAY)Sprawdzenie stylu Read-Only + testy AUnit + analiza przepływu SPARK "; \
	printf "L1.$(C_RESET)\n\n"
	@printf "$(C_CYAN)POZIOM 3 — Bramka jakości przed scaleniem do gałęzi main:$(C_RESET)\n"
	@printf "  $(C_GREEN)make verify$(C_RESET)\n"
	@printf "  $(C_GRAY)Automatyczny łańcuch: syntax -> rebuild -> build-release -> aunit -> "; \
	printf "prove-l2.$(C_RESET)\n\n"
	@printf "$(C_CYAN)POZIOM 4 — Pełny audyt kamienia milowego lub wydania:$(C_RESET)\n"
	@printf "  $(C_GREEN)make verify && make prove-l3 && make coverage && make metrics && make "; \
	printf "stats$(C_RESET)\n"
	@printf "  $(C_GRAY)Dowód kontraktów Pre/Post (L3), pokrycie GNATcov, metryki McCabe'a i "; \
	printf "statystyki.$(C_RESET)\n"
	@printf "$(C_GRAY)%s$(C_RESET)\n" "======================================================================"

.PHONY: help help-all help-tui help-all-paged help-init help-build help-test \
        help-utils help-dump help-git help-amu workflow wf workflow-test wft

ifeq ($(IS_LIBRARY),0)
workflow-library wfl workflow-library-test wflt:
	@printf "$(C_YELLOW)Informacja: ten projekt jest Programem — przewodnik biblioteki dotyczy wyłącznie Bibliotek.$(C_RESET)\n"
	@printf "$(C_CYAN)Użyj: make workflow (wf) lub make workflow-test (wft).$(C_RESET)\n"
endif
