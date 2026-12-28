# AMU Engine Workflow Guide (Profiles, Testing, Git, IDE, AI)

## 1. Five Project Profiles in `make setup-project`

| Profile | `src/` Layout | `ada_toml` Dep | Typical Use Case |
| :--- | :--- | :--- | :--- |
| **`[1] CLI Program`** | `main.adb` + `app/ configs/ core/ dbase/ driver/ example/ i18n/` *(optional `ui/`)* | Yes | Console utilities (zero extra libs by default; optional `ansiada` / `termicap`) |
| **`[2] TUI Program`** | `main.adb` + `app/ configs/ core/ driver/ example/ i18n/ ui/` | Yes | Full-screen apps and games (`flyology_tui`, `ncursesada`, `ansiada` + optional `termicap`, or raw ANSI) |
| **`[3] GUI Program`** | `main.adb` + `app/ configs/ core/ driver/ example/ i18n/ ui/` | Yes | Desktop & web UI apps (`ada_gui`, `gnoga`, `sdlada`, `asfml`, `aicwl`, `gwindows`) |
| **`[4] Pure SPARK Domain`** | `main.adb` + `core/` *(zero I/O)* | **No** | Algorithmic cores focused on AoRTE proofs (`gnatprove`) |
| **`[5] Ada Library`** | No `main.adb` + `example/` subproject | Yes | Reusable libraries (`make example-build`, `make example-run`) |

## 2. Quartet of GNAT Pragmas (`data/configs/*.adc`)
* `<project>.adc` — always active: `Assertion_Policy (Check)`, `No_Obsolescent_Features`, `Overflow_Mode (Minimized/Eliminated)`.
* `debug.adc` — debug/validation: `Initialize_Scalars`, `Debug_Policy (Check)`.
* `release.adc` — release: `Debug_Policy (Ignore)`.
* `spark.adc` — SPARK proofs: `Unevaluated_Use_Of_Old (Allow)`.

## 3. Four Testing Levels (`make wft`)
* **L1 (fast loop):** `make syntax && make build && make test-aunit`
* **L2 (before commit):** `make format-check && make build && make test-all`
* **L3 (before merging to `main`):** `make verify`
* **L4 (release audit):** `make verify && make prove-l3 && make coverage && make metrics && make stats`

## 4. Git Discipline & Two-Machine Sync
1. `commit-msg` enforces Conventional Commits (`add:`, `fix:`, `docs:`, `test:`, `refactor:`, `build:`, `chore:`...).
2. `pre-push` runs `make check && make test-all` before pushing to `origin/main`.
3. Work on branches (`make git-branch NAME=feat/xyz`), sync via `make git-getsync`.
4. `make git-push-inprogress` works only on feature branches (`main` is strictly protected).

## 5. IDEs & AI Context Dumps (`dump-txt/`)
* `make ide-setup` configures JetBrains, VS Code (and forks), Zed, GNAT Studio, Helix, Kate, Sublime Text, Vim/Neovim, Emacs, Pulsar with backup/diff and `dump-txt/reports/post-install.txt`.
* `make dump-full COMPACT=1` produces clean LLM context excluding `obj/`, `bin/`, `alire/`, `.git/`, and `vendor/`.

## 6. Custom User Profiles (`~/.amu/custom-profiles/`)
Add personal or company project templates without editing AMU core:
* Create `~/.amu/custom-profiles/<name>/` with optional `profile.toml` (`description`, `subdirs`, `strip_ada_toml`, `extra_gpr_withs`), `main.adb.tpl`, and files under `src/`.
* Pick it in `make setup-project` or pass `PROFILE=custom:<name>`.

## 7. Quiet Install & SPARK Summary Table
* `amu-install.sh --quiet --config preset.toml` collects answers upfront or from TOML (template: `amu-builder/amu-install.toml.example`), logs to `dump-txt/reports/install.log`, and prints report paths.
* `make prove-l1..l3` automatically prints a `Proved | Flow | Unproved | Timeout` summary table and appends it to the report.

## 8. Benchmarks, Sanitizers & Safe Migration

* **`make bench`:** scaffolds `bench/` (`Ada.Real_Time`) and runs `-O2` microbenchmarks (`dump-txt/reports/bench.txt`).
* **`make test-sanitized`:** compiles and runs AUnit tests with `ASan + UBSan` (`BUILD_MODE=sanitized`).
* **Update & migration (`amu update` / `amu migrate`):** supports `--dry-run`, 2 listings, Git safety checkpoint, `amu-migrate-*` backups, and `dump-txt/reports/amu-update-report.txt`. `Ctrl+D` cleanly aborts prompts.
