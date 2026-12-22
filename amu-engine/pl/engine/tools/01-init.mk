#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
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
MSG_INIT_START    := ==> Konfiguracja nowego projektu Ada / Alire...
MSG_INIT_ALR      := Inicjalizacja manifestu Alire (alire.toml)...
MSG_INIT_DIRS     := Tworzenie architektury katalogów roboczych (src/, data/, tests/, doc/)...
MSG_INIT_TPL      := Generowanie plików konfiguracyjnych, licencyjnych i dokumentacji...
MSG_INIT_ADC      := Wdrażanie 4 plików pragm kompilatora GNAT (data/configs/)...
MSG_INIT_SRC      := Wdrażanie kodu startowego Ada (src/)...
MSG_INIT_TESTS    := Wdrażanie środowiska testowego AUnit (tests/)...
MSG_INIT_DONE     := ==> Struktura projektu Ada została pomyślnie przygotowana.
MSG_GIT_INIT_OK   := ==> Repozytorium Git zainicjalizowane z gałęzią main i hookami.
# MSG END

## setup-project: Inicjalizuje strukturę nowego projektu Ady (Program lub Biblioteka)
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
		printf "$(C_CYAN)  Nazwa projektu [%s]: $(C_RESET)" "$$PASCAL_SUGG"; \
		read -r INPUT_GPR || INPUT_GPR=""; \
		GPR_ID="$${INPUT_GPR:-$$PASCAL_SUGG}"; \
	fi; \
	printf "\n$(C_CYAN)======================================================================$(C_RESET)\n"; \
	printf "$(C_CYAN)  KONFIGURACJA NOWEGO PROJEKTU ADA / ALIRE$(C_RESET)\n"; \
	printf "$(C_CYAN)======================================================================$(C_RESET)\n"; \
	printf "  $(C_GRAY)Katalog projektu               :$(C_RESET) %s\n" "$$PWD"; \
	if [ "$(TYPE)" = "library" ]; then ID_LBL="Identyfikator biblioteki Alire"; else ID_LBL="Identyfikator projektu Alire  "; fi; \
	printf "  $(C_GRAY)%s :$(C_RESET) $(C_GREEN)%s$(C_RESET)\n" "$$ID_LBL" "$$N"; \
	printf "  $(C_GRAY)Główny pakiet w kodzie Ada     :$(C_RESET) $(C_GREEN)%s$(C_RESET)\n" "$$GPR_ID"; \
	printf "$(C_GRAY)----------------------------------------------------------------------$(C_RESET)\n"; \
	PTYPE="$(TYPE)"; \
	if [ -z "$$PTYPE" ]; then \
		printf "$(C_CYAN)  Typ projektu Ada:$(C_RESET)\n"; \
		printf "    \033[32m[1]\033[0m Program (aplikacja wykonywalna: CLI / TUI / GUI)  "; \
		printf "$(C_GRAY)[domyślny]$(C_RESET)\n"; \
		printf "    \033[32m[2]\033[0m Biblioteka (pakiet wielomodułowy) z podprojektem example/\n"; \
		printf "$(C_CYAN)  Wybór [1]: $(C_RESET)"; \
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
	printf "$(C_CYAN)  1. Autor projektu [%s]: $(C_RESET)" "$$AUTH"; \
	read -r INPUT_AUTH || INPUT_AUTH=""; \
	if [ -n "$$INPUT_AUTH" ]; then AUTH="$$INPUT_AUTH"; fi; \
	MAIL="$$DEF_MAIL"; \
	printf "$(C_CYAN)  2. Adres e-mail [%s]: $(C_RESET)" "$$MAIL"; \
	read -r INPUT_MAIL || INPUT_MAIL=""; \
	if [ -n "$$INPUT_MAIL" ]; then MAIL="$$INPUT_MAIL"; fi; \
	GH_USR="$$DEF_GH"; \
	printf "$(C_CYAN)  3. Użytkownik GitHub [%s]: $(C_RESET)" "$$GH_USR"; \
	read -r INPUT_GH || INPUT_GH=""; \
	if [ -n "$$INPUT_GH" ]; then GH_USR="$$INPUT_GH"; fi; \
	DEFAULT_URL="https://github.com/$$GH_USR"; \
	printf "$(C_CYAN)  4. Adres URL serwisu GitHub [%s]: $(C_RESET)" "$$DEFAULT_URL"; \
	read -r INPUT_URL || INPUT_URL=""; \
	if [ -n "$$INPUT_URL" ]; then GH_URL="$$INPUT_URL"; else GH_URL="$$DEFAULT_URL"; fi; \
	printf "$(C_GRAY)----------------------------------------------------------------------$(C_RESET)\n\n"; \
	CURR_DATE="$$(date +%Y-%m-%d)"; \
	CURR_YEAR="$$(date +%Y)"; \
	LANG_VAL="$$(grep '^LANG=' "$(AMU_DIR)/.amu-meta" 2>/dev/null | cut -d= -f2 || echo "pl")"; \
	TDIR="$(CURDIR)/amu-engine/$$LANG_VAL/ada-init"; \
	[ -d "$$TDIR" ] || TDIR="$(CURDIR)/amu-engine/pl/ada-init"; \
	[ -d "$$TDIR" ] || TDIR="$(HOME)/.amu/amu-engine/$$LANG_VAL/ada-init"; \
	[ -d "$$TDIR" ] || TDIR="$(HOME)/.amu/amu-engine/pl/ada-init"; \
	IDIR="$(CURDIR)/amu/ide/universal"; \
	[ -d "$$IDIR" ] || IDIR="$(CURDIR)/amu-engine/$$LANG_VAL/ide/universal"; \
	[ -d "$$IDIR" ] || IDIR="$(HOME)/.amu/amu-engine/$$LANG_VAL/ide/universal"; \
	[ -d "$$IDIR" ] || IDIR="$(HOME)/.amu/amu-engine/pl/ide/universal"; \
	MAC_TGT="26.0"; \
	if [ "$$(uname -s)" = "Darwin" ] && command -v sw_vers >/dev/null 2>&1; then \
		MAC_MAJ="$$(sw_vers -productVersion 2>/dev/null | cut -d. -f1)"; \
		[ -n "$$MAC_MAJ" ] && MAC_TGT="$$MAC_MAJ.0"; \
	fi; \
	printf "$(C_BLUE)[1/6] $(MSG_INIT_ALR)$(C_RESET)\n"; \
	if [ ! -f alire.toml ] && command -v alr >/dev/null 2>&1; then \
		alr -n init --in-place --no-skel "$$N" >/dev/null 2>&1 || true; \
		printf "      • Utworzono konfigurację Alire dla projektu '%s' $(C_GREEN)[OK]$(C_RESET)\n\n" "$$N"; \
	elif [ -f alire.toml ]; then \
		printf "      • Plik alire.toml już istnieje — pomijam alr init "; \
		printf "$(C_YELLOW)[istnieje]$(C_RESET)\n\n"; \
	else \
		printf "      • Narzędzie 'alr' nie jest zainstalowane — pomijam "; \
		printf "$(C_YELLOW)[pominięto]$(C_RESET)\n\n"; \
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
			printf "      • %-16s $(C_YELLOW)[istnieje]$(C_RESET)\n" "$$d"; \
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
			printf "      • %-16s — manifest Alire (tryb biblioteki, bez executables) $(C_GREEN)[OK]$(C_RESET)\n" "alire.toml"; \
		else \
			sed -e "s|@PROJECT@|$$GPR_ID|g" -e "s|@PROJECT_LOWER@|$$N|g" \
			    -e "s|@YEAR@|$$CURR_YEAR|g" -e "s|@DATE@|$$CURR_DATE|g" \
			    -e "s|@AUTHOR@|$$AUTH|g" -e "s|@EMAIL@|$$MAIL|g" -e "s|@LICENSE@|$$LIC_VAL|g" \
			    -e "s|@GITHUB_USER@|$$GH_USR|g" -e "s|@GITHUB@|$$GH_URL|g" -e "s|@MACOS_TARGET@|$$MAC_TGT|g" \
			    "$$TDIR/alire.toml.tpl" > alire.toml; \
			printf "      • %-16s — manifest Alire (ada_toml, aunit, gnatprove, gnatcov) $(C_GREEN)[OK]$(C_RESET)\n" "alire.toml"; \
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
		printf "      • %-16s — projekt GNAT [%s] (Ada 2022 + SPARK) $(C_GREEN)[OK]$(C_RESET)\n" "$$N.gpr" "$$PTYPE"; \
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
	printf "      • data/configs/%-20s — bazowe: asercje Check, brak obsolescent, Overflow Minimized $(C_GREEN)[OK]$(C_RESET)\n" "$$N.adc"; \
	printf "      • data/configs/debug.adc            — debug/validation: Initialize_Scalars, "; \
	printf "Debug_Policy Check $(C_GREEN)[OK]$(C_RESET)\n"; \
	printf "      • data/configs/release.adc          — produkcja: wyłączenie pragma Debug (Ignore) "; \
	printf "$(C_GREEN)[OK]$(C_RESET)\n"; \
	printf "      • data/configs/spark.adc            — dowody SPARK: Unevaluated_Use_Of_Old (Allow) "; \
	printf "$(C_GREEN)[OK]$(C_RESET)\n\n"; \
	MAIN_FILE_NAME="main.adb"; \
	MAIN_PROC_NAME="Main"; \
	if [ "$$PTYPE" != "library" ]; then \
		printf "\n$(C_CYAN)  Wybierz główny punkt wejścia programu w src/:$(C_RESET)\n"; \
		printf "    \033[32m[1]\033[0m main.adb               $(C_GRAY)[standardowy, procedure "; \
		printf "Main]$(C_RESET)\n"; \
		printf "    \033[32m[2]\033[0m %s.adb          $(C_GRAY)[zbieżny z nazwą projektu]$(C_RESET)\n" "$$N"; \
		printf "    \033[32m[3]\033[0m Własna nazwa pliku\n"; \
		printf "$(C_CYAN)  Wybór [1]: $(C_RESET)"; \
		read -r ENTRY_CHOICE || ENTRY_CHOICE=""; \
		case "$$ENTRY_CHOICE" in \
			2) MAIN_FILE_NAME="$$N.adb" ;; \
			3) printf "$(C_CYAN)  Podaj nazwę pliku (np. runner.adb): $(C_RESET)"; \
			   read -r CUSTOM_M || CUSTOM_M=""; MAIN_FILE_NAME="$${CUSTOM_M:-main.adb}" ;; \
			*) MAIN_FILE_NAME="main.adb" ;; \
		esac; \
		MAIN_FILE_NAME="$$(basename "$$MAIN_FILE_NAME")"; \
		case "$$MAIN_FILE_NAME" in *.adb) : ;; *) MAIN_FILE_NAME="$$MAIN_FILE_NAME.adb" ;; esac; \
		MAIN_BASE="$$(basename "$$MAIN_FILE_NAME" .adb | tr '-' '_' | sed 's/[^a-zA-Z0-9_]/_/g; s/^_*//; s/_*$$//')"; \
		[ -n "$$MAIN_BASE" ] || MAIN_BASE="main"; \
		MAIN_PROC_NAME="$$(printf '%s' "$$MAIN_BASE" | awk -F_ '{for(i=1;i<=NF;i++) $$i=toupper(substr($$i,1,1)) substr($$i,2)}1' OFS=_)"; \
		if [ -f "$$N.gpr" ]; then \
			sed -i.bak -e "s/\"main.adb\"/\"$$MAIN_FILE_NAME\"/g" "$$N.gpr" && rm -f "$$N.gpr.bak"; \
		fi; \
	fi; \
	printf "\n$(C_BLUE)[5/6] $(MSG_INIT_SRC)$(C_RESET)\n"; \
	if [ "$$PTYPE" = "library" ]; then \
		printf "      • src/main.adb                      — pominięto w trybie biblioteki "; \
		printf "$(C_YELLOW)[biblioteka]$(C_RESET)\n"; \
	elif [ -f "$$TDIR/main.adb.tpl" ]; then \
		sed -e "s|@PROJECT@|$$GPR_ID|g" -e "s|@PROJECT_LOWER@|$$N|g" \
		    -e "s|@MAIN_PROCEDURE@|$$MAIN_PROC_NAME|g" -e "s|@MAIN_FILE@|$$MAIN_FILE_NAME|g" \
		    -e "s|@DATE@|$$CURR_DATE|g" -e "s|@AUTHOR@|$$AUTH|g" -e "s|@EMAIL@|$$MAIL|g" -e "s|@LICENSE@|$$LIC_VAL|g" \
		    -e "s|@GITHUB@|$$GH_URL|g" "$$TDIR/main.adb.tpl" > "src/$$MAIN_FILE_NAME"; \
		printf "      • src/%-31s — punkt wejścia (procedure %s) $(C_GREEN)[OK]$(C_RESET)\n" "$$MAIN_FILE_NAME" "$$MAIN_PROC_NAME"; \
	fi; \
	if [ -f "$$TDIR/example/example.ads.tpl" ]; then \
		sed -e "s|@PROJECT@|$$GPR_ID|g" -e "s|@PROJECT_LOWER@|$$N|g" \
		    -e "s|@DATE@|$$CURR_DATE|g" -e "s|@AUTHOR@|$$AUTH|g" -e "s|@EMAIL@|$$MAIL|g" -e "s|@LICENSE@|$$LIC_VAL|g" \
		    -e "s|@GITHUB@|$$GH_URL|g" "$$TDIR/example/example.ads.tpl" > "src/example/$${N}_example.ads"; \
		sed -e "s|@PROJECT@|$$GPR_ID|g" -e "s|@PROJECT_LOWER@|$$N|g" \
		    -e "s|@DATE@|$$CURR_DATE|g" -e "s|@AUTHOR@|$$AUTH|g" -e "s|@EMAIL@|$$MAIL|g" -e "s|@LICENSE@|$$LIC_VAL|g" \
		    -e "s|@GITHUB@|$$GH_URL|g" "$$TDIR/example/example.adb.tpl" > "src/example/$${N}_example.adb"; \
		printf "      • src/example/%-21s — specyfikacja modułu startowego z SPARK i Pre/Post $(C_GREEN)[OK]$(C_RESET)\n" "$${N}_example.ads"; \
		printf "      • src/example/%-21s — implementacja startowa modułu $(C_GREEN)[OK]$(C_RESET)\n" "$${N}_example.adb"; \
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
	printf "$(C_CYAN)  WYGENEROWANA STRUKTURA PROJEKTU '%s' (%s) [%s]$(C_RESET)\n" "$$N" "$$GPR_ID" "$$PTYPE"; \
	printf "$(C_CYAN)======================================================================$(C_RESET)\n"; \
	printf ".\n"; \
	printf "├── $(C_CYAN)Makefile$(C_RESET)                    $(C_GRAY)# Główny punkt "; \
	printf "automatyzacji (make help, make wf)$(C_RESET)\n"; \
	printf "├── $(C_CYAN)alire.toml$(C_RESET)                  $(C_GRAY)# Manifest Alire: "; \
	printf "zależności (ada_toml, aunit, gnatprove, gnatcov) i OS$(C_RESET)\n"; \
	printf "├── $(C_CYAN)%-27s$(C_RESET) $(C_GRAY)# Główny plik GPRbuild [%s] (Ada 2022, 3 spacje, SPARK)$(C_RESET)\n" "$$N.gpr" "$$PTYPE"; \
	printf "├── VERSION                     $(C_GRAY)# Aktualna wersja projektu (SemVer: "; \
	printf "0.1.0)$(C_RESET)\n"; \
	printf "├── README.md                   $(C_GRAY)# Dokumentacja główna projektu i szybki "; \
	printf "start$(C_RESET)\n"; \
	printf "├── ROADMAP.md                  $(C_GRAY)# Plan kamieni milowych (m0..mN)$(C_RESET)\n"; \
	printf "├── CONTRIBUTING.md             $(C_GRAY)# Konwencje commitów, gałęzi i pisania "; \
	printf "kodu Ada$(C_RESET)\n"; \
	printf "├── LICENSE / NOTICE            $(C_GRAY)# Licencja Apache License 2.0 i nota "; \
	printf "prawna$(C_RESET)\n"; \
	printf "├── .cz.toml                    $(C_GRAY)# Konfiguracja automatycznego "; \
	printf "wersjonowania Commitizen$(C_RESET)\n"; \
	printf "├── .editorconfig/.clang-format $(C_GRAY)# Reguły formatowania (3 spacje dla "; \
	printf ".ads/.adb, UTF-8, LF)$(C_RESET)\n"; \
	printf "├── .github/workflows/ci.yml    $(C_GRAY)# Automatyczne testy CI/CD na GitHub "; \
	printf "Actions$(C_RESET)\n"; \
	printf "├── .gitignore / .gitmodules    $(C_GRAY)# Wykluczenia artefaktów GNAT, Alire, IDE "; \
	printf "oraz szablon submodułów$(C_RESET)\n"; \
	printf "├── $(C_BLUE)amu/$(C_RESET)                        $(C_GRAY)# Zainstalowany silnik "; \
	printf "AMU (tools/, hooks/, scripts/, ide/, misc/, SHA-256)$(C_RESET)\n"; \
	printf "├── $(C_BLUE)data/$(C_RESET)\n"; \
	printf "│   ├── $(C_BLUE)configs/$(C_RESET)\n"; \
	printf "│   │   ├── %-19s $(C_GRAY)# Bazowe pragmy GNAT (ładowane w każdym trybie)$(C_RESET)\n" "$$N.adc"; \
	printf "│   │   ├── debug.adc           $(C_GRAY)# Pragmy diagnostyczne dla trybu debug / "; \
	printf "validation$(C_RESET)\n"; \
	printf "│   │   ├── release.adc         $(C_GRAY)# Pragmy optymalizacyjne dla trybu "; \
	printf "release$(C_RESET)\n"; \
	printf "│   │   └── spark.adc           $(C_GRAY)# Pragmy analizy formalnej SPARK "; \
	printf "(gnatprove)$(C_RESET)\n"; \
	printf "│   ├── toml/                   $(C_GRAY)# Pliki konfiguracyjne TOML$(C_RESET)\n"; \
	printf "│   ├── json/                   $(C_GRAY)# Dane JSON$(C_RESET)\n"; \
	printf "│   ├── dbase/                  $(C_GRAY)# Schematy i bazy SQL / SQLite$(C_RESET)\n"; \
	printf "│   ├── i18n/                   $(C_GRAY)# Słowniki tłumaczeń$(C_RESET)\n"; \
	printf "│   ├── text/md/                $(C_GRAY)# Teksty Markdown aplikacji$(C_RESET)\n"; \
	printf "│   └── assets/                 $(C_GRAY)# Zasoby statyczne (images/, audio/, "; \
	printf "fonts/)$(C_RESET)\n"; \
	printf "├── $(C_BLUE)doc/$(C_RESET)                        $(C_GRAY)# Dokumentacja "; \
	printf "techniczna projektu (indeksowana przez IDE/ALS)$(C_RESET)\n"; \
	printf "├── $(C_BLUE)dump-txt/reports/$(C_RESET)           $(C_GRAY)# Raporty testów "; \
	printf "(aunit.txt), dowodów SPARK, pokrycia i metryk$(C_RESET)\n"; \
	printf "├── $(C_BLUE)src/$(C_RESET)\n"; \
	if [ "$$PTYPE" != "library" ]; then \
		printf "│   ├── $(C_GREEN)%-23s$(C_RESET) $(C_GRAY)# Główny punkt wejścia programu (wywołuje %s_Example.Run)$(C_RESET)\n" "$$MAIN_FILE_NAME" "$$GPR_ID"; \
	fi; \
	printf "│   ├── $(C_BLUE)app/$(C_RESET)                    $(C_GRAY)# Orkiestracja "; \
	printf "aplikacji, pętla główna i kompozycja modułów$(C_RESET)\n"; \
	printf "│   ├── $(C_BLUE)configs/$(C_RESET)                $(C_GRAY)# Ładowanie i walidacja "; \
	printf "konfiguracji (TOML z fallbackiem w kodzie)$(C_RESET)\n"; \
	printf "│   ├── $(C_BLUE)core/$(C_RESET)                   $(C_GRAY)# Czysta logika "; \
	printf "dziedzinowa (SPARK_Mode On, Pre/Post, zero I/O)$(C_RESET)\n"; \
	printf "│   ├── $(C_BLUE)dbase/$(C_RESET)                  $(C_GRAY)# Warstwa dostępu do "; \
	printf "danych i repozytoriów$(C_RESET)\n"; \
	printf "│   ├── $(C_BLUE)driver/$(C_RESET)                 $(C_GRAY)# Sterowniki systemowe "; \
	printf "i integracje zewnętrzne (OS / terminal)$(C_RESET)\n"; \
	printf "│   ├── $(C_BLUE)example/$(C_RESET)\n"; \
	printf "│   │   ├── $(C_GREEN)%-19s$(C_RESET) $(C_GRAY)# Specyfikacja przykładowego pakietu Ada 2022 ze SPARK$(C_RESET)\n" "$${N}_example.ads"; \
	printf "│   │   └── $(C_GREEN)%-19s$(C_RESET) $(C_GRAY)# Implementacja przykładowej procedury Run i funkcji Add_Positive$(C_RESET)\n" "$${N}_example.adb"; \
	printf "│   └── $(C_BLUE)i18n/$(C_RESET)                   $(C_GRAY)# Warstwa tekstów i "; \
	printf "komunikatów programu (bez polskich znaków w UI)$(C_RESET)\n"; \
	printf "└── $(C_BLUE)tests/$(C_RESET)\n"; \
	printf "    ├── $(C_GREEN)tests.gpr$(C_RESET)               $(C_GRAY)# Niezależny projekt "; \
	printf "GNAT dla testów jednostkowych AUnit$(C_RESET)\n"; \
	printf "    ├── $(C_GREEN)test_runner.adb$(C_RESET)         $(C_GRAY)# Główny program "; \
	printf "uruchamiający wszystkie testy (kod wyjścia)$(C_RESET)\n"; \
	printf "    ├── $(C_GREEN)test_sample.ads$(C_RESET)         $(C_GRAY)# Specyfikacja "; \
	printf "wzorcowego przypadku testowego Test_Sample$(C_RESET)\n"; \
	printf "    └── $(C_GREEN)test_sample.adb$(C_RESET)         $(C_GRAY)# Implementacja testu "; \
	printf "startowego (Sanity Check)$(C_RESET)\n\n"; \
	printf "$(C_GREEN)$(MSG_INIT_DONE)$(C_RESET)\n"; \
	if [ "$$PTYPE" = "library" ]; then \
		$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 init-example; \
	fi

