#!/usr/bin/env bash
#  =============================================================================
#  PROJECT:          Ada Makefile Utils Framework (AMU Builder)
#  AUTHOR:           PyCoder Gabryl
#  EMAIL:            pycoder.gabryl@gmail.com
#  GITHUB:           https://github.com/PyCoder-Gabryl
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Interactive GitHub SSH connection checker and setup assistant.
#  -----------------------------------------------------------------------------
#  PATH:             amu-engine/en/engine/scripts/amu-gh-ssh.sh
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
    printf "  ${C_G}[OK]${C_Z} GitHub SSH connection works.\n"
    exit 0
fi

printf "\n  ${C_Y}! No working GitHub SSH connection (git@github.com).${C_Z}\n"
while true; do
    printf "${C_P}Configure SSH key now ${C_GR}(step-by-step guide)${C_P}? ${C_G}[Y/n]: ${C_Z}"
    if ! read -r ans; then [[ -t 0 ]] && { printf "\nAborted (Ctrl+D).\n"; exit 130; } || { ans="y"; break; }; fi
    case "$ans" in
        ""|t|T|tak|Tak|y|Y|yes) break ;;
        n|N|nie|Nie|no|No) printf "  ${C_GR}Skipped SSH setup — run later: make gh-repo${C_Z}\n"; exit 1 ;;
        *) printf "  ${C_Y}Enter y/yes/t/tak or n/no/nie.${C_Z}\n" ;;
    esac
done

mkdir -p "$HOME/.ssh" && chmod 700 "$HOME/.ssh"
PUB=""
for k in "$HOME/.ssh/id_ed25519.pub" "$HOME/.ssh/id_rsa.pub"; do
    [[ -f "$k" ]] && { PUB="$k"; break; }
done
if [[ -z "$PUB" ]]; then
    printf "${C_P}Enter email for the new SSH key: ${C_Z}"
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
    printf "\n  ${C_G}[OK]${C_Z} Copied public key to clipboard (${PUB}).\n"
elif command -v xclip >/dev/null 2>&1; then
    xclip -selection clipboard < "$PUB"
    printf "\n  ${C_G}[OK]${C_Z} Copied public key to clipboard (${PUB}).\n"
fi
printf "\n  ${C_GR}Your public key:${C_Z}\n  %s\n\n" "$(cat "$PUB")"
printf "  1. Open: https://github.com/settings/ssh/new\n"
printf "  2. Title: np. %s | Key type: Authentication Key (not Signing Key!)\n" "$(hostname -s)"
printf "  3. Paste the key into 'Key' and click 'Add SSH key'.\n\n"

for try in 1 2; do
    printf "${C_P}Press [Enter] once you added the key on GitHub...${C_Z}"
    read -r _ || true
    if test_ssh; then
        printf "  ${C_G}[OK] GitHub SSH authentication succeeded!${C_Z}\n"
        exit 0
    fi
    printf "  ${C_R}[!] SSH authentication still failed.${C_Z}\n"
    printf "  ${C_GR}Check: Key type = Authentication Key, chmod 700 ~/.ssh, chmod 600 ~/.ssh/id_ed25519,\n"
    printf "  ssh-add ~/.ssh/id_ed25519, and port 22 firewall rules.${C_Z}\n"
    if [[ "$try" -eq 1 ]]; then
        while true; do
            printf "${C_P}Retry SSH check now? ${C_G}[y/N]: ${C_Z}"
            if ! read -r again; then [[ -t 0 ]] && { printf "\nPrzerwano / Aborted (Ctrl+D).\n"; exit 130; } || { again="n"; break; }; fi
            case "$again" in
                t|T|tak|Tak|y|Y|yes) break ;;
                ""|n|N|nie|Nie|no|No) break 2 ;;
                *) printf "  ${C_Y}Enter y/yes/t/tak or n/no/nie.${C_Z}\n" ;;
            esac
        done
    fi
done
printf "  ${C_Y}Could not verify SSH connection — continuing installer.${C_Z}\n"
exit 1
