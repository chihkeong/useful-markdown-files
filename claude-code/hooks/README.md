# Claude Code Windows Hook Fixes

Fix for `${CLAUDE_PLUGIN_ROOT}` environment variable not expanding properly in hook commands on Windows.

## Problem

After Claude Code updates, plugin hooks fail with errors like:
```
UserPromptSubmit hook error
PreToolUse hook error
```

**Root Cause**: The `${CLAUDE_PLUGIN_ROOT}` variable doesn't expand in JSON hook configurations on Windows.

## Solution

Replace `${CLAUDE_PLUGIN_ROOT}` with hardcoded absolute paths in hooks.json files.

## Files

| File | Description |
|------|-------------|
| `windows-hook-fix.md` | Detailed documentation of the fix |
| `fix-claude-hooks.ps1` | PowerShell script to auto-fix all hooks |

## Quick Fix

1. Copy `fix-claude-hooks.ps1` to your machine
2. Run after Claude Code updates:
   ```powershell
   pwsh -File fix-claude-hooks.ps1
   ```
3. Restart Claude Code

## Affected Plugins

- hookify (PreToolUse, PostToolUse, Stop, UserPromptSubmit)
- security-guidance (PreToolUse)
- ralph-wiggum (Stop)

## Manual Fix

Edit both marketplace and cache hooks.json files:

**Marketplace:**
```
C:\Users\<username>\.claude\plugins\marketplaces\claude-plugins-official\plugins\<plugin>\hooks\hooks.json
```

**Cache:**
```
C:\Users\<username>\.claude\plugins\cache\claude-plugins-official\<plugin>\<hash>\hooks\hooks.json
```

Replace:
```json
"command": "pwsh -NoProfile -Command \"& 'D:\\py397env\\Scripts\\python.exe' \\\"${CLAUDE_PLUGIN_ROOT}\\hooks\\script.py\\\"\""
```

With:
```json
"command": "pwsh -NoProfile -Command \"& 'D:\\py397env\\Scripts\\python.exe' 'C:\\Users\\<username>\\.claude\\plugins\\marketplaces\\claude-plugins-official\\plugins\\<plugin>\\hooks\\script.py'\""
```
