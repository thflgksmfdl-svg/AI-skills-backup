$ErrorActionPreference = "Stop"

$repoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$agentsSkills = Join-Path $repoRoot ".agents\skills"
$claudeRoot = Join-Path $repoRoot ".claude"
$claudeSkills = Join-Path $claudeRoot "skills"

if (-not (Test-Path $agentsSkills -PathType Container)) {
    throw "Missing source skills folder: $agentsSkills"
}

if (-not (Test-Path $claudeRoot -PathType Container)) {
    New-Item -ItemType Directory -Path $claudeRoot | Out-Null
}

if (-not (Test-Path $claudeSkills -PathType Container)) {
    New-Item -ItemType Directory -Path $claudeSkills | Out-Null
}

$skills = Get-ChildItem -Path $agentsSkills -Directory | Sort-Object Name

foreach ($skill in $skills) {
    $junctionPath = Join-Path $claudeSkills $skill.Name
    $targetPath = $skill.FullName

    if (Test-Path $junctionPath) {
        $item = Get-Item -LiteralPath $junctionPath -Force

        if ($item.LinkType -eq "Junction") {
            $resolvedTarget = ($item.Target | Select-Object -First 1)
            if ($resolvedTarget -eq $targetPath) {
                Write-Host "[skip] $($skill.Name)"
                continue
            }

            throw "Existing junction has a different target: $junctionPath -> $resolvedTarget"
        }

        throw "Existing non-junction path blocks creation: $junctionPath"
    }

    New-Item -ItemType Junction -Path $junctionPath -Target $targetPath | Out-Null
    Write-Host "[link] $($skill.Name)"
}

$agentsCount = (Get-ChildItem -Path $agentsSkills -Directory).Count
$claudeCount = (Get-ChildItem -Path $claudeSkills -Directory).Count

Write-Host ""
Write-Host "Agents skills : $agentsCount"
Write-Host "Claude skills : $claudeCount"

if ($agentsCount -ne $claudeCount) {
    throw "Skill counts do not match after setup."
}

Write-Host "Junction setup complete."

