#  =============================================================================
#  PROJECT:          @PROJECT@
#  AUTHOR:           @AUTHOR@
#  EMAIL:            @EMAIL@
#  GITHUB:           @GITHUB@
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Manifest projektu Alire dla @PROJECT@.
#                    Zarządza zależnościami (ada_toml, aunit, gnatprove, gnatcov) i OS.
#  -----------------------------------------------------------------------------
#  PATH:             example/alire.toml
#  CREATED:          @DATE@
#  =============================================================================

#  ============================================================================
#  METADANE PROJEKTU
#  ============================================================================

name = "@PROJECT_LOWER@_example"
description = "@PROJECT@ CLI Application"
long-description = """
Aplikacja w języku Ada 2022 ze SPARK i testami AUnit utworzona z szablonu.
"""
version = "0.1.0"

authors = ["@AUTHOR@"]
maintainers = ["@AUTHOR@ <@EMAIL@>"]
maintainers-logins = ["@GITHUB_USER@"]
licenses = "Apache-2.0"
website = "@GITHUB@/@PROJECT_LOWER@"
tags = ["ada", "application", "spark", "aunit", "toml"]

#  ============================================================================
#  INTEGRACJA Z GNAT / GPRBUILD
#  ============================================================================

executables = ["@PROJECT_LOWER@_example"]
project-files = ["@PROJECT_LOWER@_example.gpr"]

#  ============================================================================
#  WARUNKOWE ZARZĄDZANIE ŚRODOWISKIEM (DEPENDENT ON OS)
#  ============================================================================

[environment.'case(os)'.macos]
#  EDUKACJA: Ustawienie zmiennej platformy, aby plik projektu @PROJECT_LOWER@.gpr
#  poprawnie rozpoznał system macOS i zaaplikował odpowiednie flagi linkera.
ALIRE_HOST_OS.set = "macos"

#  Instrukcja sprawdzania wersji systemu:
#  1. Otwórz terminal i wpisz polecenie: sw_vers -productVersion
#  2. Przepisz tylko pierwszą, główną liczbę (Major Version) do zmiennej poniżej.
MACOSX_DEPLOYMENT_TARGET.set = "@MACOS_TARGET@"

#  Poniższe ustawienia są specyficzne dla macOS ARM (M1/M2/M3).
#  Przekazanie ścieżki SDK do każdej zewnętrznej zależności w C oraz linkera.
CFLAGS.set = "-isysroot /Library/Developer/CommandLineTools/SDKs/MacOSX.sdk"
CXXFLAGS.set = "-isysroot /Library/Developer/CommandLineTools/SDKs/MacOSX.sdk"
LDFLAGS.set = "-isysroot /Library/Developer/CommandLineTools/SDKs/MacOSX.sdk"

#  Globalna zmienna środowiskowa Apple, wymuszająca na wszystkich narzędziach
#  użycie odpowiedniego SDK (rozwiązuje m.in. błąd "-lSystem").
SDKROOT.set = "/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk"

[environment.'case(os)'.windows]
#  Dla systemu Windows wymuszamy zmienną środowiskową platformy dla Alire / GNAT
ALIRE_HOST_OS.set = "windows"

[environment.'case(os)'.linux]
ALIRE_HOST_OS.set = "linux"

[environment.'case(os)'.'...']
#  Dla systemu BSD nie wymagamy dodatkowych flag SDK [TODO: do sprawdzenia].

#  ============================================================================
#  ZALEŻNOŚCI PROJEKTU (DEPENDENCIES)
#  ============================================================================
#  EDUKACJA: Alire zarządza zależnościami w sposób deklaratywny.
#  Wersjonowanie semantyczne (np. ^16.1.0) zapewnia stabilność buildu
#  przy jednoczesnym dopuszczeniu bezpiecznych poprawek błędów.

[[depends-on]]
gnatprove = "*"       # Narzędzie do formalnej weryfikacji SPARK
gnatcov = "*"         # Narzędzie do analizy pokrycia kodu (Coverage)
#  UWAGA: aunit 27.0.0 ma regresję (Tested_Line=0 -> CONSTRAINT_ERROR w Print_Location).
#  Czekamy na poprawkę >= 27.0.1; jeśli taki błąd wystąpi, użyj aunit = "<27.0.0" (26.x).
aunit = "/=27.0.0 & <28.0.0" # Framework do testów jednostkowych (xUnit style)

ada_toml = "*"         # Parser plików konfiguracyjnych TOML

#  ============================================================================
#  PROFILE KOMPILACJI (PRZEKAZYWANE DO PLIKU .GPR)
#  ============================================================================

[gpr-externals]
#  Zmienna BUILD_MODE pozwala na przełączanie flag kompilatora z poziomu Alire.
#  Użycie: alr build -- -XBUILD_MODE=release
BUILD_MODE = ["debug", "release", "validation", "sanitized"]


SPARK_MODE = ["Off", "On"]

[[depends-on]]
@PROJECT_LOWER@ = "*"

[[pins]]
@PROJECT_LOWER@ = { path = ".." }
