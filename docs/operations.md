# Operational acceptance before production

This file is a project decision checklist, not a claim that resources already exist.
Assign an owner, target and observed evidence for each item in the project brief/handoff.

| Area | Required decision and evidence |
|---|---|
| Account and state | Verify account/region, encrypted/versioned state bucket, S3 lockfile, distinct stage keys, state read/write access and recovery procedure. State and saved plans contain credentials. |
| CI identity | OIDC trust restricted to exact repository and protected branch/environment, STS audience and short sessions. Separate plan, deploy, migration and runtime identities. Scope artifact/CloudFormation/resource actions and PassRole to project roles with iam:PassedToService=lambda.amazonaws.com; use a permissions boundary where deploy can create roles. |
| Service ownership | Terraform owns persistent resources; SAM owns API/Lambda/logs/roles. Import or migrate existing resources deliberately. Preview production CloudFormation changesets and Terraform plans; record any replacement before execution. |
| Network | Verify private DNS/Secrets Manager/STS/S3 routes from the actual runner/functions; test external provider HTTPS only when NAT is enabled. Resolve CIDR overlap, regional endpoint/engine availability and quotas. |
| Availability and budget | Defaults are small, single-instance RDS and optional single-AZ NAT. Choose Multi-AZ/egress redundancy, RTO/RPO and cost alerts from the service SLO; record accepted failure dependencies. |
| Connection capacity | Measure database max_connections and reserved headroom, then budget across all DB-using functions/services, admin tools and migrations. Reserved concurrency 5 per function is a starter bound, not proof of safe aggregate load. Load-test cold/warm bursts; use RDS Proxy/pooling when justified. |
| Telemetry | Retained Lambda log groups are supplied. Define structured request/correlation IDs without tokens/PII/raw bodies, API 5xx/p95, Lambda errors/throttles, RDS connections/storage/CPU, failed migrations and webhook backlog alarms. Route alerts through an explicitly authorized destination and test alert delivery. |
| Recovery | Restore an RDS backup into an isolated environment and verify app/migration data and permissions. Record backup retention, restore owner and unique final-snapshot naming on teardown. Retain release artifacts/layer versions; test code rollback against forward-compatible schema. |
| Rotation | Rotate DB/provider credentials through controlled secret versions and the migration/grant procedure; test fresh connections and warm-container behavior. Review AWS RDS CA rotation/hostname validation; do not fix TLS by disabling checks. |
| Authentication | Test real code+S256 PKCE, OIDC state/nonce, password/MFA challenges, refresh, logout, wrong client, expired token and non-admin denial. Choose safe browser token storage, MFA and immediate revocation needs. Offline JWT verification alone cannot observe revocation. |
| Abuse and data | Enforce ownership/tenant isolation, rate/quotas and domain schemas. Choose WAF/CAPTCHA/quarantine/scanning based on exposure; test upload MIME spoofing and unauthorized downloads. Configure CSP from actual script/API origins and verify in a browser. |
| Payments | Complete provider sandbox/live onboarding, canonical amount/currency checks, atomic idempotency/replay handling, retry/backlog alerting and reconciliation. A redirect or signed event alone does not prove the order state is correct. |
| Frontend release | Verify customHttp.yml response headers on actual hosted routes, caching/fresh data, Vite rewrites versus Next static routes, mobile/keyboard/error states and the exact Amplify job/commit. |

The foundation CI uses no deployment credentials. A project must add its own authorized
release pipeline and scoped roles; do not attach AdministratorAccess to make CI pass.

Official Amplify references for the root build and header formats:
- https://docs.aws.amazon.com/amplify/latest/userguide/monorepo-configuration.html
- https://docs.aws.amazon.com/amplify/latest/userguide/custom-header-YAML-format.html
- https://docs.aws.amazon.com/amplify/latest/userguide/migrate-custom-headers.html
