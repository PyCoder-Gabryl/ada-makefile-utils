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

## setup-project: Initializes a new Ada project structure (Program or Library)
setup-project:
	$(call print_banner,make setup-project)
	@DIR_NAME="$$(basename "$$PWD")"; \
	CRATE_SUGG="$$(printf '%s' "$$DIR_NAME" | tr 'A-Z' 'a-z' | sed 's/[^a-z0-9_]/_/g; s/^_*//; s/_*$$//')"; \
	[ -n "$$CRATE_SUGG" ] || CRATE_SUGG="ada_app"; \
	N="$(NAME)"; \
	[ -n "$$N" ] || N="$$CRATE_SUGG"; \
	N="$$(printf '%s' "$$N" | tr 'A-Z' 'a-z' | sed 's/[^a-z0-9_]/_/g; s/^_*//; s/_*$$//')"; \
	PASCAL_SUGG="$$(printf '%s' "$$N" | awk -F_ '{for(i=1;i<=NF;i++) $$i=toupper(substr($$i,1,1)) substr($$i,2)}1' OFS=_)"; \
	GPR_ID="$(GPR_NAME)"; \
	if [ -z "$$GPR_ID" ]; then \
		printf "$(C_CYAN)  Project name [%s]: $(C_RESET)" "$$PASCAL_SUGG"; \
		read -r INPUT_GPR || INPUT_GPR=""; \
		GPR_ID="$${INPUT_GPR:-$$PASCAL_SUGG}"; \
	fi; \
	printf "\n$(C_CYAN)======================================================================$(C_RESET)\n"; \
	printf "$(C_CYAN)  NEW ADA / ALIRE PROJECT CONFIGURATION$(C_RESET)\n"; \
	printf "$(C_CYAN)======================================================================$(C_RESET)\n"; \
	printf "  $(C_GRAY)Project directory        :$(C_RESET) %s\n" "$$PWD"; \
	if [ "$(TYPE)" = "library" ]; then ID_LBL="Alire library identifier "; else ID_LBL="Alire project identifier "; fi; \
	printf "  $(C_GRAY)%s :$(C_RESET) $(C_GREEN)%s$(C_RESET)\n" "$$ID_LBL" "$$N"; \
	printf "  $(C_GRAY)Root Ada package name    :$(C_RESET) $(C_GREEN)%s$(C_RESET)\n" "$$GPR_ID"; \
	printf "$(C_GRAY)----------------------------------------------------------------------$(C_RESET)\n"; \
	PTYPE="$(TYPE)"; \
	if [ -z "$$PTYPE" ]; then \
		printf "$(C_CYAN)  Ada project type:$(C_RESET)\n"; \
		printf "    \033[32m[1]\033[0m Program (CLI / TUI / GUI executable application)  "; \
		printf "$(C_GRAY)[default]$(C_RESET)\n"; \
		printf "    \033[32m[2]\033[0m Library (multi-module package) with example/ subproject\n"; \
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
	USER_CFG="$$HOME/.amu/user-config.toml"; \
	DEF_AUTH="$(AUTHOR)"; DEF_MAIL="$(EMAIL)"; DEF_GH="$(GITHUB_USER)"; LIC_VAL="$(LICENSE)"; \
	if [ -f "$$USER_CFG" ]; then \
		C_A="$$(grep '^author =' "$$USER_CFG" | cut -d'"' -f2)"; [ -n "$$C_A" ] && DEF_AUTH="$$C_A"; \
		C_M="$$(grep '^email =' "$$USER_CFG" | cut -d'"' -f2)"; [ -n "$$C_M" ] && DEF_MAIL="$$C_M"; \
		C_G="$$(grep '^github_user =' "$$USER_CFG" | cut -d'"' -f2)"; [ -n "$$C_G" ] && DEF_GH="$$C_G"; C_L="$$(grep '^license =' "$$USER_CFG" | cut -d'"' -f2)"; [ -n "$$C_L" ] && LIC_VAL="$$C_L"; \
	fi; \
	AUTH="$$DEF_AUTH"; \
	printf "$(C_CYAN)  1. Project author [%s]: $(C_RESET)" "$$AUTH"; \
	read -r INPUT_AUTH || INPUT_AUTH=""; \
	if [ -n "$$INPUT_AUTH" ]; then AUTH="$$INPUT_AUTH"; fi; \
	MAIL="$$DEF_MAIL"; \
	printf "$(C_CYAN)  2. E-mail address [%s]: $(C_RESET)" "$$MAIL"; \
	read -r INPUT_MAIL || INPUT_MAIL=""; \
	if [ -n "$$INPUT_MAIL" ]; then MAIL="$$INPUT_MAIL"; fi; \
	GH_USR="$$DEF_GH"; \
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
	TDIR="$(CURDIR)/amu-engine/$$LANG_VAL/ada-init"; \
	[ -d "$$TDIR" ] || TDIR="$(CURDIR)/amu-engine/en/ada-init"; \
	[ -d "$$TDIR" ] || TDIR="$(HOME)/.amu/amu-engine/$$LANG_VAL/ada-init"; \
	[ -d "$$TDIR" ] || TDIR="$(HOME)/.amu/amu-engine/en/ada-init"; \
	IDIR="$(CURDIR)/amu/ide/universal"; \
	[ -d "$$IDIR" ] || IDIR="$(CURDIR)/amu-engine/$$LANG_VAL/ide/universal"; \
	[ -d "$$IDIR" ] || IDIR="$(HOME)/.amu/amu-engine/$$LANG_VAL/ide/universal"; \
	[ -d "$$IDIR" ] || IDIR="$(HOME)/.amu/amu-engine/en/ide/universal"; \
	MAC_TGT="26.0"; \
	if [ "$$(uname -s)" = "Darwin" ] && command -v sw_vers >/dev/null 2>&1; then \
		MAC_MAJ="$$(sw_vers -productVersion 2>/dev/null | cut -d. -f1)"; \
		[ -n "$$MAC_MAJ" ] && MAC_TGT="$$MAC_MAJ.0"; \
	fi; \
	printf "$(C_BLUE)[1/6] $(MSG_INIT_ALR)$(C_RESET)\n"; \
	if [ ! -f alire.toml ] && command -v alr >/dev/null 2>&1; then \
		alr -n init --in-place --no-skel "$$N" >/dev/null 2>&1 || true; \
		printf "      • Created Alire configuration for '%s' $(C_GREEN)[OK]$(C_RESET)\n\n" "$$N"; \
	elif [ -f alire.toml ]; then \
		printf "      • alire.toml already exists — skipping alr init "; \
		printf "$(C_YELLOW)[exists]$(C_RESET)\n\n"; \
	else \
		printf "      • 'alr' not found — skipping $(C_YELLOW)[skipped]$(C_RESET)\n\n"; \
	fi; \
	printf "$(C_BLUE)[2/6] $(MSG_INIT_DIRS)$(C_RESET)\n"; \
	for d in $(SRC_SUBDIRS); do mkdir -p "src/$$d"; touch "src/$$d/.gitkeep"; done; \
	mkdir -p tests doc "data/configs" data/toml data/json data/dbase data/i18n data/text/md \
		data/assets/images data/assets/audio data/assets/fonts \
		dump-txt/snapshots dump-txt/reports dump-txt/tests dump-txt/backup dump-txt/build; \
	rm -f "src/$$N.adb"; \
	printf "      ├── src/\n"; \
	_subs="$(SRC_SUBDIRS)"; _last="$${_subs##* }"; \
	for d in $$_subs; do if [ "$$d" = "$$_last" ]; then printf "      │   └── %s/\n" "$$d"; else printf "      │   ├── %s/\n" "$$d"; fi; done; \
	printf "      ├── data/\n      │   ├── configs/\n      │   ├── toml/\n      │   ├── json/\n      │   ├── dbase/\n      │   ├── i18n/\n      │   ├── text/md/\n      │   └── assets/\n"; \
	printf "      ├── tests/\n"; \
	if [ "$$PTYPE" = "library" ]; then printf "      ├── example/\n"; fi; \
	printf "      ├── doc/\n      └── dump-txt/  $(C_GREEN)[OK]$(C_RESET)\n\n"; \
	printf "$(C_BLUE)[3/6] $(MSG_INIT_TPL)$(C_RESET)\n"; \
	for pair in ".editorconfig.tpl .editorconfig" ".clang-format.tpl .clang-format" \
	            ".cz.toml.tpl .cz.toml" ".gitignore.tpl .gitignore" \
	            ".gitmodules.tpl .gitmodules" "README.md.tpl README.md" \
	            "ROADMAP.md.tpl ROADMAP.md" "VERSION.tpl VERSION" \
	            "CONTRIBUTING.md.tpl CONTRIBUTING.md" "LICENSE.tpl LICENSE" \
	            "NOTICE.tpl NOTICE"; do \
		fname="$$(printf '%s' "$$pair" | cut -d' ' -f1)"; \
		s="$$TDIR/$$fname"; [ -f "$$s" ] || s="$$IDIR/$$fname"; \
		d="$$(printf '%s' "$$pair" | cut -d' ' -f2)"; \
		if [ -f "$$d" ]; then \
			printf "      • %-16s $(C_YELLOW)[exists]$(C_RESET)\n" "$$d"; \
		elif [ -f "$$s" ]; then \
			sed -e "s|@PROJECT@|$$GPR_ID|g" -e "s|@PROJECT_LOWER@|$$N|g" \
			    -e "s|@YEAR@|$$CURR_YEAR|g" -e "s|@DATE@|$$CURR_DATE|g" \
			    -e "s|@AUTHOR@|$$AUTH|g" -e "s|@EMAIL@|$$MAIL|g" -e "s|@LICENSE@|$$LIC_VAL|g" \
			    -e "s|@GITHUB_USER@|$$GH_USR|g" -e "s|@GITHUB@|$$GH_URL|g" \
			    "$$s" > "$$d"; \
			printf "      • %-16s $(C_GREEN)[OK]$(C_RESET)\n" "$$d"; \
		fi; \
	done; \
	if [ -f "$$TDIR/alire.toml.tpl" ]; then \
		if [ "$$PTYPE" = "library" ]; then \
			sed -e "s|@PROJECT@|$$GPR_ID|g" -e "s|@PROJECT_LOWER@|$$N|g" \
			    -e "s|@YEAR@|$$CURR_YEAR|g" -e "s|@DATE@|$$CURR_DATE|g" \
			    -e "s|@AUTHOR@|$$AUTH|g" -e "s|@EMAIL@|$$MAIL|g" -e "s|@LICENSE@|$$LIC_VAL|g" \
			    -e "s|@GITHUB_USER@|$$GH_USR|g" -e "s|@GITHUB@|$$GH_URL|g" -e "s|@MACOS_TARGET@|$$MAC_TGT|g" \
			    "$$TDIR/alire.toml.tpl" | grep -v '^executables = ' > alire.toml; \
			printf "      • %-16s — Alire manifest (library mode, no executables) $(C_GREEN)[OK]$(C_RESET)\n" "alire.toml"; \
		else \
			sed -e "s|@PROJECT@|$$GPR_ID|g" -e "s|@PROJECT_LOWER@|$$N|g" \
			    -e "s|@YEAR@|$$CURR_YEAR|g" -e "s|@DATE@|$$CURR_DATE|g" \
			    -e "s|@AUTHOR@|$$AUTH|g" -e "s|@EMAIL@|$$MAIL|g" -e "s|@LICENSE@|$$LIC_VAL|g" \
			    -e "s|@GITHUB_USER@|$$GH_USR|g" -e "s|@GITHUB@|$$GH_URL|g" -e "s|@MACOS_TARGET@|$$MAC_TGT|g" \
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
		    -e "s|@AUTHOR@|$$AUTH|g" -e "s|@EMAIL@|$$MAIL|g" -e "s|@LICENSE@|$$LIC_VAL|g" \
		    -e "s|@GITHUB_USER@|$$GH_USR|g" -e "s|@GITHUB@|$$GH_URL|g" \
		    "$$GPR_TPL" > "$$N.gpr"; \
		printf "      • %-16s — GNAT project [%s] (Ada 2022 + SPARK) $(C_GREEN)[OK]$(C_RESET)\n" "$$N.gpr" "$$PTYPE"; \
	fi; \
	printf "\n$(C_BLUE)[4/6] $(MSG_INIT_ADC)$(C_RESET)\n"; \
	for adc_pair in "project.adc.tpl $$N.adc" "debug.adc.tpl debug.adc" \
	                "release.adc.tpl release.adc" "spark.adc.tpl spark.adc"; do \
		as="$$TDIR/$$(printf '%s' "$$adc_pair" | cut -d' ' -f1)"; \
		ad="data/configs/$$(printf '%s' "$$adc_pair" | cut -d' ' -f2)"; \
		sed -e "s|@PROJECT@|$$GPR_ID|g" -e "s|@PROJECT_LOWER@|$$N|g" \
		    -e "s|@DATE@|$$CURR_DATE|g" -e "s|@AUTHOR@|$$AUTH|g" \
		    -e "s|@EMAIL@|$$MAIL|g" -e "s|@LICENSE@|$$LIC_VAL|g" -e "s|@GITHUB@|$$GH_URL|g" "$$as" > "$$ad"; \
	done; \
	printf "      • data/configs/%-20s — base: assertions Check, no obsolescent, Overflow Minimized $(C_GREEN)[OK]$(C_RESET)\n" "$$N.adc"; \
	printf "      • data/configs/debug.adc            — debug/validation: Initialize_Scalars, "; \
	printf "Debug_Policy Check $(C_GREEN)[OK]$(C_RESET)\n"; \
	printf "      • data/configs/release.adc          — release: Debug_Policy Ignore "; \
	printf "$(C_GREEN)[OK]$(C_RESET)\n"; \
	printf "      • data/configs/spark.adc            — SPARK proof: Unevaluated_Use_Of_Old (Allow) "; \
	printf "$(C_GREEN)[OK]$(C_RESET)\n\n"; \
	MAIN_FILE_NAME="main.adb"; \
	MAIN_PROC_NAME="Main"; \
	if [ "$$PTYPE" != "library" ]; then \
		printf "\n$(C_CYAN)  Select application entry point file in src/:$(C_RESET)\n"; \
		printf "    \033[32m[1]\033[0m main.adb               $(C_GRAY)[standard, procedure "; \
		printf "Main]$(C_RESET)\n"; \
		printf "    \033[32m[2]\033[0m %s.adb          $(C_GRAY)[matching crate name]$(C_RESET)\n" "$$N"; \
		printf "    \033[32m[3]\033[0m Custom filename\n"; \
		printf "$(C_CYAN)  Choice [1]: $(C_RESET)"; \
		read -r ENTRY_CHOICE || ENTRY_CHOICE=""; \
		case "$$ENTRY_CHOICE" in \
			2) MAIN_FILE_NAME="$$N.adb" ;; \
			3) printf "$(C_CYAN)  Enter filename (e.g. runner.adb): $(C_RESET)"; read -r CUSTOM_M; MAIN_FILE_NAME="$${CUSTOM_M:-main.adb}" ;; \
			*) MAIN_FILE_NAME="main.adb" ;; \
		esac; \
		MAIN_FILE_NAME="$$(basename "$$MAIN_FILE_NAME")"; \
		case "$$MAIN_FILE_NAME" in *.adb) : ;; *) MAIN_FILE_NAME="$$MAIN_FILE_NAME.adb" ;; esac; \
		MAIN_BASE="$$(basename "$$MAIN_FILE_NAME" .adb | tr '-' '_' | sed 's/[^a-zA-Z0-9_]/_/g; s/^_*//; s/_*$$//')"; \
		[ -n "$$MAIN_BASE" ] || MAIN_BASE="main"; \
		MAIN_PROC_NAME="$$(printf '%s' "$$MAIN_BASE" | awk -F_ '{for(i=1;i<=NF;i++) $$i=toupper(substr($$i,1,1)) substr($$i,2)}1' OFS=_)"; \
		if [ -f "$$N.gpr" ]; then \
			sed -i.bak -e "s/\"main.adb\"/\""$$MAIN_FILE_NAME"\"/g" "$$N.gpr" && rm -f "$$N.gpr.bak"; \
		fi; \
	fi; \
	printf "\n$(C_BLUE)[5/6] $(MSG_INIT_SRC)$(C_RESET)\n"; \
	if [ "$$PTYPE" = "library" ]; then \
		printf "      • src/main.adb                      — skipped in library mode "; \
		printf "$(C_YELLOW)[library]$(C_RESET)\n"; \
	elif [ -f "$$TDIR/main.adb.tpl" ]; then \
		sed -e "s|@PROJECT@|$$GPR_ID|g" -e "s|@PROJECT_LOWER@|$$N|g" \
		    -e "s|@MAIN_PROCEDURE@|$$MAIN_PROC_NAME|g" -e "s|@MAIN_FILE@|$$MAIN_FILE_NAME|g" \
		    -e "s|@DATE@|$$CURR_DATE|g" -e "s|@AUTHOR@|$$AUTH|g" -e "s|@EMAIL@|$$MAIL|g" -e "s|@LICENSE@|$$LIC_VAL|g" \
		    -e "s|@GITHUB@|$$GH_URL|g" "$$TDIR/main.adb.tpl" > "src/$$MAIN_FILE_NAME"; \
		printf "      • src/%-31s — application entry point (procedure %s) $(C_GREEN)[OK]$(C_RESET)\n" "$$MAIN_FILE_NAME" "$$MAIN_PROC_NAME"; \
	fi; \
	if [ -f "$$TDIR/example/example.ads.tpl" ]; then \
		sed -e "s|@PROJECT@|$$GPR_ID|g" -e "s|@PROJECT_LOWER@|$$N|g" \
		    -e "s|@DATE@|$$CURR_DATE|g" -e "s|@AUTHOR@|$$AUTH|g" -e "s|@EMAIL@|$$MAIL|g" -e "s|@LICENSE@|$$LIC_VAL|g" \
		    -e "s|@GITHUB@|$$GH_URL|g" "$$TDIR/example/example.ads.tpl" > "src/example/$${N}_example.ads"; \
		sed -e "s|@PROJECT@|$$GPR_ID|g" -e "s|@PROJECT_LOWER@|$$N|g" \
		    -e "s|@DATE@|$$CURR_DATE|g" -e "s|@AUTHOR@|$$AUTH|g" -e "s|@EMAIL@|$$MAIL|g" -e "s|@LICENSE@|$$LIC_VAL|g" \
		    -e "s|@GITHUB@|$$GH_URL|g" "$$TDIR/example/example.adb.tpl" > "src/example/$${N}_example.adb"; \
		printf "      • src/example/%-21s — starter spec with SPARK & Pre/Post $(C_GREEN)[OK]$(C_RESET)\n" "$${N}_example.ads"; \
		printf "      • src/example/%-21s — starter module implementation $(C_GREEN)[OK]$(C_RESET)\n" "$${N}_example.adb"; \
	fi; \
	printf "\n$(C_BLUE)[6/6] $(MSG_INIT_TESTS)$(C_RESET)\n"; \
	if [ -d "$$TDIR/tests" ]; then \
		for ts in "$$TDIR/tests"/*.tpl; do \
			[ -f "$$ts" ] || continue; \
			td="tests/$$(basename "$$ts" .tpl)"; \
			sed -e "s|@PROJECT@|$$GPR_ID|g" -e "s|@PROJECT_LOWER@|$$N|g" \
			    -e "s|@DATE@|$$CURR_DATE|g" -e "s|@AUTHOR@|$$AUTH|g" -e "s|@EMAIL@|$$MAIL|g" -e "s|@LICENSE@|$$LIC_VAL|g" \
			    -e "s|@GITHUB_USER@|$$GH_USR|g" -e "s|@GITHUB@|$$GH_URL|g" \
			    "$$ts" > "$$td"; \
			printf "      • %-25s $(C_GREEN)[OK]$(C_RESET)\n" "$$td"; \
		done; \
	fi; \
	if [ -f "$$IDIR/github/ci.yml.tpl" ] && [ ! -f ".github/workflows/ci.yml" ]; then \
		mkdir -p .github/workflows; \
		sed -e "s|@PROJECT@|$$GPR_ID|g" -e "s|@PROJECT_LOWER@|$$N|g" \
		    -e "s|@DATE@|$$CURR_DATE|g" -e "s|@AUTHOR@|$$AUTH|g" \
		    -e "s|@EMAIL@|$$MAIL|g" -e "s|@LICENSE@|$$LIC_VAL|g" -e "s|@GITHUB@|$$GH_URL|g" \
		    "$$IDIR/github/ci.yml.tpl" > .github/workflows/ci.yml; \
		printf "      • %-25s $(C_GREEN)[OK]$(C_RESET)\n" ".github/workflows/ci.yml"; \
	fi; \
	printf "\n$(C_CYAN)======================================================================$(C_RESET)\n"; \
	printf "$(C_CYAN)  GENERATED PROJECT STRUCTURE '%s' (%s) [%s]$(C_RESET)\n" "$$N" "$$GPR_ID" "$$PTYPE"; \
	printf "$(C_CYAN)======================================================================$(C_RESET)\n"; \
	printf ".\n"; \
	printf "├── $(C_CYAN)Makefile$(C_RESET)                    $(C_GRAY)# Main automation entry "; \
	printf "point (make help, make wf)$(C_RESET)\n"; \
	printf "├── $(C_CYAN)alire.toml$(C_RESET)                  $(C_GRAY)# Alire manifest: "; \
	printf "dependencies (ada_toml, aunit, gnatprove, gnatcov) & OS$(C_RESET)\n"; \
	printf "├── $(C_CYAN)%-27s$(C_RESET) $(C_GRAY)# Main GPRbuild project [%s] (Ada 2022, 3 spaces, SPARK)$(C_RESET)\n" "$$N.gpr" "$$PTYPE"; \
	printf "├── VERSION                     $(C_GRAY)# Current project version (SemVer: "; \
	printf "0.1.0)$(C_RESET)\n"; \
	printf "├── README.md                   $(C_GRAY)# Project documentation and quick "; \
	printf "start$(C_RESET)\n"; \
	printf "├── ROADMAP.md                  $(C_GRAY)# Milestones plan (m0..mN)$(C_RESET)\n"; \
	printf "├── CONTRIBUTING.md             $(C_GRAY)# Commit conventions, branching, and Ada "; \
	printf "style$(C_RESET)\n"; \
	printf "├── LICENSE / NOTICE            $(C_GRAY)# Apache License 2.0 and legal "; \
	printf "notice$(C_RESET)\n"; \
	printf "├── .cz.toml                    $(C_GRAY)# Commitizen automatic versioning "; \
	printf "config$(C_RESET)\n"; \
	printf "├── .editorconfig/.clang-format $(C_GRAY)# Editor formatting rules (3 spaces for "; \
	printf ".ads/.adb, UTF-8, LF)$(C_RESET)\n"; \
	printf "├── .github/workflows/ci.yml    $(C_GRAY)# Automated GitHub Actions CI/CD "; \
	printf "workflow$(C_RESET)\n"; \
	printf "├── .gitignore / .gitmodules    $(C_GRAY)# Ignore rules for GNAT, Alire, IDE "; \
	printf "artifacts, and submodule template$(C_RESET)\n"; \
	printf "├── $(C_BLUE)amu/$(C_RESET)                        $(C_GRAY)# Installed AMU engine "; \
	printf "(tools/, hooks/, scripts/, ide/, misc/, SHA-256)$(C_RESET)\n"; \
	printf "├── $(C_BLUE)data/$(C_RESET)\n"; \
	printf "│   ├── $(C_BLUE)configs/$(C_RESET)\n"; \
	printf "│   │   ├── %-19s $(C_GRAY)# Base GNAT pragmas (loaded in all build modes)$(C_RESET)\n" "$$N.adc"; \
	printf "│   │   ├── debug.adc           $(C_GRAY)# Diagnostic pragmas for debug / "; \
	printf "validation modes$(C_RESET)\n"; \
	printf "│   │   ├── release.adc         $(C_GRAY)# Optimization pragmas for release "; \
	printf "mode$(C_RESET)\n"; \
	printf "│   │   └── spark.adc           $(C_GRAY)# SPARK formal verification pragmas "; \
	printf "(gnatprove)$(C_RESET)\n"; \
	printf "│   ├── toml/                   $(C_GRAY)# TOML config files$(C_RESET)\n"; \
	printf "│   ├── json/                   $(C_GRAY)# JSON data$(C_RESET)\n"; \
	printf "│   ├── dbase/                  $(C_GRAY)# SQL / SQLite databases$(C_RESET)\n"; \
	printf "│   ├── i18n/                   $(C_GRAY)# Translation dictionaries$(C_RESET)\n"; \
	printf "│   ├── text/md/                $(C_GRAY)# Application Markdown texts$(C_RESET)\n"; \
	printf "│   └── assets/                 $(C_GRAY)# Static assets (images/, audio/, "; \
	printf "fonts/)$(C_RESET)\n"; \
	printf "├── $(C_BLUE)doc/$(C_RESET)                        $(C_GRAY)# Technical "; \
	printf "documentation (indexed by IDE/ALS)$(C_RESET)\n"; \
	printf "├── $(C_BLUE)dump-txt/reports/$(C_RESET)           $(C_GRAY)# Test reports "; \
	printf "(aunit.txt), SPARK proofs, coverage, and metrics$(C_RESET)\n"; \
	printf "├── $(C_BLUE)src/$(C_RESET)\n"; \
	if [ "$$PTYPE" != "library" ]; then \
		printf "│   ├── $(C_GREEN)%-23s$(C_RESET) $(C_GRAY)# Application entry point (calls %s_Example.Run)$(C_RESET)\n" "$$MAIN_FILE_NAME" "$$GPR_ID"; \
	fi; \
	printf "│   ├── $(C_BLUE)app/$(C_RESET)                    $(C_GRAY)# Application "; \
	printf "orchestration, main loop, and module composition$(C_RESET)\n"; \
	printf "│   ├── $(C_BLUE)configs/$(C_RESET)                $(C_GRAY)# Configuration loading "; \
	printf "and validation (TOML with code fallback)$(C_RESET)\n"; \
	printf "│   ├── $(C_BLUE)core/$(C_RESET)                   $(C_GRAY)# Pure domain logic "; \
	printf "(SPARK_Mode On, Pre/Post, zero I/O)$(C_RESET)\n"; \
	printf "│   ├── $(C_BLUE)dbase/$(C_RESET)                  $(C_GRAY)# Data access layer and "; \
	printf "repositories$(C_RESET)\n"; \
	printf "│   ├── $(C_BLUE)driver/$(C_RESET)                 $(C_GRAY)# System drivers and "; \
	printf "external integrations (OS / terminal)$(C_RESET)\n"; \
	printf "│   ├── $(C_BLUE)example/$(C_RESET)\n"; \
	printf "│   │   ├── $(C_GREEN)%-19s$(C_RESET) $(C_GRAY)# Sample Ada 2022 package specification with SPARK$(C_RESET)\n" "$${N}_example.ads"; \
	printf "│   │   └── $(C_GREEN)%-19s$(C_RESET) $(C_GRAY)# Sample implementation of Run and Add_Positive$(C_RESET)\n" "$${N}_example.adb"; \
	printf "│   └── $(C_BLUE)i18n/$(C_RESET)                   $(C_GRAY)# Internationalization "; \
	printf "and UI text layer$(C_RESET)\n"; \
	printf "└── $(C_BLUE)tests/$(C_RESET)\n"; \
	printf "    ├── $(C_GREEN)tests.gpr$(C_RESET)               $(C_GRAY)# Standalone GNAT "; \
	printf "project for AUnit unit tests$(C_RESET)\n"; \
	printf "    ├── $(C_GREEN)test_runner.adb$(C_RESET)         $(C_GRAY)# Test suite runner "; \
	printf "returning exit status$(C_RESET)\n"; \
	printf "    ├── $(C_GREEN)test_sample.ads$(C_RESET)         $(C_GRAY)# Sample Test_Sample "; \
	printf "case specification$(C_RESET)\n"; \
	printf "    └── $(C_GREEN)test_sample.adb$(C_RESET)         $(C_GRAY)# Starter sanity-check "; \
	printf "test implementation$(C_RESET)\n\n"; \
	printf "$(C_GREEN)$(MSG_INIT_DONE)$(C_RESET)\n"; \
	if [ "$$PTYPE" = "library" ]; then \
		$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 init-example; \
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
		printf "$(C_CYAN)Do you want to create a remote GitHub repository (gh repo create via "; \
		printf "SSH)? [y/N]: $(C_RESET)"; \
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
	@SDIR="$(AMU_SCRIPTS_DIR)"; [ -d "$$SDIR" ] || SDIR="$(CURDIR)/amu-engine/en/engine/scripts"; \
	if [ -f "$$SDIR/amu-gh-ssh.sh" ] && ! bash "$$SDIR/amu-gh-ssh.sh"; then \
		printf "$(C_GRAY)Wskazówka: po skonfigurowaniu SSH uruchom make gh-repo.$(C_RESET)\n"; exit 0; \
	fi; \
	if ! gh auth status >/dev/null 2>&1; then \
		printf "$(C_YELLOW)SSH działa, ale GitHub CLI (gh) nie jest zalogowane — uruchamiam: gh auth login -p ssh -h github.com -w$(C_RESET)\n"; \
		gh auth login -p ssh -h github.com -w || exit 0; \
	fi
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
	@if [ -z "$(NAME)" ]; then \
		printf "Usage: make new-module NAME=name [DIR=core|app|driver|...]\n"; exit 1; \
	fi
	$(call check_gpr)
	@N="$(NAME)"; D="$(DIR)"; \
	P_LOWER="$$(printf '%s' "$(PROJECT_NAME)" | tr 'A-Z' 'a-z')"; \
	P_PASCAL="$$(printf '%s' "$$P_LOWER" | awk -F_ '{for(i=1;i<=NF;i++) $$i=toupper(substr($$i,1,1)) substr($$i,2)}1' OFS=_)"; \
	N_LOWER="$$(printf '%s' "$$N" | tr 'A-Z' 'a-z' | sed 's/[^a-z0-9_]/_/g')"; \
	N_PASCAL="$$(printf '%s' "$$N_LOWER" | awk -F_ '{for(i=1;i<=NF;i++) $$i=toupper(substr($$i,1,1)) substr($$i,2)}1' OFS=_)"; \
	D_LOWER="$$(printf '%s' "$$D" | tr 'A-Z' 'a-z')"; \
	D_PASCAL="$$(printf '%s' "$$D_LOWER" | awk -F_ '{for(i=1;i<=NF;i++) $$i=toupper(substr($$i,1,1)) substr($$i,2)}1' OFS=_)"; \
	TARGET_DIR="src/$$D_LOWER"; mkdir -p "$$TARGET_DIR"; \
	if [ ! -f "src/$$P_LOWER.ads" ]; then \
		( printf -- "--  ============================================================================\n"; \
		  printf -- "--  PACKAGE:          %s (root namespace)\n" "$$P_PASCAL"; \
		  printf -- "--  ----------------------------------------------------------------------------\n"; \
		  printf -- "package %s is\n   pragma Pure;\nend %s;\n" "$$P_PASCAL" "$$P_PASCAL"; ) > "src/$$P_LOWER.ads"; \
		printf "$(C_GREEN)==> Created root package: %s (src/%s.ads)$(C_RESET)\n" "$$P_PASCAL" "$$P_LOWER"; \
	fi; \
	if [ -n "$$D_LOWER" ] && [ ! -f "$$TARGET_DIR/$$P_LOWER-$$D_LOWER.ads" ]; then \
		( printf -- "--  ============================================================================\n"; \
		  printf -- "--  PACKAGE:          %s.%s (subsystem %s)\n" "$$P_PASCAL" "$$D_PASCAL" "$$D_LOWER"; \
		  printf -- "--  ----------------------------------------------------------------------------\n"; \
		  printf -- "package %s.%s is\n   pragma Pure;\nend %s.%s;\n" "$$P_PASCAL" "$$D_PASCAL" "$$P_PASCAL" "$$D_PASCAL"; ) > "$$TARGET_DIR/$$P_LOWER-$$D_LOWER.ads"; \
		printf "$(C_GREEN)==> Created parent package: %s.%s (%s/%s-%s.ads)$(C_RESET)\n" "$$P_PASCAL" "$$D_PASCAL" "$$TARGET_DIR" "$$P_LOWER" "$$D_LOWER"; \
	fi; \
	if [ -n "$$D_LOWER" ]; then \
		FILE_BASE="$$TARGET_DIR/$$P_LOWER-$$D_LOWER-$$N_LOWER"; \
		PKG_NAME="$$P_PASCAL.$$D_PASCAL.$$N_PASCAL"; \
	else \
		FILE_BASE="src/$$P_LOWER-$$N_LOWER"; \
		PKG_NAME="$$P_PASCAL.$$N_PASCAL"; \
	fi; \
	if [ -f "$$FILE_BASE.ads" ]; then \
		printf "$(C_YELLOW)File already exists: %s.ads$(C_RESET)\n" "$$FILE_BASE"; exit 1; \
	fi; \
	( printf -- "--  ============================================================================\n"; \
	  printf -- "--  PACKAGE:          %s\n" "$$PKG_NAME"; \
	  printf -- "--  ----------------------------------------------------------------------------\n"; \
	  printf -- "package %s is\n   pragma SPARK_Mode (On);\n   pragma Elaborate_Body;\n\nend %s;\n" "$$PKG_NAME" "$$PKG_NAME"; ) > "$$FILE_BASE.ads"; \
	( printf -- "package body %s is\n\nend %s;\n" "$$PKG_NAME" "$$PKG_NAME"; ) > "$$FILE_BASE.adb"; \
	printf "$(C_GREEN)==> Module created: %s (%s.ad[sb])$(C_RESET)\n" "$$PKG_NAME" "$$FILE_BASE"; \
	printf "\n$(C_YELLOW)Next step: make header-ada FILE=%s.ads$(C_RESET)\n" "$$FILE_BASE"

## new-test: Creates a new AUnit test case skeleton in tests/ (NAME=name)
new-test:
	$(call print_banner,make new-test)
	@if [ -z "$(NAME)" ]; then \
		printf "Usage: make new-test NAME=name (e.g. make new-test NAME=parser)\n"; exit 1; \
	fi
	$(call check_gpr)
	@N="$(NAME)"; \
	N_LOWER="$$(printf '%s' "$$N" | tr 'A-Z' 'a-z' | sed 's/[^a-z0-9_]/_/g; s/^test_//')"; \
	N_PASCAL="$$(printf '%s' "$$N_LOWER" | awk '{print toupper(substr($$0,1,1)) substr($$0,2)}')"; \
	PKG="Test_$$N_PASCAL"; \
	FILE_BASE="tests/test_$$N_LOWER"; \
	mkdir -p tests; \
	if [ -f "$$FILE_BASE.ads" ]; then \
		printf "$(C_YELLOW)Test file already exists: %s.ads$(C_RESET)\n" "$$FILE_BASE"; exit 1; \
	fi; \
	( printf "with AUnit;\nwith AUnit.Test_Cases;\n\npackage %s is\n\n" "$$PKG"; \
	  printf "   type Test_Case is new AUnit.Test_Cases.Test_Case with null record;\n\n"; \
	  printf "   overriding procedure Register_Tests (T : in out Test_Case);\n\n"; \
	  printf "   overriding function Name (T : Test_Case) return AUnit.Message_String;\n\n"; \
	  printf "end %s;\n" "$$PKG"; ) > "$$FILE_BASE.ads"; \
	( printf "with AUnit.Assertions;\n\npackage body %s is\n\n" "$$PKG"; \
	  printf "   procedure Test_Basic (T : in out AUnit.Test_Cases.Test_Case'Class) is\n"; \
	  printf "      pragma Unreferenced (T);\n   begin\n"; \
	  printf "      AUnit.Assertions.Assert (True, \"Basic test %s\");\n   end Test_Basic;\n\n" "$$PKG"; \
	  printf "   procedure Register_Tests (T : in out Test_Case) is\n   begin\n"; \
	  printf "      AUnit.Test_Cases.Registration.Register_Routine\n"; \
	  printf "        (T, Test_Basic'Access, \"%s: Basic test\");\n   end Register_Tests;\n\n" "$$PKG"; \
	  printf "   function Name (T : Test_Case) return AUnit.Message_String is\n"; \
	  printf "      pragma Unreferenced (T);\n   begin\n"; \
	  printf "      return AUnit.Format (\"%s\");\n   end Name;\n\n" "$$PKG"; \
	  printf "end %s;\n" "$$PKG"; ) > "$$FILE_BASE.adb"; \
	printf "$(C_GREEN)==> AUnit test case created: %s (%s.ad[sb])$(C_RESET)\n" "$$PKG" "$$FILE_BASE"; \
	printf "\n$(C_YELLOW)Next step: register 'with %s;' and 'Ret.Add_Test (new %s.Test_Case);' in tests/test_runner.adb$(C_RESET)\n" "$$PKG" "$$PKG"

## header-ada: Launches Ada file header generator (FILE=path)
header-ada:
	@SDIR="$(AMU_SCRIPTS_DIR)"; [ -d "$$SDIR" ] || SDIR="$(CURDIR)/amu-engine/en/engine/scripts"; \
	AUTHOR="$(AUTHOR)" EMAIL="$(EMAIL)" GITHUB_URL="$(GITHUB_URL)" LICENSE="$(LICENSE)" \
	bash "$$SDIR/header-ada.sh" "$(CURDIR)" "$(FILE)"


## ide-setup: Configures IDE profiles (JetBrains/VS Code/Zed/GNAT Studio) and plugins
ide-setup:
	$(call print_banner,make ide-setup)
	@SDIR="$(AMU_SCRIPTS_DIR)"; [ -d "$$SDIR" ] || SDIR="$(CURDIR)/amu-engine/en/engine/scripts"; \
	LANG_V="$$(grep '^LANG=' "$(AMU_DIR)/.amu-meta" 2>/dev/null | cut -d= -f2 || echo "en")"; \
	IDE_ARG="$(IDE)"; AUTO_F=""; [ "$(AUTO)" = "1" ] && AUTO_F="--non-interactive"; \
	if command -v python3 >/dev/null 2>&1 && [ -f "$$SDIR/amu-ide.py" ]; then \
		python3 -B "$$SDIR/amu-ide.py" --project-dir "$(CURDIR)" --lang "$$LANG_V" \
			--mode project-setup $${IDE_ARG:+--ide "$$IDE_ARG"} $$AUTO_F; \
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

.PHONY: setup-project git-init gh-repo git-reset new-module new-test header-ada ide-setup update-headers init-all
