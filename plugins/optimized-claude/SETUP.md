# Optimized-Claude — One-Time Setup Catalog
<!-- Verified 2026-07. Run once per machine (global tools) + once per project (stack-specific). -->

Everything below is **verified real and current (2026)**. Install at **user/global scope so it applies to every future chat**. This file is consulted **once** — it is not part of the always-loaded doctrine, to keep per-session tokens low.

**Rules**
- **Idempotent:** check first (`claude mcp list`, `claude plugin list`, `gh auth status`), skip what's present, don't reinstall.
- **You (Claude) run the terminal commands.** **I run** only browser auth, pasting API keys/PATs, and the interactive `/plugin` TUI if a CLI command isn't recognized.
- **Don't boil the ocean:** add marketplaces + MCP + the always-on set now; install the rest **per project when its stack calls for it**.
- After a mid-session install, run `/reload-plugins`.
- **On success, write the marker** so future sessions skip setup: create an empty file `~/.claude/.optimized-claude-setup`.

---

## 0. Fast path (convenience)
Run `setup.ps1` (Windows/PowerShell) — it does §2.1–2.4 + the always-on plugins idempotently, then writes the marker. Review it first; set `CONTEXT7_API_KEY` / `GITHUB_PAT` env vars beforehand or it skips those steps. Manual steps are below if you prefer control.

---

## 2.1 Prerequisites (check; install only if missing)
```powershell
winget install -e --id GitHub.cli      # GitHub CLI — then 👤 I run: gh auth login
node -v ; git --version ; gh --version # Node (for npx), Git, gh must exist
```
Optional runtimes used by a few items: **uv** (`fetch` MCP, spec-kit) and **pipx** (SuperClaude). Install only if you want those rows.

## 2.2 MCP servers (`claude mcp add`, user scope)
```bash
# Core:
claude mcp add --transport http --scope user context7 https://mcp.context7.com/mcp --header "CONTEXT7_API_KEY: YOUR_KEY"   # fresh, version-correct library docs (saves tokens vs stale memory)
claude mcp add --scope user sequential-thinking -- npx -y @modelcontextprotocol/server-sequential-thinking                 # structured multi-step reasoning
claude mcp add --scope project memory -e MEMORY_FILE_PATH=./.claude/memory.jsonl -- npx -y @modelcontextprotocol/server-memory  # persistent memory (per-project by design; add inside each repo)
# GitHub — prefer the gh CLI (uses my login, no token). Optional richer MCP (needs a PAT with repo scope):
claude mcp add-json --scope user github '{"type":"http","url":"https://api.githubcopilot.com/mcp","headers":{"Authorization":"Bearer YOUR_GITHUB_PAT"}}'
# Situational:
claude mcp add --scope user playwright -- npx @playwright/mcp@latest   # browser / UI e2e
claude mcp add --scope user fetch -- uvx mcp-server-fetch              # URL→markdown (needs uv)
```

## 2.3 Add the plugin marketplaces (once, global)
```bash
claude plugin marketplace add anthropics/claude-plugins-official          # first-party (also auto-available)
claude plugin marketplace add anthropics/skills                           # Agent Skills  → marketplace: anthropic-agent-skills
claude plugin marketplace add wshobson/agents                             # 90+ workflows → marketplace: claude-code-workflows
claude plugin marketplace add VoltAgent/awesome-claude-code-subagents     # 154 subagents → marketplace: voltagent-subagents
claude plugin marketplace add anthropics/claude-plugins-community         # vetted 3rd-party → marketplace: claude-community
```
> If `claude plugin …` isn't recognized on my version, these map 1:1 to the interactive `/plugin` TUI (👤 I run it; the **Discover** tab shows exact slugs).

## 2.4 Install all official Agent Skills globally
```bash
npm i -g openskills && openskills install anthropics/skills --global
```
Or via plugins: `claude plugin install document-skills@anthropic-agent-skills` (docx/pdf/pptx/xlsx) and `claude plugin install example-skills@anthropic-agent-skills`.

## 2.5 Curated plugin catalog
Legend: **★ install now** · **● install for any code project** · **○ situational**. Install a row: `claude plugin install <slug>` (marketplace suffix shown).

**Always-on — `@claude-plugins-official`:**
| Plugin | | What it does |
|---|---|---|
| `security-guidance` | ★ | Hook that reviews edits/turns/commits for vulns (injection, XSS, SSRF, secrets, IDOR) and fixes inline |
| `claude-md-management` | ★ | Audits CLAUDE.md + captures session learnings → sharper context, fewer tokens |
| `session-report` | ● | HTML report of token/cache/subagent usage — instrument for cutting waste |
| `hookify` | ● | Turn plain-markdown rules into warn/block hooks (see hooks.md) |
| `claude-code-setup` | ● | Scans a repo, recommends tailored hooks/skills/MCP/subagents (run once per project) |

**Smarter reasoning & task completion:**
| Plugin | | Marketplace | What it does |
|---|---|---|---|
| `feature-dev` | ● | official | 7-phase feature workflow orchestrating explore→architect→review subagents |
| `code-simplifier` | ● | official | Refactors recently-changed code for clarity, behavior-preserving |
| `agent-teams` | ● | claude-code-workflows | Multi-agent teams (parallel review, hypothesis-driven debugging) |
| `skill-creator` | ● | official | Author/eval/optimize your own skills |
| `error-debugging` | ● | claude-code-workflows | Multi-agent root-cause + trace debugging |
| `plugin-dev` / `mcp-server-dev` | ○ | official | Author & validate plugins / build MCP servers |
| `math-olympiad` | ○ | official | Adversarial verifier subagents that attack proofs and abstain rather than bluff |

