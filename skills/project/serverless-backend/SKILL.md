---
name: serverless-backend
description: "Implement handlers, shared Lambda runtime, SAM templates or backend packages."
---

# Build a Python AWS backend

Read docs/api-contract.md and docs/setup.md. The backend uses Python 3.12/x86_64 with
SAM/CloudFormation template.json; AWS CLI v2 handles upload/deploy. Do not install the
legacy Serverless CLI. Use scripts/backend.py package with an explicit stage.
Parse bounded JSON objects, role/ownership checks before DB access, DB-free auth/liveness,
parameterized SQL and generic server errors. Open DB only in routes that need it; release
cursors in finally even if cursor creation fails. Runtime role is not the migration owner.
Inspect ZIP root python/<project>_common for the layer, Linux native libraries, and the
combined function+layer size. Use hash-pinned requirements.lock; no third-party wheels in Git.
Test request denial/error paths, package actual artifacts, then record what was not deployed.