## git-init: Inicjalizuje repozytorium Git (main), tworzy commit startowy i pyta o GitHub
git-init:
	$(call print_banner,make git-init)
	@printf "\n$(C_GRAY)----------------------------------------------------------------------$(C_RESET)\n"
	@printf "$(C_CYAN)  INICJALIZACJA REPOZYTORIUM GIT$(C_RESET)\n"
	@printf "$(C_GRAY)----------------------------------------------------------------------$(C_RESET)\n"
	@if [ -d .git ]; then \
		printf "$(C_BLUE)[1/3]$(C_RESET) Repozytorium Git już istnieje "; \
		printf "$(C_YELLOW)[istnieje]$(C_RESET)\n"; \
	else \
		git init -b main >/dev/null || exit 1; \
		printf "$(C_BLUE)[1/3]$(C_RESET) Tworzenie repozytorium Git (gałąź główna: main) "; \
		printf "$(C_GREEN)[OK]$(C_RESET)\n"; \
	fi
	@mkdir -p .git/hooks
	@printf "$(C_BLUE)[2/3]$(C_RESET) Instalacja hooków jakości w .git/hooks/:\n"
	@HDIR="$(AMU_HOOKS_DIR)"; [ -d "$$HDIR" ] || HDIR="$(CURDIR)/amu-engine/pl/engine/hooks"; \
	if [ -f "$$HDIR/commit-msg.githook" ]; then \
		cp "$$HDIR/commit-msg.githook" .git/hooks/commit-msg && chmod +x .git/hooks/commit-msg; \
		printf "      • commit-msg — wymusza format Conventional Commits (add:, fix:, docs:...) "; \
		printf "$(C_GREEN)[OK]$(C_RESET)\n"; \
	fi; \
	if [ -f "$$HDIR/pre-push.githook" ]; then \
		cp "$$HDIR/pre-push.githook" .git/hooks/pre-push && chmod +x .git/hooks/pre-push; \
		printf "      • pre-push   — bramka jakości (make check && make test-all) przed push na "; \
		printf "main $(C_GREEN)[OK]$(C_RESET)\n"; \
	fi; \
	if ! git rev-parse --verify HEAD >/dev/null 2>&1; then \
		PNAME="$(PROJECT_NAME)"; [ -n "$$PNAME" ] || PNAME="$$(basename "$$PWD")"; \
		if git add -A && git commit -m "add: Inicjalizacja projektu $$PNAME ze szkieletu AMU" >/dev/null 2>&1; then \
			printf "$(C_BLUE)[3/3]$(C_RESET) Tworzenie commitu startowego (\"add: Inicjalizacja projektu %s...\") $(C_GREEN)[OK]$(C_RESET)\n" "$$PNAME"; \
		else \
			printf "$(C_BLUE)[3/3]$(C_RESET) Commit startowy pominięty (sprawdź git config user.name "; \
			printf "/ user.email) $(C_YELLOW)[pominięto]$(C_RESET)\n"; \
		fi; \
	else \
		printf "$(C_BLUE)[3/3]$(C_RESET) Repozytorium posiada już historię commitów "; \
		printf "$(C_YELLOW)[istnieje]$(C_RESET)\n"; \
	fi; \
	printf "$(C_GREEN)$(MSG_GIT_INIT_OK)$(C_RESET)\n"; \
	if [ "$${AMU_SKIP_GH_PROMPT:-0}" != "1" ] && command -v gh >/dev/null 2>&1; then \
		printf "\n$(C_GRAY)----------------------------------------------------------------------$(C_RESET)\n"; \
		printf "$(C_CYAN)  TWORZENIE REPOZYTORIUM GITHUB$(C_RESET)\n"; \
		printf "$(C_GRAY)----------------------------------------------------------------------$(C_RESET)\n"; \
		printf "$(C_CYAN)Czy chcesz utworzyć zdalne repozytorium na GitHubie (gh repo create via "; \
		printf "SSH)? [t/N]: $(C_RESET)"; \
		read -r make_gh || make_gh=""; \
		case "$$make_gh" in \
			t|T|tak|Tak|y|Y|yes) $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 gh-repo ;; \
			*) printf "      • Pominięto tworzenie repozytorium GitHub (możesz później: make gh-repo) $(C_YELLOW)[pominięto]$(C_RESET)\n" ;; \
		esac; \
	fi

