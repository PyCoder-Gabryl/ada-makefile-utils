{
  "folders": [
    {
      "path": ".",
      "folder_exclude_patterns": [
        ".git",
        "obj",
        "bin",
        "lib",
        "alire",
        "config",
        "dump-txt",
        "vendor/*/obj",
        "vendor/*/bin",
        "vendor/*/lib"
      ]
    }
  ],
  "build_systems": [
    {
      "name": "AMU: Buduj",
      "shell_cmd": "make build",
      "working_dir": "$project_path"
    },
    {
      "name": "AMU: Buduj Release",
      "shell_cmd": "make build-release",
      "working_dir": "$project_path"
    },
    {
      "name": "AMU: Buduj Sanitized",
      "shell_cmd": "make build-sanitized",
      "working_dir": "$project_path"
    },
    {
      "name": "AMU: Testy AUnit",
      "shell_cmd": "make test-aunit",
      "working_dir": "$project_path"
    },
    {
      "name": "AMU: Weryfikuj",
      "shell_cmd": "make verify",
      "working_dir": "$project_path"
    }
  ],
  "settings": {
    "tab_size": 3,
    "translate_tabs_to_spaces": true,
    "rulers": [
      120
    ],
    "LSP": {
      "Ada": {
        "enabled": true,
        "command": [
          "ada_language_server"
        ],
        "settings": {
          "ada.projectFile": "@PROJECT_LOWER@.gpr"
        }
      }
    }
  }
}
