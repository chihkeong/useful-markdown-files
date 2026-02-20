---
name: vs-debug
description: Build project and launch Visual Studio 2022 for debugging. Self-contained - works on any Windows machine with VS 2022.
arguments:
  - name: project_path
    description: Path to .sln, .csproj, or executable file
    required: true
---

# Visual Studio Debug Workflow (Portable)

Self-contained VS 2022 debugging skill. No external files required.

## Step 1: Create VS Debug Scripts (First Run Only)

Create the core debug script by writing this file to a temp location:

```powershell
# File: $env:TEMP\vs-debug-com.ps1
```

<details>
<summary>Click to expand: vs-debug-com.ps1 content</summary>

```powershell
param(
    [Parameter(Mandatory=$true)]
    [ValidateSet("Connect", "GetBreakpoints", "GetLocals", "GetCallStack", "Attach",
                 "StepOver", "StepInto", "StepOut", "Continue", "Stop",
                 "OpenSolution", "Build", "GetProcesses", "DebugExe", "ExecuteCommand")]
    [string]$Action,

    [string]$SolutionPath,
    [string]$ExePath,
    [string]$ProcessName,
    [int]$ProcessId,
    [string]$File,
    [int]$Line,
    [string]$Command,
    [string]$Configuration = "Debug"
)

function Get-VSInstance {
    try {
        $dte = [System.Runtime.InteropServices.Marshal]::GetActiveObject("VisualStudio.DTE.17.0")
        return $dte
    }
    catch {
        Write-Error "No running Visual Studio 2022 instance found."
        return $null
    }
}

switch ($Action) {
    "Connect" {
        $dte = Get-VSInstance
        if ($dte) {
            Write-Host "Connected to: $($dte.Name) $($dte.Version)"
            Write-Host "Mode: $($dte.Mode)"
            Write-Host "Solution: $($dte.Solution.FullName)"
            Write-Host "Debugger Mode: $($dte.Debugger.CurrentMode)"
        }
    }
    "GetBreakpoints" {
        $dte = Get-VSInstance
        if ($dte) {
            $bps = $dte.Debugger.Breakpoints
            Write-Host "Breakpoints ($($bps.Count)):"
            foreach ($bp in $bps) {
                Write-Host "  Line $($bp.Line) in $($bp.File)"
            }
        }
    }
    "GetLocals" {
        $dte = Get-VSInstance
        if ($dte) {
            $frame = $dte.Debugger.CurrentStackFrame
            foreach ($local in $frame.Locals) {
                Write-Host "  $($local.Name) = $($local.Value)"
            }
        }
    }
    "GetCallStack" {
        $dte = Get-VSInstance
        if ($dte) {
            foreach ($frame in $dte.Debugger.CurrentThread.CallStack) {
                Write-Host "  $($frame.FunctionName)"
            }
        }
    }
    "Attach" {
        $dte = Get-VSInstance
        if ($dte) {
            if ($ProcessId -gt 0) {
                $lp = $dte.Debugger.LocalProcesses | Where-Object { $_.ProcessID -eq $ProcessId }
                if ($lp) { $lp.Attach(); Write-Host "Attached to PID: $ProcessId" }
            }
            elseif ($ProcessName) {
                $procs = Get-Process -Name $ProcessName -ErrorAction SilentlyContinue
                foreach ($proc in $procs) {
                    $lp = $dte.Debugger.LocalProcesses | Where-Object { $_.ProcessID -eq $proc.Id }
                    if ($lp) { $lp.Attach(); Write-Host "Attached to $($proc.ProcessName) (PID: $($proc.Id))" }
                }
            }
        }
    }
    "StepOver" { (Get-VSInstance).Debugger.StepOver($false); Write-Host "Step Over" }
    "StepInto" { (Get-VSInstance).Debugger.StepInto($false); Write-Host "Step Into" }
    "StepOut" { (Get-VSInstance).Debugger.StepOut($false); Write-Host "Step Out" }
    "Continue" { (Get-VSInstance).Debugger.Go($false); Write-Host "Continuing..." }
    "Stop" { (Get-VSInstance).Debugger.StopDebugging(); Write-Host "Stopped" }
    "GetProcesses" {
        $dte = Get-VSInstance
        if ($dte) {
            $dte.Debugger.LocalProcesses | Select-Object ProcessID, Name | Sort-Object Name | Format-Table -AutoSize
        }
    }
    "ExecuteCommand" {
        $dte = Get-VSInstance
        if ($dte) { $dte.ExecuteCommand($Command); Write-Host "Executed: $Command" }
    }
    "OpenSolution" {
        try { $dte = [System.Runtime.InteropServices.Marshal]::GetActiveObject("VisualStudio.DTE.17.0") }
        catch { $dte = New-Object -ComObject "VisualStudio.DTE.17.0"; $dte.UserControl = $true }
        $dte.Solution.Open($SolutionPath)
        Write-Host "Opened: $SolutionPath"
    }
    "Build" {
        $dte = Get-VSInstance
        if ($dte) { $dte.Solution.SolutionBuild.Build($true); Write-Host "Build complete" }
    }
    "DebugExe" { if ($ExePath) { devenv /debugexe $ExePath } }
}
```
</details>

## Step 2: Execute Debug Workflow

### Build the Project

```bash
pwsh -Command "dotnet build '<PROJECT_PATH>' -c Debug"
```

### Launch Visual Studio

