---
description: Shell conventions for this Windows PowerShell 5.1 environment
---

# Shell rules

- The shell is Windows PowerShell 5.1: never use `&&` or `||`; chain commands with `;` or run them separately.
- Commands already run from the project root: do not `cd` into it.
- Never write command output to files inside the project (no `> file.txt`). Report results in chat only.
- Never create analysis, test-output or crash-log files in the project folder.