**GitHub repo automation & hygiene:**
| Plugin | | Marketplace | What it does |
|---|---|---|---|
| `commit-commands` | ● | official | `/commit`, `/commit-push-pr`, `/clean_gone` (needs `gh`) |
| `code-review` | ● | official | 4 parallel review subagents, posts confidence-scored (≥80) findings |
| `pr-review-toolkit` | ● | official | 6 specialized review subagents |
| `git-pr-workflows` | ● | claude-code-workflows | Git workflow + PR enhancement + onboarding |
| `cicd-automation` | ● | claude-code-workflows | Generates CI/CD + GitHub Actions pipelines |
| `documentation-generation` | ● | claude-code-workflows | Auto-gen OpenAPI / Mermaid / API docs |
| `codebase-cleanup` / `code-refactoring` | ○ | claude-code-workflows | Multi-agent tech-debt / dead-code cleanup |

**Testing & verification:**
| Plugin/Skill | | Marketplace | What it does |
|---|---|---|---|
| `unit-testing` | ● | claude-code-workflows | pytest/Jest generation with edge cases |
| `tdd-workflows` | ● | claude-code-workflows | Red-green-refactor, keeps changes test-verified |
| `comprehensive-review` | ● | claude-code-workflows | Architecture + security + quality over any diff |
| `webapp-testing` (skill) | ● | skills | Playwright launch/drive/verify of local web apps |
| `security-scanning` | ○ | claude-code-workflows | SAST, dep-vuln, container, OWASP Top-10 |

**Fewer tokens / context hygiene:** `session-report` ●, `claude-md-management` ★ (above), `documentation-standards` ○ (`@claude-code-workflows` — HADS semantic doc tagging), plus built-ins `/compact`, `/clear`, and Haiku routing (§2.6).

**Subagent orchestration:**
| Item | | What it does |
|---|---|---|
| `wshobson/agents` marketplace | ★ | 92 plugins / 199 subagents / 162 skills; each loads only its slice |
| `VoltAgent` packs | ● | `voltagent-core-dev`, `voltagent-lang`, `voltagent-infra`, `voltagent-qa-sec`, `voltagent-dev-exp`, `voltagent-meta` `@voltagent-subagents` |
| `full-stack-orchestration` | ○ | Coordinates backend/frontend/mobile/test/security/deploy (`@claude-code-workflows`) |

**Language intelligence — install only what a project's stack needs (`@claude-plugins-official`):**
`typescript-lsp` · `pyright-lsp` · `rust-analyzer-lsp` · `gopls-lsp` · `clangd-lsp` · `jdtls-lsp` · `csharp-lsp` · `ruby-lsp` · `php-lsp` · `kotlin-lsp` · `swift-lsp` · `lua-lsp` — real go-to-def / find-refs / type intelligence.

**Frontend / UI (only when building interfaces):** `frontend-design` ● (plugin+skill), `theme-factory` ○ (skill), `playground` ○ (`@official`), `web-artifacts-builder` ○ (skill).

**Global workflow frameworks (optional):**
- **SuperClaude** ● — global slash-commands/personas/modes: `pipx install SuperClaude && SuperClaude install` — <https://github.com/SuperClaude-Org/SuperClaude_Framework>
- **GitHub Spec Kit** ○ — spec-driven `/speckit.*`: `uv tool install specify-cli --from git+https://github.com/github/spec-kit.git` — <https://github.com/github/spec-kit>
- **claude-code-action** ○ — CI that responds to `@claude`: add `.github/workflows/claude.yml` — <https://github.com/anthropics/claude-code-action>

## 2.6 Model routing for cheap work
```
# .claude/agents/fast-worker.md
---
name: fast-worker
description: Fast, cheap file discovery, lookups, classification, and boilerplate. Use for high-volume mechanical subtasks.
model: haiku
---
You do high-volume, low-judgement work quickly and return only the essential result.
```

## 2.7 Built-ins (no install) — use them
`/code-review` · `/compact` & `/clear` · `/workflows` · plan mode (Shift+Tab) · `Explore`/`Plan`/`general-purpose` subagents · `/security-review`.

---

## 3. Verification & fallback ladder
Run after setup, then report one summary line + the 👤 steps left for me.
```bash
claude mcp list        # each core server present & reachable?
claude plugin list     # marketplaces added, always-on plugins enabled?
gh auth status         # authenticated?
```
Handle these failure modes instead of silently skipping:
- **`winget`/`node`/`npm` missing** → tell me to install Node.js + Git; don't fake the step.
- **`claude plugin` not recognized** (older CLI) → update (`npm i -g @anthropic-ai/claude-code@latest`) or use the `/plugin` TUI; note which.
- **`uv`/`pipx` missing** → skip `fetch`/spec-kit/SuperClaude and say so; offer the install command.
- **No `CONTEXT7_API_KEY` / `GITHUB_PAT`** → skip those rows; list them as 👤 steps. Never invent keys.
- **PAT scope errors** → the GitHub MCP needs `repo` (+ `workflow` for Actions); tell me to re-scope.
- **Corporate proxy / offline** → `npx`/remote MCP may fail; report the exact error, don't loop.
- **On full success** → `New-Item -ItemType File -Force ~/.claude/.optimized-claude-setup` (marker for §Activation).
