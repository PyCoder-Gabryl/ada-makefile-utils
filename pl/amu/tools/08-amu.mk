#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Moduł zarządzania cyklem życia samego frameworka AMU.
#  -----------------------------------------------------------------------------
#  PATH:             pl/amu/tools/08-amu.mk
#  CREATED:          2026-12-14
#  =============================================================================

# MSG
MSG_AMU_STATUS    := ==> Sprawdzanie statusu i integralności frameworka AMU...
MSG_AMU_UPDATE    := ==> Aktualizacja frameworka AMU z repozytorium GitHub...
MSG_AMU_REINSTALL := ==> Reinstalacja narzędzi AMU w bieżącym projekcie...
MSG_AMU_CLONE     := ==> Klonowanie instalatora AMU do nowego katalogu...
# MSG END

## amu-status: Wyświetla wersję, język, sumy kontrolne SHA-256 i stan aktualizacji AMU
amu-status:
	$(call print_banner,make amu-status)
	@echo "$(C_BLUE)$(MSG_AMU_STATUS)$(C_RESET)"
	@printf "  Wersja zainstalowana AMU : %s\n" "$(AMU_VERSION)"
	@if [ -f "$(AMU_DIR)/.amu-meta" ]; then \
		cat "$(AMU_DIR)/.amu-meta" | sed 's/^/  Konfiguracja metadanych   : /'; \
	fi
	@echo "  Weryfikacja integralności plików narzędziowych..."
	@if [ -f "$(AMU_DIR)/.amu-checksums" ]; then \
		(cd "$(AMU_DIR)" && shasum -a 256 -c .amu-checksums 2>/dev/null) && \
			echo "  $(C_GREEN)[OK] Wszystkie pliki narzędziowe zgodne z sumami kontrolnymi.$(C_RESET)" || \
			echo "  $(C_YELLOW)[UWAGA] Wykryto lokalne modyfikacje w plikach narzędziowych.$(C_RESET)"; \
	else \
		echo "  $(C_GRAY)[Brak pliku .amu-checksums — pomijam sprawdzanie sum]$(C_RESET)"; \
	fi

## amu-update: Aktualizuje pliki narzędziowe AMU z GitHuba przez /tmp (Alias: amu-upgrade)
amu-update amu-upgrade:
	$(call print_banner,make amu-update)
	@echo "$(C_BLUE)$(MSG_AMU_UPDATE)$(C_RESET)"
	@SDIR="$(AMU_SCRIPTS_DIR)"; [ -d "$$SDIR" ] || SDIR="$(CURDIR)/scripts"; \
	if [ -f "$$SDIR/amu-update.sh" ]; then \
		bash "$$SDIR/amu-update.sh" "$(CURDIR)" "$(SRC)"; \
	else \
		echo "$(C_YELLOW)Silnik aktualizacji zostanie wdrożony w Kroku 7.$(C_RESET)"; \
	fi

## amu-reinstall: Reinstaluje / naprawia pliki narzędziowe AMU w bieżącym katalogu
amu-reinstall:
	$(call print_banner,make amu-reinstall)
	@echo "$(C_BLUE)$(MSG_AMU_REINSTALL)$(C_RESET)"
	@SDIR="$(AMU_SCRIPTS_DIR)"; [ -d "$$SDIR" ] || SDIR="$(CURDIR)/scripts"; \
	if [ -f "$$SDIR/amu-reinstall.sh" ]; then \
		bash "$$SDIR/amu-reinstall.sh" "$(CURDIR)"; \
	else \
		echo "$(C_YELLOW)Silnik reinstalacji zostanie wdrożony w Kroku 7.$(C_RESET)"; \
	fi

## amu-clone: Klonuje czyste AMU do nowego wskazanego katalogu (DEST=/sciezka)
amu-clone:
	$(call print_banner,make amu-clone)
	@echo "$(C_BLUE)$(MSG_AMU_CLONE)$(C_RESET)"
	@SDIR="$(AMU_SCRIPTS_DIR)"; [ -d "$$SDIR" ] || SDIR="$(CURDIR)/scripts"; \
	if [ -f "$$SDIR/amu-clone.sh" ]; then \
		bash "$$SDIR/amu-clone.sh" "$(DEST)"; \
	else \
		echo "$(C_YELLOW)Silnik klonowania zostanie wdrożony w Kroku 7.$(C_RESET)"; \
	fi

.PHONY: amu-status amu-update amu-upgrade amu-reinstall amu-clone
