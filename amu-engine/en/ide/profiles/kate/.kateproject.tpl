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
    "default_target": "Build",
    "targets": [
      {
        "name": "Build",
        "build_cmd": "make build"
      },
      {
        "name": "Build Release",
        "build_cmd": "make build-release"
      },
      {
        "name": "Build Sanitized",
        "build_cmd": "make build-sanitized"
      },
      {
        "name": "Check",
        "build_cmd": "make check"
      },
      {
        "name": "Test AUnit",
        "build_cmd": "make test-aunit"
      },
      {
        "name": "Verify",
        "build_cmd": "make verify"
      }
    ]
  }
}
