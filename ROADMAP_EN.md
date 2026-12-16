# Development Roadmap — Ada Makefile Utils Framework (AMU)

> This document outlines completed milestones and potential R&D exploration tracks for the framework.
> Future points represent open architectural proposals rather than strict delivery commitments.

---

## 🏁 Completed Milestones

- [x] **m0 (v1.0.0) — Genesis of modular Makefile (Teneb project):**
  Monolith split into 01..05.mk modules, 3-space indentation style, AUnit test harness,
  basic SPARK L1-L3 proof policies, GNATcov code coverage, and Git workflow.
- [x] **m1 (v2.0.0) — Distribution architecture and bilingualism:**
  Independent repository extraction, split into AMU Builder and AMU Engine,
  100% pl/ and en/ parity, Program (CLI) vs Library project profiles,
  GNAT pragma quartet (.adc), modular AI context dumping subsystem (14 variants).
- [x] **m2 (v2.1.0) — Smart updates and ecosystem:**
  amu-config.toml configuration, non-blocking background update checks,
  CHANGELOG integration, MAJOR version jump protection, and GitHub Actions CI/CD template.
- [x] **m3 (v2.2.0) — Self-tests, local customization audit, and unification:**
  make amu-self-test target in Engine with local tweak detection,
  comprehensive amu-self-test.sh in Builder (Program + Library), amu-workhelp guide,
  color-coded distinction: Builder (red), Engine (green), and CLI (cyan).

---

## 🧭 Potential R&D Exploration Tracks

### Track A: IDE Environment Integration (`make ide-setup`)
- **Goal:** Generating preconfigured run configuration XMLs for JetBrains (IntelliJ IDEA)
  and launch.json for VS Code.
- **Value:** Immediate out-of-the-box debugging via LLDB on macOS ARM64 / GDB on Linux
  without manual SDK path or environment flag setup.

### Track B: `sanitized` Build Profile (AddressSanitizer / UBSan)
- **Goal:** Fourth build profile alongside debug, release, and validation in GPRbuild.
- **Value:** Automatic detection of memory leaks, double frees, and use-after-free bugs
  in code extending beyond pure SPARK (access pointers, C bindings).

### Track C: Domain Project Archetypes ("Flavors")
- **Goal:** Optional starter template choice during setup-project:
  1. Universal foundation (current)
  2. CLI Application (integrated Ada.Command_Line / GNAT.Command_Line argument parser)
  3. ANSI TUI Application (escape sequence screen driver, cursor positioning, buffer)
  4. Pure SPARK Domain (strict mathematical algorithms, zero I/O)

### Track D: Technical Documentation Generator (`make doc`)
- **Goal:** Automatic extraction of package specification comments (.ads) into HTML/Markdown.
- **Value:** Generating static API documentation pages in doc/html/ without external tools.

### Track E: Performance Benchmarking Tools (`make bench`)
- **Goal:** Dedicated bench/ subdirectory based on high-resolution Ada.Real_Time clocks.
- **Value:** Precise nanosecond-per-operation measurements for time-critical algorithms
  and performance gain reports of -O2/-gnatn versus debug mode.

### Track F: Alire Ecosystem Publication Audit (`make alr-check`)
- **Goal:** Completeness audit before publishing to the Alire Community Index.
- **Value:** Tag, license, dependency validation, and alr publish --dry-run execution.

---

## ⚖️ Feature Qualification Rules

Every proposal must pass an engineering filter before implementation:
1. **Zero build-time overhead** — utility tooling must never slow down the daily make build / make test loop.
2. **100% portability** — identical behavior across macOS, Linux, and Windows.
3. **Full PL / EN parity** — every feature and message must have symmetrical support in both languages.
4. **Fail-safe principle** — absence of optional tooling (e.g. fzf, zip, gnatcov) must never block compilation or tests.
