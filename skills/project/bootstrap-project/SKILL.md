---
name: bootstrap-project
description: "Start a project from foundation, select a profile and verify its actual setup."
---

# Create and configure a project

Read docs/setup.md and docs/project-brief.md. Identify audience, freshness, auth, data,
payments/uploads, region and budget. Use the smallest profile: frontend-only needs
--no-materialize; a backend starts as one domain service, not speculative microservices.
Run scripts/scaffold-project.sh with explicit name/target/options. Never overwrite a repo.
Inspect foundation.project.json, the generated README and chosen design contract.
Run project-doctor.py, install/test/build the selected frontend, and package the backend
when present. Configure stage env from Terraform outputs without reading secret values.
For AWS adoption follow docs/setup.md: private network, migrations, layer/services, frontend,
live smoke. Never claim scaffold completion means cloud readiness. Record the handoff.
