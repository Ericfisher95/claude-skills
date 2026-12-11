# claude-skills

Auto-synced Antigravity / Claude skills repository (`Ericfisher95/claude-skills`).

## 在新电脑（如家里电脑）一键还原公司环境

1. 从你的 Google Drive（`jihaozhang1995@gmail.com`）文件夹 **`Antigravity_公司环境与视频同步`** 中，把以下两个压缩包下载到家里电脑的 **`下载（Downloads）`** 文件夹：
   - `02_工程代码备份/history-shorts-studio-backup.zip`
   - `03_Antigravity插件与配置备份/agy-config-backup.zip`
   （`01_成片与剧本Word/` 里存放所有终版 MP4 与 Word 剧本分镜，可按需取用。）

2. 打开家里电脑的 **PowerShell**，依次执行以下 3 行（会自动装齐 Git / gh / Node / Python / FFmpeg / edge-tts、拉取全部 30 个 Skills、还原插件与视频工程并 `npm install`）：
   ```powershell
   winget install --id Git.Git -e; winget install --id GitHub.cli -e
   gh auth login
   gh repo clone Ericfisher95/claude-skills "$env:USERPROFILE\.gemini\config\skills"; powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\.gemini\config\skills\_sync_setup\setup_home.ps1"
   ```

3. 打开 Antigravity，在插件面板里按需重新点一次 Google Drive / Supermemory 登录授权即可使用。

## 日常双向同步
- **公司或家里改了 skill**：Antigravity 会自动提交并推送到 GitHub；
- **另一台电脑拉取最新 skills**：
  ```powershell
  python "$env:USERPROFILE\.gemini\config\sync_skills_github.py" --pull
  ```
