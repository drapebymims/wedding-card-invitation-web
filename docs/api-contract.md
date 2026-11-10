# REST API contract

contracts/openapi.yaml describes the starter routes. REST API v1 events are intentional;
HTTP API v2 needs a deliberate adapter. Keep success/data/error in every application body.

```json
{"success":true,"data":{"status":"ok"},"error":null}
```

```json
{"success":false,"data":null,"error":{"code":"VALIDATION_ERROR","message":"Body must be a JSON object"}}
```

The wire body has one data field. Fetch callers use body.data. Axios first wraps the wire
body in response.data; an API wrapper can unwrap once for components. Do not return
success({data: payload}) unless an endpoint deliberately requires that extra nesting.
AWS gateway-generated auth/throttle faults can have AWS bodies; clients must handle status
before assuming an application envelope. No raw exceptions, SQL, tokens or credentials.

| Status | Application meaning |
|---|---|
| 200/201 | Success/created, data present, error null |
| 400 | Invalid JSON/object/input, VALIDATION_ERROR |
| 401 | Unauthenticated/invalid credentials, UNAUTHORIZED |
| 403 | Authenticated but forbidden, FORBIDDEN |
| 404 | Unknown route/resource, NOT_FOUND |
| 409 | Conflicting state, CONFLICT |
| 500/503 | Generic internal/dependency failure, INTERNAL_ERROR/SERVICE_UNAVAILABLE |

JSON input is a bounded UTF-8 object, including base64 API Gateway events. Arrays,
scalars, NaN/Infinity, malformed JSON/base64 and oversize bodies are rejected. Raw payment
signatures are verified against original bytes before any JSON re-encoding. Pagination
is bounded (page 1..1,000,000; per-page 1..100). SQL identifiers/sort choices use whitelists;
all values are query parameters. Verify record/tenant ownership on every ID-based action.

Health is DB-free liveness. Readiness executes SELECT 1 through app credentials and TLS.
Auth login/refresh are DB-free. Cognito challenges are returned as challenges, never tokens.
Admin requires gateway-authenticated claims plus admin membership. Application CORS uses
the configured origin, error responses too; CORS is not authentication. Responses use
no-store and nosniff; do not cache auth/private responses at a CDN.

Payments need authoritative server totals/currency/reference, idempotency and durable
processing. A valid callback without a configured hook or successful commit returns 503;
it must not be acknowledged and forgotten. Public upload signing is disabled; downloads
require server-derived ownership/prefix authorization. MIME allowlists alone do not inspect
file bytes—validate/re-encode/quarantine uploads before treating them as trusted media.
