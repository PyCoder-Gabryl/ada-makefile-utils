# Guide: External Library Subsystem `vendor/`

AMU lets you attach Ada libraries from the curated catalog or from any GitHub URL — **including after project creation**, even if you picked `[0] No external libraries` during setup.

## 1. Two Wiring Modes: `vendor/` vs `alire` Index

| Library | Default Mode | License | Platforms | Notes |
| :--- | :--- | :--- | :--- | :--- |
| `flyology_tui` | **`vendor/`** | MIT OR Apache-2.0 | macOS, Linux | Not in Alire index; pure Ada 2022 (Elm-like) |
| `ansiada` | **`vendor/`** | MIT | macOS, Linux, Windows | Lightweight ANSI package (~25 KB); no TTY detection |
| `termicap` | **`vendor/`** | Apache-2.0 WITH LLVM-exception | macOS, Linux, Windows | TTY/color/Unicode detection; requires **`GNAT >= 16`** (`sparklib`) |
| `ncursesada` | **`alire`** *(optional `vendor/`)* | X11 OR MIT | macOS, Linux | Large C mirror (`Blady-Com/ncurses`), requires `m4` and `cc` |

## 2. How AMU Wires a Library

1. **Preflight:** checks `git`, `curl`, `alr`, `gnat` (including >= 16 for `termicap`), `gprbuild`, `m4`, `cc`, and OS.
2. **Fetch:** `git clone --depth 1 --progress` (with `curl -#` tarball fallback) and immediately **strips inner `.git/`** so code in `vendor/<crate>/` pushes cleanly to your GitHub (no broken gitlinks!).
3. **Alire + GPRbuild wiring:**
   - adds **both** `[[depends-on]]` and `[[pins]]` (`path = "vendor/<crate>"`) in `alire.toml`,
   - adds clean `with "<gpr_name>";` to root `*.gpr` (avoiding `GPR_PROJECT_PATH` conflicts with Alire),
   - records the entry in `vendor/vendor-lock.toml` and creates `vendor/README.md`.
4. **Hygiene:** `.gitignore` ignores only build outputs (`vendor/*/obj/`, `lib/`, `bin/`, `alire/`, `config/`), while `update-project-meta.py`, `amu-dump.py`, and `amu-info.py` skip `vendor/` automatically.

## 3. Daily Commands

```bash
make vendor-list                                      # Status, size, backups
make vendor-add                                       # Interactive picker or custom URL
make vendor-add LIB=flyology_tui                      # Specific catalog library
make vendor-add URL=https://github.com/owner/repo     # Any GitHub repository
make vendor-scan                                      # Adopt manually dropped directories
make vendor-check                                     # Check upstream updates (fail-safe)
make vendor-update LIB=ansiada                        # Diff -> confirm -> backup -> update
make vendor-rollback LIB=ansiada                      # Restore previous version
make vendor-backup-list                               # List snapshots in dump-txt/backup/vendor/
make vendor-backup-clean KEEP=1                       # Keep only newest backup per library
make vendor-backup-clean ALL=1                        # Delete all backups (reclaim space)
```

## 4. Backups & Multi-Machine Safety

* `make vendor-update` always backs up the old version under `dump-txt/backup/vendor/<crate>/<timestamp>/`.
* `make vendor-rollback` preserves the broken version as `*-broken/`, making rollbacks reversible.
* Since `dump-txt/` is gitignored, on a **second machine** you can always revert a bad `vendor/` update using `git revert` / `git checkout`.
* Passive `check_vendor_updates = true` in `amu/config-amu/amu-config.toml` checks at most once per `check_interval_days`, only on interactive TTYs, and never blocks offline work.
