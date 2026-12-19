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
	@printf "$(C_BLUE)==> Aktualizacja frameworka AMU z repozytorium GitHub...$(C_RESET)\n"
	@printf "    $(C_GRAY)Porównuje wersję, pobiera aktualizację do /tmp i chroni kod w "; \
	printf "src/$(C_RESET)\n"
	@SDIR="$(AMU_SCRIPTS_DIR)"; [ -d "$$SDIR" ] || SDIR="$(CURDIR)/amu-builder"; \
	if [ -f "$$SDIR/amu-update.sh" ]; then \
		AMU_FORCE_UPDATE="$(FORCE)" bash "$$SDIR/amu-update.sh" "$(CURDIR)" "$(SRC)"; \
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

## amu-clone: Klonuje AMU do nowego projektu z poziomu Engine (DEST=sciezka)
amu-clone:
	$(call print_banner,make amu-clone)
	@SDIR="$(AMU_SCRIPTS_DIR)"; [ -d "$$SDIR" ] || SDIR="$(CURDIR)/amu-engine/pl/engine/scripts"; \
	bash "$$SDIR/amu-clone.sh" "$(DEST)"

.PHONY: amu-status amu-update amu-upgrade amu-reinstall amu-config-update amu-workhelp amu-how amu-self-test amu-test amu-info amu-doctor amu-clone
