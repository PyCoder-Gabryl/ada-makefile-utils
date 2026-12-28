#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Moduł codziennego przepływu pracy z Git (Git Workflow).
#  -----------------------------------------------------------------------------
#  PATH:             pl/amu/tools/05-git.mk
#  CREATED:          2026-12-14
#  =============================================================================

## git-fetch: Podgląd nowych commitów na GitHubie bez zmian w plikach roboczych
git-fetch:
	$(call print_banner,make git-fetch)
	@CURR=$$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo "main"); \
	printf "$(C_BLUE)==> Pobieranie informacji z GitHuba (bez dotykania plików)...$(C_RESET)\n"; \
	git fetch origin || exit 1; \
	NEW_C=$$(git log "HEAD..origin/$$CURR" --oneline 2>/dev/null || true); \
	if [ -z "$$NEW_C" ]; then \
		printf "$(C_GREEN)==> Brak nowych commitów — gałąź '%s' jest aktualna.$(C_RESET)\n" "$$CURR"; \
	else \
		printf "$(C_YELLOW)==> Nowe commity na origin/%s (jeszcze niepołączone):$(C_RESET)\n" "$$CURR"; \
		printf "%s\n" "$$NEW_C" | sed 's/^/    /'; \
		printf "\n$(C_CYAN)Aby pobrać i połączyć zmiany, uruchom: make git-getsync$(C_RESET)\n"; \
	fi

## git-getsync: Bezpieczna synchronizacja z GitHubem na gałęzi roboczej (pull --rebase)
git-getsync:
	$(call print_banner,make git-getsync)
	@CURR_BRANCH=$$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo "main"); \
	printf "$(C_BLUE)==> Pobieranie zmian z GitHuba dla gałęzi '%s' (pull --rebase)...$(C_RESET)\n" "$$CURR_BRANCH"; \
	printf "    $(C_GRAY)Układa lokalne commity w czystą linię historii przed rozpoczęciem "; \
	printf "pracy$(C_RESET)\n"; \
	git pull --rebase origin "$$CURR_BRANCH" || { \
		printf "$(C_RED)Konflikt scalania podczas rebase. Rozwiąż konflikty lub cofnij: git rebase --abort$(C_RESET)\n"; exit 1; \
	}; \
	printf "$(C_GREEN)==> Repozytorium zostało zsynchronizowane z serwerem zdalnym.$(C_RESET)\n"

## git-branch: Tworzy nową gałąź roboczą i od razu się na nią przełącza (NAME=nazwa)
git-branch:
	$(call print_banner,make git-branch)
	@B="$(NAME)"; \
	if [ -z "$$B" ]; then \
		printf "$(C_YELLOW)--- TWORZENIE NOWEJ GAŁĘZI ROBOCZEJ ---$(C_RESET)\n"; \
		printf "    $(C_GRAY)Chroni gałąź 'main' przed niedokończonym lub eksperymentalnym "; \
		printf "kodem$(C_RESET)\n"; \
		printf "$(C_CYAN)Podaj nazwę nowej gałęzi (np. feat/map-renderer, fix/parser): $(C_RESET)"; \
		if ! read -r B; then printf "\nPrzerwano / Aborted (Ctrl+D).\n"; exit 130; fi; \
	fi; \
	B=$$(printf '%s' "$$B" | tr ' ' '-' | sed 's/[^a-zA-Z0-9_\/\.-]//g'); \
	if [ -z "$$B" ]; then printf "$(C_RED)Błąd: Nie podano nazwy gałęzi.$(C_RESET)\n"; exit 1; fi; \
	printf "$(C_BLUE)==> Tworzenie i przełączanie na gałąź '%s'...$(C_RESET)\n" "$$B"; \
	git checkout -b "$$B" || git switch -c "$$B" || exit 1; \
	printf "$(C_GREEN)==> Jesteś teraz na bezpiecznej gałęzi roboczej: %s$(C_RESET)\n" "$$B"; \
	printf "$(C_YELLOW)Wskazówka: Po ukończeniu pracy wykonaj: make verify przed scaleniem na "; \
	printf "main.$(C_RESET)\n"

## git-push-inprogress: Awaryjne wypchnięcie stanu roboczego (--no-verify; blokada na gałęzi main)
git-push-inprogress:
	$(call print_banner,make git-push-inprogress)
	@CURR_BRANCH=$$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo "main"); \
	if [ "$$CURR_BRANCH" = "main" ] || [ "$$CURR_BRANCH" = "master" ]; then \
		printf "$(C_RED)BŁĄD BEZPIECZEŃSTWA: 'git-push-inprogress' jest zablokowane na gałęzi %s!$(C_RESET)\n" "$$CURR_BRANCH"; \
		printf "$(C_YELLOW)Na gałąź główną kod wysyłamy wyłącznie po przejściu bramki: make verify "; \
		printf "&& git push$(C_RESET)\n"; \
		exit 1; \
	fi; \
	printf "$(C_YELLOW)==> Wypychanie stanu roboczego WIP [%s] z flagą --no-verify...$(C_RESET)\n" "$$CURR_BRANCH"; \
	printf "    $(C_GRAY)Omija lokalne hooki testowe na gałęzi roboczej, aby bezpiecznie "; \
	printf "przenieść kod między maszynami$(C_RESET)\n"; \
	git push --no-verify -u origin "$$CURR_BRANCH" || { \
		printf "$(C_RED)Błąd: Wypchnięcie stanu roboczego nie powiodło się.$(C_RESET)\n"; exit 1; \
	}; \
	printf "$(C_GREEN)==> Stan roboczy gałęzi %s został przesłany na GitHub.$(C_RESET)\n" "$$CURR_BRANCH"

