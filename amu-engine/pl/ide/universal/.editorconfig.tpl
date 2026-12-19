#  =============================================================================
#  PROJECT:          @PROJECT@
#  AUTHOR:           @AUTHOR@
#  EMAIL:            @EMAIL@
#  GITHUB:           @GITHUB@
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Konfiguracja standardów formatowania tekstu dla projektu @PROJECT@.
#                    Wymusza wcięcia 3 spacje dla Ady, UTF-8 oraz końce linii LF.
#  -----------------------------------------------------------------------------
#  PATH:             .editorconfig
#  CREATED:          @DATE@
#  =============================================================================

root = true

#  Ustawienia globalne dla wszystkich plików
[*]
charset = utf-8
end_of_line = lf
insert_final_newline = true
trim_trailing_whitespace = true
indent_style = space
indent_size = 4

#  Specyficzne ustawienia dla języka Ada (standard 3 spacje)
[{*.ads,*.adb}]
indent_size = 3
max_line_length = 120

#  Pliki projektu GPR i Makefile (spójność z projektem)
[{*.gpr,Makefile}]
indent_size = 3

#  Pliki konfiguracyjne (standard 2 spacje)
[{*.toml,*.yaml,*.yml}]
indent_size = 2

#  Dokumentacja
[*.md]
indent_size = 2
trim_trailing_whitespace = false
