[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$failures = [System.Collections.Generic.List[string]]::new()
$skillsRoot = Join-Path $PSScriptRoot 'skills'
$expectedSkills = @('dragon-tsl-to-bm', 'dragon-bm-minimization')

function Add-Failure {
    param([string]$Message)
    [void]$failures.Add($Message)
}

foreach ($skillName in $expectedSkills) {
    $skillRoot = Join-Path $skillsRoot $skillName
    $skillFile = Join-Path $skillRoot 'SKILL.md'

    if (-not (Test-Path -LiteralPath $skillFile -PathType Leaf)) {
        Add-Failure "Missing $skillName/SKILL.md"
        continue
    }

    $skillText = Get-Content -LiteralPath $skillFile -Raw
    $nameMatch = [regex]::Match($skillText, '(?m)^name:\s*([^\r\n]+)')
    if (-not $nameMatch.Success -or $nameMatch.Groups[1].Value.Trim() -ne $skillName) {
        Add-Failure "Frontmatter name does not match folder: $skillName"
    }

    $linkMatches = [regex]::Matches($skillText, '!?(?:\[[^]]*\])\(([^)]+)\)')
    foreach ($match in $linkMatches) {
        $target = $match.Groups[1].Value.Trim().Split(' ')[0].Trim('<>')
        if ($target -match '^[A-Za-z][A-Za-z0-9+.-]*:' -or
            $target.StartsWith('#') -or $target.StartsWith('/')) {
            continue
        }

        if (-not (Test-Path -LiteralPath (Join-Path $skillRoot $target))) {
            Add-Failure "Broken link in $skillName/SKILL.md: $target"
        }
    }

    foreach ($jsonFile in Get-ChildItem -LiteralPath $skillRoot -Filter '*.json' -File -Recurse) {
        try {
            Get-Content -LiteralPath $jsonFile.FullName -Raw | ConvertFrom-Json | Out-Null
        }
        catch {
            Add-Failure "Invalid JSON: $($jsonFile.FullName.Substring($PSScriptRoot.Length + 1))"
        }
    }

    foreach ($file in Get-ChildItem -LiteralPath $skillRoot -File -Recurse) {
        $text = Get-Content -LiteralPath $file.FullName -Raw
        if ($text -match '[A-Za-z]:\\|\\\\') {
            Add-Failure "Concrete Windows path found: $($file.FullName.Substring($PSScriptRoot.Length + 1))"
        }
        if ($text -match '\b0x[0-9A-Fa-f]+\b') {
            Add-Failure "Concrete hexadecimal constant found: $($file.FullName.Substring($PSScriptRoot.Length + 1))"
        }
    }
}

if ($failures.Count -gt 0) {
    $failures | ForEach-Object { Write-Error $_ }
    exit 1
}

Write-Host "PASS: validated $($expectedSkills.Count) skills."