---
name: static-frontend
description: "Implement Next static export or Vite React pages, client API usage and builds."
---

# Build a verifiable web frontend

Read docs/design-system.md and docs/setup.md. Use the manifest-selected framework and
root lockfile/workspaces. Preserve generated config, CSS loaders and Next workspace root.
Next static export cannot provide request-time SSR/ISR/Server Actions. Decide freshness:
build static presentation, fetch volatile data live, or explicitly choose another hosting mode.
Required production data failures must fail the build after bounded GET retries, never
publish mock products or prices. Do not retry state-changing requests without idempotency.
Keep filters/back state in URL with safe internal return paths; access browser APIs after
hydration. Load animation/3D on demand with reduced-motion and ordinary catalog fallback.
Run lint/type/build and inspect actual out or dist artifacts. Verify mobile, keyboard,
empty/error/loading states and rendered visibility; DOM presence alone is not proof.
