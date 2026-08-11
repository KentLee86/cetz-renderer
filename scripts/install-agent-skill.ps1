[CmdletBinding()]
param(
    [ValidateSet("Prompt", "Symlink", "Copy")]
    [string]$Mode = "Prompt",
    [switch]$Yes,
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"
$repoRoot = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot ".."))
$source = Join-Path $repoRoot "skills\cetz-renderer"

if (-not (Test-Path -LiteralPath (Join-Path $source "SKILL.md"))) {
    throw "Skill source not found: $source"
}

$targets = @(
    [pscustomobject]@{
        Name = "Codex and universal Agent Skills (.agents)"
        Path = Join-Path $repoRoot ".agents\skills\cetz-renderer"
    },
    [pscustomobject]@{
        Name = "Claude Code (.claude)"
        Path = Join-Path $repoRoot ".claude\skills\cetz-renderer"
    },
    [pscustomobject]@{
        Name = "Pi (.pi)"
        Path = Join-Path $repoRoot ".pi\skills\cetz-renderer"
    },
    [pscustomobject]@{
        Name = "OpenHands (.openhands)"
        Path = Join-Path $repoRoot ".openhands\skills\cetz-renderer"
    }
)

function Confirm-Choice([string]$Prompt, [bool]$DefaultYes) {
    if ($Yes) { return $true }
    $suffix = if ($DefaultYes) { "[Y/n]" } else { "[y/N]" }
    $answer = Read-Host "$Prompt $suffix"
    if ([string]::IsNullOrWhiteSpace($answer)) { return $DefaultYes }
    return $answer -match '^(?i:y|yes)$'
}

if ($Mode -eq "Prompt") {
    $answer = Read-Host "Installation method: symbolic link (recommended) or copy? [L/c]"
    $Mode = if ($answer -match '^(?i:c|copy)$') { "Copy" } else { "Symlink" }
}

Write-Host "Canonical skill: $source"
Write-Host "Method: $Mode"

foreach ($target in $targets) {
    $targetMode = $Mode
    $defaultInstall = $target.Path -match '\\(\.agents|\.claude)\\'
    if (-not (Confirm-Choice "Install for $($target.Name)?" $defaultInstall)) {
        Write-Host "SKIP $($target.Name)"
        continue
    }

    if ($target.Name -like "Claude Code*" -and $targetMode -eq "Symlink") {
        $claudeCommand = Get-Command claude -ErrorAction SilentlyContinue
        if ($claudeCommand) {
            $versionText = (& $claudeCommand.Source --version 2>$null | Out-String)
            if ($versionText -match '(\d+\.\d+\.\d+)' -and
                [version]$Matches[1] -lt [version]'2.1.203') {
                Write-Warning "Claude Code $($Matches[1]) predates official skill symlink support (2.1.203)."
                if (Confirm-Choice "Use copy mode for Claude Code?" $true) {
                    $targetMode = "Copy"
                }
            }
        }
    }

    if (Test-Path -LiteralPath $target.Path) {
        $sameTarget = $false
        try {
            $sameTarget = (Resolve-Path -LiteralPath $target.Path).Path -eq
                (Resolve-Path -LiteralPath $source).Path
        } catch {}

        if ($sameTarget) {
            Write-Host "OK   $($target.Path) already points to the canonical skill"
            continue
        }

        if (-not (Confirm-Choice "Target exists. Replace only this target: $($target.Path)?" $false)) {
            Write-Host "SKIP existing target $($target.Path)"
            continue
        }

        if ($DryRun) {
            Write-Host "DRY  remove $($target.Path)"
        } else {
            Remove-Item -LiteralPath $target.Path -Recurse -Force
        }
    }

    $parent = Split-Path -Parent $target.Path
    if ($DryRun) {
        Write-Host "DRY  create $($target.Path) using $targetMode"
        continue
    }

    New-Item -ItemType Directory -Path $parent -Force | Out-Null
    if ($targetMode -eq "Copy") {
        Copy-Item -LiteralPath $source -Destination $target.Path -Recurse
    } else {
        $relativeSource = [IO.Path]::GetRelativePath($parent, $source)
        try {
            New-Item -ItemType SymbolicLink -Path $target.Path -Target $relativeSource | Out-Null
        } catch {
            Write-Warning "Symbolic link failed for $($target.Name): $($_.Exception.Message)"
            if (-not (Confirm-Choice "Fall back to a copy for this target?" $true)) { throw }
            Copy-Item -LiteralPath $source -Destination $target.Path -Recurse
        }
    }

    if (-not (Test-Path -LiteralPath (Join-Path $target.Path "SKILL.md"))) {
        throw "Installation verification failed: $($target.Path)"
    }
    Write-Host "OK   $($target.Path)"
}

Write-Host "Done. Restart an agent if it does not detect the skill automatically."
