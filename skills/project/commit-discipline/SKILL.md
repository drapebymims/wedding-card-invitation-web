---
name: commit-discipline
description: "Choose branches, review secrets, commit changes and prepare a PR or handoff."
---

# Commit and deliver reviewable work

Read docs/agent-workflow.md. Preserve unrelated work, use an isolated review branch and
make coherent conventional commits. Foundation PRs target main; generated projects follow
their documented dev/prod policy. Do not force-push or merge/deploy beyond authorization.
Review the diff and include relevant checks, behavior/adoption impact and unrun gates in
PR descriptions. Keep env/state/plans/artifacts/credentials out of Git and logs. ARNs and
resource IDs are configuration, not passwords; examples use placeholders. Protect real
configuration according to the project's privacy requirements. Do not alter unrelated files.
Update handoff and append genuine new lessons. Deliver a concrete review URL/artifact.
