{
  "version": "2.0.0",
  "tasks": [
    {
      "label": "Ada: Build (Debug)",
      "type": "shell",
      "command": "make build",
      "group": "build",
      "problemMatcher": []
    },
    {
      "label": "Ada: Build (Release)",
      "type": "shell",
      "command": "make build-release",
      "group": "build",
      "problemMatcher": []
    },
    {
      "label": "Ada: Test AUnit",
      "type": "shell",
      "command": "make test-aunit",
      "group": "test",
      "problemMatcher": []
    },
    {
      "label": "Ada: Verify Gate",
      "type": "shell",
      "command": "make verify",
      "group": "test",
      "problemMatcher": []
    },
    {
      "label": "Ada: Format Check",
      "type": "shell",
      "command": "make format-check",
      "group": "test",
      "problemMatcher": []
    },
    {
      "label": "Ada: Run",
      "type": "shell",
      "command": "make run",
      "group": "none",
      "problemMatcher": []
    }
  ]
}
