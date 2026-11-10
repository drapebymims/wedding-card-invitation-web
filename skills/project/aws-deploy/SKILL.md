---
name: aws-deploy
description: "Provision or debug Terraform, SAM/CloudFormation, Lambda, Amplify and release workflows."
---

# Validate and release an AWS project

Read docs/setup.md, docs/security.md and docs/decisions/0001-platform.md. Use AWS CLI v2
with temporary identity (SSO/OIDC), confirm account/region/stage and scoped deploy rights.
Terraform owns persistent infra; SAM owns service APIs/functions/roles. Validate, inspect a
saved plan and stop on unexpected deletion/replacement. Never blindly apply or recreate a
data stack to repair a rollback. Remote encrypted stage state needs locking and backups.
Order: compatible migrations, layer, services, readiness/access smoke, frontend build.
Use backend.py package/deploy with explicit stage and migrations evidence. Keep prior layer
versions/artifacts for rollback; pruning does not fix the per-function 250 MiB package limit.
Poll Amplify by expected commit. A green build is not deployed acceptance: inspect content,
assets, denied access and target-device behavior. Promote only within user authorization.
