# Fix Claude Code Plugin Hooks
# Replaces ${CLAUDE_PLUGIN_ROOT} with hardcoded paths in hooks.json files
# Run this after Claude Code updates to restore hook functionality

$ErrorActionPreference = "Stop"

# Plugin paths
$pluginsRoot = "C:\Users\root\.claude\plugins\marketplaces\claude-plugins-official\plugins"
$cacheRoot = "C:\Users\root\.claude\plugins\cache\claude-plugins-official"

# Find cache hash dynamically (it may change after updates)
$hookifyCacheDir = Get-ChildItem -Path "$cacheRoot\hookify" -Directory -ErrorAction SilentlyContinue | Select-Object -First 1
$securityCacheDir = Get-ChildItem -Path "$cacheRoot\security-guidance" -Directory -ErrorAction SilentlyContinue | Select-Object -First 1
$ralphCacheDir = Get-ChildItem -Path "$cacheRoot\ralph-wiggum" -Directory -ErrorAction SilentlyContinue | Select-Object -First 1

$replacementPaths = @{
    "hookify" = "$pluginsRoot\hookify"
    "security-guidance" = "$pluginsRoot\security-guidance"
    "ralph-wiggum" = "$pluginsRoot\ralph-wiggum"
}

$filesToFix = @()

# Marketplace files
$filesToFix += "$pluginsRoot\hookify\hooks\hooks.json"
$filesToFix += "$pluginsRoot\security-guidance\hooks\hooks.json"
$filesToFix += "$pluginsRoot\ralph-wiggum\hooks\hooks.json"

# Cache files (if directories exist)
if ($hookifyCacheDir) {
    $filesToFix += "$($hookifyCacheDir.FullName)\hooks\hooks.json"
}
if ($securityCacheDir) {
    $filesToFix += "$($securityCacheDir.FullName)\hooks\hooks.json"
}
if ($ralphCacheDir) {
    $filesToFix += "$($ralphCacheDir.FullName)\hooks\hooks.json"
}

Write-Host "Fixing Claude Code plugin hooks..." -ForegroundColor Cyan
Write-Host ""

$fixedCount = 0

foreach ($file in $filesToFix) {
    if (Test-Path $file) {
        $content = Get-Content $file -Raw
        $originalContent = $content

        # Detect which plugin this file belongs to
        $pluginName = $null
        foreach ($key in $replacementPaths.Keys) {
            if ($file -match $key) {
                $pluginName = $key
                break
            }
        }

        if ($pluginName -and $content -match '\$\{CLAUDE_PLUGIN_ROOT\}') {
            $replacementPath = $replacementPaths[$pluginName]
            $content = $content -replace '\$\{CLAUDE_PLUGIN_ROOT\}', $replacementPath
            $content = $content -replace '\\\\",', "',"`
            Set-Content $file $content -NoNewline
            Write-Host "  Fixed: $file" -ForegroundColor Green
            $fixedCount++
        } else {
            Write-Host "  Skipped (no issues): $file" -ForegroundColor Gray
        }
    } else {
        Write-Host "  Not found: $file" -ForegroundColor Yellow
    }
}

Write-Host ""
if ($fixedCount -gt 0) {
    Write-Host "Fixed $fixedCount file(s)." -ForegroundColor Green
    Write-Host ""
    Write-Host "IMPORTANT: Restart Claude Code for changes to take effect." -ForegroundColor Yellow
} else {
    Write-Host "No files needed fixing." -ForegroundColor Cyan
}
