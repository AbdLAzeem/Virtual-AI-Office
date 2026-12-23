#requires -Version 5.1
<#
.SYNOPSIS
Clones upstream repositories for selected layers listed in repos.yaml.

.DESCRIPTION
Reads repos.yaml and clones matching repositories into vendor/<layer>/<id>.
Optional runtimes are skipped unless -IncludeOptional is set.
Use -DryRun to print the git commands without running them.
#>
[CmdletBinding()]
param(
    [string[]]$Layers = @(),
    [string]$Destination = 'vendor',
    [switch]$IncludeOptional,
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path -Parent $PSScriptRoot
$yamlPath = Join-Path $repoRoot 'repos.yaml'

if (-not (Test-Path -LiteralPath $yamlPath)) {
    throw "repos.yaml not found at $yamlPath"
}

function ConvertFrom-ReposYaml {
    param([Parameter(Mandatory = $true)][string]$Path)

    $items = New-Object System.Collections.Generic.List[object]
    $current = $null

    foreach ($raw in [System.IO.File]::ReadAllLines($Path)) {
        $line = $raw.TrimEnd()
        if ($line -match '^\s*-\s+id:\s*(.+?)\s*$') {
            if ($null -ne $current) { $items.Add([pscustomobject]$current) }
            $current = @{
                id = $Matches[1].Trim('"').Trim("'")
                url = ''
                layer = ''
                kind = ''
                default_branch = ''
            }
            continue
        }
        if ($null -ne $current -and $line -match '^\s{2,}([A-Za-z_]+):\s*(.*?)\s*$') {
            $key = $Matches[1]
            $value = $Matches[2].Trim('"').Trim("'")
            if ($current.ContainsKey($key)) { $current[$key] = $value }
        }
    }
    if ($null -ne $current) { $items.Add([pscustomobject]$current) }
    return $items
}

$repos = @(ConvertFrom-ReposYaml -Path $yamlPath)
if ($repos.Count -eq 0) {
    throw 'No repositories found in repos.yaml.'
}

$knownLayers = @($repos | ForEach-Object { $_.layer } | Sort-Object -Unique)

$requested = New-Object System.Collections.Generic.List[string]
foreach ($entry in $Layers) {
    foreach ($part in ($entry -split ',')) {
        $value = $part.Trim()
        if ($value) { $requested.Add($value) }
    }
}

if ($requested.Count -eq 0) {
    throw "Specify -Layers with a layer name, comma-separated list, or 'all'. Valid layers: $($knownLayers -join ', ')"
}

$selectAll = $false
foreach ($value in $requested) {
    if ($value -eq 'all' -or $value -eq '*') {
        $selectAll = $true
        continue
    }
    if ($knownLayers -notcontains $value) {
        throw "Unknown layer '$value'. Valid layers: $($knownLayers -join ', ')"
    }
}

if (-not [System.IO.Path]::IsPathRooted($Destination)) {
    $Destination = Join-Path $repoRoot $Destination
}

if (-not $DryRun -and -not (Get-Command git -ErrorAction SilentlyContinue)) {
    throw 'git was not found on PATH.'
}

$cloned = 0
$skipped = 0

foreach ($repo in $repos) {
    $inScope = $selectAll -or ($requested -contains $repo.layer)
    if (-not $inScope) { continue }

    if ($repo.kind -eq 'optional-runtime' -and -not $IncludeOptional) {
        Write-Host "SKIP optional: $($repo.id) ($($repo.layer)) - pass -IncludeOptional to clone"
        $skipped++
        continue
    }

    $target = Join-Path (Join-Path $Destination $repo.layer) $repo.id

    if (Test-Path -LiteralPath $target) {
        Write-Host "SKIP exists: $($repo.id) at $target"
        $skipped++
        continue
    }

    $gitArgs = @('clone', '--depth', '1', '--branch', $repo.default_branch, $repo.url, $target)

    if ($DryRun) {
        Write-Host "DRY-RUN: git $($gitArgs -join ' ')"
        continue
    }

    $parent = Split-Path -Parent $target
    if (-not (Test-Path -LiteralPath $parent)) {
        New-Item -ItemType Directory -Path $parent -Force | Out-Null
    }

    Write-Host "CLONE: $($repo.id) -> $target (branch $($repo.default_branch))"
    & git @gitArgs
    if ($LASTEXITCODE -ne 0) {
        throw "git clone failed for $($repo.id) with exit code $LASTEXITCODE"
    }
    $cloned++
}

Write-Host "Done. cloned=$cloned skipped=$skipped dry_run=$($DryRun.IsPresent)"
