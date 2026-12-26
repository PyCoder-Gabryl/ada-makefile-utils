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

CFLAGS.set = "-isysroot /Library/Developer/CommandLineTools/SDKs/MacOSX.sdk"
CXXFLAGS.set = "-isysroot /Library/Developer/CommandLineTools/SDKs/MacOSX.sdk"
LDFLAGS.set = "-isysroot /Library/Developer/CommandLineTools/SDKs/MacOSX.sdk"
#  Forces Apple CommandLineTools SDK across tools (prevents "-lSystem" linker error).
SDKROOT.set = "/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk"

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
