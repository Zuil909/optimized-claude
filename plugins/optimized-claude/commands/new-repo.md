---
description: Scaffold a cohesive GitHub repo for the current project (gitignore, license, README, first commit).
allowed-tools: Bash, Read, Write
argument-hint: "[repo-name] [--public|--private]"
---
Create or upgrade a cohesive repository for the current project, following the doctrine's GitHub lifecycle:

1. If this isn't a git repo yet, `git init -b main`.
2. Add anything missing: a language-appropriate `.gitignore`, a `LICENSE` (ask which; default MIT), and a real `README.md` (what it is, quickstart, usage, layout).
3. Stage and make an initial **Conventional Commit** (e.g. `feat: initial project scaffold`). Never stage secrets — use `.env.example`, not `.env`.
4. If I want it hosted, run `gh repo create $ARGUMENTS` — **confirm public vs private first**, then push.
5. Report the repo URL and what was created. Confirm with me before any force-push, public release, or delete.
