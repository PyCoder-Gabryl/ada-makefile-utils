#  =============================================================================
#  PROJECT:          @PROJECT@
#  AUTHOR:           @AUTHOR@
#  EMAIL:            @EMAIL@
#  GITHUB:           @GITHUB@
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Compiler, Alire, coverage, and IDE ignore rules for @PROJECT@.
#  -----------------------------------------------------------------------------
#  PATH:             .gitignore
#  CREATED:          @DATE@
#  =============================================================================

#  GNAT compiler and linker artifacts
*.o
*.obj
*.ali
*.a
*.so
*.dylib
*.dll
*.exe
*.gprc
.gnat/

#  Build output directories
obj/
bin/
lib/
build/
dist/

#  AUnit test harness objects and binaries
tests/obj/
tests/bin/
bench/obj/
bench/bin/

#  Code quality tools, GNATcov coverage, and metrics
*.trace
*.srctrace
*.map
coverage_report/
gnatcov_rts/
gnatcov_rts.gpr
*_metrics.txt

#  Alire workspace
alire/
.alr/
.alire/
alire.lock
alr.lock
config/
*_install_manifest.xml

#  AI context dumps and logs
dump-txt/
context.txt
/logs/
*.log
*.stdout
*.stderr
*.npp

#  IDEs and editors (multi-machine safe)
.idea/*
!.idea/runConfigurations/
!.idea/runConfigurations/*.xml
*.iml
out/
cmake-build-*/
.vscode/*
!.vscode/settings.json
!.vscode/tasks.json
!.vscode/launch.json
!.vscode/extensions.json
.zed/*
!.zed/settings.json
!.zed/tasks.json
.history/
*.code-workspace
*.bak
*.tmp
*.swp
*.swo
*~
*.orig

#  Operating systems
.DS_Store
.AppleDouble
.LSOverride
.cache/
.nfs*
Thumbs.db
Desktop.ini
$RECYCLE.BIN/

# Build artifacts inside vendored libraries (source code itself stays tracked)
vendor/*/obj/
vendor/*/lib/
vendor/*/bin/
vendor/*/alire/
vendor/*/config/
