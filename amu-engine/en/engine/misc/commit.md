<!--
================================================================================
PROJECT:          Ada Makefile Utils Framework (AMU Builder)
AUTHOR:           PyCoder Gabryl
EMAIL:            pycoder.gabryl@gmail.com
GITHUB:           https://github.com/PyCoder-Gabryl/ada-makefile-utils
LICENSE:          Apache License 2.0
--------------------------------------------------------------------------------
DESCRIPTION:      Conventional Commits and Semantic Versioning (SemVer) for AMU.
--------------------------------------------------------------------------------
PATH:             en/amu/misc/commit.md
CREATED:          2026-12-14
================================================================================
-->

# Conventional Commits & Semantic Versioning (SemVer)

<p align="center">
  <a href="https://www.conventionalcommits.org/"><img src="https://img.shields.io/badge/Conventional-Commits-blue.svg?style=for-the-badge" alt="Conventional Commits"></a>
  <a href="https://semver.org/"><img src="https://img.shields.io/badge/SemVer-2.0.0-teal.svg?style=for-the-badge" alt="SemVer"></a>
</p>

**Conventional Commits** is a standardized commit message format in Git. It
enables clean changelogs and consistent project versioning under **Semantic
Versioning (SemVer)**.

---

## 1. Commit Message Structure

```text
<prefix>: <short_imperative_description>

[optional_detailed_body]

[optional_footer]
```

### Examples matching `commit-msg` hook:

* `add: TOML configuration loader with code fallback in src/configs`
* `fix: handle empty input buffer in parser package`
* `docs: update quick start instructions in README`
* `refactor: extract pure domain logic into src/core`

---

## 2. Prefix Table & SemVer Impact

**SemVer** uses **`MAJOR.MINOR.PATCH`** (e.g. `0.1.0`).

| Prefix       | Meaning                  | Usage in Ada / AMU Projects                                           | SemVer Impact |
|:-------------|:-------------------------|:----------------------------------------------------------------------|:--------------|
| **`add`**    | *Add / Feature*          | New module, capability, or asset added to the project.                | **MINOR**     |
| **`fix`**    | *Bug Fix*                | Fix in source code, SPARK contracts, or tests.                        | **PATCH**     |
| **`docs`**   | *Documentation*          | Changes to `README`, `ROADMAP`, comments, or `doc/`.                  | None          |
| **`test`**   | *Testing*                | Adding or updating AUnit unit tests in `tests/`.                      | None          |
| **`refactor`** | *Refactoring*          | Code restructuring without changing external behavior.                | None          |
| **`style`**  | *Formatting*             | Formatting (`make format` / `gnatpp`), 3 spaces, line width.          | None          |
| **`perf`**   | *Performance*            | Speed optimizations or stack/memory reduction.                        | None          |
| **`build`**  | *Build System*           | Changes to `Makefile`, `*.gpr`, `alire.toml`, and `.adc` pragmas.     | None          |
| **`ci`**     | *Continuous Integration* | Changes to `.github/workflows/ci.yml` or Git hooks.                   | None          |
| **`chore`**  | *Chore*                  | Routine maintenance outside source code (`.gitignore`, `.editorconfig`). | None       |
| **`revert`** | *Revert*                 | Reverting changes from a previous commit.                             | Depends       |
| **`release`**| *Release*                | Project release (`make release LEVEL=patch|minor|major`).             | Depends       |
| **`bump`**   | *Version Bump*           | Version bump across `VERSION`, `alire.toml`, and `.cz.toml`.          | Technical     |

---

## 3. Semantic Versioning (SemVer) Rules

1. **`MAJOR`:** incremented on backwards-incompatible API changes.
2. **`MINOR`:** incremented when adding new backwards-compatible features.
3. **`PATCH`:** incremented for backwards-compatible bug fixes.

---

## 4. JetBrains Shortcuts (macOS)

* **`Cmd + K`** — open Commit tool window.
* **`Cmd + Enter`** — perform commit.
* **`Cmd + Option + K`** — commit and open Push dialog.
* **`Option + F12`** — toggle built-in terminal.
* **`Cmd + Shift + O`** — open any file quickly (including hidden files).
* **`Cmd + Shift + K`** — push commits and tags to remote repository.

---

## 5. 7 Essential Git Habits (Terminal + IntelliJ IDEA / CLion)

1. **Atomic commits (`git add -p`):** stage individual hunks (IDEA: `Cmd + K` -> checkboxes in diff preview).
2. **Finding regressions (`git bisect`):** locates the breaking commit quickly (IDEA: Git tab `Cmd + 9` + terminal `Opt + F12`).
3. **Safe undo (`restore` / `reset` / `revert`):** working file `git restore <file>` (`Cmd + Opt + Z`); local commit `git reset --soft HEAD~1`; pushed commit `git revert <hash>`.
4. **Safety net (`git reflog`):** recover commits after mistaken `reset`/`rebase`.
5. **History cleanup (`git rebase -i HEAD~n`):** squash WIP commits (IDEA: `Cmd + 9` -> *Interactively Rebase from Here*).
6. **Conscious fetching (`make git-fetch`):** preview new GitHub commits without touching local files, then run `make git-getsync`.
7. **Quick investigation (`git blame`, `git log --grep`):** in IDEA right-click gutter -> *Annotate with Git Blame*.
