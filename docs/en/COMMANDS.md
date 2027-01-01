# Make Targets Catalog — AMU Engine (`00..10.mk`, 113 targets)

> Complete reference of all **113 targets** (`109` in Program projects + `4` `example/` targets in Library projects).
> In installed projects this guide is copied automatically to `amu/misc/COMMANDS.md`.

## [01-init] Project Initialization & Profiles (8)
| Command | Description |
| :--- | :--- |
| `make setup-project` | 5-profile wizard (`PROFILE=cli\|tui\|gui\|spark\|library`, `TUI_ENGINE=`, `GUI_ENGINE=`, `TERMICAP=`, `VENDOR_URL=`, `VENDOR_MODE=`, `OFFLINE_VENDOR=1`, `AUTO=1`) |
| `make init-all` | Compound setup: `setup-project` + `git-init` |
| `make git-init` | Initializes Git (`main`), installs `commit-msg` and `pre-push` hooks, prompts for GitHub |
| `make gh-repo` | Creates remote GitHub repo via `gh` (SSH) and pushes |
| `make ide-setup` | Configures IDE profiles (JetBrains, VS Code (and forks), Zed, GNAT Studio, Helix, Kate, Sublime Text, Vim/Neovim, Emacs, Pulsar) and `post-install.txt` |
| `make update-headers` | Updates project file headers (skips `amu/` and `vendor/`) |
| `make header-ada` | Prepends 80-col header to an Ada file (`FILE=path`) |
| `make git-reset` | Removes `.git` and resets `VERSION` to `0.1.0` (`CONFIRM=1`) |

## [02-build] Build, Run & Cleanup (10)
| Command | Description |
| :--- | :--- |
| `make build` | Debug build (`-O0`, `-g`, `-gnata`, `-gnato`) |
| `make build-release` | Production build (`-O2`, `-gnatn`, `-gnatwe`) |
| `make build-sanitized` | Diagnostic build with sanitizers (ASan + UBSan, `-O1 -g`) |
| `make rebuild` | Clean rebuild (`clean` + `build`) |
| `make run` | Runs project via `alr run` |
| `make run-bin` | Runs compiled binary directly from `bin/` |
| `make clean` | Removes `obj/`, `bin/`, `lib/`, and test artifacts |
| `make clean-logs` | Removes `logs/*.log` |
| `make clean-reports` | Cleans `dump-txt/reports/` |
| `make clean-all` | Deep cleanup including dumps and Alire cache |

## [03-test] AUnit Tests, SPARK & Coverage (13)
| Command | Description |
| :--- | :--- |
| `make verify` | Quality gate: `syntax` -> `rebuild` -> `build-release` -> `test-aunit` -> `prove-l2` |
| `make test-all` | Fast automated check: `test-aunit` -> `prove-l1` |
| `make test-aunit` | Builds and runs AUnit tests (`tests/`) |
| `make test` | Unit test shortcut |
| `make test-sanitized` | AUnit tests with ASan + UBSan (`BUILD_MODE=sanitized`) |
| `make bench` | `Ada.Real_Time` microbenchmarks (`-O2`, `bench/`) |
| `make prove-l1` | SPARK Level 1 (Data Flow) |
| `make prove-l2` | SPARK Level 2 (AoRTE proof) |
| `make prove-l3` | SPARK Level 3 (full `Pre`/`Post` contracts) |
| `make coverage` | AUnit code coverage (`GNATcov`, `stmt+decision`) |
| `make coverage-app` | Coverage via manual application run |
| `make coverage-summary` | Percentage coverage summary table |
| `make show-coverage` | Interactive `fzf` viewer for `.xcov` reports |

## [04-utils] Diagnostics, Style, Metrics & SemVer (17)
| Command | Description |
| :--- | :--- |
| `make check` | Read-only check: `syntax` -> `format-check` |
| `make doctor` | Diagnoses system tools, Alire, GNAT toolchain, and SDK |
| `make syntax` | Fast Ada 2022 semantic check (`gnatc`) |
| `make format` | Auto-formats with `gnatpp` (3 spaces, UTF-8) |
| `make format-check` | Read-only style verification (`-gnatyM120`) |
| `make metrics` | Code metrics and McCabe complexity (`gnatmetric`) |
| `make stats` | Combined Ada source and `data/` statistics |
| `make stats-ada` | Detailed line, comment, and SPARK statistics |
| `make stats-data` | File statistics for `data/` |
| `make todos` | Scans `src/` and `tests/` for `TODO`/`FIXME` |
| `make bump` | Bumps SemVer version (`LEVEL=patch\|minor\|major`) |
| `make index-update` | Updates Alire indexes (`alr index --update-all`) |
| `make gpr-info` | Prints Ada units and deps via `gprls` |
| `make alr-check` | Validates Alire manifest before publishing (`alr publish --skip-submit`) |
| `make doc` | Generates API docs from `.ads` specs (`gnatdoc`, fail-safe) |
| `make package` | Packages project ZIP in `dist/` |
| `make release` | Full release: `verify` -> `bump` -> `commit` -> `tag` |

## [05-git] Git & Multi-Machine Workflow (8)
| Command | Description |
| :--- | :--- |
| `make git-fetch` | Previews remote commits |
| `make git-getsync` | Safe sync (`pull --rebase`) |
| `make git-branch` | Creates and switches to working branch (`NAME=x`) |
| `make git-push-inprogress` | Emergency WIP push with `--no-verify` (blocked on `main`) |
| `make git-status` (`gs`) | Compact Git status with legend |
| `make git-log` (`gl`) | Colorized graph of last 15 commits |
| `make git-clean-submodules` | Cleans Git submodules |
| `make git-workhelp` | Multi-machine Git guide |