## gh-repo: Tworzy repozytorium na GitHubie przez gh (SSH) i wysyła kod
gh-repo:
	$(call print_banner,make gh-repo)
	@if ! command -v gh >/dev/null 2>&1; then \
		printf "$(C_RED)Błąd: Brak narzędzia GitHub CLI (gh). Zainstaluj: brew install gh$(C_RESET)\n"; exit 1; \
	fi
	@if [ ! -d .git ]; then $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 git-init; fi
	@SDIR="$(AMU_SCRIPTS_DIR)"; [ -d "$$SDIR" ] || SDIR="$(CURDIR)/amu-engine/pl/engine/scripts"; \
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
		printf "-> Repozytorium %s/%s już istnieje na GitHubie.\n" "$$U" "$$R"; \
	else \
		printf "-> Tworzenie repozytorium %s/%s na GitHubie...\n" "$$U" "$$R"; \
		gh repo create "$$R" --$(REPO_VISIBILITY) || exit 1; \
	fi; \
	git remote remove origin 2>/dev/null || true; \
	git remote add origin "git@github.com:$$U/$$R.git"; \
	git push -u origin main || printf "$(C_YELLOW)Wskazówka: Wykonaj najpierw commit w projekcie przed push.$(C_RESET)\n"

## git-reset: Usuwa .git i cofa wersję do 0.1.0 (wymaga CONFIRM=1)
git-reset:
	$(call print_banner,make git-reset)
	@if [ "$(CONFIRM)" != "1" ]; then \
		printf "$(C_RED)Błąd bezpieczeństwa: Potwierdź operację przez: make git-reset CONFIRM=1$(C_RESET)\n"; exit 1; \
	fi
	@$(RM) .git
	@printf "0.1.0\n" > VERSION
	@printf "$(C_GREEN)==> Repozytorium .git zostało usunięte, a wersja cofnięta do "; \
	printf "0.1.0.$(C_RESET)\n"

