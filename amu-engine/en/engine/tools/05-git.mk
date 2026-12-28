#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Daily Git Workflow automation module.
#  -----------------------------------------------------------------------------
#  PATH:             en/amu/tools/05-git.mk
#  CREATED:          2026-12-14
#  =============================================================================

## git-fetch: Previews new GitHub commits without modifying local working files
git-fetch:
	$(call print_banner,make git-fetch)
	@CURR=$$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo "main"); \
	printf "$(C_BLUE)==> Fetching refs from GitHub (working tree untouched)...$(C_RESET)\n"; \
	git fetch origin || exit 1; \
	NEW_C=$$(git log "HEAD..origin/$$CURR" --oneline 2>/dev/null || true); \
	if [ -z "$$NEW_C" ]; then \
		printf "$(C_GREEN)==> No new commits — branch '%s' is up to date.$(C_RESET)\n" "$$CURR"; \
	else \
		printf "$(C_YELLOW)==> New commits on origin/%s (not yet merged):$(C_RESET)\n" "$$CURR"; \
		printf "%s\n" "$$NEW_C" | sed 's/^/    /'; \
		printf "\n$(C_CYAN)To pull and rebase these changes, run: make git-getsync$(C_RESET)\n"; \
	fi

## git-getsync: Safe sync with remote branch (pull --rebase)
git-getsync:
	$(call print_banner,make git-getsync)
	@CURR_BRANCH=$$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo "main"); \
	printf "$(C_BLUE)==> Syncing branch '%s' with GitHub (pull --rebase)...$(C_RESET)\n" "$$CURR_BRANCH"; \
	printf "    $(C_GRAY)Keeps linear commit history before starting work on another "; \
	printf "machine$(C_RESET)\n"; \
	git pull --rebase origin "$$CURR_BRANCH" || { \
		printf "$(C_RED)Merge conflict during rebase. Resolve or abort: git rebase --abort$(C_RESET)\n"; exit 1; \
	}; \
	printf "$(C_GREEN)==> Repository synchronized with remote.$(C_RESET)\n"

## git-branch: Creates and switches to a new working branch (NAME=branch)
git-branch:
	$(call print_banner,make git-branch)
	@B="$(NAME)"; \
	if [ -z "$$B" ]; then \
		printf "$(C_YELLOW)--- CREATING NEW WORKING BRANCH ---$(C_RESET)\n"; \
		printf "    $(C_GRAY)Protects 'main' from unfinished or experimental code$(C_RESET)\n"; \
		printf "$(C_CYAN)Enter new branch name (e.g. feat/map-renderer, fix/parser): $(C_RESET)"; \
		if ! read -r B; then printf "\nPrzerwano / Aborted (Ctrl+D).\n"; exit 130; fi; \
	fi; \
	B=$$(printf '%s' "$$B" | tr ' ' '-' | sed 's/[^a-zA-Z0-9_\/\.-]//g'); \
	if [ -z "$$B" ]; then printf "$(C_RED)Error: No branch name provided.$(C_RESET)\n"; exit 1; fi; \
	printf "$(C_BLUE)==> Creating and switching to branch '%s'...$(C_RESET)\n" "$$B"; \
	git checkout -b "$$B" || git switch -c "$$B" || exit 1; \
	printf "$(C_GREEN)==> Switched to working branch: %s$(C_RESET)\n" "$$B"; \
	printf "$(C_YELLOW)Hint: Before merging into main, run: make verify$(C_RESET)\n"

## git-push-inprogress: Emergency WIP push (--no-verify; blocked on main)
git-push-inprogress:
	$(call print_banner,make git-push-inprogress)
	@CURR_BRANCH=$$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo "main"); \
	if [ "$$CURR_BRANCH" = "main" ] || [ "$$CURR_BRANCH" = "master" ]; then \
		printf "$(C_RED)SAFETY ERROR: 'git-push-inprogress' is blocked on branch %s!$(C_RESET)\n" "$$CURR_BRANCH"; \
		printf "$(C_YELLOW)On main, push only after passing quality gate: make verify && git "; \
		printf "push$(C_RESET)\n"; \
		exit 1; \
	fi; \
	printf "$(C_YELLOW)==> Pushing WIP state [%s] with --no-verify...$(C_RESET)\n" "$$CURR_BRANCH"; \
	printf "    $(C_GRAY)Bypasses local test hooks on working branch for quick "; \
	printf "machine-to-machine transfer$(C_RESET)\n"; \
	git push --no-verify -u origin "$$CURR_BRANCH" || { \
		printf "$(C_RED)Error: WIP push failed.$(C_RESET)\n"; exit 1; \
	}; \
	printf "$(C_GREEN)==> Working branch %s pushed to GitHub.$(C_RESET)\n" "$$CURR_BRANCH"

