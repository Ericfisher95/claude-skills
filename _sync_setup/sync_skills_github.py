# -*- coding: utf-8 -*-
"""
Sync local Antigravity skills (~/.gemini/config/skills) with GitHub (Ericfisher95/claude-skills).
Supports both push (default) and --pull (update local skills from GitHub) across multiple PCs.
Uses system `git` or portable MinGit (`~/.gemini/config/bin/mingit/cmd/git.exe`) + `gh auth token`.
"""

import argparse
import base64
import shutil
import subprocess
import sys
from pathlib import Path

OWNER = "Ericfisher95"
REPO = "claude-skills"
BRANCH = "main"
REMOTE_URL = f"https://github.com/{OWNER}/{REPO}.git"

HOME_DIR = Path.home()
CONFIG_DIR = HOME_DIR / ".gemini" / "config"
SKILLS_DIR = CONFIG_DIR / "skills"
AGENTS_SKILLS_DIR = HOME_DIR / ".agents" / "skills"
GIT_DIR = CONFIG_DIR / ".skills_git"


def find_bin(name: str, fallbacks: list[Path]) -> str:
    found = shutil.which(name)
    if found:
        return found
    for p in fallbacks:
        if p.exists():
            return str(p)
    raise FileNotFoundError(f"{name} not found.")


GIT = find_bin("git", [CONFIG_DIR / "bin" / "mingit" / "cmd" / "git.exe"])
GH = find_bin("gh", [Path(r"C:\Program Files\GitHub CLI\gh.exe")])


def get_gh_token() -> str:
    proc = subprocess.run([GH, "auth", "token"], capture_output=True, text=True, check=True)
    token = proc.stdout.strip()
    if not token:
        raise RuntimeError("Empty token from `gh auth token`. Run `gh auth login` first.")
    return token


def run_git(args: list[str], auth_header: str | None = None, check: bool = True) -> subprocess.CompletedProcess:
    cmd = [GIT]
    if auth_header:
        cmd.extend(["-c", f"http.https://github.com/.extraheader={auth_header}"])
    cmd.extend(["--git-dir", str(GIT_DIR), "--work-tree", str(SKILLS_DIR), *args])
    proc = subprocess.run(cmd, capture_output=True, text=True, encoding="utf-8", errors="replace")
    if check and proc.returncode != 0:
        raise RuntimeError(f"git {' '.join(args)} failed:\n{proc.stderr}\n{proc.stdout}")
    return proc


def write_excludes():
    info_dir = GIT_DIR / "info"
    info_dir.mkdir(parents=True, exist_ok=True)
    excludes = [
        ".git/",
        "node_modules/",
        "__pycache__/",
        ".venv/",
        ".pytest_cache/",
        ".DS_Store",
        "Thumbs.db",
    ]
    (info_dir / "exclude").write_text("\n".join(excludes) + "\n", encoding="utf-8")


def ensure_repo(auth_header: str):
    SKILLS_DIR.mkdir(parents=True, exist_ok=True)
    if not GIT_DIR.exists():
        subprocess.run([GIT, "init", "--bare", str(GIT_DIR)], check=True, capture_output=True)
        run_git(["config", "core.bare", "false"])
        run_git(["config", "user.name", OWNER])
        run_git(["config", "user.email", f"{OWNER}@users.noreply.github.com"])
        run_git(["remote", "add", "origin", REMOTE_URL])
        write_excludes()
        fetch = run_git(["fetch", "origin", BRANCH], auth_header=auth_header, check=False)
        if fetch.returncode == 0:
            run_git(["reset", "--soft", "FETCH_HEAD"])
        run_git(["checkout", "-B", BRANCH])
    else:
        write_excludes()


def sync_to_agents():
    if not AGENTS_SKILLS_DIR.exists():
        return
    for skill_dir in SKILLS_DIR.iterdir():
        if not skill_dir.is_dir() or not (skill_dir / "SKILL.md").exists():
            continue
        target = AGENTS_SKILLS_DIR / skill_dir.name
        if target.exists():
            shutil.copy2(skill_dir / "SKILL.md", target / "SKILL.md")


def do_pull(auth_header: str):
    ensure_repo(auth_header)
    run_git(["fetch", "origin", BRANCH], auth_header=auth_header)
    run_git(["checkout", "-B", BRANCH])
    run_git(["reset", "--hard", f"origin/{BRANCH}"])
    sync_to_agents()
    sha = run_git(["rev-parse", "--short", "HEAD"]).stdout.strip()
    print(f"Pulled latest skills from https://github.com/{OWNER}/{REPO} (commit {sha}).")


def do_push(auth_header: str, commit_msg: str):
    ensure_repo(auth_header)
    run_git(["add", "-A"])

    status = run_git(["status", "--porcelain"]).stdout.strip()
    if status:
        run_git(["commit", "-m", commit_msg])

    fetch = run_git(["fetch", "origin", BRANCH], auth_header=auth_header, check=False)
    if fetch.returncode == 0:
        behind = run_git(["rev-list", "--count", f"{BRANCH}..origin/{BRANCH}"], check=False)
        if behind.returncode == 0 and int(behind.stdout.strip() or "0") > 0:
            run_git(["rebase", f"origin/{BRANCH}"])

    ahead = run_git(["rev-list", "--count", f"origin/{BRANCH}..{BRANCH}"], check=False)
    if ahead.returncode == 0 and ahead.stdout.strip() == "0" and not status:
        print(f"Already up to date with {OWNER}/{REPO}.")
        return

    run_git(["push", "-u", "origin", BRANCH], auth_header=auth_header)
    sha = run_git(["rev-parse", "--short", "HEAD"]).stdout.strip()
    changed_count = len([line for line in status.splitlines() if line.strip()])
    print(f"Synced to https://github.com/{OWNER}/{REPO} (commit {sha}, {changed_count} file(s) changed).")


def main():
    parser = argparse.ArgumentParser(description="Sync Antigravity skills with GitHub.")
    parser.add_argument("--pull", action="store_true", help="Pull latest skills from GitHub to local.")
    parser.add_argument("message", nargs="*", help="Commit message when pushing.")
    args = parser.parse_args()

    token = get_gh_token()
    b64 = base64.b64encode(f"x-access-token:{token}".encode("utf-8")).decode("ascii")
    auth_header = f"AUTHORIZATION: basic {b64}"

    if args.pull:
        do_pull(auth_header)
    else:
        commit_msg = " ".join(args.message).strip() or "chore(skills): auto-sync local skills"
        do_push(auth_header, commit_msg)


if __name__ == "__main__":
    main()
