#!/usr/bin/env bash
#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Przewodnik po 3 trybach pracy AMU (COPY/CLONE, INSTALL, UPDATE).
#  -----------------------------------------------------------------------------
#  PATH:             amu-engine/pl/engine/scripts/amu-workhelp.sh
#  CREATED:          2026-12-14
#  =============================================================================

set -euo pipefail

#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Przewodnik architektoniczny po trybach pracy instalatora
#                    i cyklu życia AMU (COPY/CLONE, INSTALL, UPDATE).
#  =============================================================================

printf "\n\033[1;36m======================================================================\033[0m\n"
printf "\033[1;36m  JAK DZIAŁA AMU FRAMEWORK — 3 TRYBY PRACY I CYKL ŻYCIA               \033[0m\n"
printf "\033[1;36m======================================================================\033[0m\n\n"

# BLOK 1: Przegląd trybów pracy
printf "\033[1;34m[BLOK 1/3] TRZY TRYBY PRACY INSTALATORA I ZARZĄDZANIA AMU:\033[0m\n"
printf "  1. \033[1;33mCOPY / CLONE\033[0m  (make amu-clone | amu new | amu clone)\n"
printf "     Tworzy nowy, czysty katalog ze źródłami AMU gotowymi do instalacji.\n"
printf "  2. \033[1;32mINSTALL\033[0m       (make amu-install)\n"
printf "     Wdraża silnik AMU do katalogu i opcjonalnie buduje cały projekt Ady.\n"
printf "  3. \033[1;36mUPDATE\033[0m        (make amu-update | make amu-upgrade)\n"
printf "     Odświeża narzędzia w istniejącym projekcie z GitHuba bez dotykania kodu.\n\n"

# BLOK 2: Dokładne działanie i efekty każdego trybu
printf "\033[1;34m[BLOK 2/3] SZCZEGÓŁOWY PRZEBIEG I EFEKT KAŻDEGO TRYBU:\033[0m\n"
printf "\033[1;33m  ▸ TRYB COPY / CLONE (Klonowanie szkieletu):\033[0m\n"
printf "    • W repozytorium AMU sprawdza GitHuba (timeout 2s) i proponuje pull,\n"
printf "      gdy pojawiła się nowsza wersja; poza repo pobiera AMU z GitHuba do /tmp.\n"
printf "    • Waliduje ścieżkę, pokazuje zawartość przez 'tree' gdy katalog nie jest\n"
printf "      pusty, odfiltrowuje śmieci (.git, .idea, dump-txt/) i sprząta pliki /tmp.\n"
printf "    • \033[32mEfekt:\033[0m świeży katalog gotowy na uruchomienie 'make amu-install'.\n\n"

printf "\033[1;32m  ▸ TRYB INSTALL (Instalacja i inicjalizacja projektu Ady):\033[0m\n"
printf "    • Zapisuje cache w ~/.amu/, kopiuje moduły do amu/, tworzy .amu-meta,\n"
printf "      amu/config-amu/amu-config.toml (auto-check co 7 dni) oraz sumy SHA-256.\n"
printf "    • Usuwa pliki źródłowe samego repozytorium AMU (CHANGELOG/, .amu-repo).\n"
printf "    • \033[1;37mCo staje się z AMU po inicjacji projektu Ada (krok [5/5]):\033[0m\n"
printf "      Po wygenerowaniu Twojego projektu (CLI, TUI, GUI, SPARK lub Biblioteka: src/,\n"
printf "      data/configs/*.adc, tests/, ci.yml, Git + hooki) \033[36mAMU przestaje być\033[0m\n"
printf "      \033[36minstalatorem, a staje się wbudowanym silnikiem automatyzacji\033[0m w amu/.\n"
printf "      Udostępnia 111 poleceń 'make': budowanie, AUnit, SPARK L1-L3, GNATcov,\n"
printf "      zrzuty dla AI, workflow Git, wydania 'make release' i auto-aktualizacje.\n\n"

printf "\033[1;36m  ▸ TRYB UPDATE (Bezpieczna aktualizacja w projekcie):\033[0m\n"
printf "    • Porównuje wersję lokalną z GitHubem, pokazuje CHANGELOG nowej wersji\n"
printf "      i blokuje niekompatybilny skok MAJOR bez potwierdzenia migracji.\n"
printf "    • Wykrywa wersję i przez globalne amu / amu-migrate.py wykonuje update lub pełną migrację.\n"
printf "    • Obsługuje --dry-run, 2 listingi, punkt Git, backup w dump-txt/backup/ i raport w dump-txt/reports/.\n"
printf "    • \033[32mEfekt:\033[0m najnowsze narzędzia AMU i sumy SHA-256 — Twój kod w src/,\n"
printf "      testy w tests/, dane w data/ oraz *.gpr pozostają w 100%% nietknięte.\n\n"

# BLOK 3: Szybka ściągawka sterowania
printf "\033[1;34m[BLOK 3/3] PRZYDATNE POLECENIA UTRZYMANIA:\033[0m\n"
printf "  • \033[36mmake amu-status\033[0m        — weryfikacja SHA-256, ustawień i wersji na GitHubie\n"
printf "  • \033[36mmake amu-config-update\033[0m — zmiana interwału (7/14/30 dni lub wyłączenie)\n"
printf "  • \033[36mmake amu-reinstall\033[0m     — naprawa modułów lub przełączenie języka (pl/en)\n"
printf "\033[1;36m======================================================================\033[0m\n\n"
