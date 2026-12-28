#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Ada / Alire project initialization and scaffolding module.
#  -----------------------------------------------------------------------------
#  PATH:             en/amu/tools/01-init.mk
#  CREATED:          2026-12-14
#  =============================================================================

# MSG
MSG_INIT_START    := ==> Configuring new Ada / Alire project...
MSG_INIT_ALR      := Initializing Alire manifest (alire.toml)...
MSG_INIT_DIRS     := Creating project directory layout (src/, data/, tests/, doc/)...
MSG_INIT_TPL      := Generating configuration, license, and documentation files...
MSG_INIT_ADC      := Deploying 4 GNAT pragma files (data/configs/)...
MSG_INIT_SRC      := Deploying Ada starter source code (src/)...
MSG_INIT_TESTS    := Deploying AUnit test environment (tests/)...
MSG_INIT_DONE     := ==> Ada project structure prepared successfully.
MSG_GIT_INIT_OK   := ==> Git repository initialized with main branch and hooks.
# MSG END

## setup-project: Initializes a new Ada project structure (CLI/TUI/GUI/SPARK/Library)
setup-project:
	$(call print_banner,make setup-project)
	@SDIR="$(AMU_SCRIPTS_DIR)"; [ -d "$$SDIR" ] || SDIR="$(CURDIR)/amu-engine/en/engine/scripts"; \
	if command -v python3 >/dev/null 2>&1 && [ -f "$$SDIR/amu-setup.py" ]; then \
		python3 -B "$$SDIR/amu-setup.py" --project-dir "$(CURDIR)" \
			$(if $(NAME),--name "$(NAME)",) \
			$(if $(GPR_NAME),--gpr-name "$(GPR_NAME)",) \
			$(if $(TYPE),--type "$(TYPE)",) \
			$(if $(PROFILE),--profile "$(PROFILE)",) \
			$(if $(TUI_ENGINE),--tui-engine "$(TUI_ENGINE)",) \
			$(if $(GUI_ENGINE),--gui-engine "$(GUI_ENGINE)",) \
			$(if $(TERMICAP),--termicap "$(TERMICAP)",) \
			$(if $(VENDOR_URL),--vendor-url "$(VENDOR_URL)",) \
			$(if $(VENDOR_MODE),--vendor-mode "$(VENDOR_MODE)",) \
			--src-subdirs "$(SRC_SUBDIRS)" \
			--author "$(AUTHOR)" --email "$(EMAIL)" \
			--github-user "$(GITHUB_USER)" --license "$(LICENSE)" \
			$(if $(filter 1,$(OFFLINE_VENDOR)),--offline-vendor,) \
			$(if $(filter 1,$(AUTO)),--yes,); \
	else \
		printf "$(C_RED)ERROR: Requires python3 and amu/scripts/amu-setup.py.$(C_RESET)\n"; exit 1; \
	fi

