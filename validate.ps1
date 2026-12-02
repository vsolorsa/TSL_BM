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

    if ($skillName -eq 'dragon-tsl-to-bm') {
        $manifestPath = Join-Path $skillRoot 'assets\manifest-template.json'
        $manifest = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json
        $allowedProfiles = @($manifest.execution_profile.allowed_values)
        $pipelineIds = @($manifest.conversion_pipeline | ForEach-Object { $_.id })
        $normalPipeline = @($manifest.execution_profile.profiles.normal.pipeline)
        $slicePipeline = @($manifest.execution_profile.profiles.slice.pipeline)

        if ($allowedProfiles.Count -ne 2 -or
            $allowedProfiles -notcontains 'normal' -or
            $allowedProfiles -notcontains 'slice') {
            Add-Failure 'TSL manifest must allow exactly normal and slice profiles'
        }
        if ($pipelineIds -notcontains 'slice_mode_prepare' -or
            $pipelineIds -notcontains 'direct_tsl_to_bm') {
            Add-Failure 'TSL manifest lacks the profile preparation or direct conversion stage'
        }
        if ($normalPipeline.Count -ne 1 -or
            $normalPipeline[0] -ne 'direct_tsl_to_bm') {
            Add-Failure 'Normal profile must use direct_tsl_to_bm without Slice preparation'
        }
        if ($slicePipeline -notcontains 'slice_mode_prepare' -or
            $slicePipeline -notcontains 'direct_tsl_to_bm' -or
            $manifest.execution_profile.profiles.slice.required_adapter -ne $true) {
            Add-Failure 'Slice profile must require preparation and direct conversion'
        }
        foreach ($profileName in @('normal', 'slice')) {
            $profile = $manifest.execution_profile.profiles.$profileName
            if ($profile.final_stage -ne 'direct_tsl_to_bm' -or
                $profile.artifact_type -ne 'bare-metal-obj') {
                Add-Failure "$profileName profile must end in a Bare Metal OBJ"
            }
        }

        $adapterPath = Join-Path $skillRoot 'assets\template-adapter-template.json'
        $adapter = Get-Content -LiteralPath $adapterPath -Raw | ConvertFrom-Json
        if ($adapter.execution_profiles.normal.preserve_source_hash -ne $true -or
            $adapter.adapter.applies_to_profiles -notcontains 'slice') {
            Add-Failure 'Template adapter does not preserve normal source or target Slice'
        }

        $gatesPath = Join-Path $skillRoot 'references\acceptance-gates.md'
        $gates = Get-Content -LiteralPath $gatesPath -Raw
        if ($gates -notmatch '(?m)^## G6 - Execution Profile Preparation\r?$' -or
            $gates -notmatch '(?m)^## G8 - Direct TSL to BM Conversion\r?$') {
            Add-Failure 'Acceptance gates do not model profile preparation and direct conversion'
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
        if ($text -match '(?i)\b(?:wiki\.ith|[A-Za-z0-9.-]+\.intel\.com)\b') {
            Add-Failure "Internal host found: $($file.FullName.Substring($PSScriptRoot.Length + 1))"
        }
    }
}

if ($failures.Count -gt 0) {
    $failures | ForEach-Object { Write-Error $_ }
    exit 1
}

Write-Host "PASS: validated $($expectedSkills.Count) skills."