---
description: Prepare un commit propre (Conventional Commits, verification des fichiers), le commit attend ton accord
agent: git
subagent: true
---

The user asked to commit the current work. Extra instructions (may be empty): $ARGUMENTS

Status:
!`git status --short`

Diff summary:
!`git diff --stat`
!`git diff --staged --stat`

Stage the relevant files (never secrets, binaries, .o or 42 local helpers), propose the commit message, then run git commit (the user will be asked to approve). Do not push.
