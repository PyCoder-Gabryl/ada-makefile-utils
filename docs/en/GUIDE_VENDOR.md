# Guide: External Library Subsystem `vendor/`

AMU lets you attach Ada libraries from the curated catalog (CLI, TUI, GUI) or from any GitHub URL — **including after project creation**, even if you picked `[0] No external libraries` during setup.

## 1. Three Wiring Modes: `vendor/` vs `alire` Index vs `submodule`

### CLI / TUI Libraries
| Library | Default Mode | GPR File | License | Platforms | Notes |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `flyology_tui` | **`vendor/`** | `flyology_tui` | MIT OR Apache-2.0 | macOS, Linux | Not in Alire index; pure Ada 2022 (Elm + mouse) |
| `ansiada` | **`vendor/`** | `ansiada` | MIT | macOS, Linux, Windows | Lightweight ANSI package (~25 KB); no TTY detection |
| `termicap` | **`vendor/`** | `termicap` | Apache-2.0 WITH LLVM-exception | macOS, Linux, Windows | TTY/color/Unicode detection; requires **`GNAT >= 16`** (`sparklib`) |
| `ncursesada` | **`alire`** *(optional `vendor/`)* | `lib_adacurses` | X11 OR MIT | macOS, Linux | Large C mirror (`Blady-Com/ncurses`), requires `m4` and `cc` |

### GUI Libraries
| Library | Default Mode | GPR File | License | Platforms | System Requirements |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `ada_gui` | **`alire`** *(optional `vendor/`)* | `ada_gui` | BSD-3-Clause | macOS, Linux, Windows | None (uses internal adapted Gnoga) |
| `gnoga` | **`alire`** *(optional `vendor/`)* | `lib_gnoga` | GPL-3.0-only WITH GCC-exception-3.1 | macOS, Linux, Windows | None |
| `sdlada` | **`alire`** *(optional `vendor/`)* | `sdlada` | Zlib | macOS, Linux, Windows | `pkg:sdl2` (`pkg-config`) |
| `asfml` | **`alire`** *(optional `vendor/`)* | `asfml` | custom-zlib-acknowledgement | macOS, Linux, Windows | `pkg:sfml-graphics` (`pkg-config`) |
| `aicwl` | **`alire`** *(optional `vendor/`)* | `aicwl` | GPL-2.0-or-later WITH GCC-exception-3.1 | macOS, Linux, Windows | `pkg:gtk+-3.0` (`pkg-config`) |
| `gwindows` | **`alire`** | `gwindows` | GPL-3.0-or-later WITH GCC-exception-3.1 | Windows | Windows-only |

## 2. How AMU Wires, Audits, and Detaches a Library

1. **Preflight:** checks `git`, `curl`, `alr`, `gnat` (including >= 16 for `termicap`), `gprbuild`, `m4`, `cc`, OS, and C libraries via **`pkg-config`** (`pkg:sdl2`, `pkg:sfml-graphics`, `pkg:gtk+-3.0`).
2. **Fetch:** `git clone --depth 1 --progress` (with `curl -#` tarball fallback) and immediately **strips inner `.git/`** so `vendor/<crate>/` pushes cleanly to your GitHub without broken gitlinks.
3. **Alire + GPRbuild wiring:**
   - adds **both** `[[depends-on]]` and `[[pins]]` (`path = "vendor/<crate>"` in `vendor` mode) in `alire.toml`,
   - adds `with "<gpr_name>";` to **both root `*.gpr` and `tests/tests.gpr`** (so `make test-aunit` and coverage work seamlessly),
   - records the entry in `vendor/vendor-lock.toml` with a **`tree_sha256`** integrity hash and creates `vendor/README.md`.
4. **Hygiene & `make doctor`:** `.gitignore` ignores only build outputs (`vendor/*/obj/`, `lib/`, `bin/`, `alire/`, `config/`), `update-project-meta.py`/`amu-dump.py`/`amu-info.py` skip `vendor/`, and `make doctor` checks wiring integrity and local edits (`modified` via `tree_sha256`).

## 3. Daily Commands

```bash
make vendor-list                                      # Status, size, backups, integrity
make vendor-add                                       # Interactive picker or custom GitHub URL
make vendor-add LIB=flyology_tui                      # Specific catalog library
make vendor-add URL=https://github.com/owner/repo     # Any GitHub repository
make vendor-scan                                      # Adopt manually dropped directories
make vendor-check                                     # Check upstream updates (fail-safe)
make vendor-update LIB=ansiada                        # Diff + Release Notes -> backup -> update
make vendor-rollback LIB=ansiada                      # Restore previous version
make vendor-remove LIB=ansiada                        # Backup *-removed + unwire alire.toml/*.gpr
make vendor-backup-list                               # List snapshots in dump-txt/backup/vendor/
make vendor-backup-clean KEEP=1                       # Keep only newest backup per library
make vendor-backup-clean ALL=1                        # Delete all backups (reclaim space)
```

## 4. Backups & Multi-Machine Safety

* `make vendor-update` always backs up the old version under `dump-txt/backup/vendor/<crate>/<timestamp>/` and previews GitHub Release Notes before confirmation when available.
* `make vendor-rollback` preserves the broken version as `*-broken/`, making rollbacks reversible.
* `make vendor-remove` saves a `*-removed/` snapshot and cleans `vendor-lock.toml`, `alire.toml`, root `*.gpr`, and `tests/tests.gpr`.
* Since `dump-txt/` is gitignored, on a **second machine** you can always revert a bad `vendor/` update via `git revert` / `git checkout`.
* Passive `check_vendor_updates = true` in `amu/config-amu/amu-config.toml` runs once per `check_interval_days`, only on interactive TTYs, and never blocks offline work.

## 5. `submodule` Mode & macOS C/SDL2 Support

* **`MODE=submodule`:** `make vendor-add LIB=ansiada MODE=submodule` tracks the crate as a Git submodule under `vendor/<crate>/` (requires `.git`; supports `vendor-update`, commit `vendor-rollback`, and `vendor-remove`).
* **macOS SDK + C (`Ada_GUI`, `SDLAda`):** `alire.toml.tpl` sets `C_INCLUDE_PATH` and `LIBRARY_PATH` (`xcrun` SDK + `/opt/homebrew`), and `SDLAda` auto-wires linker flags in `*.gpr` (cleaned on `vendor-remove`).
