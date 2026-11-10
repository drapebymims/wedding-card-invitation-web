# Decision 0001 — Foundation 2 platform and model workflow

Status: adopted for new scaffolds; PR #1 merged to main as ccc87a4 (2026-10-16). Existing
applications are not migrated automatically.

Keep Python 3.12/x86_64, PostgreSQL 16, Cognito, S3/CloudFront and TypeScript frontends.
Use Terraform for persistent infrastructure and AWS SAM/CloudFormation for service/layer
resources. Use Python ZIP tooling plus AWS CLI v2 instead of a global Serverless CLI.
The Serverless 3 dependency audit exposed high/critical advisories; removing the Node
backend CLI avoids shipping that dependency tree and an unverified major/licensing change.

The topology is private by default. Auth and DB-free liveness do not need RDS. Runtime DB
credentials are separate from schema/migration credentials. Payments use runtime secret
references, never signature bypasses, and acknowledge only durable/committed processing.

Skill files remain plain Markdown with valid frontmatter, discoverable by file path from
AGENTS.md. One agent workflow defines authorization, evidence, review and handoff. Any
model may execute it; spawning agents is optional and subject to the active user's/tool
policy. Foundation should not assume one vendor's skill invocation, a model name or IDE.

Tradeoffs: private endpoints/NAT add operating cost; the included NAT/DB profile is not an
HA promise; CloudFormation stack ownership changes need a deliberate migration from
Serverless; new projects still need domain-specific APIs, UI, ownership rules and tests.
See setup.md for the implementation and review-coverage.md for validation limits.
