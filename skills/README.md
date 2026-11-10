# Portable project skills

Start at AGENTS.md, then docs/agent-workflow.md. Every task skill is a folder containing
SKILL.md with name/description frontmatter. A model can read it directly; auto-discovery
and @skill syntax are optional tool capabilities, not requirements.

| Skill | Task |
|---|---|
| plan-first | Audit/plan authorized changes and define evidence |
| bootstrap-project | Profile, brief, scaffold, doctor and setup |
| serverless-backend | Python SAM handlers/runtime/ZIPs (historical skill name retained) |
| api-contract | Request/response, ownership and client contract |
| cognito-auth | Code/PKCE, JWT/client binding, roles and sessions |
| data-migrations | Checksums, grants, runner and schema ordering |
| static-frontend | Next/Vite build/freshness/UI verification |
| aws-deploy | Terraform/SAM/AWS CLI/Amplify and release evidence |
| commit-discipline | Scope, diff, secrets, commits/PRs/handoff |
| foundation-sync | Canonical-source checks and append-safe explicit sync |
| design-style | One language, semantic tokens and accessible components |

To use with any agent, point it at AGENTS.md or copy the workflow **folders** into the
agent's supported skill directory. Do not copy a nonexistent skills/project/*.md glob.
Keep their referenced docs/contracts available. Never install all design languages into a
model's active context: load one chosen language and relevant source files only.

The design catalog is vendored MIT content; provenance/license are in VENDORED.md and
design-system/LICENSE. Do not hand-edit it. Catalog refresh is deliberate and reviewable.
Canonical distribution requires foundation.repo.json, a clean source commit and explicit
target paths. A generated project cannot declare its rewritten copy canonical upstream.