## new-module: Tworzy nowy moduł Ada w src/DIR/NAME.ad[sb] (NAME=nazwa DIR=core)
new-module:
	$(call print_banner,make new-module)
	@if [ -z "$(NAME)" ]; then \
		printf "Użycie: make new-module NAME=nazwa [DIR=core|app|driver|...]\n"; exit 1; \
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
		  printf -- "--  PAKIET:           %s (korzeń przestrzeni nazw)\n" "$$P_PASCAL"; \
		  printf -- "--  ----------------------------------------------------------------------------\n"; \
		  printf -- "package %s is\n   pragma Pure;\nend %s;\n" "$$P_PASCAL" "$$P_PASCAL"; ) > "src/$$P_LOWER.ads"; \
		printf "$(C_GREEN)==> Utworzono pakiet główny: %s (src/%s.ads)$(C_RESET)\n" "$$P_PASCAL" "$$P_LOWER"; \
	fi; \
	if [ -n "$$D_LOWER" ] && [ ! -f "$$TARGET_DIR/$$P_LOWER-$$D_LOWER.ads" ]; then \
		( printf -- "--  ============================================================================\n"; \
		  printf -- "--  PAKIET:           %s.%s (podsystem %s)\n" "$$P_PASCAL" "$$D_PASCAL" "$$D_LOWER"; \
		  printf -- "--  ----------------------------------------------------------------------------\n"; \
		  printf -- "package %s.%s is\n   pragma Pure;\nend %s.%s;\n" "$$P_PASCAL" "$$D_PASCAL" "$$P_PASCAL" "$$D_PASCAL"; ) > "$$TARGET_DIR/$$P_LOWER-$$D_LOWER.ads"; \
		printf "$(C_GREEN)==> Utworzono pakiet nadrzędny: %s.%s (%s/%s-%s.ads)$(C_RESET)\n" "$$P_PASCAL" "$$D_PASCAL" "$$TARGET_DIR" "$$P_LOWER" "$$D_LOWER"; \
	fi; \
	if [ -n "$$D_LOWER" ]; then \
		FILE_BASE="$$TARGET_DIR/$$P_LOWER-$$D_LOWER-$$N_LOWER"; \
		PKG_NAME="$$P_PASCAL.$$D_PASCAL.$$N_PASCAL"; \
	else \
		FILE_BASE="src/$$P_LOWER-$$N_LOWER"; \
		PKG_NAME="$$P_PASCAL.$$N_PASCAL"; \
	fi; \
	if [ -f "$$FILE_BASE.ads" ]; then \
		printf "$(C_YELLOW)Plik już istnieje: %s.ads$(C_RESET)\n" "$$FILE_BASE"; exit 1; \
	fi; \
	( printf -- "--  ============================================================================\n"; \
	  printf -- "--  PAKIET:           %s\n" "$$PKG_NAME"; \
	  printf -- "--  ----------------------------------------------------------------------------\n"; \
	  printf -- "package %s is\n   pragma SPARK_Mode (On);\n   pragma Elaborate_Body;\n\nend %s;\n" "$$PKG_NAME" "$$PKG_NAME"; ) > "$$FILE_BASE.ads"; \
	( printf -- "package body %s is\n\nend %s;\n" "$$PKG_NAME" "$$PKG_NAME"; ) > "$$FILE_BASE.adb"; \
	printf "$(C_GREEN)==> Utworzono moduł: %s (%s.ad[sb])$(C_RESET)\n" "$$PKG_NAME" "$$FILE_BASE"; \
	printf "\n$(C_YELLOW)Następny krok: make header-ada FILE=%s.ads$(C_RESET)\n" "$$FILE_BASE"

