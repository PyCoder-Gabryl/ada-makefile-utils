<!--
================================================================================
PROJECT:          @PROJECT@
AUTHOR:           @AUTHOR@
EMAIL:            @EMAIL@
GITHUB:           @GITHUB@/@PROJECT_LOWER@
LICENSE:          Apache License 2.0
--------------------------------------------------------------------------------
DESCRIPTION:      Milestones roadmap for @PROJECT@.
--------------------------------------------------------------------------------
PATH:             ROADMAP.md
CREATED:          @DATE@
================================================================================
-->

# Roadmap — @PROJECT@

<p align="center">
  <a href="VERSION"><img src="https://img.shields.io/badge/Version-0.1.0-brightgreen.svg?style=for-the-badge" alt="Version"></a>
  <a href="https://www.adacore.com/about-spark"><img src="https://img.shields.io/badge/SPARK-L1..L3-green.svg?style=for-the-badge" alt="SPARK"></a>
</p>

Convention: milestones `m0..mN`. Each milestone finishes with a clean build,
passing AUnit tests, and at least SPARK Level 1 proof.

## m0 — Foundation

- [x] directory layout + Makefile (Ada Makefile Utils Framework — AMU)
- [x] Git repository + quality hooks (`commit-msg`, `pre-push`)
- [ ] GitHub remote repository (`make gh-repo`)
- [ ] completed `alire.toml` metadata (`authors`, `licenses`, `tags`)

## m1 — Core Domain

- [ ] package(s) in `src/core` with `Pre`/`Post` contracts
- [ ] AUnit unit tests for `core`
- [ ] `make prove-l2` with zero unproved checks

## m2 — Feature Expansion

- [ ] upcoming features and modules

## Engineering Rules (enforced at every milestone)

- 1 file = 1 responsibility; scaffold new packages via `make new-module`
- `pragma SPARK_Mode (On)` + contracts on public interfaces
- every domain module has unit tests in `tests/`
- commit format per `CONTRIBUTING.md`; bump version via `make bump LEVEL=...`
