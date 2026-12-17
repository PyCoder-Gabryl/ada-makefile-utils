<!--
================================================================================
PROJECT:          @PROJECT@
AUTHOR:           @AUTHOR@
EMAIL:            @EMAIL@
GITHUB:           @GITHUB@/@PROJECT_LOWER@
LICENSE:          Apache License 2.0
--------------------------------------------------------------------------------
DESCRIPTION:      Zasady współpracy, commitów i kodu w projekcie @PROJECT@.
--------------------------------------------------------------------------------
PATH:             CONTRIBUTING.md
CREATED:          @DATE@
================================================================================
-->

# Konwencje współpracy - @PROJECT@

<p align="center">
  <a href="amu/misc/commit.md"><img src="https://img.shields.io/badge/Commits-Conventional-blue.svg?style=for-the-badge" alt="Conventional Commits"></a>
  <a href="VERSION"><img src="https://img.shields.io/badge/Versioning-SemVer-teal.svg?style=for-the-badge" alt="SemVer"></a><br>
  <a href="https://learn.adacore.com/"><img src="https://img.shields.io/badge/Ada_Style-3_Spaces-blueviolet.svg?style=for-the-badge" alt="3 Spaces"></a>
  <a href="https://www.adacore.com/about-spark"><img src="https://img.shields.io/badge/SPARK_Mode-On-green.svg?style=for-the-badge" alt="SPARK Mode On"></a>
</p>

## Commity

Format: `prefiks: opis po polsku` (tryb rozkazujący, bez kropki na końcu).
Format waliduje hook `.git/hooks/commit-msg` (instaluje `make git-init`).

Dozwolone prefiksy:

| Prefiks    | Kiedy                                         |
|------------|-----------------------------------------------|
| `add`      | nowy moduł / funkcjonalność                   |
| `fix`      | poprawka błędu                                |
| `docs`     | dokumentacja (README, ROADMAP, komentarze)    |
| `test`     | testy AUnit / GNATtest                        |
| `refactor` | zmiana struktury bez zmiany zachowania        |
| `style`    | formatowanie (gnatpp), porządki               |
| `perf`     | optymalizacja                                 |
| `build`    | Makefile, GPR, alire.toml, szablony           |
| `ci`       | automatyzacja / hooki                         |
| `chore`    | rzeczy porządkowe poza kodem                  |
| `revert`   | cofnięcie commita                             |
| `release`  | podbicie wersji i tag                         |
| `bump`     | commit wersji tworzony przez hook post-commit |

Przykłady:

- `add: moduł @PROJECT_LOWER@-core-config (odczyt TOML z fallbackiem)`
- `fix: obsługa braku pliku logger.toml w src/logging`
- `docs: aktualizacja roadmapy m2`

## Wersjonowanie

- `make bump LEVEL=patch|minor|major` - ścieżka bez zależności
  (podbija VERSION + alire.toml + .cz.toml)
- `make release LEVEL=patch|minor|major` — pełny łańcuch wydania (`verify` -> `bump` -> `commit` -> `tag`)
- tagi w postaci `vX.Y.Z`

## Kod

- SPARK: `pragma SPARK_Mode (On)` w modułach dowodzonych; kontrakty Pre/Post
  na interfejsach publicznych
- 1 plik = 1 odpowiedzialność; moduły w `src/<podkatalog>`
- nowy moduł: `make new-module NAME=nazwa DIR=core`
- testy: własna uprząż AUnit w `tests/`; nowy przypadek wygeneruje
  `make new-test NAME=nazwa`
- przed commitem: `make syntax` + `make test-aunit`; przy zmianie kontraktów
  `make prove-l2`

## Autor

@AUTHOR@ <@EMAIL@>
