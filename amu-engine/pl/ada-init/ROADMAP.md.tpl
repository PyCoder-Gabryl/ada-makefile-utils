<!--
================================================================================
PROJECT:          @PROJECT@
AUTHOR:           @AUTHOR@
EMAIL:            @EMAIL@
GITHUB:           @GITHUB@/@PROJECT_LOWER@
LICENSE:          Apache License 2.0
--------------------------------------------------------------------------------
DESCRIPTION:      Plan kamieni milowych projektu @PROJECT@.
--------------------------------------------------------------------------------
PATH:             ROADMAP.md
CREATED:          @DATE@
================================================================================
-->

# Roadmapa — @PROJECT@

<p align="center">
  <a href="VERSION"><img src="https://img.shields.io/badge/Version-0.1.0-brightgreen.svg?style=for-the-badge" alt="Version"></a>
  <a href="https://www.adacore.com/about-spark"><img src="https://img.shields.io/badge/SPARK-L1..L3-green.svg?style=for-the-badge" alt="SPARK"></a>
</p>

Konwencja: kamienie milowe `m0..mN`. Każdy kamień kończy się działającym
budowaniem, przechodzącymi testami AUnit oraz dowodem SPARK co najmniej poziomu 1.

## m0 — Fundament

- [x] struktura katalogów + Makefile (Ada Makefile Utils Framework — AMU)
- [x] repozytorium Git + hooki jakości (`commit-msg`, `pre-push`)
- [ ] repozytorium na GitHubie (`make gh-repo`)
- [ ] uzupełniony manifest `alire.toml` (`authors`, `licenses`, `tags`)

## m1 — Rdzeń dziedziny

- [ ] pakiet(y) w `src/core` z kontraktami `Pre`/`Post`
- [ ] testy jednostkowe AUnit dla modułów `core`
- [ ] `make prove-l2` bez czerwonych dowodów

## m2 — Rozbudowa funkcjonalna

- [ ] kolejne funkcjonalności i moduły projektu

## Zasady techniczne (obowiązujące w każdym kamieniu)

- 1 plik = 1 odpowiedzialność; biblioteki zewnętrzne przez `make vendor-add`
- `pragma SPARK_Mode (On)` + kontrakty na interfejsach publicznych
- każdy moduł dziedzinowy ma testy w `tests/`
- commity wg `CONTRIBUTING.md`; wersje przez `make bump LEVEL=...`
