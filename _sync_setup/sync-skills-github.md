---
trigger: always_on
---

# Auto-Sync Skills to GitHub (`Ericfisher95/claude-skills`)

Whenever you create, update, or delete any skill under `~/.gemini/config/skills/` (Windows: `$env:USERPROFILE\.gemini\config\skills\`):

1. Keep `~/.agents/skills/<skill-name>/` in sync if the skill also exists there.
2. Immediately run the GitHub sync script so the changes are committed and pushed to `https://github.com/Ericfisher95/claude-skills`:
   ```powershell
   python "$env:USERPROFILE\.gemini\config\sync_skills_github.py" "chore(skills): update <skill-name>"
   ```
3. Report the resulting commit SHA / sync summary to the user.
