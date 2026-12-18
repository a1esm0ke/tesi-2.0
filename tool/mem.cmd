@echo off
rem Local project memory (ECC Memory Vault at workspace root).
rem Usage: tool\mem.cmd search "<query>" | save --title "..." --kind context --stdin | read <id> | doctor
rem Body via stdin: ... | tool\mem.cmd save --title "..." --kind context --stdin
setlocal
set "ECC_MEMORY_PROJECT_ROOT=%~dp0..\..\.."
set "ECC_MEMORY_HARNESS=opencode"
node "%ECC_MEMORY_PROJECT_ROOT%\ECC\scripts\ecc.js" memory %*