## git-init: Initializes Git repository (main), creates initial commit and asks about GitHub
git-init:
	$(call print_banner,make git-init)
	@printf "\n$(C_GRAY)----------------------------------------------------------------------$(C_RESET)\n"
	@printf "$(C_CYAN)  GIT REPOSITORY INITIALIZATION$(C_RESET)\n"
	@printf "$(C_GRAY)----------------------------------------------------------------------$(C_RESET)\n"
	@if [ -d .git ]; then \
		printf "$(C_BLUE)[1/3]$(C_RESET) Git repository already exists "; \
		printf "$(C_YELLOW)[exists]$(C_RESET)\n"; \
	else \
		git init -b main >/dev/null || exit 1; \
		printf "$(C_BLUE)[1/3]$(C_RESET) Creating Git repository (default branch: main) "; \
		printf "$(C_GREEN)[OK]$(C_RESET)\n"; \
	fi
	@mkdir -p .git/hooks
	@printf "$(C_BLUE)[2/3]$(C_RESET) Installing quality hooks in .git/hooks/:\n"
	@HDIR="$(AMU_HOOKS_DIR)"; [ -d "$$HDIR" ] || HDIR="$(CURDIR)/amu-engine/en/engine/hooks"; \
	if [ -f "$$HDIR/commit-msg.githook" ]; then \
		cp "$$HDIR/commit-msg.githook" .git/hooks/commit-msg && chmod +x .git/hooks/commit-msg; \
		printf "      • commit-msg — enforces Conventional Commits (add:, fix:, docs:...) "; \
		printf "$(C_GREEN)[OK]$(C_RESET)\n"; \
	fi; \
	if [ -f "$$HDIR/pre-push.githook" ]; then \
		cp "$$HDIR/pre-push.githook" .git/hooks/pre-push && chmod +x .git/hooks/pre-push; \
		printf "      • pre-push   — quality gate (make check && make test-all) before push to "; \
		printf "main $(C_GREEN)[OK]$(C_RESET)\n"; \
	fi; \
	if ! git rev-parse --verify HEAD >/dev/null 2>&1; then \
		PNAME="$(PROJECT_NAME)"; [ -n "$$PNAME" ] || PNAME="$$(basename "$$PWD")"; \
		if git add -A && git commit -m "add: Initialize project $$PNAME from AMU skeleton" >/dev/null 2>&1; then \
			printf "$(C_BLUE)[3/3]$(C_RESET) Creating initial commit (\"add: Initialize project %s...\") $(C_GREEN)[OK]$(C_RESET)\n" "$$PNAME"; \
		else \
			printf "$(C_BLUE)[3/3]$(C_RESET) Initial commit skipped (check git config user.name / "; \
			printf "user.email) $(C_YELLOW)[skipped]$(C_RESET)\n"; \
		fi; \
	else \
		printf "$(C_BLUE)[3/3]$(C_RESET) Repository already has commit history "; \
		printf "$(C_YELLOW)[exists]$(C_RESET)\n"; \
	fi; \
	printf "$(C_GREEN)$(MSG_GIT_INIT_OK)$(C_RESET)\n"; \
	if [ "$${AMU_SKIP_GH_PROMPT:-0}" != "1" ] && command -v gh >/dev/null 2>&1; then \
		printf "\n$(C_GRAY)----------------------------------------------------------------------$(C_RESET)\n"; \
		printf "$(C_CYAN)  GITHUB REPOSITORY CREATION$(C_RESET)\n"; \
		printf "$(C_GRAY)----------------------------------------------------------------------$(C_RESET)\n"; \
		_ssh_out="$$(ssh -o BatchMode=yes -o ConnectTimeout=5 -o StrictHostKeyChecking=accept-new -T git@github.com 2>&1 || true)"; \
		if printf '%s' "$$_ssh_out" | grep -qi "successfully authenticated"; then printf "  $(C_GREEN)SSH status : [OK] GitHub SSH connected$(C_RESET)\n"; else printf "  $(C_YELLOW)SSH status : [!] not connected — answering 'y' launches SSH assistant$(C_RESET)\n"; fi; \
		while true; do \
			printf "\n$(C_CYAN)Do you want to create a remote GitHub repository (gh repo create via SSH)? [y/N]: $(C_RESET)"; \
			if ! read -r make_gh; then [ -t 0 ] && { printf "\nPrzerwano / Aborted (Ctrl+D).\n"; exit 130; } || make_gh=""; fi; \
			case "$$make_gh" in \
				t|T|tak|Tak|y|Y|yes) $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 gh-repo; break ;; \
				""|n|N|nie|Nie|no|No) printf "      • Skipped GitHub repository creation (run later: make gh-repo) $(C_YELLOW)[skipped]$(C_RESET)\n"; break ;; \
				*) printf "$(C_YELLOW)  Enter y/yes/t/tak or n/no/nie.$(C_RESET)\n" ;; \
			esac; \
		done; \
	fi

## gh-repo: Creates GitHub repository via gh (SSH) and pushes code
gh-repo:
	$(call print_banner,make gh-repo)
	@if ! command -v gh >/dev/null 2>&1; then \
		printf "$(C_RED)Error: GitHub CLI (gh) not found. Install: brew install gh$(C_RESET)\n"; exit 1; \
	fi
	@if [ ! -d .git ]; then $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 git-init; fi
	@SDIR="$(AMU_SCRIPTS_DIR)"; [ -d "$$SDIR" ] || SDIR="$(CURDIR)/amu-engine/en/engine/scripts"; \
	if [ -f "$$SDIR/amu-gh-ssh.sh" ] && ! bash "$$SDIR/amu-gh-ssh.sh"; then \
		printf "$(C_GRAY)Hint: after configuring SSH, run make gh-repo.$(C_RESET)\n"; exit 0; \
	fi; \
	if ! gh auth status >/dev/null 2>&1; then \
		printf "$(C_YELLOW)SSH works, but GitHub CLI (gh) is not logged in — running: gh auth login -p ssh -h github.com -w$(C_RESET)\n"; \
		gh auth login -p ssh -h github.com -w || exit 0; \
	fi
	@R="$(REPO_NAME)"; if [ -z "$$R" ]; then R="$(PROJECT_NAME)"; fi; \
	if [ -z "$$R" ]; then R="$$(basename "$$PWD")"; fi; \
	U="$$(gh api user -q .login 2>/dev/null || echo "$(GITHUB_USER)")"; \
	if gh repo view "$$U/$$R" >/dev/null 2>&1; then \
		printf -- "-> Repository %s/%s already exists on GitHub.\n" "$$U" "$$R"; \
	else \
		printf -- "-> Creating repository %s/%s on GitHub...\n" "$$U" "$$R"; \
		gh repo create "$$R" --$(REPO_VISIBILITY) || exit 1; \
	fi; \
	git remote remove origin 2>/dev/null || true; \
	git remote add origin "git@github.com:$$U/$$R.git"; \
	git push -u origin main || printf "$(C_YELLOW)Hint: Create a commit in the project before pushing.$(C_RESET)\n"

