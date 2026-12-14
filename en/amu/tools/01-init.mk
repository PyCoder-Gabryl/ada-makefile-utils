#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework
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
MSG_INIT_ALR      := Initializing Alire crate (alr init --in-place)...
MSG_INIT_DIRS     := Creating project directory layout (src/, data/, tests/, doc/)...
MSG_INIT_TPL      := Generating configuration, license, and documentation files...
MSG_INIT_ADC      := Deploying 4 GNAT pragma files (data/configs/)...
MSG_INIT_SRC      := Deploying Ada starter source code (src/)...
MSG_INIT_TESTS    := Deploying standalone AUnit test harness (tests/)...
MSG_INIT_DONE     := ==> Ada project structure prepared successfully.
MSG_GIT_INIT_OK   := ==> Git repository initialized with main branch and hooks.
# MSG END

## setup-project: Initializes a new Ada project structure (Program or Library)
setup-project:
	$(call print_banner,make setup-project)
	@DIR_NAME="$$(basename "$$PWD")"; \
	CRATE_SUGG="$$(printf '%s' "$$DIR_NAME" | tr 'A-Z' 'a-z' | sed 's/[^a-z0-9_]/_/g; s/^_*//; s/_*$$//')"; \
	[ -n "$$CRATE_SUGG" ] || CRATE_SUGG="ada_app"; \
	N="$(NAME)"; \
	[ -n "$$N" ] || N="$$CRATE_SUGG"; \
	N="$$(printf '%s' "$$N" | tr 'A-Z' 'a-z' | sed 's/[^a-z0-9_]/_/g; s/^_*//; s/_*$$//')"; \
	GPR_ID="$(GPR_NAME)"; \
	if [ -z "$$GPR_ID" ]; then \
		FIRST_C="$$(printf '%s' "$$N" | cut -c1 | tr 'a-z' 'A-Z')"; \
		REST_C="$$(printf '%s' "$$N" | cut -c2-)"; \
		GPR_ID="$${FIRST_C}$${REST_C}"; \
	fi; \
	printf "\n$(C_CYAN)======================================================================$(C_RESET)\n"; \
	printf "$(C_CYAN)  NEW ADA / ALIRE PROJECT CONFIGURATION$(C_RESET)\n"; \
	printf "$(C_CYAN)======================================================================$(C_RESET)\n"; \
	printf "  $(C_GRAY)Project directory :$(C_RESET) %s\n" "$$PWD"; \
	printf "  $(C_GRAY)Project / Crate   :$(C_RESET) $(C_GREEN)%s$(C_RESET)  $(C_GRAY)|  Ada Unit:$(C_RESET) $(C_GREEN)%s$(C_RESET)\n" "$$N" "$$GPR_ID"; \
	printf "$(C_GRAY)----------------------------------------------------------------------$(C_RESET)\n"; \
	PTYPE="$(TYPE)"; \
	if [ -z "$$PTYPE" ]; then \
		printf "$(C_CYAN)  Ada project type:$(C_RESET)\n"; \
		printf "    \033[32m[1]\033[0m Program (CLI executable application)  $(C_GRAY)[default]$(C_RESET)\n"; \
		printf "    \033[32m[2]\033[0m Library (static / shared library)\n"; \
		printf "$(C_CYAN)  Choice [1]: $(C_RESET)"; \
		read -r INPUT_TYPE || INPUT_TYPE=""; \
		case "$$INPUT_TYPE" in \
			2|lib|library|LIB|LIBRARY) PTYPE="library" ;; \
			*) PTYPE="program" ;; \
		esac; \
	else \
		case "$$PTYPE" in \
			2|lib|library|LIB|LIBRARY) PTYPE="library" ;; \
			*) PTYPE="program" ;; \
		esac; \
	fi; \
	AUTH="$(AUTHOR)"; \
	printf "$(C_CYAN)  1. Project author [%s]: $(C_RESET)" "$$AUTH"; \
	read -r INPUT_AUTH || INPUT_AUTH=""; \
	if [ -n "$$INPUT_AUTH" ]; then AUTH="$$INPUT_AUTH"; fi; \
	MAIL="$(EMAIL)"; \
	printf "$(C_CYAN)  2. E-mail address [%s]: $(C_RESET)" "$$MAIL"; \
	read -r INPUT_MAIL || INPUT_MAIL=""; \
	if [ -n "$$INPUT_MAIL" ]; then MAIL="$$INPUT_MAIL"; fi; \
	GH_USR="$(GITHUB_USER)"; \
	printf "$(C_CYAN)  3. GitHub username [%s]: $(C_RESET)" "$$GH_USR"; \
	read -r INPUT_GH || INPUT_GH=""; \
	if [ -n "$$INPUT_GH" ]; then GH_USR="$$INPUT_GH"; fi; \
	DEFAULT_URL="https://github.com/$$GH_USR"; \
	printf "$(C_CYAN)  4. GitHub URL [%s]: $(C_RESET)" "$$DEFAULT_URL"; \
	read -r INPUT_URL || INPUT_URL=""; \
	if [ -n "$$INPUT_URL" ]; then GH_URL="$$INPUT_URL"; else GH_URL="$$DEFAULT_URL"; fi; \
	printf "$(C_GRAY)----------------------------------------------------------------------$(C_RESET)\n\n"; \
	CURR_DATE="$$(date +%Y-%m-%d)"; \
	CURR_YEAR="$$(date +%Y)"; \
	LANG_VAL="$$(grep '^LANG=' "$(AMU_DIR)/.amu-meta" 2>/dev/null | cut -d= -f2 || echo "en")"; \
	TDIR="$(CURDIR)/$$LANG_VAL/templates"; \
	[ -d "$$TDIR" ] || TDIR="$(CURDIR)/en/templates"; \
	[ -d "$$TDIR" ] || TDIR="$(HOME)/.amu/$$LANG_VAL/templates"; \
	[ -d "$$TDIR" ] || TDIR="$(HOME)/.amu/en/templates"; \
	printf "$(C_BLUE)[1/6] $(MSG_INIT_ALR)$(C_RESET)\n"; \
	if [ ! -f alire.toml ] && command -v alr >/dev/null 2>&1; then \
		alr -n init --in-place --no-skel "$$N" >/dev/null 2>&1 || true; \
		printf "      • Initialized Alire crate for '%s' $(C_GREEN)[OK]$(C_RESET)\n\n" "$$N"; \
	elif [ -f alire.toml ]; then \
		printf "      • alire.toml already exists — skipping alr init $(C_YELLOW)[exists]$(C_RESET)\n\n"; \
	else \
		printf "      • 'alr' not found — skipping $(C_YELLOW)[skipped]$(C_RESET)\n\n"; \
	fi; \
	printf "$(C_BLUE)[2/6] $(MSG_INIT_DIRS)$(C_RESET)\n"; \
	for d in $(SRC_SUBDIRS); do mkdir -p "src/$$d"; touch "src/$$d/.gitkeep"; done; \
	mkdir -p tests doc "data/configs" data/toml data/json data/dbase data/i18n data/text/md \
		data/assets/images data/assets/audio data/assets/fonts dump-txt/reports; \
	rm -f "src/$$N.adb"; \
	printf "      • Ada source directories (src/app, configs, core, dbase, driver, example, i18n) $(C_GREEN)[OK]$(C_RESET)\n"; \
	printf "      • Data directories (data/configs, toml, json, dbase, i18n, text/md, assets) $(C_GREEN)[OK]$(C_RESET)\n"; \
	printf "      • Test, doc, and report directories (tests/, doc/, dump-txt/reports/) $(C_GREEN)[OK]$(C_RESET)\n\n"; \
	printf "$(C_BLUE)[3/6] $(MSG_INIT_TPL)$(C_RESET)\n"; \
	for pair in ".editorconfig.tpl .editorconfig" ".clang-format.tpl .clang-format" \
	            ".cz.toml.tpl .cz.toml" ".gitignore.tpl .gitignore" \
	            ".gitmodules.tpl .gitmodules" "README.md.tpl README.md" \
	            "ROADMAP.md.tpl ROADMAP.md" "VERSION.tpl VERSION" \
	            "CONTRIBUTING.md.tpl CONTRIBUTING.md" "LICENSE.tpl LICENSE" \
	            "NOTICE.tpl NOTICE"; do \
		s="$$TDIR/$$(printf '%s' "$$pair" | cut -d' ' -f1)"; \
		d="$$(printf '%s' "$$pair" | cut -d' ' -f2)"; \
		if [ -f "$$d" ]; then \
			printf "      • %-16s $(C_YELLOW)[exists]$(C_RESET)\n" "$$d"; \
		elif [ -f "$$s" ]; then \
			sed -e "s|@PROJECT@|$$GPR_ID|g" -e "s|@PROJECT_LOWER@|$$N|g" \
			    -e "s|@YEAR@|$$CURR_YEAR|g" -e "s|@DATE@|$$CURR_DATE|g" \
			    -e "s|@AUTHOR@|$$AUTH|g" -e "s|@EMAIL@|$$MAIL|g" \
			    -e "s|@GITHUB_USER@|$$GH_USR|g" -e "s|@GITHUB@|$$GH_URL|g" \
			    "$$s" > "$$d"; \
			printf "      • %-16s $(C_GREEN)[OK]$(C_RESET)\n" "$$d"; \
		fi; \
	done; \
	if [ -f "$$TDIR/alire.toml.tpl" ]; then \
		if [ "$$PTYPE" = "library" ]; then \
			sed -e "s|@PROJECT@|$$GPR_ID|g" -e "s|@PROJECT_LOWER@|$$N|g" \
			    -e "s|@YEAR@|$$CURR_YEAR|g" -e "s|@DATE@|$$CURR_DATE|g" \
			    -e "s|@AUTHOR@|$$AUTH|g" -e "s|@EMAIL@|$$MAIL|g" \
			    -e "s|@GITHUB_USER@|$$GH_USR|g" -e "s|@GITHUB@|$$GH_URL|g" \
			    "$$TDIR/alire.toml.tpl" | grep -v '^executables = ' > alire.toml; \
			printf "      • %-16s — Alire manifest (library mode, no executables) $(C_GREEN)[OK]$(C_RESET)\n" "alire.toml"; \
		else \
			sed -e "s|@PROJECT@|$$GPR_ID|g" -e "s|@PROJECT_LOWER@|$$N|g" \
			    -e "s|@YEAR@|$$CURR_YEAR|g" -e "s|@DATE@|$$CURR_DATE|g" \
			    -e "s|@AUTHOR@|$$AUTH|g" -e "s|@EMAIL@|$$MAIL|g" \
			    -e "s|@GITHUB_USER@|$$GH_USR|g" -e "s|@GITHUB@|$$GH_URL|g" \
			    "$$TDIR/alire.toml.tpl" > alire.toml; \
			printf "      • %-16s — Alire manifest (ada_toml, aunit, gnatprove, gnatcov) $(C_GREEN)[OK]$(C_RESET)\n" "alire.toml"; \
		fi; \
	fi; \
	GPR_TPL="$$TDIR/project.gpr.tpl"; \
	if [ "$$PTYPE" = "library" ] && [ -f "$$TDIR/library.gpr.tpl" ]; then \
		GPR_TPL="$$TDIR/library.gpr.tpl"; \
	fi; \
	if [ -f "$$GPR_TPL" ]; then \
		sed -e "s|@PROJECT@|$$GPR_ID|g" -e "s|@PROJECT_LOWER@|$$N|g" \
		    -e "s|@YEAR@|$$CURR_YEAR|g" -e "s|@DATE@|$$CURR_DATE|g" \
		    -e "s|@AUTHOR@|$$AUTH|g" -e "s|@EMAIL@|$$MAIL|g" \
		    -e "s|@GITHUB_USER@|$$GH_USR|g" -e "s|@GITHUB@|$$GH_URL|g" \
		    "$$GPR_TPL" > "$$N.gpr"; \
		printf "      • %-16s — GNAT project [%s] (Ada 2022, 3 spaces) $(C_GREEN)[OK]$(C_RESET)\n" "$$N.gpr" "$$PTYPE"; \
	fi; \
	printf "\n$(C_BLUE)[4/6] $(MSG_INIT_ADC)$(C_RESET)\n"; \
	sed -e "s|@PROJECT@|$$GPR_ID|g" -e "s|@PROJECT_LOWER@|$$N|g" \
	    -e "s|@DATE@|$$CURR_DATE|g" "$$TDIR/project.adc.tpl" > "data/configs/$$N.adc"; \
	sed -e "s|@PROJECT@|$$GPR_ID|g" -e "s|@DATE@|$$CURR_DATE|g" "$$TDIR/debug.adc.tpl" > "data/configs/debug.adc"; \
	sed -e "s|@PROJECT@|$$GPR_ID|g" -e "s|@DATE@|$$CURR_DATE|g" "$$TDIR/release.adc.tpl" > "data/configs/release.adc"; \
	sed -e "s|@PROJECT@|$$GPR_ID|g" -e "s|@DATE@|$$CURR_DATE|g" "$$TDIR/spark.adc.tpl" > "data/configs/spark.adc"; \
	printf "      • data/configs/%s.adc  — base: assertions Check, no obsolescent, Overflow Minimized $(C_GREEN)[OK]$(C_RESET)\n" "$$N"; \
	printf "      • data/configs/debug.adc   — debug/validation: Initialize_Scalars, Debug_Policy Check $(C_GREEN)[OK]$(C_RESET)\n"; \
	printf "      • data/configs/release.adc — release: Debug_Policy Ignore $(C_GREEN)[OK]$(C_RESET)\n"; \
	printf "      • data/configs/spark.adc   — SPARK proof: Unevaluated_Use_Of_Old (Allow) $(C_GREEN)[OK]$(C_RESET)\n\n"; \
	printf "$(C_BLUE)[5/6] $(MSG_INIT_SRC)$(C_RESET)\n"; \
	if [ "$$PTYPE" = "library" ]; then \
		printf "      • src/main.adb                 — skipped in library mode $(C_YELLOW)[library]$(C_RESET)\n"; \
	elif [ ! -f "src/main.adb" ] && [ -f "$$TDIR/main.adb.tpl" ]; then \
		sed -e "s|@PROJECT@|$$GPR_ID|g" -e "s|@PROJECT_LOWER@|$$N|g" \
		    -e "s|@DATE@|$$CURR_DATE|g" -e "s|@AUTHOR@|$$AUTH|g" -e "s|@EMAIL@|$$MAIL|g" \
		    -e "s|@GITHUB@|$$GH_URL|g" "$$TDIR/main.adb.tpl" > "src/main.adb"; \
		printf "      • src/main.adb                 — application entry point (procedure Main) $(C_GREEN)[OK]$(C_RESET)\n"; \
	fi; \
	if [ -f "$$TDIR/example/example.ads.tpl" ]; then \
		sed -e "s|@PROJECT@|$$GPR_ID|g" -e "s|@PROJECT_LOWER@|$$N|g" \
		    -e "s|@DATE@|$$CURR_DATE|g" -e "s|@AUTHOR@|$$AUTH|g" -e "s|@EMAIL@|$$MAIL|g" \
		    -e "s|@GITHUB@|$$GH_URL|g" "$$TDIR/example/example.ads.tpl" > "src/example/$${N}_example.ads"; \
		sed -e "s|@PROJECT@|$$GPR_ID|g" -e "s|@PROJECT_LOWER@|$$N|g" \
		    -e "s|@DATE@|$$CURR_DATE|g" -e "s|@AUTHOR@|$$AUTH|g" -e "s|@EMAIL@|$$MAIL|g" \
		    -e "s|@GITHUB@|$$GH_URL|g" "$$TDIR/example/example.adb.tpl" > "src/example/$${N}_example.adb"; \
		printf "      • src/example/%s_example.ads — starter spec with SPARK & Pre/Post $(C_GREEN)[OK]$(C_RESET)\n" "$$N"; \
		printf "      • src/example/%s_example.adb — starter module implementation $(C_GREEN)[OK]$(C_RESET)\n" "$$N"; \
	fi; \
	printf "\n$(C_BLUE)[6/6] $(MSG_INIT_TESTS)$(C_RESET)\n"; \
	if [ -d "$$TDIR/tests" ]; then \
		for ts in "$$TDIR/tests"/*.tpl; do \
			[ -f "$$ts" ] || continue; \
			td="tests/$$(basename "$$ts" .tpl)"; \
			sed -e "s|@PROJECT@|$$GPR_ID|g" -e "s|@PROJECT_LOWER@|$$N|g" \
			    -e "s|@DATE@|$$CURR_DATE|g" -e "s|@AUTHOR@|$$AUTH|g" -e "s|@EMAIL@|$$MAIL|g" \
			    -e "s|@GITHUB_USER@|$$GH_USR|g" -e "s|@GITHUB@|$$GH_URL|g" \
			    "$$ts" > "$$td"; \
			printf "      • %-25s $(C_GREEN)[OK]$(C_RESET)\n" "$$td"; \
		done; \
	fi; \
	printf "\n$(C_CYAN)======================================================================$(C_RESET)\n"; \
	printf "$(C_CYAN)  GENERATED PROJECT STRUCTURE '%s' (%s) [%s]$(C_RESET)\n" "$$N" "$$GPR_ID" "$$PTYPE"; \
	printf "$(C_CYAN)======================================================================$(C_RESET)\n"; \
	printf ".\n"; \
	printf "├── $(C_CYAN)Makefile$(C_RESET)                    $(C_GRAY)# Main automation entry point (make help, make wf)$(C_RESET)\n"; \
	printf "├── $(C_CYAN)alire.toml$(C_RESET)                  $(C_GRAY)# Alire manifest: dependencies (ada_toml, aunit, gnatprove, gnatcov) & OS$(C_RESET)\n"; \
	printf "├── $(C_CYAN)%-27s$(C_RESET) $(C_GRAY)# Main GPRbuild project [%s] (Ada 2022, 3 spaces, SPARK)$(C_RESET)\n" "$$N.gpr" "$$PTYPE"; \
	printf "├── VERSION                     $(C_GRAY)# Current project version (SemVer: 0.1.0)$(C_RESET)\n"; \
	printf "├── README.md                   $(C_GRAY)# Project documentation and quick start$(C_RESET)\n"; \
	printf "├── ROADMAP.md                  $(C_GRAY)# Milestones plan (m0..mN)$(C_RESET)\n"; \
	printf "├── CONTRIBUTING.md             $(C_GRAY)# Commit conventions, branching, and Ada style$(C_RESET)\n"; \
	printf "├── LICENSE / NOTICE            $(C_GRAY)# Apache License 2.0 and legal notice$(C_RESET)\n"; \
	printf "├── .cz.toml                    $(C_GRAY)# Commitizen automatic versioning config$(C_RESET)\n"; \
	printf "├── .editorconfig/.clang-format $(C_GRAY)# Editor formatting rules (3 spaces for .ads/.adb, UTF-8, LF)$(C_RESET)\n"; \
	printf "├── .gitignore / .gitmodules    $(C_GRAY)# Ignore rules for GNAT, Alire, IDE artifacts, and submodule template$(C_RESET)\n"; \
	printf "├── $(C_BLUE)amu/$(C_RESET)                        $(C_GRAY)# Installed AMU engine (tools/, hooks/, scripts/, misc/, SHA-256)$(C_RESET)\n"; \
	printf "├── $(C_BLUE)data/$(C_RESET)\n"; \
	printf "│   ├── $(C_BLUE)configs/$(C_RESET)\n"; \
	printf "│   │   ├── %-19s $(C_GRAY)# Base GNAT pragmas (loaded in all build modes)$(C_RESET)\n" "$$N.adc"; \
	printf "│   │   ├── debug.adc           $(C_GRAY)# Diagnostic pragmas for debug / validation modes$(C_RESET)\n"; \
	printf "│   │   ├── release.adc         $(C_GRAY)# Optimization pragmas for release mode$(C_RESET)\n"; \
	printf "│   │   └── spark.adc           $(C_GRAY)# SPARK formal verification pragmas (gnatprove)$(C_RESET)\n"; \
	printf "│   ├── toml/ json/ dbase/      $(C_GRAY)# TOML configs, JSON data, and SQL / SQLite databases$(C_RESET)\n"; \
	printf "│   ├── i18n/ text/md/          $(C_GRAY)# Translation dictionaries and application Markdown texts$(C_RESET)\n"; \
	printf "│   └── assets/                 $(C_GRAY)# Static assets (images/, audio/, fonts/)$(C_RESET)\n"; \
	printf "├── $(C_BLUE)doc/$(C_RESET)                        $(C_GRAY)# Technical documentation (indexed by IDE/ALS)$(C_RESET)\n"; \
	printf "├── $(C_BLUE)dump-txt/reports/$(C_RESET)           $(C_GRAY)# Test reports (aunit.txt), SPARK proofs, coverage, and metrics$(C_RESET)\n"; \
	printf "├── $(C_BLUE)src/$(C_RESET)\n"; \
	if [ "$$PTYPE" != "library" ]; then \
		printf "│   ├── $(C_GREEN)main.adb$(C_RESET)                $(C_GRAY)# Application entry point (calls %s_Example.Run)$(C_RESET)\n" "$$GPR_ID"; \
	fi; \
	printf "│   ├── $(C_BLUE)app/$(C_RESET)                    $(C_GRAY)# Application orchestration, main loop, and module composition$(C_RESET)\n"; \
	printf "│   ├── $(C_BLUE)configs/$(C_RESET)                $(C_GRAY)# Configuration loading and validation (TOML with code fallback)$(C_RESET)\n"; \
	printf "│   ├── $(C_BLUE)core/$(C_RESET)                   $(C_GRAY)# Pure domain logic (SPARK_Mode On, Pre/Post, zero I/O)$(C_RESET)\n"; \
	printf "│   ├── $(C_BLUE)dbase/$(C_RESET)                  $(C_GRAY)# Data access layer and repositories$(C_RESET)\n"; \
	printf "│   ├── $(C_BLUE)driver/$(C_RESET)                 $(C_GRAY)# System drivers and external integrations (OS / terminal)$(C_RESET)\n"; \
	printf "│   ├── $(C_BLUE)example/$(C_RESET)\n"; \
	printf "│   │   ├── $(C_GREEN)%-19s$(C_RESET) $(C_GRAY)# Sample Ada 2022 package specification with SPARK$(C_RESET)\n" "$${N}_example.ads"; \
	printf "│   │   └── $(C_GREEN)%-19s$(C_RESET) $(C_GRAY)# Sample implementation of Run and Add_Positive$(C_RESET)\n" "$${N}_example.adb"; \
	printf "│   └── $(C_BLUE)i18n/$(C_RESET)                   $(C_GRAY)# Internationalization and UI text layer$(C_RESET)\n"; \
	printf "└── $(C_BLUE)tests/$(C_RESET)\n"; \
	printf "    ├── $(C_GREEN)tests.gpr$(C_RESET)               $(C_GRAY)# Standalone GNAT project for AUnit unit tests$(C_RESET)\n"; \
	printf "    ├── $(C_GREEN)test_runner.adb$(C_RESET)         $(C_GRAY)# Test suite runner returning exit status$(C_RESET)\n"; \
	printf "    ├── $(C_GREEN)test_sample.ads$(C_RESET)         $(C_GRAY)# Sample Test_Sample case specification$(C_RESET)\n"; \
	printf "    └── $(C_GREEN)test_sample.adb$(C_RESET)         $(C_GRAY)# Starter sanity-check test implementation$(C_RESET)\n\n"; \
	printf "$(C_GREEN)$(MSG_INIT_DONE)$(C_RESET)\n"

## git-init: Initializes Git repository (main), creates initial commit and asks about GitHub
git-init:
	$(call print_banner,make git-init)
	@printf "\n$(C_GRAY)----------------------------------------------------------------------$(C_RESET)\n"
	@printf "$(C_CYAN)  GIT REPOSITORY INITIALIZATION$(C_RESET)\n"
	@printf "$(C_GRAY)----------------------------------------------------------------------$(C_RESET)\n"
	@if [ -d .git ]; then \
		printf "$(C_BLUE)[1/3]$(C_RESET) Git repository already exists $(C_YELLOW)[exists]$(C_RESET)\n"; \
	else \
		git init -b main >/dev/null || exit 1; \
		printf "$(C_BLUE)[1/3]$(C_RESET) Creating Git repository (default branch: main) $(C_GREEN)[OK]$(C_RESET)\n"; \
	fi
	@mkdir -p .git/hooks
	@printf "$(C_BLUE)[2/3]$(C_RESET) Installing quality hooks in .git/hooks/:\n"
	@HDIR="$(AMU_HOOKS_DIR)"; [ -d "$$HDIR" ] || HDIR="$(CURDIR)/en/amu/hooks"; \
	if [ -f "$$HDIR/commit-msg.githook" ]; then \
		cp "$$HDIR/commit-msg.githook" .git/hooks/commit-msg && chmod +x .git/hooks/commit-msg; \
		printf "      • commit-msg — enforces Conventional Commits (add:, fix:, docs:...) $(C_GREEN)[OK]$(C_RESET)\n"; \
	fi; \
	if [ -f "$$HDIR/pre-push.githook" ]; then \
		cp "$$HDIR/pre-push.githook" .git/hooks/pre-push && chmod +x .git/hooks/pre-push; \
		printf "      • pre-push   — quality gate (make check && make test-all) before push to main $(C_GREEN)[OK]$(C_RESET)\n"; \
	fi; \
	if ! git rev-parse --verify HEAD >/dev/null 2>&1; then \
		PNAME="$(PROJECT_NAME)"; [ -n "$$PNAME" ] || PNAME="$$(basename "$$PWD")"; \
		if git add -A && git commit -m "add: Initialize project $$PNAME from AMU skeleton" >/dev/null 2>&1; then \
			printf "$(C_BLUE)[3/3]$(C_RESET) Creating initial commit (\"add: Initialize project %s...\") $(C_GREEN)[OK]$(C_RESET)\n" "$$PNAME"; \
		else \
			printf "$(C_BLUE)[3/3]$(C_RESET) Initial commit skipped (check git config user.name / user.email) $(C_YELLOW)[skipped]$(C_RESET)\n"; \
		fi; \
	else \
		printf "$(C_BLUE)[3/3]$(C_RESET) Repository already has commit history $(C_YELLOW)[exists]$(C_RESET)\n"; \
	fi; \
	printf "$(C_GREEN)$(MSG_GIT_INIT_OK)$(C_RESET)\n"; \
	if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then \
		printf "\n$(C_CYAN)Do you want to create a remote GitHub repository (gh repo create via SSH)? [y/N]: $(C_RESET)"; \
		read -r make_gh || make_gh=""; \
		case "$$make_gh" in \
			t|T|tak|Tak|y|Y|yes) $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 gh-repo ;; \
			*) printf "      • Skipped GitHub repository creation (run later: make gh-repo) $(C_YELLOW)[skipped]$(C_RESET)\n" ;; \
		esac; \
	fi

## gh-repo: Creates GitHub repository via gh (SSH) and pushes code
gh-repo:
	$(call print_banner,make gh-repo)
	@if ! command -v gh >/dev/null 2>&1; then \
		printf "$(C_RED)Error: GitHub CLI (gh) not found. Install: brew install gh$(C_RESET)\n"; exit 1; \
	fi
	@if [ ! -d .git ]; then $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 git-init; fi
	@R="$(REPO_NAME)"; if [ -z "$$R" ]; then R="$(PROJECT_NAME)"; fi; \
	if [ -z "$$R" ]; then R="$$(basename "$$PWD")"; fi; \
	U="$$(gh api user -q .login 2>/dev/null || echo "$(GITHUB_USER)")"; \
	if gh repo view "$$U/$$R" >/dev/null 2>&1; then \
		printf "-> Repository %s/%s already exists on GitHub.\n" "$$U" "$$R"; \
	else \
		printf "-> Creating repository %s/%s on GitHub...\n" "$$U" "$$R"; \
		gh repo create "$$R" --$(REPO_VISIBILITY) || exit 1; \
	fi; \
	git remote remove origin 2>/dev/null || true; \
	git remote add origin "git@github.com:$$U/$$R.git"; \
	git push -u origin main || printf "$(C_YELLOW)Hint: Create a commit in the project before pushing.$(C_RESET)\n"

## git-reset: Removes .git and resets version to 0.1.0 (requires CONFIRM=1)
git-reset:
	$(call print_banner,make git-reset)
	@if [ "$(CONFIRM)" != "1" ]; then \
		printf "$(C_RED)Safety error: Confirm operation with: make git-reset CONFIRM=1$(C_RESET)\n"; exit 1; \
	fi
	@$(RM) .git
	@printf "0.1.0\n" > VERSION
	@printf "$(C_GREEN)==> .git removed and VERSION reset to 0.1.0.$(C_RESET)\n"

## new-module: Creates a new Ada module in src/DIR/NAME.ad[sb] (NAME=name DIR=core)
new-module:
	$(call print_banner,make new-module)
	@N="$(NAME)"; D="$(DIR)"; \
	if [ -z "$$N" ]; then \
		printf "Usage: make new-module NAME=name [DIR=core|app|driver|...]\n"; exit 1; \
	fi; \
	$(call check_gpr); \
	P_UPPER="$(PROJECT_NAME)"; P_LOWER="$$(printf '%s' "$$P_UPPER" | tr 'A-Z' 'a-z')"; \
	N_LOWER="$$(printf '%s' "$$N" | tr 'A-Z' 'a-z' | sed 's/[^a-z0-9_]/_/g')"; \
	N_PASCAL="$$(printf '%s' "$$N_LOWER" | awk '{print toupper(substr($$0,1,1)) substr($$0,2)}')"; \
	D_LOWER="$$(printf '%s' "$$D" | tr 'A-Z' 'a-z')"; \
	D_PASCAL="$$(printf '%s' "$$D_LOWER" | awk '{print toupper(substr($$0,1,1)) substr($$0,2)}')"; \
	TARGET_DIR="src/$$D_LOWER"; mkdir -p "$$TARGET_DIR"; \
	FILE_BASE="$$TARGET_DIR/$$P_LOWER-$$D_LOWER-$$N_LOWER"; \
	PKG_NAME="$$P_UPPER.$$D_PASCAL.$$N_PASCAL"; \
	if [ -f "$$FILE_BASE.ads" ]; then \
		printf "$(C_YELLOW)File already exists: %s.ads$(C_RESET)\n" "$$FILE_BASE"; exit 1; \
	fi; \
	( printf -- "--  ============================================================================\n"; \
	  printf -- "--  PACKAGE:          %s\n" "$$PKG_NAME"; \
	  printf -- "--  ----------------------------------------------------------------------------\n"; \
	  printf -- "package %s is\n   pragma SPARK_Mode (On);\n\nend %s;\n" "$$PKG_NAME" "$$PKG_NAME"; ) > "$$FILE_BASE.ads"; \
	( printf -- "package body %s is\n\nend %s;\n" "$$PKG_NAME" "$$PKG_NAME"; ) > "$$FILE_BASE.adb"; \
	printf "$(C_GREEN)==> Module created: %s (%s.ad[sb])$(C_RESET)\n" "$$PKG_NAME" "$$FILE_BASE"; \
	printf "$(C_YELLOW)Next step: make header-ada FILE=%s.ads$(C_RESET)\n" "$$FILE_BASE"

## header-ada: Launches Ada file header generator (FILE=path)
header-ada:
	@SDIR="$(AMU_SCRIPTS_DIR)"; [ -d "$$SDIR" ] || SDIR="$(CURDIR)/en/amu/scripts"; \
	bash "$$SDIR/header-ada.sh" "$(CURDIR)" "$(FILE)"

## init-all: Full initialization process for a new project (setup -> git)
init-all:
	$(call print_banner,make init-all)
	@$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 setup-project
	@$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 git-init

.PHONY: setup-project git-init gh-repo git-reset new-module header-ada init-all