## [06-dump] AI Context Dumps (18)
| Command | Description |
| :--- | :--- |
| `make dump` | Interactive dump menu |
| `make dump-full` | Full `src/`, config, and pragma dump (`COMPACT=1`) |
| `make dump-list` | Dumps custom path list |
| `make dump-src` | Source dump (`KIND=all\|ads\|adb`) |
| `make dump-ads` / `make dump-adb` | Only `.ads` specs or `.adb` bodies |
| `make dump-dir` | Specific `src/` subdir (`DIR=core`) |
| `make dump-src-data` | Combined `src/` + `data/` dump |
| `make dump-tests` | AUnit test dump (`tests/`) |
| `make dump-data` | `data/` files dump |
| `make dump-editor` | Editor configs and `.gitignore` dump |
| `make dump-tree` / `make dump-tree-dir` | File tree or directory-only tree |
| `make dump-makefile` | `Makefile` and `amu/tools/` dump |
| `make dump-project` | `README`, `ROADMAP`, `VERSION`, `alire.toml` dump |
| `make dump-env` | OS and toolchain environment report |
| `make dump-headers` | Ada header extraction |
| `make dump-clean` | Cleans temporary dumps (preserves `backup/` and `reports/`) |

## [07-help] Help & Guides (13)
| Command | Description |
| :--- | :--- |
| `make help` | Color-coded main cockpit |
| `make help-all` | Full alphabetical list of targets |
| `make help-tui` | Interactive `fzf` viewer |
| `make help-all-paged` | Paged printout via `less -RFX` |
| `make help-init` / `build` / `test` / `utils` / `dump` / `git` / `amu` | Module help screens |
| `make workflow` (`wf`) | 4-stage lifecycle guide |
| `make workflow-test` (`wft`) | 4-level testing guide (L1–L4) |

## [08-amu] AMU Engine Management (12)
| Command | Description |
| :--- | :--- |
| `make amu-status` | Version, language, and SHA-256 audit |
| `make amu-update` | Updates/migrates `amu/` (`DRY=1`, `FORCE=1`; prefers global `amu`) |
| `make amu-reinstall` | Repairs or switches language (`pl` <-> `en`) |
| `make amu-config-update` | Configures auto-check interval in `amu-config.toml` |
| `make amu-workhelp` | Guide to the 3 AMU modes |
| `make amu-self-test` | AMU Engine health self-test |
| `make amu-info` | Environment and project summary (`dump-txt/reports/`) |
| `make amu-doctor` | Diagnostics for AMU Engine itself |
| `make amu-global-install` | Installs global `amu` CLI and `~/.amu/` |
| `make amu-global-uninstall` | Removes global `amu` CLI and `~/.amu/` |
| `make amu-clone` (`amu-new`) | Clones AMU framework to a new project from within Engine (`DEST=path`) |
| `make amu-docs` (`amu-guides`) | Browses offline guides from `amu/misc/` (`FILE=name`) |

## [09-example] `example/` Subproject — Libraries Only (4 + `example-%`)
| Command | Description |
| :--- | :--- |
| `make init-example` | Creates or recreates `example/` |
| `make help-example` | Help for `example/` subproject |
| `make workflow-library` (`wfl`) | Library + `example/` lifecycle guide |
| `make workflow-library-test` (`wflt`) | 4-level Library + `example/` testing guide |
| `make example-<target>` | Runs allowed target inside `example/` (e.g. `example-build`, `example-run`) |

## [10-vendor] External Libraries `vendor/` (10)
| Command | Description |
| :--- | :--- |
| `make vendor-list` (`vendor-status`) | Lists libraries from `vendor-lock.toml`, size, backups, and wiring health |
| `make vendor-scan` | Scans `vendor/`, `alire.toml`, and `*.gpr` (adopts manually dropped folders) |
| `make vendor-add` | Adds a library from catalog or GitHub URL (`LIB=x`, `URL=x`, `MODE=vendor\|alire\|submodule`, `AUTO=1`) |
| `make vendor-check` | Checks upstream tags/commits (fail-safe offline) |
| `make vendor-update` | Staging + diff + confirm + backup to `dump-txt/backup/vendor/` + update |
| `make vendor-remove` | Detaches and removes a library (backup + cleans `alire.toml` / `*.gpr`) |
| `make vendor-rollback` | Restores latest backup (keeps broken copy as `*-broken`) |
| `make vendor-backup-list` | Lists saved backups with timestamps and sizes |
| `make vendor-backup-clean` | Deletes old backups (`LIB=x`, `KEEP=1`, `ALL=1`, `CONFIRM=1`) |
| `make help-vendor` | Help for `10-vendor.mk` |

## Make Command Aliases
| Alias | Main Target | Alias | Main Target |
| :--- | :--- | :--- | :--- |
| `build-prod` | `build-release` | `wf` / `wft` | `workflow` / `workflow-test` |
| `prove` | `prove-l2` | `wfl` / `wflt` | `workflow-library` / `workflow-library-test` |
| `cov` / `cov-sum` / `cov-view` | `coverage` / `coverage-summary` / `show-coverage` | `amu-upgrade` | `amu-update` |
| `mt` | `metrics` | `amu-how` / `amu-test` | `amu-workhelp` / `amu-self-test` |
| `gs` / `gl` | `git-status` / `git-log` | `amu-new` | `amu-clone` |
| `dump-all` / `dump-make` / `clean-dump` | `dump-full` / `dump-makefile` / `dump-clean` | `vendor-status` | `vendor-list` |
