# Create, verify and release a project

Decide the tier with [sop.md](sop.md#deployment-tiers):

- **`basic`** — the stage owns its VPC and RDS instance. This is what `main` uses.
- **`shared`** — the stage attaches to **the same project's `main`**: own database, roles,
  secrets, Cognito pool and buckets; the host's network and instance. This is what `dev` uses,
  and it is the default shape: one project costs one RDS instance.
- **`demo`** — attaches to the shared demo host in a different (internal) account, dev only.
- **`custom`** — `basic` plus priced add-ons (VPC endpoints, NAT, and so on).

`shared` and `demo` use the same mechanics (`terraform.tfvars.demo` plus the host's outputs);
they differ only in whose network and instance they sit on.

## 0. Two stages, one instance (the default)

Deploy `main` first, because it creates the instance the second stage attaches to:

```bash
# --- main: owns everything
terraform -chdir=infra/terraform init
terraform -chdir=infra/terraform apply -var-file=terraform.tfvars
terraform -chdir=infra/terraform output -json > /tmp/<project>-main-outputs.json

# --- dev: attaches to main (own database, own role, own secret)
deployment_tier                 = "shared"
db_name                         = "<project>_dev"          # must differ from main's db_name
db_username                     = "<project>_dev"
app_db_username                 = "<project>_dev_app"
shared_vpc_id                   = "<vpc_id from the outputs>"
shared_subnet_ids               = ["<subnet-...>", "<subnet-...>"]
shared_lambda_security_group_id = "<lambda_security_group_id>"
shared_db_host                  = "<db_endpoint>"
shared_db_name                  = "<main's db_name>"
shared_db_admin_secret_arn      = "<db_admin_secret_arn>"
```

`terraform plan` refuses a `shared` stage that reuses the host's `db_name` or that fills in none
of the host inputs — a mis-configured attachment fails at plan time, not during a demo.

When a project outgrows the shared instance (prod latency, or a migration that needs headroom),
move `dev` to its own instance: set `deployment_tier = "basic"` and apply. That is a deliberate
step, not a default.

## 1. Choose and scaffold

Requirements: Bash, Python 3.12, Git; Node/npm for web apps; Terraform >=1.10 and AWS CLI
v2 for infrastructure/deployment. No model-specific skill runner or global Serverless CLI.

```bash
bash scripts/scaffold-project.sh portfolio ../portfolio --frontend next --no-materialize
bash scripts/scaffold-project.sh inventory ../inventory --frontend vite --services catalog --uploads
bash scripts/scaffold-project.sh shop ../shop --frontend next --services orders --payments chip,stripe --uploads
```

Run these from a foundation checkout. Names start with a lowercase letter, use lowercase
letters/digits/dashes and are <=32 characters. Service names also allow underscores;
`order-items` becomes `order_items_module`. Targets must not already exist. Generated
`foundation.project.json` records the selected profile; `docs/project-brief.md` records
requirements. Do not assume frontend/backend directories exist without checking it.

Frontend generators are pinned to create-next-app 16.4.2 / create-vite 9.2.1; Motion is
pinned to 14.3.0 and Oxlint to 1.88.0 at creation. Override CREATE_NEXT_APP_VERSION, CREATE_VITE_VERSION or
MOTION_VERSION only after testing a new baseline. Commit the root lockfile. The script configures Next static export while preserving generated
loaders/root settings, or selects Vite's dist artifacts, and commits after frontend setup.

```bash
python3 scripts/project-doctor.py
npm ci                 # frontend only; backend has no Node dependency/toolchain
npm run lint:web
npm run build:web
```

Inspect apps/web/out for Next or apps/web/dist for Vite. Check a real page/CSS utility,
mobile keyboard navigation and error/empty states. Required API data must not silently
fall back to mock products/prices. See docs/design-system.md and the selected design skill.

## 2. Plan identity, state and network before provisioning

Choose region, stages, budget, data ownership and deployment authorization in the brief.
Use temporary AWS identity (SSO locally, OIDC in CI), then `aws sts get-caller-identity`.
Use an encrypted/versioned private remote-state bucket with a distinct dev/prod key and
locking; copy templates/backend/terraform/backend.tf.example to backend.tf with actual
resource identifiers. Terraform state contains passwords even when outputs are sensitive.
Do not commit state, real tfvars, saved plans or env files. Review regional engine support.

Terraform creates private subnets in two AZs, RDS accessible only from the Lambda security
group, private Secrets Manager/STS endpoints and an S3 gateway endpoint. The default has
**no internet egress**. Public browser auth runs outside the VPC. Enable the explicit NAT
profile for payment/external HTTPS APIs used by private functions. Interface endpoints,
RDS and NAT incur charges; estimate the selected regional footprint before applying.
A single NAT is a cost-conscious option with an AZ failure dependency; choose multi-AZ
NAT/egress when the application's availability requirement justifies it.

Use project-specific bucket_suffix, DB identifiers, Cognito domain and frontend URL in
an ignored terraform.tfvars.dev/prod. Production requires HTTPS callbacks, at least seven
backup days and deletion protection. Never solve connectivity by opening RDS publicly.

```bash
terraform init
terraform validate
terraform plan -var-file=terraform.tfvars.dev -out=dev.tfplan
terraform show dev.tfplan
terraform apply dev.tfplan
terraform output -json > /tmp/project-outputs.json
```

Run in infra/terraform with the intended backend/profile. Stop on unexpected deletes or
replacements; verify state/account and review the plan. A zero-destroy plan alone does not
prove correctness. Production migration from an existing public DB needs its own backup,
network/state/rollback plan; this foundation change does not migrate it automatically.

## 3. Configure the project without copying secrets

From project root, using that stage's output JSON:

```bash
python3 scripts/configure-project.py /tmp/project-outputs.json --stage dev
python3 scripts/project-doctor.py --stage dev
```

The first command creates .env.dev with mode 0600 and refuses overwrite. It contains
resource configuration/secret references, not secret values. Dotenv is parsed as data;
never source untrusted env files as shell scripts. Keep profile credentials in the standard
AWS credential chain; project env files must not contain AWS access keys.

For payments, Terraform creates an empty stage secret when selected. Populate it with
provider keys, flags and configuration as a JSON object via an authorized secret-management
operation. Do not put keys into tfvars or Lambda/CloudFormation parameter values. See the
payments library README. Enable external egress before using provider APIs from the VPC.

## 4. Migrations and runtime grants

Use an authorized runner in the VPC with the Lambda security group and identity allowed
to read the admin/app secrets. Configure regional STS. A local workstation cannot reach
private RDS directly; use a controlled VPC build runner or an approved SSM tunnel/runner.
The template provisions networking, not a permanently running migration host.

Install the pinned Python dependencies for the runner (psycopg2-binary and boto3) in an
isolated Python 3.12 environment. From project root:

```bash
python3 scripts/migrate.py --stage dev
```

The runner checks account/stage, locks the migration transaction, verifies checksums,
applies new numbered SQL and creates/refreshes a separate non-owner app role. Runtime
gets data DML and sequence usage, not schema creation or the admin secret. Every future
migration reruns grants; the migration ledger remains read-only to runtime. Use transactional
SQL only; no embedded COMMIT/VACUUM/CONCURRENTLY statements. Retain historical migration
files; add corrective migrations instead of editing already-applied ones.

Default grants are for one application's public schema. For multi-tenant systems add
server-enforced tenant/record ownership and deliberate DB row policies; do not assume one
DB role provides per-user isolation. Adapt domain seeds before enabling SEED_DOMAIN_READY.

## 5. Build real backend artifacts

The layer requirements.lock pins **all** Linux Python 3.12 wheels with hashes. Source
requirements.in is for deliberate lock regeneration with scripts/lock-runtime.py, which
selects the foundation template or generated project layer. Re-audit and package-test changes. The package builder
preserves native .libs directories, bundles the public RDS CA certificate, and verifies
ZIP roots, excluded sensitive/test files and combined function+layer size.

```bash
python3 scripts/backend.py package --stage dev
```

Artifacts live under ignored .build/dev. A package-only layer ARN placeholder is a review
value; deploy always captures the real version from the completed layer stack. Each service
has template.json (SAM). The deployment bucket is private/versioned/encrypted. No Docker,
SAM CLI or Node backend dependency is needed for the scripted ZIP/AWS CLI path.

## 6. Release within the user's authorization

Verify migrations and application tests first, then:

```bash
python3 scripts/backend.py deploy --stage dev --migrations-verified
```

The script verifies the active account, builds artifacts, uploads/deploys the layer through
AWS CLI cloudformation package/deploy, captures its version ARN and deploys services with
that ARN. It uses bounded resource names and stage stacks. Deploy roles need scoped
CloudFormation/artifact upload and resource-management permissions plus PassRole for
project execution roles. Runtime roles are separate and cannot provision infrastructure.

After capturing the service ApiUrl output, set API_BASE_URL/ADMIN_TOKEN in your shell and run:

```bash
bash scripts/test-flow.sh
```

This is read-only: health, DB readiness, unauthenticated denial and admin access. Set
NON_ADMIN_TOKEN to verify role denial too; absence is reported as an unrun check. Add a
domain smoke flow with explicit test fixtures before production payments/order release.
Create staff in Cognito, complete their password/MFA setup, and assign admin membership
via an authorized operator. Public signup cannot grant that role. Browser auth uses an
OIDC client with code, S256 PKCE, state/nonce verification and the configured redirect URI.

Only then build/deploy the frontend to Amplify. Use root amplify.yml, appRoot apps/web and
AMPLIFY_MONOREPO_APP_ROOT=apps/web. buildPath is the repository root and artifacts use
apps/web/out or apps/web/dist. Headers live in root customHttp.yml. Vite needs an app-level SPA rewrite; Next static export
must not have it. Static builds must not overlap backend deploys they read from.

```bash
bash scripts/wait-amplify.sh <app-id> dev "" "$(git rev-parse HEAD)"
```

Check actual page bodies/assets/mobile behavior. Record commit, artifacts, layer ARN and
migration version. Promote to prod under the project's authorization policy after dev
acceptance. Retain prior layer versions/artifacts for code rollback; do not automatically
reverse migrations or delete persistent stacks to recover a failed deployment.

For production acceptance, record the decisions and observed evidence in docs/operations.md.

## Foundation validation and adoption

```bash
python3 -m venv .venv
. .venv/bin/activate
python3 -m pip install -r tests/requirements.txt
bash scripts/check-foundation.sh
```

CI also runs actual Terraform provider validation/mock plans and SAM translation. Mock
plans exercise topology/configuration; they do not prove regional quotas or live access.
Existing Serverless projects must deliberately adopt the new SAM stack ownership, private
DB topology, separate roles and code-flow auth; do not blindly copy/apply these templates.
Read docs/review-coverage.md for exact tests, limitations and migration implications.

## Database roles — the application is never the master

Terraform writes two names: `db_username` (the owner/migration role) and `app_db_username` (what
the Lambda authenticates as). The owner creates the second one:

```bash
# admin secret holds the master (db_username); app secret is rewritten in the same run
python3 scripts/db-roles.py \
  --admin-secret <project>-admin-db-credentials \
  --app-secret <project>-dev-db-credentials \
  --role <project>_dev_app --database <project>_dev
```

What it enforces, and why each line matters:

- **DML only.** No `CREATE`, no `CREATEDB`/`CREATEROLE`, no superuser. An application that can
  run DDL turns one leaked credential into a rewritten schema.
- **`ALTER DEFAULT PRIVILEGES`** for the admin role, so a migration's new table is already readable
  by the running application instead of failing with `permission denied` after deploy.
- **`REVOKE CONNECT … FROM PUBLIC`.** PostgreSQL grants CONNECT on every new database to everyone;
  without this, another project's role can open a session here and probe what was left ungranted.
- **The app secret is rewritten in the same run** as the role, so there is no window where the
  function holds a password the database rejects.

Keep the master in its own secret (e.g. `<project>-admin-db-credentials`) that is **never**
attached to a function. Migrations use it; nothing else does.

### The application role must own nothing

Grants are not enough if the app role also *owns* the database or its tables: an owner can
`DROP TABLE` whatever its grants say. Check and fix, in one pass, in each database:

```sql
-- who owns the objects, and the database itself
SELECT tableowner, count(*) FROM pg_tables WHERE schemaname = 'public' GROUP BY 1;
SELECT datname, pg_get_userbyid(datdba) FROM pg_database WHERE datname = current_database();

REASSIGN OWNED BY <app_role> TO <admin_role>;   -- objects: tables, sequences, views, functions
ALTER DATABASE <db> OWNER TO <admin_role>;

-- OWNERSHIP TRANSFER DROPS EVERY PRIVILEGE THE OLD OWNER GRANTED.
-- The app's CONNECT and its table grants came from the app role as owner, so they are gone now.
-- Re-grant immediately, in the same run, then verify a read, a write and a refused CREATE TABLE:
GRANT CONNECT ON DATABASE <db> TO <app_role>, <admin_role>;
GRANT USAGE ON SCHEMA public TO <app_role>;
GRANT SELECT, INSERT, UPDATE, DELETE, REFERENCES, TRIGGER ON ALL TABLES IN SCHEMA public TO <app_role>;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO <app_role>;
REVOKE CREATE ON SCHEMA public FROM <app_role>;   -- survives the transfer via pg_database_owner
```

Skipping the re-grant is a production outage: the database refuses the application's next
connection with `permission denied for database`. Existing pooled connections keep working, which
makes it look fine for a minute and then fail.

## Dev test accounts (default for every project)

Every project gets one account per role in its **dev** pool, so the app can be seen as a
salesperson, an agent, a dropship, an admin and an owner without inviting real people:

```bash
cp templates/dev-accounts.example.json <repo>/.dev/accounts.json   # git-ignored
python3 scripts/seed-dev-accounts.py <repo>/.dev/accounts.json --password '…'
```

The script is idempotent and does three things per role: the Cognito user (permanent password,
so no first-login challenge), membership of that role's group (the API reads `cognito:groups`),
and the row in the project's users table — a valid token with no row is a 403 by design, so the
row is not optional.

It refuses a secret or database whose name contains `prod`, `production` or `live`. These are
accounts with working passwords and full role grants; they must never exist outside dev. Keep
the password in `~/.hermes/secrets/`, never in the repo.