## git-reset: Removes .git and resets version to 0.1.0 (prompts for DELETE)
git-reset:
	$(call print_banner,make git-reset)
	@if [ "$(CONFIRM)" != "1" ]; then \
		printf "$(C_YELLOW)WARNING: this removes .git history and resets VERSION to 0.1.0.$(C_RESET)\n"; \
		printf "\033[1;35mType DELETE to confirm: \033[0m"; if ! read -r _c; then printf "\nPrzerwano / Aborted (Ctrl+D).\n"; exit 130; fi; \
		if [ "$$_c" != "DELETE" ] && [ "$$_c" != "KASUJ" ]; then printf "Aborted.\n"; exit 0; fi; \
	fi
	@$(RM) .git
	@printf "0.1.0\n" > VERSION
	@printf "$(C_GREEN)==> .git removed and VERSION reset to 0.1.0.$(C_RESET)\n"

## header-ada: Launches Ada file header generator (FILE=path)
header-ada:
	@printf "$(C_BLUE)==> 80-col header generator for .ads/.adb file$(C_RESET)\n"
	@SDIR="$(AMU_SCRIPTS_DIR)"; [ -d "$$SDIR" ] || SDIR="$(CURDIR)/amu-engine/en/engine/scripts"; \
	AUTHOR="$(AUTHOR)" EMAIL="$(EMAIL)" GITHUB_URL="$(GITHUB_URL)" LICENSE="$(LICENSE)" \
	bash "$$SDIR/header-ada.sh" "$(CURDIR)" "$(FILE)"


## ide-setup: Configures IDE profiles (10 editors) and plugins
ide-setup:
	$(call print_banner,make ide-setup)
	@SDIR="$(AMU_SCRIPTS_DIR)"; [ -d "$$SDIR" ] || SDIR="$(CURDIR)/amu-engine/en/engine/scripts"; \
	LANG_V="$$(grep '^LANG=' "$(AMU_DIR)/.amu-meta" 2>/dev/null | cut -d= -f2 || echo "en")"; \
	IDE_ARG="$(IDE)"; AUTO_F=""; [ "$(AUTO)" = "1" ] && AUTO_F="--non-interactive"; \
	if command -v python3 >/dev/null 2>&1 && [ -f "$$SDIR/amu-ide.py" ]; then \
		python3 -B "$$SDIR/amu-ide.py" --project-dir "$(CURDIR)" --lang "$$LANG_V" \
			--mode project-setup $${IDE_ARG:+--ide "$$IDE_ARG"} $$AUTO_F || { _rc=$$?; [ $$_rc -eq 130 ] && exit 0 || exit $$_rc; }; \
	else \
		printf "$(C_YELLOW)python3 is required for make ide-setup — configure IDE manually.$(C_RESET)\n"; \
	fi


## update-headers: Updates author, email, GitHub, and license in project (skips amu/)
update-headers:
	$(call print_banner,make update-headers)
	@SDIR="$(AMU_SCRIPTS_DIR)"; [ -d "$$SDIR" ] || SDIR="$(CURDIR)/amu-engine/en/engine/scripts"; \
	python3 -B "$$SDIR/update-project-meta.py" --project-dir "$(CURDIR)"

## init-all: Full initialization process for a new project (setup -> git)
init-all:
	$(call print_banner,make init-all)
	@$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 setup-project
	@$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 git-init

.PHONY: setup-project git-init gh-repo git-reset header-ada ide-setup update-headers init-all
