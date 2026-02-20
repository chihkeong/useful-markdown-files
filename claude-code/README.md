# Claude Code Resources

Custom commands, scripts, and troubleshooting guides for Claude Code CLI on Windows.

## Commands

Custom slash commands for Claude Code.

### [vs-debug](commands/vs-debug.md)

Build project and launch Visual Studio 2022 for debugging.

```text
/vs-debug <project_path>
```

**Features:**
- Build project in Debug configuration
- Launch Visual Studio 2022
- Attach to processes (by PID or name)
- Debug controls: Step Over/Into/Out, Continue, Break, Stop
- Inspect: Call stack, local variables, breakpoints

**Requirements:** Visual Studio 2022, PowerShell 7+, .NET SDK

## Scripts

Standalone PowerShell scripts.

### [fix-claude-hooks.ps1](scripts/fix-claude-hooks.ps1)

Fix plugin hooks after Claude Code updates.

```powershell
pwsh -File fix-claude-hooks.ps1
```

**What it fixes:** Replaces `${CLAUDE_PLUGIN_ROOT}` with hardcoded paths in hookify, security-guidance, and ralph-wiggum plugins.

## Troubleshooting

### [Windows Hook Fix Guide](troubleshooting/windows-hook-fix.md)

Detailed documentation for fixing `${CLAUDE_PLUGIN_ROOT}` not expanding in hook configurations on Windows.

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

### Scripts

Run directly or copy to a location in your PATH.
