<!--
================================================================================
PROJECT:          Ada Makefile Utils Framework (AMU Builder)
AUTHOR:           PyCoder Gabryl
EMAIL:            pycoder.gabryl@gmail.com
GITHUB:           https://github.com/PyCoder-Gabryl/ada-makefile-utils
LICENSE:          Apache License 2.0
--------------------------------------------------------------------------------
DESCRIPTION:      Konwencje commitów i wersjonowanie SemVer dla AMU.
--------------------------------------------------------------------------------
PATH:             pl/amu/misc/commit.md
CREATED:          2026-12-14
================================================================================
-->

# Conventional Commits & Semantic Versioning (SemVer)

<p align="center">
  <a href="https://www.conventionalcommits.org/"><img src="https://img.shields.io/badge/Conventional-Commits-blue.svg?style=for-the-badge" alt="Conventional Commits"></a>
  <a href="https://semver.org/"><img src="https://img.shields.io/badge/SemVer-2.0.0-teal.svg?style=for-the-badge" alt="SemVer"></a>
</p>

**Conventional Commits** to ustandaryzowany format wiadomości w systemie kontroli
wersji Git. Pozwala na czytelne rejestry zmian (*Changelog*) oraz spójne
wersjonowanie projektu zgodnie ze standardem **Semantic Versioning (SemVer)**.

---

## 1. Budowa wiadomości commitu

Składnia pojedynczej wiadomości wygląda następująco:

```text
<prefiks>: <krótki_opis_zmiany>

[opcjonalna_treść_rozwinięcia]

[opcjonalna_stopka]
```

### Przykłady zgodne z hookiem `commit-msg`:

* `add: parser konfiguracji TOML z fallbackiem w src/configs`
* `fix: obsługa pustego wejścia w module parsera`
* `docs: aktualizacja instrukcji uruchomienia w README`
* `refactor: wydzielenie czystej logiki domenowej do src/core`

---

## 2. Tabela prefiksów commitów i wpływ na wersję (SemVer)

Standard **SemVer** zapisujemy w formacie **`MAJOR.MINOR.PATCH`** (np. `0.1.0`).

| Prefiks      | Znaczenie                | Zastosowanie w projekcie Ada / AMU                                      | Wpływ na SemVer |
|:-------------|:-------------------------|:------------------------------------------------------------------------|:----------------|
| **`add`**    | *Add / Feature*          | Dodanie nowego modułu, funkcji lub zasobu do projektu.                  | **MINOR**       |
| **`fix`**    | *Bug Fix*                | Naprawa błędu w kodzie, kontraktach SPARK lub testach.                  | **PATCH**       |
| **`docs`**   | *Documentation*          | Modyfikacja dokumentacji (`README`, `ROADMAP`, komentarze, `doc/`).     | Brak            |
| **`test`**   | *Testing*                | Dodanie lub poprawa testów jednostkowych AUnit w `tests/`.              | Brak            |
| **`refactor`** | *Refactoring*          | Przebudowa struktury kodu bez zmiany jego zachowania zewnętrznego.      | Brak            |
| **`style`**  | *Formatting*             | Formatowanie (`make format` / `gnatpp`), 3 spacje, szerokość linii.     | Brak            |
| **`perf`**   | *Performance*            | Optymalizacja wydajności lub ograniczenie zużycia stosu/pamięci.        | Brak            |
| **`build`**  | *Build System*           | Zmiany w `Makefile`, `*.gpr`, `alire.toml` oraz konfiguracjach `.adc`.  | Brak            |
| **`ci`**     | *Continuous Integration* | Zmiany w `.github/workflows/ci.yml` lub hookach Git.                    | Brak            |
| **`chore`**  | *Chore*                  | Rutynowe porządki poza kodem (np. `.gitignore`, `.editorconfig`).       | Brak            |
| **`revert`** | *Revert*                 | Cofnięcie zmian wprowadzonych przez wcześniejszy commit.                | Zależny         |
| **`release`**| *Release*                | Wydanie nowej wersji (`make release LEVEL=patch|minor|major`).          | Zależny         |
| **`bump`**   | *Version Bump*           | Podbicie numeru wersji w `VERSION`, `alire.toml` i `.cz.toml`.          | Techniczny      |

---

## 3. Zasady Semantic Versioning (SemVer)

1. **`MAJOR` (wersja główna):** podbijana przy zmianach łamiących wsteczną kompatybilność.
2. **`MINOR` (wersja mniejsza):** podbijana przy dodaniu nowej funkcjonalności bez psucia API.
3. **`PATCH` (poprawka):** podbijana przy naprawach błędów wstecznie kompatybilnych.

---

## 4. Ściągawka skrótów JetBrains (macOS)

* **`Cmd + K`** — otwórz okno Commit.
* **`Cmd + Enter`** — zatwierdź commit (gdy fokus jest w oknie Commit).
* **`Cmd + Option + K`** — wykonaj Commit i przejdź do okna Push.
* **`Option + F12`** — otwórz / zamknij wbudowany terminal.
* **`Cmd + Shift + O`** — szybkie otwieranie dowolnego pliku (w tym ukrytych).
* **`Cmd + Shift + K`** — wyślij commity na zdalne repozytorium (*Push*).

---

## 5. 7 nawyków pracy z Git (Terminal + IntelliJ IDEA / CLion)

1. **Atomowe commity (`git add -p`):** wybierasz pojedyncze fragmenty zmian (w IDEA: `Cmd + K` -> checkboxy w podglądzie diffu).
2. **Szukanie regresji (`git bisect`):** szybko wskazuje winny commit (w IDEA: zakładka Git `Cmd + 9` + terminal `Opt + F12`).
3. **Bezpieczne cofanie (`restore` / `reset` / `revert`):** plik roboczy `git restore <plik>` (`Cmd + Opt + Z`); lokalny commit `git reset --soft HEAD~1`; wysłany commit `git revert <hash>`.
4. **Siatka bezpieczeństwa (`git reflog`):** odzyskiwanie commitów po błędnym `reset`/`rebase`.
5. **Porządkowanie historii (`git rebase -i HEAD~n`):** łączenie brudnych commitów WIP (w IDEA: `Cmd + 9` -> *Interactively Rebase from Here*).
6. **Świadome pobieranie (`make git-fetch`):** najpierw podgląd nowych commitów z GitHuba bez zmian w plikach, potem `make git-getsync`.
7. **Szybkie śledztwo (`git blame`, `git log --grep`):** w IDEA prawy klik na numerach linii -> *Annotate with Git Blame*.
