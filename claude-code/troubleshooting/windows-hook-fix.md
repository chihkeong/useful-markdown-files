# Hook Command Issue Resolution

**Date**: 2026-01-20 (Updated: 2026-02-20)

## Problem

The `${CLAUDE_PLUGIN_ROOT}` environment variable does not expand properly in hook commands on Windows, causing hook execution failures.

**Affected Plugins**:
- ralph-wiggum (Stop hook - bash script)
- hookify (PreToolUse, PostToolUse, Stop, UserPromptSubmit - Python scripts)
- security-guidance (PreToolUse - Python script)

## Root Cause

- `${CLAUDE_PLUGIN_ROOT}` environment variable not properly expanding
- Complex nested quoting between Git Bash, PowerShell, and JSON
- Inconsistent use of `pwsh` vs `powershell.exe`

## Solution Pattern

**Rule**: Replace `${CLAUDE_PLUGIN_ROOT}` with hardcoded absolute paths.

### For Bash Scripts (ralph-wiggum pattern)

**Original (Failing)**:
```json
"command": "pwsh -Command '& \"C:\\Program Files\\Git\\usr\\bin\\bash.exe\" -l \"${CLAUDE_PLUGIN_ROOT}/hooks/stop-hook.sh\"'"
```

**Fixed**:
```json
"command": "powershell.exe -Command \"& 'C:\\Program Files\\Git\\usr\\bin\\bash.exe' -l 'C:\\Users\\root\\.claude\\plugins\\marketplaces\\claude-plugins-official\\plugins\\ralph-wiggum\\hooks\\stop-hook.sh'\""
```

### For Python Scripts (hookify/security-guidance pattern)

**Original (Failing)**:
```json
"command": "pwsh -NoProfile -Command \"& 'D:\\py397env\\Scripts\\python.exe' \\\"${CLAUDE_PLUGIN_ROOT}\\hooks\\userpromptsubmit.py\\\"\""
```

**Fixed**:
```json
"command": "pwsh -NoProfile -Command \"& 'D:\\py397env\\Scripts\\python.exe' 'C:\\Users\\root\\.claude\\plugins\\marketplaces\\claude-plugins-official\\plugins\\hookify\\hooks\\userpromptsubmit.py'\""
```

## Files to Update After Claude Code Update

Both **marketplace** and **cache** directories must be updated:

### 1. Hookify Plugin

**Marketplace**:
```
C:\Users\root\.claude\plugins\marketplaces\claude-plugins-official\plugins\hookify\hooks\hooks.json
```

**Cache**:
```
C:\Users\root\.claude\plugins\cache\claude-plugins-official\hookify\dbc4a7733cd4\hooks\hooks.json
```

**Commands to fix** (4 hooks):
- PreToolUse → `pretooluse.py`
- PostToolUse → `posttooluse.py`
- Stop → `stop.py`
- UserPromptSubmit → `userpromptsubmit.py`

### 2. Security-Guidance Plugin

**Marketplace**:
```
C:\Users\root\.claude\plugins\marketplaces\claude-plugins-official\plugins\security-guidance\hooks\hooks.json
```

**Cache**:
```
C:\Users\root\.claude\plugins\cache\claude-plugins-official\security-guidance\dbc4a7733cd4\hooks\hooks.json
```

**Command to fix**:
- PreToolUse → `security_reminder_hook.py`

### 3. Ralph-Wiggum Plugin

**Marketplace**:
```
C:\Users\root\.claude\plugins\marketplaces\claude-plugins-official\plugins\ralph-wiggum\hooks\hooks.json
```

**Cache**:
```
C:\Users\root\.claude\plugins\cache\claude-plugins-official\ralph-wiggum\dbc4a7733cd4\hooks\hooks.json
```

**Command to fix**:
- Stop → `stop-hook.sh`

## Complete Fixed Configurations

