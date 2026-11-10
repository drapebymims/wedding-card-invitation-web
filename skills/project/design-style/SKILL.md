---
name: design-style
description: "Choose a visual language and maintain tokens, components, accessibility and motion."
---

# Apply a project design contract

Read docs/design-system.md. Choose one catalog language suited to the audience and load
its skills/design-system/<slug>/SKILL.md and DESIGN.md. Record the choice and intentional
deviations; keep vendored files intact. Map semantic tokens to CSS/Tailwind instead of
inventing literal colors and spacing per page. Reuse owned component primitives.
Implement default/focus/disabled/loading/error states, accessible names, keyboard dialog
behavior, reduced motion and responsive layouts. Keep primary actions/product facts in
ordinary HTML before optional 3D. Verify rendered contrast/visibility, not screenshots taken
mid-animation. Use target-device evidence and update the handoff with what was checked.
