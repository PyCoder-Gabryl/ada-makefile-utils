# AMU Helix configuration for @PROJECT@ (3 spaces, ada_language_server)
[language-server.ada-ls]
command = "ada_language_server"

[language-server.ada-ls.config.ada]
projectFile = "@PROJECT_LOWER@.gpr"

[[language]]
name = "ada"
roots = [".git", "@PROJECT_LOWER@.gpr"]
language-servers = ["ada-ls"]
indent = { tab-width = 3, unit = "   " }
auto-format = false