## git-status: Compact repository status with legend (Alias: gs)
git-status gs:
	@printf "$(C_BLUE)=== GIT REPOSITORY STATUS ===$(C_RESET)\n"
	@git status -s || exit 1
	@printf "\n  $(C_GRAY)Status legend:$(C_RESET)\n"
	@printf "  $(C_GRAY)• ?? - new untracked file$(C_RESET)\n"
	@printf "  $(C_GRAY)•  M - modified locally (unstaged)$(C_RESET)\n"
	@printf "  $(C_GRAY)• M  - modified and staged for commit$(C_RESET)\n"
	@printf "  $(C_GRAY)•  D - deleted locally$(C_RESET)\n"
	@printf "  $(C_GRAY)%s$(C_RESET)\n" "------------------------------------------------------------------"

## git-log: Graph of last 15 commits with authors and dates (Alias: gl)
git-log gl:
	@printf "$(C_BLUE)=== LAST 15 COMMITS GRAPH ===$(C_RESET)\n"
	@git log --graph --abbrev-commit -n 15 \
		--pretty=format:'%C(yellow)%h%Creset -%C(red)%d%Creset %s ' \
		'%C(green)(%cr) %C(bold blue)<%an>%Creset' || exit 1
	@printf "\n"

## git-clean-submodules: Recursively cleans and resets all Git submodules
git-clean-submodules:
	$(call print_banner,make git-clean-submodules)
	@printf "$(C_YELLOW)==> Cleaning local changes in all Git submodules...$(C_RESET)\n"
	@git submodule foreach --recursive 'git clean -fdx && git reset --hard'
	@printf "$(C_GREEN)==> Submodules reset to clean state.$(C_RESET)\n"

## git-workhelp: Educational guide to daily Git & GitHub workflow
git-workhelp:
	$(call print_banner,make git-workhelp)
	@printf "$(C_BLUE)======================================================================$(C_RESET)\n"
	@printf "$(C_BLUE)              GIT WORKFLOW GUIDE FOR ADA PROJECTS                     "; \
	printf "$(C_RESET)\n"
	@printf "$(C_BLUE)======================================================================$(C_RESET)\n"
	@printf "$(C_GREEN)1. START ON ANOTHER MACHINE:  $(C_RESET) $(C_CYAN)make "; \
	printf "git-getsync$(C_RESET)\n"
	@printf "   $(C_GRAY)Fetches remote commits and rebases cleanly.$(C_RESET)\n\n"
	@printf "$(C_GREEN)2. NEW FEATURE / FIX:         $(C_RESET) $(C_CYAN)make git-branch "; \
	printf "NAME=feat/your-name$(C_RESET)\n"
	@printf "   $(C_GRAY)The main branch must always compile and pass tests.$(C_RESET)\n\n"
	@printf "$(C_GREEN)3. SAVE WORK IN PROGRESS:     $(C_RESET) $(C_CYAN)make "; \
	printf "git-push-inprogress$(C_RESET)\n"
	@printf "   $(C_GRAY)Pushes WIP branch without running hooks (blocked on main).$(C_RESET)\n\n"
	@printf "$(C_GREEN)4. GATE BEFORE MERGE TO MAIN: $(C_RESET) $(C_CYAN)make verify$(C_RESET)\n"
	@printf "   $(C_GRAY)Full gate: syntax -> rebuild -> build-release -> test-aunit -> "; \
	printf "prove-l2.$(C_RESET)\n\n"
	@printf "$(C_GREEN)5. QUICK STATUS & HISTORY:    $(C_RESET) $(C_CYAN)make gs$(C_RESET) "; \
	printf "(status) | $(C_CYAN)make gl$(C_RESET) (log)\n"
	@printf "$(C_GRAY)%s$(C_RESET)\n" "======================================================================"

.PHONY: git-fetch git-getsync git-branch git-push-inprogress git-status gs git-log gl \
        git-clean-submodules git-workhelp