## new-test: Tworzy nowy szkielet testu jednostkowego AUnit w tests/ (NAME=nazwa)
new-test:
	$(call print_banner,make new-test)
	@if [ -z "$(NAME)" ]; then \
		printf "Użycie: make new-test NAME=nazwa (np. make new-test NAME=parser)\n"; exit 1; \
	fi
	$(call check_gpr)
	@N="$(NAME)"; \
	N_LOWER="$$(printf '%s' "$$N" | tr 'A-Z' 'a-z' | sed 's/[^a-z0-9_]/_/g; s/^test_//')"; \
	N_PASCAL="$$(printf '%s' "$$N_LOWER" | awk '{print toupper(substr($$0,1,1)) substr($$0,2)}')"; \
	PKG="Test_$$N_PASCAL"; \
	FILE_BASE="tests/test_$$N_LOWER"; \
	mkdir -p tests; \
	if [ -f "$$FILE_BASE.ads" ]; then \
		printf "$(C_YELLOW)Plik testowy już istnieje: %s.ads$(C_RESET)\n" "$$FILE_BASE"; exit 1; \
	fi; \
	( printf "with AUnit;\nwith AUnit.Test_Cases;\n\npackage %s is\n\n" "$$PKG"; \
	  printf "   type Test_Case is new AUnit.Test_Cases.Test_Case with null record;\n\n"; \
	  printf "   overriding procedure Register_Tests (T : in out Test_Case);\n\n"; \
	  printf "   overriding function Name (T : Test_Case) return AUnit.Message_String;\n\n"; \
	  printf "end %s;\n" "$$PKG"; ) > "$$FILE_BASE.ads"; \
	( printf "with AUnit.Assertions;\n\npackage body %s is\n\n" "$$PKG"; \
	  printf "   procedure Test_Basic (T : in out AUnit.Test_Cases.Test_Case'Class) is\n"; \
	  printf "      pragma Unreferenced (T);\n   begin\n"; \
	  printf "      AUnit.Assertions.Assert (True, \"Test podstawowy %s\");\n   end Test_Basic;\n\n" "$$PKG"; \
	  printf "   procedure Register_Tests (T : in out Test_Case) is\n   begin\n"; \
	  printf "      AUnit.Test_Cases.Registration.Register_Routine\n"; \
	  printf "        (T, Test_Basic'Access, \"%s: Test podstawowy\");\n   end Register_Tests;\n\n" "$$PKG"; \
	  printf "   function Name (T : Test_Case) return AUnit.Message_String is\n"; \
	  printf "      pragma Unreferenced (T);\n   begin\n"; \
	  printf "      return AUnit.Format (\"%s\");\n   end Name;\n\n" "$$PKG"; \
	  printf "end %s;\n" "$$PKG"; ) > "$$FILE_BASE.adb"; \
	printf "$(C_GREEN)==> Utworzono przypadek testowy AUnit: %s (%s.ad[sb])$(C_RESET)\n" "$$PKG" "$$FILE_BASE"; \
	printf "\n$(C_YELLOW)Następny krok: dodaj 'with %s;' oraz 'Ret.Add_Test (new %s.Test_Case);' w tests/test_runner.adb$(C_RESET)\n" "$$PKG" "$$PKG"

