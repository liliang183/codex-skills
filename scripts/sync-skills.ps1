[CmdletBinding()]
param(
    [string[]]$Skill,
    [switch]$UpdateExisting,
    [string]$TargetRoot
)

$ErrorActionPreference = 'Stop'

function Get-SkillFilter {
    param([string[]]$Values)

    $result = @()
    foreach ($value in $Values) {
        if ([string]::IsNullOrWhiteSpace($value)) {
            continue
        }

        $result += $value.Split(',', [System.StringSplitOptions]::RemoveEmptyEntries)
    }

    return $result | ForEach-Object { $_.Trim() } | Where-Object { $_ } | Select-Object -Unique
}

function Get-RepoSkillDirectories {
    param([string]$RepoRoot)

    Get-ChildItem -Path $RepoRoot -Directory | Where-Object {
        Test-Path (Join-Path $_.FullName 'SKILL.md')
    } | Sort-Object Name
}

$repoRoot = Split-Path -Parent $PSScriptRoot
$targetRoot = if ($TargetRoot) { $TargetRoot } else { Join-Path $HOME '.codex\skills' }
$selectedSkills = Get-SkillFilter -Values $Skill

New-Item -ItemType Directory -Path $targetRoot -Force | Out-Null

$repoSkills = @(Get-RepoSkillDirectories -RepoRoot $repoRoot)

if ($selectedSkills.Count -gt 0) {
    $repoSkills = @($repoSkills | Where-Object { $_.Name -in $selectedSkills })
    $missingSkills = @($selectedSkills | Where-Object { $_ -notin $repoSkills.Name })
    if ($missingSkills.Count -gt 0) {
        throw "Skills not found in repo: $($missingSkills -join ', ')"
    }
}

if ($repoSkills.Count -eq 0) {
    Write-Output 'No skills selected for sync.'
    exit 0
}

$installed = New-Object System.Collections.Generic.List[string]
$updated = New-Object System.Collections.Generic.List[string]
$skipped = New-Object System.Collections.Generic.List[string]

foreach ($skillDir in $repoSkills) {
    $destination = Join-Path $targetRoot $skillDir.Name

    if (-not (Test-Path $destination)) {
        Copy-Item -Path $skillDir.FullName -Destination $destination -Recurse
        $installed.Add($skillDir.Name)
        Write-Output "installed: $($skillDir.Name)"
        continue
    }

    if (-not $UpdateExisting) {
        $skipped.Add($skillDir.Name)
        Write-Output "skipped: $($skillDir.Name)"
        continue
    }

    Remove-Item -LiteralPath $destination -Recurse -Force
    Copy-Item -Path $skillDir.FullName -Destination $destination -Recurse
    $updated.Add($skillDir.Name)
    Write-Output "updated: $($skillDir.Name)"
}

Write-Output ''
Write-Output 'Summary:'
Write-Output "  Installed: $($installed.Count)"
Write-Output "  Updated:   $($updated.Count)"
Write-Output "  Skipped:   $($skipped.Count)"
