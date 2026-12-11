param(
    [string]$BackupDir = (Join-Path $env:USERPROFILE "Downloads")
)

$ErrorActionPreference = "Continue"

Write-Host "=== [1/4] 检查并安装基础软件环境 (Git, gh, Node.js, Python, FFmpeg) ===" -ForegroundColor Cyan
$packages = @(
    @{ Id = "Git.Git"; Cmd = "git" },
    @{ Id = "GitHub.cli"; Cmd = "gh" },
    @{ Id = "OpenJS.NodeJS.LTS"; Cmd = "node" },
    @{ Id = "Python.Python.3.13"; Cmd = "python" },
    @{ Id = "Gyan.FFmpeg"; Cmd = "ffmpeg" }
)
foreach ($pkg in $packages) {
    if (-not (Get-Command $pkg.Cmd -ErrorAction SilentlyContinue)) {
        Write-Host "Installing $($pkg.Id)..."
        winget install --id $pkg.Id -e --accept-source-agreements --accept-package-agreements --silent
    } else {
        Write-Host "OK: $($pkg.Cmd) already installed."
    }
}

# Refresh PATH for current session
$env:Path = [System.Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path", "User")

if (Get-Command python -ErrorAction SilentlyContinue) {
    Write-Host "Installing Python packages (edge-tts, python-docx)..."
    python -m pip install -q --upgrade edge-tts python-docx
}

Write-Host "`n=== [2/4] 配置 Skills 与 GitHub 双向自动同步 ===" -ForegroundColor Cyan
$configDir = Join-Path $env:USERPROFILE ".gemini\config"
$skillsDir = Join-Path $configDir "skills"
$rulesDir = Join-Path $configDir "rules"
$setupDir = Join-Path $skillsDir "_sync_setup"
$gitDir = Join-Path $configDir ".skills_git"
$agentsSkillsDir = Join-Path $env:USERPROFILE ".agents\skills"

New-Item -ItemType Directory -Force -Path $rulesDir, $agentsSkillsDir | Out-Null

Copy-Item (Join-Path $setupDir "sync_skills_github.py") (Join-Path $configDir "sync_skills_github.py") -Force
Copy-Item (Join-Path $setupDir "sync-skills-github.md") (Join-Path $rulesDir "sync-skills-github.md") -Force

$embeddedGit = Join-Path $skillsDir ".git"
if ((Test-Path $embeddedGit) -and -not (Test-Path $gitDir)) {
    Move-Item $embeddedGit $gitDir
    if (Get-Command git -ErrorAction SilentlyContinue) {
        git --git-dir $gitDir config core.bare false
    }
}

# Sync SKILL.md copies to ~/.agents/skills/
Get-ChildItem $skillsDir -Directory | Where-Object { Test-Path (Join-Path $_.FullName "SKILL.md") } | ForEach-Object {
    $dst = Join-Path $agentsSkillsDir $_.Name
    New-Item -ItemType Directory -Force -Path $dst | Out-Null
    Copy-Item (Join-Path $_.FullName "SKILL.md") (Join-Path $dst "SKILL.md") -Force
}

Write-Host "`n=== [3/4] 还原 Antigravity 插件、MCP 与设置 (agy-config-backup.zip) ===" -ForegroundColor Cyan
$cfgZip = Join-Path $BackupDir "agy-config-backup.zip"
if (Test-Path $cfgZip) {
    Expand-Archive -Path $cfgZip -DestinationPath $configDir -Force
    # Re-apply sync-skills-github.md just in case
    Copy-Item (Join-Path $setupDir "sync-skills-github.md") (Join-Path $rulesDir "sync-skills-github.md") -Force
    Write-Host "OK: Restored plugins, config.json, mcp_config.json, rules, and agy-beautify."
} else {
    Write-Host "SKIP: $cfgZip not found. Download it from Google Drive -> Antigravity_公司环境与视频同步/03_Antigravity插件与配置备份/ and re-run." -ForegroundColor Yellow
}

Write-Host "`n=== [4/4] 还原视频工程与依赖 (history-shorts-studio-backup.zip) ===" -ForegroundColor Cyan
$projZip = Join-Path $BackupDir "history-shorts-studio-backup.zip"
$projDir = Join-Path $env:USERPROFILE ".gemini\antigravity\scratch\history-shorts-studio"
if (Test-Path $projZip) {
    New-Item -ItemType Directory -Force -Path $projDir | Out-Null
    Expand-Archive -Path $projZip -DestinationPath $projDir -Force
    if ((Get-Command npm.cmd -ErrorAction SilentlyContinue) -and -not (Test-Path (Join-Path $projDir "node_modules"))) {
        Write-Host "Installing npm dependencies in history-shorts-studio..."
        Push-Location $projDir
        npm.cmd install
        Pop-Location
    }
    Write-Host "OK: Restored history-shorts-studio to $projDir"
} else {
    Write-Host "SKIP: $projZip not found. Download it from Google Drive -> Antigravity_公司环境与视频同步/02_工程代码备份/ and re-run." -ForegroundColor Yellow
}

Write-Host "`n全部还原步骤完成！请打开/重启 Antigravity（如有需要，在插件管理中重新登录 Google Drive / Supermemory 账号即可）。" -ForegroundColor Green
