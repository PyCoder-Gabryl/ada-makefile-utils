{
  "version": "0.2.0",
  "configurations": [
    {
      "name": "Debug @PROJECT@ (macOS LLDB)",
      "type": "cppdbg",
      "request": "launch",
      "program": "${workspaceFolder}/bin/@PROJECT_LOWER@",
      "cwd": "${workspaceFolder}",
      "MIMode": "lldb"
    },
    {
      "name": "Debug @PROJECT@ (Linux GDB)",
      "type": "cppdbg",
      "request": "launch",
      "program": "${workspaceFolder}/bin/@PROJECT_LOWER@",
      "cwd": "${workspaceFolder}",
      "MIMode": "gdb"
    }
  ]
}
