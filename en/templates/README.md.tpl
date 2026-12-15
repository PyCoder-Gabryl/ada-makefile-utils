# @PROJECT@

> Ada 2022 / SPARK / Alire project created with Ada Makefile Utils Framework (AMU, @YEAR@).

## Description

<!-- One paragraph: what this project does, for whom, and why. -->

## Requirements

- GNAT + GNATprove (SPARK) and Alire (`alr`)
- optional: GNATcov (code coverage), `gh` (GitHub CLI), `fzf` (TUI browser)

## Quick Start

```bash
make help         # grouped command cockpit
make help-all     # alphabetical list of all targets
make wf           # project lifecycle guide
make wft          # 4-level testing procedure
make check        # diagnostics + syntax + style check
make build        # development build (debug)
make run          # launch application (CLI programs)
make test-aunit   # AUnit unit tests
make prove-l1     # SPARK data flow analysis (L1)
make verify       # full quality gate before merging to main
```

## Directory Layout

| Directory | Role |
| :--- | :--- |
| `src/app/` | Application orchestration and main loop |
| `src/configs/` | Configuration loading (TOML + safe in-code fallback) |
| `src/core/` | Pure domain logic (`SPARK_Mode On`, zero I/O) |
| `src/dbase/` | Repositories and data access layer |
| `src/driver/` | System drivers and external integrations |
| `src/example/` | Starter package with SPARK (safe to remove) |
| `src/i18n/` | Localization and UI message layer |
| `data/` | GNAT `.adc` pragmas, TOML/JSON configs, assets |
| `tests/` | Standalone AUnit test harness |
| `doc/` | Project documentation |
| `amu/` | Installed AMU automation engine |

## Conventions

- commits & versioning: `CONTRIBUTING.md`
- milestones: `ROADMAP.md`
- new module: `make new-module NAME=name DIR=core`
- new test: `make new-test NAME=name`

## License

Apache License 2.0 - see `LICENSE`.

## Author

@AUTHOR@ <@EMAIL@>
