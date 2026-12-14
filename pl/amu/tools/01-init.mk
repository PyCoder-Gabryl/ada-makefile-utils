#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Moduł inicjalizacji i strukturyzacji projektu Ada / Alire.
#  -----------------------------------------------------------------------------
#  PATH:             pl/amu/tools/01-init.mk
#  CREATED:          2026-12-14
#  =============================================================================

# MSG
MSG_INIT_START    := ==> Inicjalizacja nowego projektu Ada / Alire (setup-project)...
MSG_INIT_ALR      :=   [1/6] Inicjalizacja skrzynki Alire (alr init)...
MSG_INIT_DIRS     :=   [2/6] Tworzenie architektury katalogów (src/, data/, tests/, doc/)...
MSG_INIT_TPL      :=   [3/6] Wdrażanie szablonów konfiguracyjnych i dokumentacji...
MSG_INIT_ADC      :=   [4/6] Wdrażanie 4 plików pragm GNAT (data/configs/)...
MSG_INIT_SRC      :=   [5/6] Wdrażanie punktu wejścia src/main.adb i modułu example/...
MSG_INIT_DONE     := ==> Struktura projektu Ada została pomyślnie przygotowana.
MSG_GIT_INIT_OK   := ==> Repozytorium Git zainicjalizowane z gałęzią main i hookami.
# MSG END

