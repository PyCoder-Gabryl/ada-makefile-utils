#  =============================================================================
#  PROJECT:          @PROJECT@
#  AUTHOR:           @AUTHOR@
#  EMAIL:            @EMAIL@
#  GITHUB:           @GITHUB@
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Potok CI/CD GitHub Actions dla projektu @PROJECT@ (Ada 2022 / SPARK).
#  -----------------------------------------------------------------------------
#  PATH:             .github/workflows/ci.yml
#  CREATED:          @DATE@
#  =============================================================================

name: Ada CI (@PROJECT@)

on:
  push:
    branches: [ main ]
  pull_request:
    branches: [ main ]

jobs:
  build-and-test:
    name: Build & Verify (${{ matrix.os }})
    runs-on: ${{ matrix.os }}
    strategy:
      fail-fast: false
      matrix:
        os: [ ubuntu-latest, macos-latest ]

    steps:
      - name: Checkout repository
        uses: actions/checkout@v4

      - name: Setup Alire & GNAT toolchain
        uses: alire-project/setup-alire@v6

      - name: Configure SDK path on macOS
        if: runner.os == 'macOS'
        run: |
          SDK_PATH="$(xcrun --show-sdk-path)"
          echo "SDKROOT=$SDK_PATH" >> "$GITHUB_ENV"

      - name: Syntax and style check
        run: make AMU_BANNER_SHOWN=1 syntax format-check

      - name: Build (debug & release)
        run: make AMU_BANNER_SHOWN=1 build build-release

      - name: Run AUnit unit tests
        run: make AMU_BANNER_SHOWN=1 test-aunit
