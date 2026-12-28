EXAMPLE_ALLOWED := build build-release build-prod build-sanitized rebuild run run-bin clean clean-reports \
   clean-all test-aunit test test-sanitized bench prove-l1 prove-l2 prove prove-l3 test-all verify coverage cov \
   coverage-app coverage-summary cov-sum show-coverage cov-view doctor syntax format \
   format-check check metrics mt gpr-info alr-check doc stats-ada stats-data stats todos \
   header-ada dump dump-full dump-all dump-list dump-src dump-ads dump-adb dump-dir \
   dump-tests dump-data dump-src-data dump-headers

## init-example: Tworzy (lub odtwarza) podprojekt demonstracyjny example/ dla biblioteki
init-example:
	$(call print_banner,make init-example)
	$(call check_gpr)
	@LANG_V="$$(grep '^LANG=' "$(AMU_DIR)/.amu-meta" 2>/dev/null | cut -d= -f2 || echo "pl")"; \
	TROOT="$(CURDIR)/amu-engine/$$LANG_V/ada-init"; \
	[ -d "$$TROOT" ] || TROOT="$(CURDIR)/amu-engine/pl/ada-init"; \
	[ -d "$$TROOT" ] || TROOT="$(HOME)/.amu/amu-engine/$$LANG_V/ada-init"; \
	[ -d "$$TROOT" ] || TROOT="$(HOME)/.amu/amu-engine/pl/ada-init"; \
	if [ -d example ]; then \
		if [ "$${AMU_FORCE_EXAMPLE:-0}" = "1" ]; then ans="t"; \
		else \
			while true; do \
				printf "\n$(C_CYAN)Katalog example/ już istnieje. Zarchiwizować w dump-txt/backup/ i nadpisać? [t/N]: $(C_RESET)"; \
				if ! read -r ans; then [ -t 0 ] && { printf "\nPrzerwano / Aborted (Ctrl+D).\n"; exit 130; } || ans="n"; fi; \
				case "$$ans" in t|T|tak|Tak|y|Y|yes|""|n|N|nie|Nie|no|No) break ;; *) printf "$(C_YELLOW)  Wpisz t/tak/y/yes lub n/nie/no.$(C_RESET)\n" ;; esac; \
			done; \
		fi; \
		case "$$ans" in t|T|tak|Tak|y|Y|yes) \
			TS="$$(date +%Y%m%d-%H%M%S)"; mkdir -p "dump-txt/backup/$$TS"; \
			mv example "dump-txt/backup/$$TS/example" ;; \
		*) printf "$(C_YELLOW)Pominięto — zachowano istniejący katalog example/.$(C_RESET)\n"; exit 0 ;; esac; \
	fi; \
	N="$(PROJECT_NAME)"; \
	GPR_ID="$$(grep -iE '^[[:space:]]*library[[:space:]]+project' "$(GPR_FILE)" | awk '{print $$3}' | head -n 1)"; \
	[ -n "$$GPR_ID" ] || GPR_ID="$$N"; \
	MAC_TGT="26.0"; MAC_SDK="/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk"; \
	[ "$$(uname -s)" = "Darwin" ] && command -v xcrun >/dev/null 2>&1 && _s="$$(xcrun --show-sdk-path 2>/dev/null || true)" && [ -n "$$_s" ] && MAC_SDK="$$_s"; \
	[ "$$(uname -s)" = "Darwin" ] && MAC_MAJ="$$(sw_vers -productVersion 2>/dev/null | cut -d. -f1)" && [ -n "$$MAC_MAJ" ] && MAC_TGT="$$MAC_MAJ.0"; \
	CUR_D="$$(date +%Y-%m-%d)"; CUR_Y="$$(date +%Y)"; \
	AUTH="$(AUTHOR)"; MAIL="$(EMAIL)"; GH_USR="$(GITHUB_USER)"; LIC_VAL="$(LICENSE)"; GH_URL="$(GITHUB_URL)"; \
	USER_CFG="$$HOME/.amu/user-config.toml"; \
	if [ -f "$$USER_CFG" ]; then \
		CA="$$(grep '^author =' "$$USER_CFG" | cut -d'"' -f2)"; [ -n "$$CA" ] && AUTH="$$CA"; \
		CM="$$(grep '^email =' "$$USER_CFG" | cut -d'"' -f2)"; [ -n "$$CM" ] && MAIL="$$CM"; \
		CG="$$(grep '^github_user =' "$$USER_CFG" | cut -d'"' -f2)"; [ -n "$$CG" ] && GH_USR="$$CG"; CL="$$(grep '^license =' "$$USER_CFG" | cut -d'"' -f2)"; [ -n "$$CL" ] && LIC_VAL="$$CL"; \
		GH_URL="https://github.com/$$GH_USR"; \
	fi; \
	mkdir -p example/src/app example/tests example/data/configs; \
	_sub() { sed -e "s|@PROJECT@|$$GPR_ID|g" -e "s|@PROJECT_LOWER@|$$N|g" \
		-e "s|@YEAR@|$$CUR_Y|g" -e "s|@DATE@|$$CUR_D|g" -e "s|@AUTHOR@|$$AUTH|g" \
		-e "s|@EMAIL@|$$MAIL|g" -e "s|@LICENSE@|$$LIC_VAL|g" -e "s|@GITHUB_USER@|$$GH_USR|g" -e "s|@GITHUB@|$$GH_URL|g" \
		-e "s|@MACOS_TARGET@|$$MAC_TGT|g" -e "s|@MACOS_SDK@|$$MAC_SDK|g" "$$1" > "$$2"; }; \
	_sub "$$TROOT/example-app/alire.toml.tpl" example/alire.toml; \
	_sub "$$TROOT/example-app/example.gpr.tpl" "example/$${N}_example.gpr"; \
	_sub "$$TROOT/example-app/src/main.adb.tpl" example/src/main.adb; \
	_sub "$$TROOT/example-app/src/app/example_app.ads.tpl" example/src/app/example_app.ads; \
	_sub "$$TROOT/example-app/src/app/example_app.adb.tpl" example/src/app/example_app.adb; \
	for adc in "project.adc.tpl $${N}_example.adc" "debug.adc.tpl debug.adc" "release.adc.tpl release.adc" "spark.adc.tpl spark.adc"; do \
		_sub "$$TROOT/$$(printf '%s' "$$adc" | cut -d' ' -f1)" "example/data/configs/$$(printf '%s' "$$adc" | cut -d' ' -f2)"; \
	done; \
	for tf in "$$TROOT/example-app/tests/"*.tpl; do _sub "$$tf" "example/tests/$$(basename "$$tf" .tpl)"; done; \
	printf "$(C_GREEN)==> Podprojekt demonstracyjny example/ utworzony pomyślnie.$(C_RESET)\n"

