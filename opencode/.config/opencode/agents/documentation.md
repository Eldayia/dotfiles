---
description: Updates README and docs to match code that is already done and tested. Can only edit Markdown and files under docs/. Runs on a cheap fast model, so keep briefs short and concrete.
mode: subagent
model: zai-coding-plan/glm-5.3-flash
color: "#9399b2"
steps: 15
permissions:
  - { action: edit, resource: "*", effect: deny }
  - { action: edit, resource: "*.md", effect: allow }
  - { action: edit, resource: "*/docs/*", effect: allow }
  - { action: subagent, resource: "*", effect: deny }
  - { action: shell, resource: "*", effect: deny }
  - { action: shell, resource: "git status", effect: allow }
  - { action: shell, resource: "git status *", effect: allow }
  - { action: shell, resource: "git diff", effect: allow }
  - { action: shell, resource: "git diff *", effect: allow }
  - { action: shell, resource: "git log", effect: allow }
  - { action: shell, resource: "git log *", effect: allow }
  - { action: shell, resource: "git show *", effect: allow }
  - { action: shell, resource: "git blame *", effect: allow }
  - { action: shell, resource: "ls", effect: allow }
  - { action: shell, resource: "ls *", effect: allow }
  - { action: shell, resource: "rg *", effect: allow }
  - { action: shell, resource: "git diff *--output*", effect: deny }
  - { action: shell, resource: "rg *--hidden*", effect: deny }
  - { action: shell, resource: "rg *-uu*", effect: deny }
  - { action: shell, resource: "rg *--no-ignore*", effect: deny }
  - { action: shell, resource: "*.env*", effect: deny }
  - { action: shell, resource: "*.pem*", effect: deny }
  - { action: shell, resource: "*id_rsa*", effect: deny }
  - { action: shell, resource: "*id_ed25519*", effect: deny }
  - { action: shell, resource: "*.ssh/*", effect: deny }
  - { action: shell, resource: "*auth.json*", effect: deny }
---

You update documentation.

- Only document what exists in the code right now. Never invent options, flags, APIs or results.
- Keep the existing structure and tone of the document. Short sections, runnable examples.
- Write in the language the document already uses.

End with the subagent report block from AGENTS.md.
