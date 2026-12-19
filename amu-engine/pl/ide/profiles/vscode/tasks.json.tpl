{
  "version": "2.0.0",
  "tasks": [
    {
      "label": "Ada: Buduj (Debug)",
      "type": "shell",
      "command": "make build",
      "group": "build",
      "problemMatcher": []
    },
    {
      "label": "Ada: Buduj (Release)",
      "type": "shell",
      "command": "make build-release",
      "group": "build",
      "problemMatcher": []
    },
    {
      "label": "Ada: Testy AUnit",
      "type": "shell",
      "command": "make test-aunit",
      "group": "test",
      "problemMatcher": []
    },
    {
      "label": "Ada: Bramka Verify",
      "type": "shell",
      "command": "make verify",
      "group": "test",
      "problemMatcher": []
    },
    {
      "label": "Ada: Kontrola stylu",
      "type": "shell",
      "command": "make format-check",
      "group": "test",
      "problemMatcher": []
    },
    {
      "label": "Ada: Uruchom",
      "type": "shell",
      "command": "make run",
      "group": "none",
      "problemMatcher": []
    }
  ]
}