```bash
pwsh -Command "Start-Process devenv -ArgumentList '<SOLUTION_PATH>'"
```

Wait 3-5 seconds for VS to load.

### Debug Commands (Use These Directly)

**Connect to VS:**
```bash
pwsh -Command "powershell.exe -ExecutionPolicy Bypass -Command \"
    try {
        `$dte = [System.Runtime.InteropServices.Marshal]::GetActiveObject('VisualStudio.DTE.17.0')
        Write-Host 'Connected to:' `$dte.Name `$dte.Version
        Write-Host 'Solution:' `$dte.Solution.FullName
    } catch { Write-Error 'No VS 2022 instance found' }
\""
```

**Attach to process by PID:**
```bash
pwsh -Command "powershell.exe -ExecutionPolicy Bypass -Command \"
    `$dte = [System.Runtime.InteropServices.Marshal]::GetActiveObject('VisualStudio.DTE.17.0')
    `$lp = `$dte.Debugger.LocalProcesses | Where-Object { `$_.ProcessID -eq <PID> }
    if (`$lp) { `$lp.Attach(); Write-Host 'Attached to PID: <PID>' }
\""
```

**Attach to process by name:**
```bash
pwsh -Command "powershell.exe -ExecutionPolicy Bypass -Command \"
    `$dte = [System.Runtime.InteropServices.Marshal]::GetActiveObject('VisualStudio.DTE.17.0')
    `$procs = Get-Process -Name '<PROCESS_NAME>' -ErrorAction SilentlyContinue
    foreach (`$proc in `$procs) {
        `$lp = `$dte.Debugger.LocalProcesses | Where-Object { `$_.ProcessID -eq `$proc.Id }
        if (`$lp) { `$lp.Attach(); Write-Host 'Attached to:' `$proc.ProcessName 'PID:' `$proc.Id }
    }
\""
```

**Continue (F5):**
```bash
pwsh -Command "powershell.exe -ExecutionPolicy Bypass -Command \"
    (`[System.Runtime.InteropServices.Marshal]::GetActiveObject('VisualStudio.DTE.17.0')).Debugger.Go(`$false)
    Write-Host 'Continuing...'
\""
```

**Step Over (F10):**
```bash
pwsh -Command "powershell.exe -ExecutionPolicy Bypass -Command \"
    (`[System.Runtime.InteropServices.Marshal]::GetActiveObject('VisualStudio.DTE.17.0')).Debugger.StepOver(`$false)
    Write-Host 'Step Over'
\""
```

**Step Into (F11):**
```bash
pwsh -Command "powershell.exe -ExecutionPolicy Bypass -Command \"
    (`[System.Runtime.InteropServices.Marshal]::GetActiveObject('VisualStudio.DTE.17.0')).Debugger.StepInto(`$false)
    Write-Host 'Step Into'
\""
```

**Break All (Ctrl+Alt+Break):**
```bash
pwsh -Command "powershell.exe -ExecutionPolicy Bypass -Command \"
    (`[System.Runtime.InteropServices.Marshal]::GetActiveObject('VisualStudio.DTE.17.0')).ExecuteCommand('Debug.BreakAll')
    Write-Host 'Break All executed'
\""
```

**Stop Debugging (Shift+F5):**
```bash
pwsh -Command "powershell.exe -ExecutionPolicy Bypass -Command \"
    (`[System.Runtime.InteropServices.Marshal]::GetActiveObject('VisualStudio.DTE.17.0')).Debugger.StopDebugging()
    Write-Host 'Stopped'
\""
```

**Get Call Stack:**
```bash
pwsh -Command "powershell.exe -ExecutionPolicy Bypass -Command \"
    `$dte = [System.Runtime.InteropServices.Marshal]::GetActiveObject('VisualStudio.DTE.17.0')
    foreach (`$frame in `$dte.Debugger.CurrentThread.CallStack) {
        Write-Host `$frame.FunctionName
    }
\""
```

**Get Local Variables:**
```bash
pwsh -Command "powershell.exe -ExecutionPolicy Bypass -Command \"
    `$dte = [System.Runtime.InteropServices.Marshal]::GetActiveObject('VisualStudio.DTE.17.0')
    foreach (`$local in `$dte.Debugger.CurrentStackFrame.Locals) {
        Write-Host \"`$(`$local.Name) = `$(`$local.Value)\"
    }
\""
```

**List Attachable Processes:**
```bash
pwsh -Command "powershell.exe -ExecutionPolicy Bypass -Command \"
    `$dte = [System.Runtime.InteropServices.Marshal]::GetActiveObject('VisualStudio.DTE.17.0')
    `$dte.Debugger.LocalProcesses | Select-Object ProcessID, Name | Sort-Object Name
\""
```

## Quick Reference

| Action | Command |
|--------|---------|
| Build | `dotnet build '<path>' -c Debug` |
| Open VS | `Start-Process devenv -ArgumentList '<solution>'` |
| Attach | Use attach command above with PID or name |
| Continue | `Debugger.Go($false)` |
| Step Over | `Debugger.StepOver($false)` |
| Step Into | `Debugger.StepInto($false)` |
| Break | `ExecuteCommand('Debug.BreakAll')` |
| Stop | `Debugger.StopDebugging()` |

## Requirements

- Visual Studio 2022 Community (or any edition)
- PowerShell 7+ (pwsh)
- Windows PowerShell (powershell.exe) for COM access
- .NET SDK (for dotnet build)
