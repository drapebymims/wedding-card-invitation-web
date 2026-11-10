---
name: api-contract
description: "Design or modify REST endpoints, HTTP clients, envelopes, pagination or errors."
---

# Define and verify APIs

Read docs/api-contract.md and contracts/openapi.yaml before adding endpoints.
Keep {success,data,error}; the HTTP body has one application data field. Axios wraps the
body separately. Do not add another success({data: ...}) layer without a documented need.
Use strict JSON-object parsing; reject malformed/oversized bodies and clamp pagination.
Bind every record/tenant read and mutation to server-verified ownership/permission. Do not
trust client role, amount, price, upload key or payment state. Apply server-side validation.
Update schema, consumers and handler/contract tests together. Test 400/401/403/404 and
server faults; gateway auth errors may have AWS bodies outside the application envelope.
