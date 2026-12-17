#  =============================================================================
#  PROJECT:          @PROJECT@
#  AUTHOR:           @AUTHOR@
#  EMAIL:            @EMAIL@
#  GITHUB:           @GITHUB@
#  LICENSE:          Apache License 2.0
#  -----------------------------------------------------------------------------
#  DESCRIPTION:      Commitizen configuration (SemVer and Conventional Commits).
#  -----------------------------------------------------------------------------
#  PATH:             .cz.toml
#  CREATED:          @DATE@
#  =============================================================================

[tool.commitizen]
name = "cz_conventional_commits"
version = "0.1.0"
version_files = [
  "VERSION",
  "alire.toml:version"
]
tag_format = "v$version"
