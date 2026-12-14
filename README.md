# Ada Makefile Utils Framework (AMU)

> Version: 2.0.0 | Standard: Ada 2022 / SPARK | License: Apache License 2.0

Ada Makefile Utils Framework (AMU) to modułowy system automatyzacji budowania i generator projektów dla języka Ada 2022.

## 1. Struktura repozytorium

ada-makefile-utils/
|-- Makefile
|-- .amu-repo
|-- VERSION
|-- LICENSE
|-- NOTICE
|-- CONTRIBUTING.md
|-- README.md
|-- README_EN.md
|-- scripts/
|   |-- amu-dev.mk
|   |-- amu-install.sh
|   |-- amu-update.sh
|   |-- amu-reinstall.sh
|   |-- amu-clone.sh
|   |-- amu-status.sh
|   |-- amu-self-test.sh
|   `-- amu-check-parity.sh
|-- pl/
|   |-- amu/
|   |   |-- VERSION
|   |   |-- tools/ (00-core.mk .. 08-amu.mk)
|   |   |-- hooks/ (commit-msg, pre-push)
|   |   |-- scripts/
|   |   `-- misc/
|   `-- templates/
|       |-- alire.toml.tpl
|       |-- project.gpr.tpl
|       |-- project.adc.tpl, debug.adc.tpl, release.adc.tpl, spark.adc.tpl
|       |-- main.adb.tpl
|       |-- example/
|       |   |-- example.ads.tpl
|       |   `-- example.adb.tpl
|       `-- tests/
|           |-- tests.gpr.tpl
|           |-- test_runner.adb.tpl
|           |-- test_sample.ads.tpl
|           `-- test_sample.adb.tpl
`-- en/
    |-- amu/
    `-- templates/

## 2. Szybki start

- Klonowanie: `make amu-clone`
- Instalacja: `make amu-install`