## setup-project: Inicjalizuje strukturę nowego projektu Ady z szablonów
setup-project:
	$(call print_banner,make setup-project)
	@echo "$(C_BLUE)$(MSG_INIT_START)$(C_RESET)"
	@DIR_NAME="$$(basename "$$PWD")"; \
	CRATE_SUGG="$$(printf '%s' "$$DIR_NAME" | tr 'A-Z' 'a-z' | sed 's/[^a-z0-9_]/_/g; s/^_*//; s/_*$$//')"; \
	N="$(NAME)"; \
	if [ -z "$$N" ]; then \
		printf "  1. Nazwa skrzynki Alire / pliku binarnego [%s]: " "$$CRATE_SUGG"; \
		read -r N || N=""; \
		if [ -z "$$N" ]; then N="$$CRATE_SUGG"; fi; \
	fi; \
	N="$$(printf '%s' "$$N" | tr 'A-Z' 'a-z' | sed 's/[^a-z0-9_]/_/g; s/^_*//; s/_*$$//')"; \
	FIRST_C="$$(printf '%s' "$$N" | cut -c1 | tr 'a-z' 'A-Z')"; \
	REST_C="$$(printf '%s' "$$N" | cut -c2-)"; \
	DEFAULT_GPR="$${FIRST_C}$${REST_C}"; \
	GPR_ID="$(GPR_NAME)"; \
	if [ -z "$$GPR_ID" ]; then \
		printf "  2. Nazwa jednostki Ada / pliku GNAT [%s]: " "$$DEFAULT_GPR"; \
		read -r GPR_ID || GPR_ID=""; \
		if [ -z "$$GPR_ID" ]; then GPR_ID="$$DEFAULT_GPR"; fi; \
	fi; \
	AUTH="$(AUTHOR)"; \
	printf "  3. Autor projektu [%s]: " "$$AUTH"; \
	read -r INPUT_AUTH || INPUT_AUTH=""; \
	if [ -n "$$INPUT_AUTH" ]; then AUTH="$$INPUT_AUTH"; fi; \
	MAIL="$(EMAIL)"; \
	printf "  4. Adres e-mail [%s]: " "$$MAIL"; \
	read -r INPUT_MAIL || INPUT_MAIL=""; \
	if [ -n "$$INPUT_MAIL" ]; then MAIL="$$INPUT_MAIL"; fi; \
	GH_USR="$(GITHUB_USER)"; \
	printf "  5. Użytkownik GitHub [%s]: " "$$GH_USR"; \
	read -r INPUT_GH || INPUT_GH=""; \
	if [ -n "$$INPUT_GH" ]; then GH_USR="$$INPUT_GH"; fi; \
	DEFAULT_URL="https://github.com/$$GH_USR"; \
	printf "  6. Adres URL serwisu GitHub [%s]: " "$$DEFAULT_URL"; \
	read -r INPUT_URL || INPUT_URL=""; \
	if [ -n "$$INPUT_URL" ]; then GH_URL="$$INPUT_URL"; else GH_URL="$$DEFAULT_URL"; fi; \
	CURR_DATE="$$(date +%Y-%m-%d)"; \
	CURR_YEAR="$$(date +%Y)"; \
	LANG_VAL="$$(grep '^LANG=' "$(AMU_DIR)/.amu-meta" 2>/dev/null | cut -d= -f2 || echo "pl")"; \
	TDIR="$(CURDIR)/$$LANG_VAL/templates"; \
	[ -d "$$TDIR" ] || TDIR="$(CURDIR)/pl/templates"; \
	[ -d "$$TDIR" ] || TDIR="$(HOME)/.amu/$$LANG_VAL/templates"; \
	[ -d "$$TDIR" ] || TDIR="$(HOME)/.amu/pl/templates"; \
	echo "$(C_BLUE)$(MSG_INIT_ALR)$(C_RESET)"; \
	if [ ! -f alire.toml ] && command -v alr >/dev/null 2>&1; then \
		alr -n init --in-place --no-skel "$$N" >/dev/null 2>&1 || true; \
	fi; \
	echo "$(C_BLUE)$(MSG_INIT_DIRS)$(C_RESET)"; \
	for d in $(SRC_SUBDIRS); do mkdir -p "src/$$d"; touch "src/$$d/.gitkeep"; done; \
	mkdir -p tests doc "data/configs" data/toml data/json data/dbase data/i18n data/text/md \
		data/assets/images data/assets/audio data/assets/fonts dump-txt/reports; \
	rm -f "src/$$N.adb"; \
	echo "$(C_BLUE)$(MSG_INIT_TPL)$(C_RESET)"; \
	for pair in ".editorconfig.tpl .editorconfig" ".clang-format.tpl .clang-format" \
	            ".cz.toml.tpl .cz.toml" ".gitignore.tpl .gitignore" \
	            ".gitmodules.tpl .gitmodules" "README.md.tpl README.md" \
	            "ROADMAP.md.tpl ROADMAP.md" "VERSION.tpl VERSION" \
	            "CONTRIBUTING.md.tpl CONTRIBUTING.md" "LICENSE.tpl LICENSE" \
	            "NOTICE.tpl NOTICE"; do \
		s="$$TDIR/$$(printf '%s' "$$pair" | cut -d' ' -f1)"; \
		d="$$(printf '%s' "$$pair" | cut -d' ' -f2)"; \
		if [ -f "$$d" ]; then \
			echo "        [istnieje] $$d"; \
		elif [ -f "$$s" ]; then \
			sed -e "s|@PROJECT@|$$GPR_ID|g" -e "s|@PROJECT_LOWER@|$$N|g" \
			    -e "s|@YEAR@|$$CURR_YEAR|g" -e "s|@DATE@|$$CURR_DATE|g" \
			    -e "s|@AUTHOR@|$$AUTH|g" -e "s|@EMAIL@|$$MAIL|g" \
			    -e "s|@GITHUB_USER@|$$GH_USR|g" -e "s|@GITHUB@|$$GH_URL|g" \
			    "$$s" > "$$d"; \
			echo "        [OK] $$d"; \
		fi; \
	done; \
	if [ -f "$$TDIR/alire.toml.tpl" ]; then \
		sed -e "s|@PROJECT@|$$GPR_ID|g" -e "s|@PROJECT_LOWER@|$$N|g" \
		    -e "s|@YEAR@|$$CURR_YEAR|g" -e "s|@DATE@|$$CURR_DATE|g" \
		    -e "s|@AUTHOR@|$$AUTH|g" -e "s|@EMAIL@|$$MAIL|g" \
		    -e "s|@GITHUB_USER@|$$GH_USR|g" -e "s|@GITHUB@|$$GH_URL|g" \
		    "$$TDIR/alire.toml.tpl" > alire.toml; \
		echo "        [OK] alire.toml"; \
	fi; \
	if [ -f "$$TDIR/project.gpr.tpl" ]; then \
		sed -e "s|@PROJECT@|$$GPR_ID|g" -e "s|@PROJECT_LOWER@|$$N|g" \
		    -e "s|@YEAR@|$$CURR_YEAR|g" -e "s|@DATE@|$$CURR_DATE|g" \
		    -e "s|@AUTHOR@|$$AUTH|g" -e "s|@EMAIL@|$$MAIL|g" \
		    -e "s|@GITHUB_USER@|$$GH_USR|g" -e "s|@GITHUB@|$$GH_URL|g" \
		    "$$TDIR/project.gpr.tpl" > "$$N.gpr"; \
		echo "        [OK] $$N.gpr"; \
	fi; \
	echo "$(C_BLUE)$(MSG_INIT_ADC)$(C_RESET)"; \
	sed -e "s|@PROJECT@|$$GPR_ID|g" -e "s|@PROJECT_LOWER@|$$N|g" \
	    -e "s|@DATE@|$$CURR_DATE|g" "$$TDIR/project.adc.tpl" > "data/configs/$$N.adc"; \
	sed -e "s|@PROJECT@|$$GPR_ID|g" -e "s|@DATE@|$$CURR_DATE|g" "$$TDIR/debug.adc.tpl" > "data/configs/debug.adc"; \
	sed -e "s|@PROJECT@|$$GPR_ID|g" -e "s|@DATE@|$$CURR_DATE|g" "$$TDIR/release.adc.tpl" > "data/configs/release.adc"; \
	sed -e "s|@PROJECT@|$$GPR_ID|g" -e "s|@DATE@|$$CURR_DATE|g" "$$TDIR/spark.adc.tpl" > "data/configs/spark.adc"; \
	echo "        [OK] data/configs/{$$N,debug,release,spark}.adc"; \
	echo "$(C_BLUE)$(MSG_INIT_SRC)$(C_RESET)"; \
	if [ ! -f "src/main.adb" ] && [ -f "$$TDIR/main.adb.tpl" ]; then \
		sed -e "s|@PROJECT@|$$GPR_ID|g" -e "s|@PROJECT_LOWER@|$$N|g" \
		    -e "s|@DATE@|$$CURR_DATE|g" -e "s|@AUTHOR@|$$AUTH|g" -e "s|@EMAIL@|$$MAIL|g" \
		    -e "s|@GITHUB@|$$GH_URL|g" "$$TDIR/main.adb.tpl" > "src/main.adb"; \
		echo "        [OK] src/main.adb"; \
	fi; \
	if [ -f "$$TDIR/example/example.ads.tpl" ]; then \
		sed -e "s|@PROJECT@|$$GPR_ID|g" -e "s|@PROJECT_LOWER@|$$N|g" \
		    -e "s|@DATE@|$$CURR_DATE|g" -e "s|@AUTHOR@|$$AUTH|g" -e "s|@EMAIL@|$$MAIL|g" \
		    -e "s|@GITHUB@|$$GH_URL|g" "$$TDIR/example/example.ads.tpl" > "src/example/$$N-example.ads"; \
		sed -e "s|@PROJECT@|$$GPR_ID|g" -e "s|@PROJECT_LOWER@|$$N|g" \
		    -e "s|@DATE@|$$CURR_DATE|g" -e "s|@AUTHOR@|$$AUTH|g" -e "s|@EMAIL@|$$MAIL|g" \
		    -e "s|@GITHUB@|$$GH_URL|g" "$$TDIR/example/example.adb.tpl" > "src/example/$$N-example.adb"; \
		echo "        [OK] src/example/$$N-example.ad[sb]"; \
	fi; \
	if [ -d "$$TDIR/tests" ]; then \
		for ts in "$$TDIR/tests"/*.tpl; do \
			[ -f "$$ts" ] || continue; \
			td="tests/$$(basename "$$ts" .tpl)"; \
			sed -e "s|@PROJECT@|$$GPR_ID|g" -e "s|@PROJECT_LOWER@|$$N|g" \
			    -e "s|@DATE@|$$CURR_DATE|g" -e "s|@AUTHOR@|$$AUTH|g" -e "s|@EMAIL@|$$MAIL|g" \
			    -e "s|@GITHUB_USER@|$$GH_USR|g" -e "s|@GITHUB@|$$GH_URL|g" \
			    "$$ts" > "$$td"; \
			echo "        [OK] $$td"; \
		done; \
	fi; \
	echo "$(C_GREEN)$(MSG_INIT_DONE)$(C_RESET)"

## git-init: Inicjalizuje repozytorium Git (main), tworzy commit startowy i pyta o GitHub
git-init:
	$(call print_banner,make git-init)
	@if [ -d .git ]; then \
		echo "-> Repozytorium Git już istnieje."; \
	else \
		echo "-> Inicjalizacja repozytorium Git (branch main)..."; \
		git init -b main || exit 1; \
	fi
	@mkdir -p .git/hooks
	@HDIR="$(AMU_HOOKS_DIR)"; [ -d "$$HDIR" ] || HDIR="$(CURDIR)/pl/amu/hooks"; \
	if [ -f "$$HDIR/commit-msg.githook" ]; then \
		cp "$$HDIR/commit-msg.githook" .git/hooks/commit-msg && chmod +x .git/hooks/commit-msg; \
		echo "-> Zainstalowano hook .git/hooks/commit-msg (Conventional Commits)"; \
	fi; \
	if [ -f "$$HDIR/pre-push.githook" ]; then \
		cp "$$HDIR/pre-push.githook" .git/hooks/pre-push && chmod +x .git/hooks/pre-push; \
		echo "-> Zainstalowano hook .git/hooks/pre-push (Read-Only Quality Gate)"; \
	fi; \
	if ! git rev-parse --verify HEAD >/dev/null 2>&1; then \
		echo "-> Tworzenie pierwszego commitu startowego w projekcie..."; \
		git add -A && git commit -m "feat: Inicjalizacja projektu $(PROJECT_NAME) ze szkieletu AMU" >/dev/null 2>&1 || true; \
		echo "-> Commit startowy został utworzony."; \
	fi; \
	echo "$(C_GREEN)$(MSG_GIT_INIT_OK)$(C_RESET)"; \
	if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then \
		printf "\nCzy chcesz utworzyć zdalne repozytorium na GitHubie (gh repo create via SSH)? [t/N]: "; \
		read -r make_gh || make_gh=""; \
		case "$$make_gh" in \
			t|T|tak|Tak|y|Y|yes) $(MAKE) --no-print-directory gh-repo ;; \
			*) echo "Pominięto tworzenie repozytorium na GitHubie. Możesz to zrobić później: make gh-repo" ;; \
		esac; \
	fi

## gh-repo: Tworzy repozytorium na GitHubie przez gh (SSH) i wysyła kod
gh-repo:
	$(call print_banner,make gh-repo)
	@if ! command -v gh >/dev/null 2>&1; then \
		echo "$(C_RED)Błąd: Brak narzędzia GitHub CLI (gh). Zainstaluj: brew install gh$(C_RESET)"; exit 1; \
	fi
	@if [ ! -d .git ]; then $(MAKE) --no-print-directory git-init; fi
	@R="$(REPO_NAME)"; if [ -z "$$R" ]; then R="$(PROJECT_NAME)"; fi; \
	if [ -z "$$R" ]; then R="$$(basename "$$PWD")"; fi; \
	U="$$(gh api user -q .login 2>/dev/null || echo "$(GITHUB_USER)")"; \
	if gh repo view "$$U/$$R" >/dev/null 2>&1; then \
		echo "-> Repozytorium $$U/$$R już istnieje na GitHubie."; \
	else \
		echo "-> Tworzenie repozytorium $$U/$$R na GitHubie..."; \
		gh repo create "$$R" --$(REPO_VISIBILITY) || exit 1; \
	fi; \
	git remote remove origin 2>/dev/null || true; \
	git remote add origin "git@github.com:$$U/$$R.git"; \
	git push -u origin main || echo "$(C_YELLOW)Wskazówka: Wykonaj najpierw commit w projekcie przed push.$(C_RESET)"

## new-module: Tworzy nowy moduł Ada w src/DIR/NAME.ad[sb] (NAME=nazwa DIR=core)
new-module:
	$(call print_banner,make new-module)
	@N="$(NAME)"; D="$(DIR)"; \
	if [ -z "$$N" ]; then \
		echo "Użycie: make new-module NAME=nazwa [DIR=core|app|driver|...]"; exit 1; \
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
		echo "$(C_YELLOW)Plik już istnieje: $$FILE_BASE.ads$(C_RESET)"; exit 1; \
	fi; \
	( printf -- "--  ============================================================================\n"; \
	  printf -- "--  PAKIET:           %s\n" "$$PKG_NAME"; \
	  printf -- "--  ----------------------------------------------------------------------------\n"; \
	  printf -- "package %s is\n   pragma SPARK_Mode (On);\n\nend %s;\n" "$$PKG_NAME" "$$PKG_NAME"; ) > "$$FILE_BASE.ads"; \
	( printf -- "package body %s is\n\nend %s;\n" "$$PKG_NAME" "$$PKG_NAME"; ) > "$$FILE_BASE.adb"; \
	echo "$(C_GREEN)==> Utworzono moduł: $$PKG_NAME ($$FILE_BASE.ad[sb])$(C_RESET)"; \
	echo "$(C_YELLOW)Następny krok: make header-ada FILE=$$FILE_BASE.ads$(C_RESET)"

## header-ada: Uruchamia interaktywny generator nagłówków plików Ada
header-ada:
	@SDIR="$(AMU_SCRIPTS_DIR)"; [ -d "$$SDIR" ] || SDIR="$(CURDIR)/pl/amu/scripts"; \
	bash "$$SDIR/header-ada.sh" "$(CURDIR)" "$(FILE)"

## init-all: Pełny proces inicjalizacji nowego projektu (setup -> git -> gh)
init-all:
	$(call print_banner,make init-all)
	@$(MAKE) --no-print-directory setup-project
	@$(MAKE) --no-print-directory git-init

.PHONY: setup-project git-init gh-repo new-module header-ada init-all
