# Security boundaries and release decisions

| Asset/trust boundary | Default control | Application/release evidence still required |
|---|---|---|
| Public browser → API | Cognito pool/client checks, server-side role gates | Ownership/tenant checks for every domain ID and mutation |
| Browser login | Code+S256 PKCE, no public-client secret, signup off | OIDC state/nonce validation, MFA policy, safe token storage and sign-out |
| Runtime → DB | Private subnets, Lambda SG source, verify-full TLS, non-owner app role | Runner connectivity, live grants, load/concurrency limits, restore drill |
| Runtime → secrets | Exact runtime/payment secret ARNs; no admin-secret permission | Scoped deploy/runner identities, rotation and access review |
| API payload | Bounded strict JSON and pagination | Per-domain field/length/schema checks and business invariants |
| Payment provider → webhook | Raw signature checks, no bypass, 503 on uncommitted work | Idempotency/reconciliation, canonical amount/currency/reference, replay tests |
| User bytes → storage | Admin signing, bounded POST, UUID keys, private bucket | File-byte inspection/re-encoding, malware/quarantine and authorized download prefix |
| Infra state/artifacts | Ignored local artifacts, private/versioned/encrypted buckets, state locking example | Restricted state/deploy roles, retention, rollback and backup validation |
| Agent → tools | Explicit authorization/scope, data treated as data | Diff review and test evidence; no hidden production/sibling operations |

Auth and data functions have separate roles. Data role scopes Secrets Manager and S3
resources; EC2 ENI operations use wildcard resources because those control-plane APIs
require it. API throttling and reserved function concurrency are starting limits, not an
abuse-prevention guarantee. Add WAF/rate limits/quotas according to observed exposure.

The master DB password exists in Terraform state, encrypted/restricted state is mandatory.
The runtime secret contains a different username/password; migrations provision that role
inside the VPC and refresh grants. Never use master credentials for application requests.
The bundled AWS CA file is public trust material, not a private key; review CA rotations.

The baseline intentionally does not promise high availability: a micro database and an
optional single-AZ NAT have failure dependencies. Choose Multi-AZ, egress redundancy,
alerts and retention based on the project budget/SLO. A live account-specific plan and
smoke test remain necessary; mock/provider tests are not a security certification.

Historical pain-point rows describe earlier implementations. They cannot override current
security policy: “always ACK 200”, implicit auth, world-open DB ingress, administrator
runtime roles and deleting data stacks to fix rollbacks are not supported defaults.

Operational acceptance and scoped CI identity: see docs/operations.md.

Primary references:
- https://docs.aws.amazon.com/cognito/latest/developerguide/amazon-cognito-user-pools-using-tokens-verifying-a-jwt.html
- https://docs.aws.amazon.com/cognito/latest/developerguide/using-pkce-in-authorization-code.html
- https://docs.aws.amazon.com/secretsmanager/latest/userguide/vpc-endpoint-overview.html
- https://docs.aws.amazon.com/lambda/latest/dg/python-layers.html
- https://docs.stripe.com/webhooks
