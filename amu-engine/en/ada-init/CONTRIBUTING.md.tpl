<!--
================================================================================
PROJECT:          @PROJECT@
AUTHOR:           @AUTHOR@
EMAIL:            @EMAIL@
GITHUB:           @GITHUB@/@PROJECT_LOWER@
LICENSE:          Apache License 2.0
--------------------------------------------------------------------------------
DESCRIPTION:      Contribution, commit, and coding guidelines for @PROJECT@.
--------------------------------------------------------------------------------
PATH:             CONTRIBUTING.md
CREATED:          @DATE@
================================================================================
-->

# Contributing Guidelines — @PROJECT@

<p align="center">
  <a href="amu/misc/commit.md"><img src="https://img.shields.io/badge/Commits-Conventional-blue.svg?style=for-the-badge" alt="Conventional Commits"></a>
  <a href="VERSION"><img src="https://img.shields.io/badge/Versioning-SemVer-teal.svg?style=for-the-badge" alt="SemVer"></a><br>
  <a href="https://learn.adacore.com/"><img src="https://img.shields.io/badge/Ada_Style-3_Spaces-blueviolet.svg?style=for-the-badge" alt="3 Spaces"></a>
  <a href="https://www.adacore.com/about-spark"><img src="https://img.shields.io/badge/SPARK_Mode-On-green.svg?style=for-the-badge" alt="SPARK Mode On"></a>
</p>

## Commits

Format: `prefix: concise description` (imperative mood, no trailing period).
Validated automatically by `.git/hooks/commit-msg` (installed via `make git-init`).

Allowed prefixes:

| Prefix     | When to use                                               |
|------------|-----------------------------------------------------------|
| `add`      | New module / capability                                   |
| `fix`      | Bug fix                                                   |
| `docs`     | Documentation (`README`, `ROADMAP`, comments)             |
| `test`     | AUnit / GNATtest unit tests                               |
| `refactor` | Structural refactor without behavior change               |
| `style`    | Code formatting (`gnatpp`), style cleanup                 |
| `perf`     | Performance optimization                                  |
| `build`    | `Makefile`, `.gpr`, `alire.toml`, templates               |
| `ci`       | CI/CD workflows / Git hooks                               |
| `chore`    | Routine maintenance outside source code                   |
| `revert`   | Revert a previous commit                                  |
| `release`  | Version release commit & tag                              |
| `bump`     | Version bump across `VERSION`, `alire.toml`, `.cz.toml`   |

Examples:

- `add: @PROJECT_LOWER@-core-config package (TOML loader with fallback)`
- `fix: handle missing config file gracefully in src/configs`
- `docs: update m2 milestone checklist`

## Versioning

- `make bump LEVEL=patch|minor|major` — dependency-free SemVer bump
- `make release LEVEL=patch|minor|major` — `verify` -> `bump` -> `commit` -> `tag` (`vX.Y.Z`)

## Code Standards

- **SPARK:** `pragma SPARK_Mode (On)` in proved domain packages; `Pre`/`Post` contracts on public APIs
- **Modularity:** one file = one responsibility; place packages under `src/<subdir>`
- **New module:** `make new-module NAME=name DIR=core`
- **New test:** `make new-test NAME=name` (AUnit test case in `tests/`)
- **Before commit:** `make syntax && make test-aunit`; run `make prove-l2` when changing contracts

## Author

@AUTHOR@ <@EMAIL@>
