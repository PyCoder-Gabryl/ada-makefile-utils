{
  "name": "@PROJECT@",
  "files": [
    {
      "directory": "src",
      "recursive": true
    },
    {
      "directory": "tests",
      "recursive": true
    },
    {
      "directory": "data",
      "recursive": true
    }
  ],
  "build": {
    "default_target": "Buduj",
    "targets": [
      {
        "name": "Buduj",
        "build_cmd": "make build"
      },
      {
        "name": "Buduj Release",
        "build_cmd": "make build-release"
      },
      {
        "name": "Buduj Sanitized",
        "build_cmd": "make build-sanitized"
      },
      {
        "name": "Kontrola",
        "build_cmd": "make check"
      },
      {
        "name": "Testy AUnit",
        "build_cmd": "make test-aunit"
      },
      {
        "name": "Weryfikuj",
        "build_cmd": "make verify"
      }
    ]
  }
}
