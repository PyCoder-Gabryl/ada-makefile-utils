#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Moduł zarządzania frameworkiem AMU w zainstalowanym projekcie.
#  -----------------------------------------------------------------------------
#  PATH:             pl/amu/tools/08-amu.mk
#  CREATED:          2026-12-14
#  =============================================================================

## amu-status: Pokazuje wersję, ustawienia, sumy SHA-256 i sprawdza aktualizację na GH
amu-status:
	$(call print_banner,make amu-status)
	@printf "$(C_BLUE)==> Sprawdzanie statusu i integralności frameworka AMU...$(C_RESET)\n"
	@printf "  Wersja zainstalowana AMU : %s\n" "$(AMU_VERSION)"
	@if [ -f "$(AMU_DIR)/.amu-meta" ]; then \
		sed 's/^/  Konfiguracja metadanych   : /' "$(AMU_DIR)/.amu-meta"; \
	fi
	@printf "  Weryfikacja integralności plików narzędziowych...\n"
	@if [ -f "$(AMU_DIR)/.amu-checksums" ]; then \
		if (cd "$(AMU_DIR)" && { command -v shasum >/dev/null 2>&1 && shasum -a 256 -c .amu-checksums >/dev/null 2>&1 || sha256sum -c .amu-checksums >/dev/null 2>&1; }); then \
			printf "  $(C_GREEN)[OK] Wszystkie pliki narzędziowe zgodne z sumami kontrolnymi "; \
			printf "SHA-256.$(C_RESET)\n"; \
		else \
			printf "  $(C_YELLOW)[UWAGA] Wykryto lokalne modyfikacje w plikach "; \
			printf "narzędziowych.$(C_RESET)\n"; \
		fi; \
	else \
		printf "  $(C_GRAY)[Brak pliku .amu-checksums — pomijam sprawdzanie sum]$(C_RESET)\n"; \
	fi
	@if [ -f "$(AMU_SCRIPTS_DIR)/amu-check-update.py" ] && command -v python3 >/dev/null 2>&1; then \
		python3 "$(AMU_SCRIPTS_DIR)/amu-check-update.py" --project-dir "$(CURDIR)" --mode status; \
	fi

## amu-update: Aktualizuje pliki narzędziowe AMU z GitHuba (Alias: amu-upgrade, opcja FORCE=1)
amu-update amu-upgrade:
	$(call print_banner,make amu-update)
	@if [ -z "$$AMU_DELEGATED" ] && [ -z "$(SRC)" ] && command -v amu >/dev/null 2>&1 && [ -f "$$HOME/.amu/amu-builder/amu-migrate.py" ]; then \
		AMU_DELEGATED=1 exec amu update "$(CURDIR)" $(if $(filter 1,$(DRY)),--dry-run,) $(if $(filter 1,$(FORCE)),--force,); \
	fi
	@printf "$(C_BLUE)==> Aktualizacja frameworka AMU z repozytorium GitHub...$(C_RESET)\n"
	@printf "    $(C_GRAY)Porównuje wersję, pobiera aktualizację do /tmp i chroni kod w "; \
	printf "src/$(C_RESET)\n"
	@SDIR="$(AMU_SCRIPTS_DIR)"; [ -d "$$SDIR" ] || SDIR="$(CURDIR)/amu-builder"; \
	if [ -f "$$SDIR/amu-update.sh" ]; then \
		AMU_FORCE_UPDATE="$${AMU_FORCE_UPDATE:-$(FORCE)}" bash "$$SDIR/amu-update.sh" "$(CURDIR)" "$(SRC)"; \
	else \
		printf "$(C_RED)Błąd: Brak skryptu amu-update.sh w %s$(C_RESET)\n" "$$SDIR"; exit 1; \
	fi

## amu-reinstall: Reinstaluje AMU lub zmienia wersję językową (pl <-> en) w projekcie
amu-reinstall:
	$(call print_banner,make amu-reinstall)
	@printf "$(C_BLUE)==> Reinstalacja / zmiana języka narzędzi AMU w bieżącym "; \
	printf "projekcie...$(C_RESET)\n"
	@SDIR="$(AMU_SCRIPTS_DIR)"; [ -d "$$SDIR" ] || SDIR="$(CURDIR)/amu-builder"; \
	if [ -f "$$SDIR/amu-reinstall.sh" ]; then \
		bash "$$SDIR/amu-reinstall.sh" "$(CURDIR)"; \
	else \
		printf "$(C_RED)Błąd: Brak skryptu amu-reinstall.sh w %s$(C_RESET)\n" "$$SDIR"; exit 1; \
	fi