### hookify/hooks.json
```json
{
  "description": "Hookify plugin - User-configurable hooks from .local.md files",
  "hooks": {
    "PreToolUse": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "pwsh -NoProfile -Command \"& 'D:\\py397env\\Scripts\\python.exe' 'C:\\Users\\root\\.claude\\plugins\\marketplaces\\claude-plugins-official\\plugins\\hookify\\hooks\\pretooluse.py'\"",
            "timeout": 10
          }
        ]
      }
    ],
    "PostToolUse": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "pwsh -NoProfile -Command \"& 'D:\\py397env\\Scripts\\python.exe' 'C:\\Users\\root\\.claude\\plugins\\marketplaces\\claude-plugins-official\\plugins\\hookify\\hooks\\posttooluse.py'\"",
            "timeout": 10
          }
        ]
      }
    ],
    "Stop": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "pwsh -NoProfile -Command \"& 'D:\\py397env\\Scripts\\python.exe' 'C:\\Users\\root\\.claude\\plugins\\marketplaces\\claude-plugins-official\\plugins\\hookify\\hooks\\stop.py'\"",
            "timeout": 10
          }
        ]
      }
    ],
    "UserPromptSubmit": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "pwsh -NoProfile -Command \"& 'D:\\py397env\\Scripts\\python.exe' 'C:\\Users\\root\\.claude\\plugins\\marketplaces\\claude-plugins-official\\plugins\\hookify\\hooks\\userpromptsubmit.py'\"",
            "timeout": 10
          }
        ]
      }
    ]
  }
}
```

### security-guidance/hooks.json
```json
{
  "description": "Security reminder hook that warns about potential security issues when editing files",
  "hooks": {
    "PreToolUse": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "pwsh -NoProfile -Command \"& 'D:\\py397env\\Scripts\\python.exe' 'C:\\Users\\root\\.claude\\plugins\\marketplaces\\claude-plugins-official\\plugins\\security-guidance\\hooks\\security_reminder_hook.py'\""
          }
        ],
        "matcher": "Edit|Write|MultiEdit"
      }
    ]
  }
}
```

## Quick Fix Script

After a Claude Code update, run this to fix all hooks:

```powershell
# Hookify
$hookifyPath = "C:\Users\root\.claude\plugins\marketplaces\claude-plugins-official\plugins\hookify\hooks"
$hookifyCache = "C:\Users\root\.claude\plugins\cache\claude-plugins-official\hookify\dbc4a7733cd4\hooks"

# Security-guidance
$securityPath = "C:\Users\root\.claude\plugins\marketplaces\claude-plugins-official\plugins\security-guidance\hooks"
$securityCache = "C:\Users\root\.claude\plugins\cache\claude-plugins-official\security-guidance\dbc4a7733cd4\hooks"

# Replace ${CLAUDE_PLUGIN_ROOT} with actual path in all hooks.json files
Get-ChildItem -Path $hookifyPath, $hookifyCache, $securityPath, $securityCache -Filter "hooks.json" -Recurse | ForEach-Object {
    (Get-Content $_.FullName) -replace '\$\{CLAUDE_PLUGIN_ROOT\}', 'C:\Users\root\.claude\plugins\marketplaces\claude-plugins-official\plugins\hookify' | Set-Content $_.FullName
}
```

## Important Notes

1. **Restart Required**: Hooks are loaded into memory at startup. Changes require **complete Claude Code restart**.

2. **Pattern for Python hooks**:
   - Use `pwsh -NoProfile` (works fine for Python)
   - Use single quotes inside the command for the Python script path
   - JSON escape: `\\` for backslashes in paths

3. **Pattern for Bash hooks**:
   - Use `powershell.exe` (more reliable for bash.exe invocation)
   - Follow the quoting pattern: `"& 'path\\to\\bash.exe' -l 'path\\to\\script.sh'"`

4. **Cache Synchronization**: Both marketplace and cache directories must be updated.

5. **Hash in cache path may change**: The `dbc4a7733cd4` hash in the cache path may differ after updates. Check the actual cache directory structure.
