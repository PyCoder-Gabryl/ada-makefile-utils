#  =============================================================================
#  PROJECT:          @PROJECT@
#  AUTHOR:           @AUTHOR@
#  EMAIL:            @EMAIL@
#  GITHUB:           @GITHUB@
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Reguły ignorowania plików kompilatora, Alire i IDE dla @PROJECT@.
#  -----------------------------------------------------------------------------
#  PATH:             .gitignore
#  CREATED:          @DATE@
#  =============================================================================

#  Artefakty kompilatora GNAT i konsolidatora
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

#  Katalogi wyjściowe budowania
obj/
bin/
lib/
build/
dist/

#  Obiekty i binaria uprzęży testowej AUnit
tests/obj/
tests/bin/
bench/obj/
bench/bin/

#  Narzędzia jakości kodu, pokrycie GNATcov i metryki
*.trace
*.srctrace
*.map
coverage_report/
gnatcov_rts/
gnatcov_rts.gpr
*_metrics.txt

#  Środowisko Alire
alire/
.alr/
.alire/
alire.lock
alr.lock
config/
*_install_manifest.xml

#  Zrzuty kontekstu dump-txt/ i pliki dziennika
dump-txt/
context.txt
/logs/
*.log
*.stdout
*.stderr
*.npp

#  Środowiska IDE i edytory (praca wielomaszynowa)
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

#  Systemy operacyjne
.DS_Store
.AppleDouble
.LSOverride
.cache/
.nfs*
Thumbs.db
Desktop.ini
$RECYCLE.BIN/

# Artefakty budowania bibliotek lokalnych w vendor/ (sam kod jest śledzony)
vendor/*/obj/
vendor/*/lib/
vendor/*/bin/
vendor/*/alire/
vendor/*/config/