## git-status: Kompaktowy stan repozytorium z objaśnieniem oznaczeń (Alias: gs)
git-status gs:
	@printf "$(C_BLUE)=== STAN REPOZYTORIUM GIT ===$(C_RESET)\n"
	@git status -s || exit 1
	@printf "\n  $(C_GRAY)Legenda oznaczeń:$(C_RESET)\n"
	@printf "  $(C_GRAY)• ?? - plik nowy, nieśledzony$(C_RESET)\n"
	@printf "  $(C_GRAY)•  M - plik zmodyfikowany lokalnie (nie w poczekalni)$(C_RESET)\n"
	@printf "  $(C_GRAY)• M  - plik w poczekalni do zatwierdzenia (staged)$(C_RESET)\n"
	@printf "  $(C_GRAY)•  D - plik usunięty lokalnie$(C_RESET)\n"
	@printf "  $(C_GRAY)%s$(C_RESET)\n" "------------------------------------------------------------------"

## git-log: Drzewo ostatnich 15 commitów w terminalu z autorami i datami (Alias: gl)
git-log gl:
	@printf "$(C_BLUE)=== DRZEWO OSTATNICH 15 COMMITÓW ===$(C_RESET)\n"
	@git log --graph --abbrev-commit -n 15 \
		--pretty=format:'%C(yellow)%h%Creset -%C(red)%d%Creset %s ' \
		'%C(green)(%cr) %C(bold blue)<%an>%Creset' || exit 1
	@printf "\n"

## git-clean-submodules: Rekurencyjne czyszczenie brudnego stanu we wszystkich submodułach
git-clean-submodules:
	$(call print_banner,make git-clean-submodules)
	@printf "$(C_YELLOW)==> Czyszczenie zmian i artefaktów we wszystkich submodułach "; \
	printf "Git...$(C_RESET)\n"
	@git submodule foreach --recursive 'git clean -fdx && git reset --hard'
	@printf "$(C_GREEN)==> Submoduły zostały przywrócone do czystego stanu.$(C_RESET)\n"

## git-workhelp: Edukacyjny przewodnik po codziennej pracy z Git i GitHubem
git-workhelp:
	$(call print_banner,make git-workhelp)
	@printf "$(C_BLUE)======================================================================$(C_RESET)\n"
	@printf "$(C_BLUE)              PRZEWODNIK GIT WORKFLOW W PROJEKCIE ADA                 "; \
	printf "$(C_RESET)\n"
	@printf "$(C_BLUE)======================================================================$(C_RESET)\n"
	@printf "$(C_GREEN)1. START NA DRUGIEJ MASZYNIE:$(C_RESET) $(C_CYAN)make git-getsync$(C_RESET)\n"
	@printf "   $(C_GRAY)Pobiera zmiany i układa Twoje commity w czystą linię (pull "; \
	printf -- "--rebase).$(C_RESET)\n\n"
	@printf "$(C_GREEN)2. NOWA FUNKCJONALNOŚĆ:       $(C_RESET) $(C_CYAN)make git-branch "; \
	printf "NAME=feat/twoja-nazwa$(C_RESET)\n"
	@printf "   $(C_GRAY)Gałąź main musi zawsze się budować i przechodzić testy.$(C_RESET)\n\n"
	@printf "$(C_GREEN)3. ZAPIS W TRAKCIE PRACY:     $(C_RESET) $(C_CYAN)make "; \
	printf "git-push-inprogress$(C_RESET)\n"
	@printf "   $(C_GRAY)Wypycha niedokończoną pracę na gałęzi roboczej (--no-verify; "; \
	printf "zablokowane na main).$(C_RESET)\n\n"
	@printf "$(C_GREEN)4. BRAMKA PRZED MERGE NA MAIN:$(C_RESET) $(C_CYAN)make verify$(C_RESET)\n"
	@printf "   $(C_GRAY)Pełna kontrola: syntax -> rebuild -> build-release -> test-aunit -> "; \
	printf "prove-l2.$(C_RESET)\n\n"
	@printf "$(C_GREEN)5. PODGLĄD ZMIAN I HISTORII:  $(C_RESET) $(C_CYAN)make gs$(C_RESET) "; \
	printf "(status) | $(C_CYAN)make gl$(C_RESET) (historia)\n"
	@printf "$(C_GRAY)%s$(C_RESET)\n" "======================================================================"

.PHONY: git-fetch git-getsync git-branch git-push-inprogress git-status gs git-log gl \
        git-clean-submodules git-workhelp
