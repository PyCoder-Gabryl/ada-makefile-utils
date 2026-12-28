#  =============================================================================
#  PROJECT:          @PROJECT@
#  AUTHOR:           @AUTHOR@
#  EMAIL:            @EMAIL@
#  GITHUB:           @GITHUB@
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Alire manifest for @PROJECT@.
#                    Manages dependencies (ada_toml, aunit, gnatprove, gnatcov) and OS env.
#  -----------------------------------------------------------------------------
#  PATH:             example/alire.toml
#  CREATED:          @DATE@
#  =============================================================================

#  ============================================================================
#  PROJECT METADATA
#  ============================================================================

name = "@PROJECT_LOWER@_example"
description = "@PROJECT@ Ada 2022 Application"
long-description = """
Ada 2022 application with SPARK verification and AUnit tests generated via AMU.
"""
version = "0.1.0"

authors = ["@AUTHOR@"]
maintainers = ["@AUTHOR@ <@EMAIL@>"]
maintainers-logins = ["@GITHUB_USER@"]
licenses = "Apache-2.0"
website = "@GITHUB@/@PROJECT_LOWER@"
tags = ["ada", "application", "spark", "aunit", "toml"]

#  ============================================================================
#  GNAT / GPRBUILD INTEGRATION
#  ============================================================================

executables = ["@PROJECT_LOWER@_example"]
project-files = ["@PROJECT_LOWER@_example.gpr"]

#  ============================================================================
#  OS-DEPENDENT ENVIRONMENT CONFIGURATION
#  ============================================================================

[environment.'case(os)'.macos]
ALIRE_HOST_OS.set = "macos"
MACOSX_DEPLOYMENT_TARGET.set = "@MACOS_TARGET@"

CFLAGS.set = "-isysroot @MACOS_SDK@"
CXXFLAGS.set = "-isysroot @MACOS_SDK@"
LDFLAGS.set = "-isysroot @MACOS_SDK@"
#  Forces Apple clang/ld tools to use the active macOS CommandLineTools/Xcode SDK.
SDKROOT.set = "@MACOS_SDK@"

#  EDUCATION (macOS + FSF GNAT / C-backed Alire crates such as Ada_GUI, SDL2, SQLite):
#  gprbuild does not forward CFLAGS/LDFLAGS to .c units inside external Alire crates
#  (e.g. sqlite3.c in simple_components), and FSF gcc ignores Apple's SDKROOT env var.
#  C_INCLUDE_PATH and LIBRARY_PATH expose the active macOS SDK (via xcrun) and Homebrew
#  prefixes (/opt/homebrew on Apple Silicon, /usr/local on Intel) directly to FSF gcc/ld.
#  We use .append (not .prepend) so SDK headers follow GCC's internal headers, which is
#  required by GCC's #include_next <stdint.h>.
C_INCLUDE_PATH.append = "@MACOS_SDK@/usr/include:/opt/homebrew/include:/usr/local/include"
LIBRARY_PATH.append = "@MACOS_SDK@/usr/lib:/opt/homebrew/lib:/usr/local/lib"

[environment.'case(os)'.windows]
ALIRE_HOST_OS.set = "windows"

[environment.'case(os)'.linux]
ALIRE_HOST_OS.set = "linux"

[environment.'case(os)'.'...']
#  No extra SDK flags required on BSD systems.

#  ============================================================================
#  DEPENDENCIES
#  ============================================================================

[[depends-on]]
gnatprove = "*"       # SPARK formal verification tool
gnatcov = "*"         # Code coverage analysis tool
#  NOTE: aunit 27.0.0 has a regression (Tested_Line=0 -> CONSTRAINT_ERROR in Print_Location).
#  Waiting for >= 27.0.1 fix; if this crash occurs, pin aunit = "<27.0.0" (26.x).
aunit = "/=27.0.0 & <28.0.0" # Unit testing framework (xUnit style)
ada_toml = "*"        # TOML configuration parser

#  ============================================================================
#  GPRBUILD EXTERNALS
#  ============================================================================

[gpr-externals]
BUILD_MODE = ["debug", "release", "validation", "sanitized"]
SPARK_MODE = ["Off", "On"]

[[depends-on]]
@PROJECT_LOWER@ = "*"

[[pins]]
@PROJECT_LOWER@ = { path = ".." }
