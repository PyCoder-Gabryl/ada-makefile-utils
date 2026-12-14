#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework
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

# MSG
MSG_SYNC_START    := ==> Pobieranie zmian z GitHuba (pull --rebase)...
MSG_SYNC_OK       := ==> Repozytorium zostało zsynchronizowane z serwerem zdalnym.
MSG_BRANCH_START  := ==> Tworzenie i przełączanie na gałąź roboczą...
MSG_PUSH_WIP      := ==> Wypychanie stanu roboczego (WIP) z flagą --no-verify...
# MSG END

## git-getsync: Bezpieczna synchronizacja z GitHubem na gałęzi roboczej (pull --rebase)
git-getsync:
	$(call print_banner,make git-getsync)
	@CURR_BRANCH=$$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo "main"); \
	echo "$(C_BLUE)$(MSG_SYNC_START) [$$CURR_BRANCH]$(C_RESET)"; \
	git pull --rebase origin "$$CURR_BRANCH" || { \
		echo "$(C_RED)Konflikt scalania podczas rebase. Rozwiąż konflikty lub: git rebase --abort$(C_RESET)"; exit 1; \
	}; \
	echo "$(C_GREEN)$(MSG_SYNC_OK)$(C_RESET)"

## git-branch: Tworzy nową gałąź roboczą i od razu się na nią przełącza (NAME=nazwa)
git-branch:
	$(call print_banner,make git-branch)
	@B="$(NAME)"; \
	if [ -z "$$B" ]; then \
		printf "Podaj nazwę nowej gałęzi (np. feat/map-renderer, fix/parser): "; \
		read -r B || B=""; \
	fi; \
	B=$$(printf '%s' "$$B" | tr ' ' '-' | sed 's/[^a-zA-Z0-9_\/\.-]//g'); \
	if [ -z "$$B" ]; then echo "$(C_RED)Błąd: Nie podano nazwy gałęzi.$(C_RESET)"; exit 1; fi; \
	echo "$(C_BLUE)$(MSG_BRANCH_START) [$$B]$(C_RESET)"; \
	git checkout -b "$$B" || git switch -c "$$B" || exit 1; \
	echo "$(C_GREEN)==> Przełączono na gałąź roboczą: $$B$(C_RESET)"

## git-push-inprogress: Awaryjne wypchnięcie stanu roboczego (--no-verify; blokada na gałęzi main)
git-push-inprogress:
	$(call print_banner,make git-push-inprogress)
	@CURR_BRANCH=$$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo "main"); \
	if [ "$$CURR_BRANCH" = "main" ] || [ "$$CURR_BRANCH" = "master" ]; then \
		echo "$(C_RED)BŁĄD BEZPIECZEŃSTWA: 'git-push-inprogress' jest zablokowane na gałęzi $$CURR_BRANCH!$(C_RESET)"; \
		echo "$(C_YELLOW)Na gałąź główną kod wysyłamy wyłącznie po przejściu testów: make verify && git push$(C_RESET)"; \
		exit 1; \
	fi; \
	echo "$(C_YELLOW)$(MSG_PUSH_WIP) [$$CURR_BRANCH]$(C_RESET)"; \
	git push --no-verify -u origin "$$CURR_BRANCH" || { \
		echo "$(C_RED)Błąd: Wypchnięcie stanu roboczego nie powiodło się.$(C_RESET)"; exit 1; \
	}; \
	echo "$(C_GREEN)==> Stan roboczy gałęzi $$CURR_BRANCH został przesłany na GitHub.$(C_RESET)"

## git-status: Kompaktowy stan repozytorium z objaśnieniem oznaczeń (Alias: gs)
git-status gs:
	@echo "$(C_BLUE)=== STAN REPOZYTORIUM GIT ===$(C_RESET)"
	@git status -s || exit 1
	@echo ""
	@echo "  $(C_GRAY)Legenda oznaczeń:$(C_RESET)"
	@echo "  $(C_GRAY)• ?? - plik nowy, nieśledzony$(C_RESET)"
	@echo "  $(C_GRAY)•  M - plik zmodyfikowany lokalnie (nie w poczekalni)$(C_RESET)"
	@echo "  $(C_GRAY)• M  - plik w poczekalni do zatwierdzenia (staged)$(C_RESET)"
	@echo "  $(C_GRAY)•  D - plik usunięty lokalnie$(C_RESET)"
	@echo "  ------------------------------------------------------------------"

## git-log: Drzewo ostatnich 15 commitów w terminalu z autorami i datami (Alias: gl)
git-log gl:
	@echo "$(C_BLUE)=== DRZEWO OSTATNICH COMMITÓW ===$(C_RESET)"
	@git log --graph --pretty=format:'%C(yellow)%h%Creset -%C(red)%d%Creset %s %C(green)(%cr) %C(bold blue)<%an>%Creset' \
		--abbrev-commit -n 15 || exit 1
	@echo ""

## git-clean-submodules: Rekurencyjne czyszczenie brudnego stanu we wszystkich submodułach
git-clean-submodules:
	$(call print_banner,make git-clean-submodules)
	@echo "$(C_YELLOW)==> Czyszczenie zmian i artefaktów we wszystkich submodułach Git...$(C_RESET)"
	@git submodule foreach --recursive 'git clean -fdx && git reset --hard'
	@echo "$(C_GREEN)==> Submoduły zostały przywrócone do czystego stanu.$(C_RESET)"

## git-workhelp: Przewodnik po codziennych dobrych praktykach pracy z Git
git-workhelp:
	@echo "$(C_BLUE)======================================================================$(C_RESET)"
	@echo "$(C_BLUE)              PRZEWODNIK GIT WORKFLOW W PROJEKCIE ADA                 $(C_RESET)"
	@echo "$(C_BLUE)======================================================================$(C_RESET)"
	@echo "$(C_GREEN)1. START NA DRUGIEJ MASZYNIE:$(C_RESET) make git-getsync"
	@echo "$(C_GREEN)2. NOWA FUNKCJONALNOŚĆ:       $(C_RESET) make git-branch NAME=feat/twoja-nazwa"
	@echo "$(C_GREEN)3. ZAPIS W TRAKCIE PRACY:     $(C_RESET) make git-push-inprogress (tylko gałęzie robocze)"
	@echo "$(C_GREEN)4. BRAMKA PRZED MERGE NA MAIN:$(C_RESET) make verify"
	@echo "$(C_GREEN)5. PODGLĄD ZMIAN I HISTORII:  $(C_RESET) make gs (status) | make gl (drzewo)"
	@echo "======================================================================"

.PHONY: git-getsync git-branch git-push-inprogress git-status gs git-log gl \
        git-clean-submodules git-workhelp