## amu-config-update: Konfiguruje interwał sprawdzania aktualizacji (7/14/30 dni/off)
amu-config-update:
	$(call print_banner,make amu-config-update)
	@SDIR="$(AMU_SCRIPTS_DIR)"; [ -d "$$SDIR" ] || SDIR="$(CURDIR)/amu-builder"; \
	if [ -f "$$SDIR/amu-config-update.py" ] && command -v python3 >/dev/null 2>&1; then \
		python3 "$$SDIR/amu-config-update.py" --project-dir "$(CURDIR)"; \
	else \
		printf "$(C_RED)Błąd: Brak skryptu amu-config-update.py w %s$(C_RESET)\n" "$$SDIR"; exit 1; \
	fi

## amu-workhelp: Wyjaśnia 3 tryby pracy AMU (copy/clone, install, update) (Alias: amu-how)
amu-workhelp amu-how:
	$(call print_banner,make amu-workhelp)
	@SDIR="$(AMU_SCRIPTS_DIR)"; [ -d "$$SDIR" ] || SDIR="$(CURDIR)/amu-engine/pl/engine/scripts"; \
	bash "$$SDIR/amu-workhelp.sh"

## amu-self-test: Autotest silnika AMU Engine i audyt modyfikacji (Alias: amu-test)
amu-self-test amu-test:
	$(call print_banner,make amu-self-test)
	@SDIR="$(AMU_SCRIPTS_DIR)"; [ -d "$$SDIR" ] || SDIR="$(CURDIR)/amu-engine/pl/engine/scripts"; \
	if [ -f "$$SDIR/amu-engine-test.py" ] && command -v python3 >/dev/null 2>&1; then \
		python3 "$$SDIR/amu-engine-test.py" --project-dir "$(CURDIR)"; \
	else \
		printf "$(C_RED)Błąd: Brak skryptu amu-engine-test.py w %s$(C_RESET)\n" "$$SDIR"; exit 1; \
	fi

## amu-info: Raport o środowisku, projekcie i silniku (zapis w dump-txt/reports/)
amu-info:
	$(call print_banner,make amu-info)
	@SDIR="$(AMU_SCRIPTS_DIR)"; [ -d "$$SDIR" ] || SDIR="$(CURDIR)/amu-engine/pl/engine/scripts"; \
	if [ -f "$$SDIR/amu-info.py" ] && command -v python3 >/dev/null 2>&1; then \
		python3 -B "$$SDIR/amu-info.py" --target-dir "$(CURDIR)" \
			$(if $(OUT),--out "$(OUT)"); \
	else \
		printf "$(C_RED)Błąd: Brak skryptu amu-info.py w %s$(C_RESET)\n" "$$SDIR"; exit 1; \
	fi

## amu-doctor: Diagnostyka samego silnika AMU Engine, modułów i sum kontrolnych
amu-doctor:
	$(call print_banner,make amu-doctor)
	@SDIR="$(AMU_SCRIPTS_DIR)"; [ -d "$$SDIR" ] || SDIR="$(CURDIR)/amu-engine/pl/engine/scripts"; \
	if [ -f "$$SDIR/amu-doctor.sh" ]; then \
		bash "$$SDIR/amu-doctor.sh" "$(CURDIR)"; \
	else \
		printf "$(C_RED)Błąd: Brak skryptu amu-doctor.sh w %s$(C_RESET)\n" "$$SDIR"; exit 1; \
	fi

## amu-clone amu-new: Klonuje AMU do nowego projektu z poziomu Engine (DEST=ścieżka)
amu-clone amu-new:
	$(call print_banner,make amu-clone)
	@SDIR="$(AMU_SCRIPTS_DIR)"; [ -d "$$SDIR" ] || SDIR="$(CURDIR)/amu-engine/pl/engine/scripts"; \
	bash "$$SDIR/amu-clone.sh" "$(DEST)"


