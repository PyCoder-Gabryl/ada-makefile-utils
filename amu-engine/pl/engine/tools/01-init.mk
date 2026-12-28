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

## setup-project: Inicjalizuje strukturę nowego projektu Ady (CLI/TUI/GUI/SPARK/Biblioteka)
setup-project:
	$(call print_banner,make setup-project)
	@SDIR="$(AMU_SCRIPTS_DIR)"; [ -d "$$SDIR" ] || SDIR="$(CURDIR)/amu-engine/pl/engine/scripts"; \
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
		printf "$(C_RED)BŁĄD: Wymagany python3 i amu/scripts/amu-setup.py.$(C_RESET)\n"; exit 1; \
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
		_ssh_out="$$(ssh -o BatchMode=yes -o ConnectTimeout=5 -o StrictHostKeyChecking=accept-new -T git@github.com 2>&1 || true)"; \
		if printf '%s' "$$_ssh_out" | grep -qi "successfully authenticated"; then printf "  $(C_GREEN)Status SSH : [OK] połączenie z GitHubem aktywne$(C_RESET)\n"; else printf "  $(C_YELLOW)Status SSH : [!] brak połączenia — po wybraniu 't' uruchomię asystenta SSH$(C_RESET)\n"; fi; \
		while true; do \
			printf "\n$(C_CYAN)Czy chcesz utworzyć zdalne repozytorium na GitHubie (gh repo create via SSH)? [t/N]: $(C_RESET)"; \
			if ! read -r make_gh; then [ -t 0 ] && { printf "\nPrzerwano / Aborted (Ctrl+D).\n"; exit 130; } || make_gh=""; fi; \
			case "$$make_gh" in \
				t|T|tak|Tak|y|Y|yes) $(MAKE) --no-print-directory AMU_BANNER_SHOWN=1 gh-repo; break ;; \
				""|n|N|nie|Nie|no|No) printf "      • Pominięto tworzenie repozytorium GitHub (możesz później: make gh-repo) $(C_YELLOW)[pominięto]$(C_RESET)\n"; break ;; \
				*) printf "$(C_YELLOW)  Wpisz t/tak/y/yes lub n/nie/no.$(C_RESET)\n" ;; \
			esac; \
		done; \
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
		printf -- "-> Repozytorium %s/%s już istnieje na GitHubie.\n" "$$U" "$$R"; \
	else \
		printf -- "-> Tworzenie repozytorium %s/%s na GitHubie...\n" "$$U" "$$R"; \
		gh repo create "$$R" --$(REPO_VISIBILITY) || exit 1; \
	fi; \
	git remote remove origin 2>/dev/null || true; \
	git remote add origin "git@github.com:$$U/$$R.git"; \
	git push -u origin main || printf "$(C_YELLOW)Wskazówka: Wykonaj najpierw commit w projekcie przed push.$(C_RESET)\n"

## git-reset: Usuwa .git i cofa wersję do 0.1.0 (wymaga potwierdzenia KASUJ)
git-reset:
	$(call print_banner,make git-reset)
	@if [ "$(CONFIRM)" != "1" ]; then \
		printf "$(C_YELLOW)UWAGA: ta operacja usunie historię .git i cofnie VERSION do 0.1.0.$(C_RESET)\n"; \
		printf "\033[1;35mAby potwierdzić, wpisz KASUJ lub DELETE: \033[0m"; if ! read -r _c; then printf "\nPrzerwano / Aborted (Ctrl+D).\n"; exit 130; fi; \
		if [ "$$_c" != "KASUJ" ] && [ "$$_c" != "DELETE" ]; then printf "Anulowano.\n"; exit 0; fi; \
	fi
	@$(RM) .git
	@printf "0.1.0\n" > VERSION
	@printf "$(C_GREEN)==> Repozytorium .git usunięte, VERSION cofnięte do 0.1.0.$(C_RESET)\n"

## header-ada: Uruchamia generator nagłówków plików Ada (FILE=ścieżka)
header-ada:
	@printf "$(C_BLUE)==> Generator 80-znakowego nagłówka dla pliku .ads/.adb$(C_RESET)\n"
	@SDIR="$(AMU_SCRIPTS_DIR)"; [ -d "$$SDIR" ] || SDIR="$(CURDIR)/amu-engine/pl/engine/scripts"; \
	AUTHOR="$(AUTHOR)" EMAIL="$(EMAIL)" GITHUB_URL="$(GITHUB_URL)" LICENSE="$(LICENSE)" \
	bash "$$SDIR/header-ada.sh" "$(CURDIR)" "$(FILE)"


## ide-setup: Konfiguruje profile IDE (10 edytorów) i wtyczki
ide-setup:
	$(call print_banner,make ide-setup)
	@SDIR="$(AMU_SCRIPTS_DIR)"; [ -d "$$SDIR" ] || SDIR="$(CURDIR)/amu-engine/pl/engine/scripts"; \
	LANG_V="$$(grep '^LANG=' "$(AMU_DIR)/.amu-meta" 2>/dev/null | cut -d= -f2 || echo "pl")"; \
	IDE_ARG="$(IDE)"; AUTO_F=""; [ "$(AUTO)" = "1" ] && AUTO_F="--non-interactive"; \
	if command -v python3 >/dev/null 2>&1 && [ -f "$$SDIR/amu-ide.py" ]; then \
		python3 -B "$$SDIR/amu-ide.py" --project-dir "$(CURDIR)" --lang "$$LANG_V" \
			--mode project-setup $${IDE_ARG:+--ide "$$IDE_ARG"} $$AUTO_F || { _rc=$$?; [ $$_rc -eq 130 ] && exit 0 || exit $$_rc; }; \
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

.PHONY: setup-project git-init gh-repo git-reset header-ada ide-setup update-headers init-all
