#  =============================================================================
#  PROJECT:          @PROJECT@
#  AUTHOR:           @AUTHOR@
#  EMAIL:            @EMAIL@
#  GITHUB:           @GITHUB@
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Manifest projektu Alire dla @PROJECT@.
#                    Zarzadza zaleznosciami (ada_toml, aunit, gnatprove, gnatcov) i OS.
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
Aplikacja w jezyku Ada 2022 ze SPARK i testami AUnit utworzona z szablonu.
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
#  WARUNKOWE ZARZADZANIE SRODOWISKIEM (DEPENDENT ON OS)
#  ============================================================================

[environment.'case(os)'.macos]
#  EDUKACJA: Ustawienie zmiennej platformy, aby plik projektu @PROJECT_LOWER@.gpr
#  poprawnie rozpoznal system macOS i zaaplikowal odpowiednie flagi linkera.
ALIRE_HOST_OS.set = "macos"

#  Instrukcja sprawdzania wersji systemu:
#  1. Otworz terminal i wpisz polecenie: sw_vers -productVersion
#  2. Przepisz tylko pierwsza, glowna liczbe (Major Version) do zmiennej ponizej.
MACOSX_DEPLOYMENT_TARGET.set = "@MACOS_TARGET@"

#  Ponizsze ustawienia sa specyficzne dla macOS ARM (M1/M2/M3).
#  Przekazanie sciezki SDK do kazdej zewnetrznej zaleznosci w C oraz linkera.
CFLAGS.set = "-isysroot @MACOS_SDK@"
CXXFLAGS.set = "-isysroot @MACOS_SDK@"
LDFLAGS.set = "-isysroot @MACOS_SDK@"

#  Globalna zmienna srodowiskowa Apple, wymuszajaca na narzedziach Apple uzycie SDK.
SDKROOT.set = "@MACOS_SDK@"

#  EDUKACJA (macOS + FSF GNAT / zewnetrzne biblioteki C, np. Ada_GUI, SDL2, SQLite):
#  gprbuild nie przekazuje zmiennych CFLAGS/LDFLAGS do plikow .c wewnatrz obcych skrzynek
#  Alire (np. sqlite3.c w simple_components), a FSF gcc nie czyta Apple SDKROOT.
#  Dlatego FSF gcc/ld potrzebuje jawnych sciezek w C_INCLUDE_PATH i LIBRARY_PATH
#  (SDK macOS z xcrun + Homebrew ARM64 /opt/homebrew oraz Intel /usr/local).
#  Uzywamy .append (nie .prepend), aby naglowki SDK weszly PO wewnetrznych naglowkach GCC
#  - wymaga tego dyrektywa #include_next <stdint.h> w GCC.
C_INCLUDE_PATH.append = "@MACOS_SDK@/usr/include:/opt/homebrew/include:/usr/local/include"
LIBRARY_PATH.append = "@MACOS_SDK@/usr/lib:/opt/homebrew/lib:/usr/local/lib"

[environment.'case(os)'.windows]
#  Dla systemu Windows wymuszamy zmienna srodowiskowa platformy dla Alire / GNAT
ALIRE_HOST_OS.set = "windows"

[environment.'case(os)'.linux]
ALIRE_HOST_OS.set = "linux"

[environment.'case(os)'.'...']
#  Dla systemu BSD nie wymagamy dodatkowych flag SDK [TODO: do sprawdzenia].

#  ============================================================================
#  ZALEZNOSCI PROJEKTU (DEPENDENCIES)
#  ============================================================================
#  EDUKACJA: Alire zarzadza zaleznosciami w sposob deklaratywny.
#  Wersjonowanie semantyczne (np. ^16.1.0) zapewnia stabilnosc buildu
#  przy jednoczesnym dopuszczeniu bezpiecznych poprawek bledow.

[[depends-on]]
gnatprove = "*"       # Narzedzie do formalnej weryfikacji SPARK
gnatcov = "*"         # Narzedzie do analizy pokrycia kodu (Coverage)
#  UWAGA: aunit 27.0.0 ma regresje (Tested_Line=0 -> CONSTRAINT_ERROR w Print_Location).
#  Czekamy na poprawke >= 27.0.1; jesli taki blad wystapi, uzyj aunit = "<27.0.0" (26.x).
aunit = "/=27.0.0 & <28.0.0" # Framework do testow jednostkowych (xUnit style)

ada_toml = "*"         # Parser plikow konfiguracyjnych TOML

#  ============================================================================
#  PROFILE KOMPILACJI (PRZEKAZYWANE DO PLIKU .GPR)
#  ============================================================================

[gpr-externals]
#  Zmienna BUILD_MODE pozwala na przelaczanie flag kompilatora z poziomu Alire.
#  Uzycie: alr build -- -XBUILD_MODE=release
BUILD_MODE = ["debug", "release", "validation", "sanitized"]


SPARK_MODE = ["Off", "On"]

[[depends-on]]
@PROJECT_LOWER@ = "*"

[[pins]]
@PROJECT_LOWER@ = { path = ".." }