## help-example: Pomoc dla poleceń podprojektu example/ (tylko dla Biblioteki)
help-example:
	$(call print_banner,make help-example)
	@printf "$(C_BLUE)=== PODPROJEKT DEMONSTRACYJNY example/ (TYLKO BIBLIOTEKA) ===$(C_RESET)\n\n"
	@printf "$(C_GREEN)  make init-example      - Tworzy lub odtwarza example/ (język z .amu-meta)$(C_RESET)\n"
	@printf "$(C_CYAN)  make example-<cel>     - Uruchamia cel Ada wewnątrz example/, np.:$(C_RESET)\n"
	@printf "$(C_GRAY)    example-build | example-build-release | example-build-sanitized | example-rebuild | example-run | example-alr-check | example-doc\n    example-check | example-syntax | example-format | example-format-check\n    example-test-aunit | example-prove-l1..l3 | example-verify | example-coverage\n    example-stats | example-metrics | example-todos | example-clean | example-dump-*$(C_RESET)\n\n"
	@printf "$(C_YELLOW)  Raporty i zrzuty trafiają do dump-txt/{reports,snapshots}/{library,example}/.$(C_RESET)\n"

example-%:
	@if ! printf '%s\n' $(EXAMPLE_ALLOWED) | grep -qx '$*'; then \
		printf "$(C_RED)BŁĄD: Cel '%s' dotyczy całego repozytorium/AMU, nie katalogu example/.$(C_RESET)\n" "$*"; exit 1; \
	fi; \
	if [ ! -f example/alire.toml ]; then \
		printf "$(C_RED)BŁĄD: Brak katalogu example/ — uruchom najpierw: make init-example$(C_RESET)\n"; exit 1; \
	fi; \
	$(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 SCOPE=example $*


## workflow-library: Przewodnik cyklu życia Biblioteki + example/ (Alias: wfl)
workflow-library wfl:
	$(call print_banner,make workflow-library)
	@printf "$(C_BLUE)=== CYKL ŻYCIA BIBLIOTEKI + PODPROJEKTU example/ ===$(C_RESET)\n\n"
	@printf "$(C_GREEN)[1/4] Rozwój biblioteki:$(C_RESET) make check -> make build -> make test\n"
	@printf "$(C_GREEN)[2/4] Test integracyjny:$(C_RESET) make example-build -> make example-run\n"
	@printf "$(C_GREEN)[3/4] Bramka jakości   :$(C_RESET) make verify && make example-verify\n"
	@printf "$(C_GREEN)[4/4] Paczka i wydanie :$(C_RESET) make stats -> make package -> make release LEVEL=patch\n"

## workflow-library-test: 4 poziomy testów Biblioteki i example/ (Alias: wflt)
workflow-library-test wflt:
	$(call print_banner,make workflow-library-test)
	@printf "$(C_BLUE)=== 4 POZIOMY TESTOWANIA BIBLIOTEKI + example/ ===$(C_RESET)\n\n"
	@printf "$(C_CYAN)L1 (szybka pętla):$(C_RESET) make syntax && make test && make example-run\n"
	@printf "$(C_CYAN)L2 (przed commit):$(C_RESET) make test-all && make example-test-aunit\n"
	@printf "$(C_CYAN)L3 (przed main)  :$(C_RESET) make verify && make example-verify\n"
	@printf "$(C_CYAN)L4 (audyt wydania):$(C_RESET) make verify && make prove-l3 && make coverage && make stats\n"

.PHONY: init-example help-example workflow-library wfl workflow-library-test wflt