## header-ada: Uruchamia generator nagłówków plików Ada (FILE=sciezka)
header-ada:
	@SDIR="$(AMU_SCRIPTS_DIR)"; [ -d "$$SDIR" ] || SDIR="$(CURDIR)/amu-engine/pl/engine/scripts"; \
	AUTHOR="$(AUTHOR)" EMAIL="$(EMAIL)" GITHUB_URL="$(GITHUB_URL)" LICENSE="$(LICENSE)" \
	bash "$$SDIR/header-ada.sh" "$(CURDIR)" "$(FILE)"


## ide-setup: Konfiguruje profile IDE (JetBrains/VS Code/Zed/GNAT Studio) i wtyczki
ide-setup:
	$(call print_banner,make ide-setup)
	@SDIR="$(AMU_SCRIPTS_DIR)"; [ -d "$$SDIR" ] || SDIR="$(CURDIR)/amu-engine/pl/engine/scripts"; \
	LANG_V="$$(grep '^LANG=' "$(AMU_DIR)/.amu-meta" 2>/dev/null | cut -d= -f2 || echo "pl")"; \
	IDE_ARG="$(IDE)"; AUTO_F=""; [ "$(AUTO)" = "1" ] && AUTO_F="--non-interactive"; \
	if command -v python3 >/dev/null 2>&1 && [ -f "$$SDIR/amu-ide.py" ]; then \
		python3 -B "$$SDIR/amu-ide.py" --project-dir "$(CURDIR)" --lang "$$LANG_V" \
			--mode project-setup $${IDE_ARG:+--ide "$$IDE_ARG"} $$AUTO_F; \
	else \
		printf "$(C_YELLOW)Wymagany python3 dla make ide-setup — skonfiguruj IDE ręcznie.$(C_RESET)\n"; \
	fi


## update-headers: Aktualizuje autora, e-mail, GitHub i licencję w projekcie (pomija amu/)
update-headers:
	$(call print_banner,make update-headers)
	@SDIR="$(AMU_SCRIPTS_DIR)"; [ -d "$$SDIR" ] || SDIR="$(CURDIR)/amu-engine/pl/engine/scripts"; \
	python3 -B "$$SDIR/update-project-meta.py" --project-dir "$(CURDIR)"

## init-all: Pełny proces inicjalizacji nowego projektu (setup -> git)
init-all:
	$(call print_banner,make init-all)
	@$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 setup-project
	@$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 git-init

.PHONY: setup-project git-init gh-repo git-reset new-module new-test header-ada ide-setup update-headers init-all
