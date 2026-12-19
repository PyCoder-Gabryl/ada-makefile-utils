#  =============================================================================
#  PROJECT:          @PROJECT@
#  AUTHOR:           @AUTHOR@
#  EMAIL:            @EMAIL@
#  GITHUB:           @GITHUB@
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Text formatting rules for @PROJECT@.
#                    Enforces 3-space Ada indentation, UTF-8 encoding, and LF endings.
#  -----------------------------------------------------------------------------
#  PATH:             .editorconfig
#  CREATED:          @DATE@
#  =============================================================================

root = true

#  Global settings for all files
[*]
charset = utf-8
end_of_line = lf
insert_final_newline = true
trim_trailing_whitespace = true
indent_style = space
indent_size = 4

#  Ada-specific settings (3-space standard)
[{*.ads,*.adb}]
indent_size = 3
max_line_length = 120

#  GPRbuild project files and Makefile
[{*.gpr,Makefile}]
indent_size = 3

#  Configuration files (2-space standard)
[{*.toml,*.yaml,*.yml}]
indent_size = 2

#  Markdown documentation
[*.md]
indent_size = 2
trim_trailing_whitespace = false
