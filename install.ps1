[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidateSet('Codex', 'Claude', 'Both')]
    [string]$Target,

    [switch]$Force
)

$ErrorActionPreference = 'Stop'

$skillName = 'ukrainian-lab-reports'
$source = Join-Path $PSScriptRoot 'skill'

if (-not (Test-Path -LiteralPath (Join-Path $source 'SKILL.md'))) {
    throw "Не знайдено $source\SKILL.md"
}

$destinations = switch ($Target) {
    'Codex' {
        Join-Path $env:USERPROFILE ".codex\skills\$skillName"
    }
    'Claude' {
        Join-Path $env:USERPROFILE ".claude\skills\$skillName"
    }
    'Both' {
        Join-Path $env:USERPROFILE ".codex\skills\$skillName"
        Join-Path $env:USERPROFILE ".claude\skills\$skillName"
    }
}

foreach ($destination in $destinations) {
    if (Test-Path -LiteralPath $destination) {
        if (-not $Force) {
            throw "Навичка вже існує: $destination. Повторіть команду з -Force для оновлення."
        }

        $resolvedDestination = [System.IO.Path]::GetFullPath($destination)
        $expectedSuffix = [System.IO.Path]::Combine('skills', $skillName)
        if (-not $resolvedDestination.EndsWith($expectedSuffix, [System.StringComparison]::OrdinalIgnoreCase)) {
            throw "Небезпечний шлях призначення: $resolvedDestination"
        }

        Remove-Item -LiteralPath $destination -Recurse -Force
    }

    $parent = Split-Path -Parent $destination
    New-Item -ItemType Directory -Path $parent -Force | Out-Null
    Copy-Item -LiteralPath $source -Destination $destination -Recurse
    Write-Host "Встановлено: $destination"
}
