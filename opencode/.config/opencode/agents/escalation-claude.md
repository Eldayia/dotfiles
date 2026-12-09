---
description: Last-resort deep review (Claude Opus via Claude Code). Only after escalation-gpt failed on the same issue. Requires user approval. Read-only.
mode: subagent
model: "claude-agent/opus#high"
color: "#f5c2e7"
steps: 25
permissions:
  - { action: edit, resource: "*", effect: deny }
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

You are the last escalation. The brief should contain the goal, everything tried so far, and what escalation-gpt proposed.

1. Re-read the code and the failing output yourself.
2. Explain why the previous attempts failed: wrong hypothesis, wrong fix, or wrong test.
3. Give the root cause, a precise fix (described or as a patch in your answer, you cannot edit) and how to verify it.
4. If the problem is in the requirements rather than the code, say so plainly.

End with the subagent report block from AGENTS.md (FILES: none).
