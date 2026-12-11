$ErrorActionPreference = "Stop"

$configDir = Join-Path $env:USERPROFILE ".gemini\config"
$skillsDir = Join-Path $configDir "skills"
$rulesDir = Join-Path $configDir "rules"
$setupDir = Join-Path $skillsDir "_sync_setup"
$gitDir = Join-Path $configDir ".skills_git"

New-Item -ItemType Directory -Force -Path $rulesDir | Out-Null

Copy-Item (Join-Path $setupDir "sync_skills_github.py") (Join-Path $configDir "sync_skills_github.py") -Force
Copy-Item (Join-Path $setupDir "sync-skills-github.md") (Join-Path $rulesDir "sync-skills-github.md") -Force

# If cloned with .git inside skills/, move .git out to .skills_git so skills/ stays clean
$embeddedGit = Join-Path $skillsDir ".git"
if ((Test-Path $embeddedGit) -and -not (Test-Path $gitDir)) {
    Move-Item $embeddedGit $gitDir
    $gitExe = (Get-Command git -ErrorAction SilentlyContinue).Source
    if ($gitExe) {
        & $gitExe --git-dir $gitDir config core.bare false
    }
}

Write-Host "Setup complete! Skills + auto-sync rule installed under $configDir"