## amu-global-install: Instaluje lub odświeża globalne CLI 'amu' i cache ~/.amu/
amu-global-install:
	$(call print_banner,make amu-global-install)
	@BIN_DIR="$${BIN_DIR:-$$HOME/.local/bin}"; CACHE="$$HOME/.amu"; \
	mkdir -p "$$BIN_DIR" "$$CACHE/amu-builder" "$$CACHE/amu-engine"; \
	TMP_G="$$(mktemp -d /tmp/amu-glob-XXXXXX)"; \
	trap 'rm -rf "$$TMP_G"' EXIT; \
	if GIT_TERMINAL_PROMPT=0 git clone --depth=1 https://github.com/PyCoder-Gabryl/ada-makefile-utils.git "$$TMP_G/repo" >/dev/null 2>&1; then \
		cp -Rf "$$TMP_G/repo/amu-engine/"* "$$CACHE/amu-engine/"; \
		cp -Rf "$$TMP_G/repo/amu-builder/"* "$$CACHE/amu-builder/"; \
		cp -f "$$TMP_G/repo/Makefile" "$$TMP_G/repo/VERSION" "$$CACHE/"; \
		[ -d "$$TMP_G/repo/docs" ] && { rm -rf "$$CACHE/docs"; cp -Rf "$$TMP_G/repo/docs" "$$CACHE/docs"; }; \
		cp -f "$$TMP_G/repo/amu-builder/amu.sh" "$$BIN_DIR/amu"; \
	elif [ -f "$$CACHE/amu-builder/amu.sh" ]; then \
		cp -f "$$CACHE/amu-builder/amu.sh" "$$BIN_DIR/amu"; \
	else \
		printf "$(C_RED)Błąd: Brak sieci i brak cache ~/.amu/amu-builder/amu.sh.$(C_RESET)\n"; exit 1; \
	fi; \
	chmod +x "$$BIN_DIR/amu" "$$CACHE/amu-builder/"*.sh "$$CACHE/amu-builder/"*.py 2>/dev/null || true; \
	printf "$(C_GREEN)==> Zainstalowano globalne CLI: %s/amu (v%s)$(C_RESET)\n" "$$BIN_DIR" "$$(cat "$$CACHE/VERSION" 2>/dev/null || echo "3.9.1")"

## amu-global-uninstall: Usuwa globalne CLI 'amu' i cache ~/.amu/ z komputera
amu-global-uninstall:
	$(call print_banner,make amu-global-uninstall)
	@BIN_P="$${BIN_DIR:-$$HOME/.local/bin}/amu"; CACHE="$$HOME/.amu"; \
	printf "$(C_YELLOW)UWAGA: Usunie globalne CLI (%s) oraz cache (%s).$(C_RESET)\n" "$$BIN_P" "$$CACHE"; \
	if [ "$(CONFIRM)" != "1" ]; then \
		printf "\033[1;35mAby potwierdzić usunięcie, wpisz KASUJ lub DELETE: \033[0m"; if ! read -r _c; then printf "\nPrzerwano / Aborted (Ctrl+D).\n"; exit 130; fi; \
		if [ "$$_c" != "KASUJ" ] && [ "$$_c" != "DELETE" ]; then printf "Anulowano.\n"; exit 0; fi; \
	fi; \
	rm -f "$$BIN_P"; rm -rf "$$CACHE"; \
	printf "$(C_GREEN)==> Usunięto globalne CLI 'amu' oraz ~/.amu/.$(C_RESET)\n"

## amu-docs: Przegląda i wyświetla w terminalu poradniki z amu/misc/ (FILE=nazwa, alias: amu-guides)
amu-docs amu-guides:
	$(call print_banner,make amu-docs)
	@MDIR="$(AMU_MISC_DIR)"; \
	if [ ! -d "$$MDIR" ]; then printf "$(C_RED)Brak katalogu amu/misc/.$(C_RESET)\n"; exit 1; fi; \
	PAGER_CMD="cat"; [ -t 1 ] && command -v less >/dev/null 2>&1 && PAGER_CMD="less -RFX"; \
	if [ -n "$(FILE)" ]; then \
		F="$$MDIR/$(FILE)"; [ -f "$$F" ] || { printf "$(C_RED)Brak pliku: %s$(C_RESET)\n" "$$F"; exit 1; }; \
		if command -v bat >/dev/null 2>&1; then bat --paging=always "$$F"; else $$PAGER_CMD "$$F"; fi; \
		exit 0; \
	fi; \
	if [ -t 0 ] && [ -t 1 ] && command -v fzf >/dev/null 2>&1; then \
		ch=$$(find "$$MDIR" -maxdepth 1 -type f -name "*.md" | sort | xargs -n1 basename | \
			fzf --prompt="Dokumentacja amu/misc/ > " --height=70% --reverse \
			--preview-window=right:70%:wrap --preview "cat '$$MDIR/'{}"); \
		[ -n "$$ch" ] && { if command -v bat >/dev/null 2>&1; then bat --paging=always "$$MDIR/$$ch"; else $$PAGER_CMD "$$MDIR/$$ch"; fi; }; \
	else \
		printf "$(C_BLUE)=== DOKUMENTACJA AMU W amu/misc/ ===$(C_RESET)\n"; \
		ls -1 "$$MDIR"/*.md 2>/dev/null | xargs -n1 basename | nl -w2 -s". "; \
		printf "\n$(C_GRAY)Użycie: make amu-docs FILE=<nazwa.md> (np. FILE=GUIDE_GNATDOC.md)$(C_RESET)\n"; \
	fi

.PHONY: amu-status amu-update amu-upgrade amu-reinstall amu-config-update amu-workhelp amu-how amu-self-test amu-test amu-info amu-doctor amu-clone amu-new amu-global-install amu-global-uninstall amu-docs amu-guides
