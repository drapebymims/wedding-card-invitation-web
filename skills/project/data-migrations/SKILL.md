---
name: data-migrations
description: "Change PostgreSQL schema, runtime grants, migrations or seed data."
---

# Migrate and protect project data

Read docs/setup.md and scripts/migrate.py. Use separate stage state and separate admin
and non-owner runtime credentials. Run the migration tool from an authorized VPC runner;
never open RDS publicly to make a local command work. Verify account and stage first.
Write numbered transactional SQL migrations; the runner checks duplicate versions/checksums
and applies each new file with the grant refresh in one transaction/advisory lock. Do not
embed COMMIT/VACUUM/CREATE INDEX CONCURRENTLY in these transaction-bound files.
Apply backwards-compatible schema additions before code. Defer destructive cleanup to a
separate approved release. Do not rewrite applied migrations. Check runtime readiness and
permission boundaries. Seeds are domain-specific; adapt them before enabling their flag.
