# Claude Code Custom Resources

Custom commands and fixes for Claude Code CLI on Windows.

## Commands

### vs-debug

Build project and launch Visual Studio 2022 for debugging.

```text
/vs-debug <project_path>
```

**Arguments:**
- `project_path` - Path to .sln, .csproj, or executable file

**Features:**
- Build project in Debug configuration
- Launch Visual Studio 2022
- Attach to processes (by PID or name)
- Debug controls: Step Over/Into/Out, Continue, Break, Stop
- Inspect: Call stack, local variables, breakpoints

**Requirements:**
- Visual Studio 2022
- PowerShell 7+ (pwsh)
- .NET SDK

See [commands/](commands/) for installation.

## Hooks

### Windows Hook Fix

Fix for `${CLAUDE_PLUGIN_ROOT}` not expanding in hook configurations on Windows.

**Problem**: After Claude Code updates, plugin hooks fail with errors.

**Solution**: Run the fix script or manually replace environment variables with hardcoded paths.

```powershell
pwsh -File fix-claude-hooks.ps1
```

See [hooks/](hooks/) for detailed documentation.

## Installation

### Commands

Copy to your project's `.claude/commands/` directory:

```bash
mkdir -p .claude/commands
cp commands/vs-debug.md .claude/commands/
```

Or globally:
```
C:\Users\<username>\.claude\commands\vs-debug.md
```

### Hooks

After Claude Code updates, run the fix script:
```powershell
pwsh -File hooks/fix-claude-hooks.ps1
```
