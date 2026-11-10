---
name: cognito-auth
description: "Handle Cognito login, JWTs, PKCE, sessions, roles and callbacks."
---

# Implement identity and access checks

Read docs/security.md and the Cognito template. Browser login uses authorization code
with S256 PKCE, random state and nonce, exact redirect allowlist and verified callback state.
Use a maintained OIDC client for token validation/session refresh; do not implement implicit
flow or trust decoded JWT claims. No secret in a public client. Signup is off by default.
REST admin uses an ID token bound to the app-client audience and enforces admin membership
server-side. Direct verify_token consumers supply the expected pool/client/token type.
A valid signature is not enough: check expiry, issuer, subject and client. Offline validity
cannot detect early revocation. Complete MFA/new-password challenges before claiming login.
Keep tokens/passwords out of URLs/logs. Test expired, wrong-client and non-admin requests.
