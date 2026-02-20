# Claude Code Custom Commands

Custom slash commands for Claude Code CLI.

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

## Installation

Copy the command file to your project's `.claude/commands/` directory:

```bash
mkdir -p .claude/commands
cp vs-debug.md .claude/commands/
```

Or copy to your global commands directory:
```
C:\Users\<username>\.claude\commands\vs-debug.md
```
