# claude-skills

Auto-synced Antigravity / Claude skills repository (`Ericfisher95/claude-skills`).

## 在新电脑（如家里电脑）一键启用

1. 安装 GitHub CLI（如未安装）并登录同一个 GitHub 账号：
   ```powershell
   winget install --id GitHub.cli -e
   gh auth login
   ```
2. 拉取本仓库到 Antigravity 全局 `skills` 目录并运行配置脚本：
   ```powershell
   gh repo clone Ericfisher95/claude-skills "$env:USERPROFILE\.gemini\config\skills"
   powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\.gemini\config\skills\_sync_setup\setup_home.ps1"
   ```

配置完成后：
- 重启或新开 Antigravity 对话即可直接加载全部 skills；
- 以后在任意一台电脑修改了 skill，Antigravity 会自动提交并推送到 GitHub；
- 在另一台电脑需要拉取最新 skills 时，运行：
  ```powershell
  python "$env:USERPROFILE\.gemini\config\sync_skills_github.py" --pull
  ```
