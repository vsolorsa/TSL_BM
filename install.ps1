[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [string]$Destination = (Join-Path $HOME '.copilot\skills'),
    [ValidateSet('dragon-tsl-to-bm', 'dragon-bm-minimization')]
    [string[]]$Skill = @('dragon-tsl-to-bm', 'dragon-bm-minimization'),
    [switch]$Replace
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$sourceRoot = Join-Path $PSScriptRoot 'skills'
$backupRoot = Join-Path $Destination '.backup'
$timestamp = Get-Date -Format 'yyyyMMdd-HHmmss'

New-Item -ItemType Directory -Path $Destination -Force | Out-Null

foreach ($skillName in $Skill) {
    $source = Join-Path $sourceRoot $skillName
    $target = Join-Path $Destination $skillName

    if (-not (Test-Path -LiteralPath (Join-Path $source 'SKILL.md') -PathType Leaf)) {
        throw "Invalid skill source: $source"
    }

    if (Test-Path -LiteralPath $target) {
        if (-not $Replace) {
            throw "Skill already exists at $target. Use -Replace to back it up and update it."
        }

        $backup = Join-Path $backupRoot "$skillName-$timestamp"
        if ($PSCmdlet.ShouldProcess($target, "Back up to $backup")) {
            New-Item -ItemType Directory -Path $backupRoot -Force | Out-Null
            Copy-Item -LiteralPath $target -Destination $backup -Recurse
            Remove-Item -LiteralPath $target -Recurse -Force
        }
    }

    if ($PSCmdlet.ShouldProcess($target, "Install $skillName")) {
        Copy-Item -LiteralPath $source -Destination $target -Recurse
        Write-Host "Installed $skillName -> $target"
    }
}