#!/usr/bin/env bash
#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Asystent weryfikacji i konfiguracji połączenia SSH z GitHub.
#  -----------------------------------------------------------------------------
#  PATH:             amu-engine/pl/engine/scripts/amu-gh-ssh.sh
#  CREATED:          2026-12-22
#  =============================================================================
set -uo pipefail

C_P="\033[1;35m" C_G="\033[1;32m" C_Y="\033[33m" C_R="\033[31m" C_GR="\033[90m" C_Z="\033[0m"

test_ssh() {
    local out
    out="$(ssh -o BatchMode=yes -o ConnectTimeout=5 -o StrictHostKeyChecking=accept-new -T git@github.com 2>&1 || true)"
    printf '%s' "$out" | grep -qi "successfully authenticated"
}

if test_ssh; then
    printf "  ${C_G}[OK]${C_Z} Połączenie SSH z GitHubem działa.\n"
    exit 0
fi

printf "\n  ${C_Y}! Brak działającego połączenia SSH z GitHubem (git@github.com).${C_Z}\n"
while true; do
    printf "${C_P}Czy chcesz teraz skonfigurować klucz SSH ${C_GR}(instrukcja krok po kroku)${C_P}? ${C_G}[T/n]: ${C_Z}"
    if ! read -r ans; then [[ -t 0 ]] && { printf "\nPrzerwano (Ctrl+D).\n"; exit 130; } || { ans="t"; break; }; fi
    case "$ans" in
        ""|t|T|tak|Tak|y|Y|yes) break ;;
        n|N|nie|Nie|no|No) printf "  ${C_GR}Pominięto konfigurację SSH — możesz to zrobić później: make gh-repo${C_Z}\n"; exit 1 ;;
        *) printf "  ${C_Y}Wpisz t/tak/y/yes lub n/nie/no.${C_Z}\n" ;;
    esac
done

mkdir -p "$HOME/.ssh" && chmod 700 "$HOME/.ssh"
PUB=""
for k in "$HOME/.ssh/id_ed25519.pub" "$HOME/.ssh/id_rsa.pub"; do
    [[ -f "$k" ]] && { PUB="$k"; break; }
done
if [[ -z "$PUB" ]]; then
    printf "${C_P}Podaj adres e-mail do nowego klucza SSH: ${C_Z}"
    if ! read -r em; then [[ -t 0 ]] && { printf "\nPrzerwano / Aborted (Ctrl+D).\n"; exit 130; } || em=""; fi
    ssh-keygen -t ed25519 -C "${em:-github}" -f "$HOME/.ssh/id_ed25519" || exit 1
    chmod 600 "$HOME/.ssh/id_ed25519"
    PUB="$HOME/.ssh/id_ed25519.pub"
fi
if [[ "$(uname -s)" == "Darwin" ]]; then
    ssh-add --apple-use-keychain "${PUB%.pub}" >/dev/null 2>&1 || ssh-add "${PUB%.pub}" >/dev/null 2>&1 || true
else
    ssh-add "${PUB%.pub}" >/dev/null 2>&1 || true
fi
if command -v pbcopy >/dev/null 2>&1; then
    pbcopy < "$PUB"
    printf "\n  ${C_G}[OK]${C_Z} Skopiowano klucz publiczny do schowka (${PUB}).\n"
elif command -v xclip >/dev/null 2>&1; then
    xclip -selection clipboard < "$PUB"
    printf "\n  ${C_G}[OK]${C_Z} Skopiowano klucz publiczny do schowka (${PUB}).\n"
fi
printf "\n  ${C_GR}Twój klucz publiczny:${C_Z}\n  %s\n\n" "$(cat "$PUB")"
printf "  1. Otwórz: https://github.com/settings/ssh/new\n"
printf "  2. Title: np. %s | Key type: Authentication Key (nie Signing Key!)\n" "$(hostname -s)"
printf "  3. W pole Key wklej klucz (Cmd+V) i kliknij 'Add SSH key'.\n\n"

for try in 1 2; do
    printf "${C_P}Wciśnij [Enter], gdy dodasz klucz na stronie GitHuba...${C_Z}"
    read -r _ || true
    if test_ssh; then
        printf "  ${C_G}[OK] Połączenie SSH z GitHubem działa!${C_Z}\n"
        exit 0
    fi
    printf "  ${C_R}[!] Nadal brak autoryzacji SSH.${C_Z}\n"
    printf "  ${C_GR}Sprawdź: Key type = Authentication Key, chmod 700 ~/.ssh, chmod 600 ~/.ssh/id_ed25519,\n"
    printf "  ssh-add ~/.ssh/id_ed25519 oraz czy sieć nie blokuje portu 22.${C_Z}\n"
    if [[ "$try" -eq 1 ]]; then
        while true; do
            printf "${C_P}Spróbować sprawdzić połączenie jeszcze raz? ${C_G}[t/N]: ${C_Z}"
            if ! read -r again; then [[ -t 0 ]] && { printf "\nPrzerwano / Aborted (Ctrl+D).\n"; exit 130; } || { again="n"; break; }; fi
            case "$again" in
                t|T|tak|Tak|y|Y|yes) break ;;
                ""|n|N|nie|Nie|no|No) break 2 ;;
                *) printf "  ${C_Y}Wpisz t/tak/y/yes lub n/nie/no.${C_Z}\n" ;;
            esac
        done
    fi
done
printf "  ${C_Y}Nie udało się potwierdzić połączenia SSH — kontynuuję instalator.${C_Z}\n"
exit 1
