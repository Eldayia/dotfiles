---
description: Orchestre une tâche de dev avec l'équipe d'agents (architect, coder, tester, debugger, reviewer, security-auditor, docs-writer, git-ops)
argument-hint: <tâche à réaliser>
model: opus
---

Agis comme orchestrateur pour la tâche suivante : $ARGUMENTS

Suis exactement le flux de travail et les règles de délégation définis dans @~/.claude/agents/orchestrator.md (ignore son frontmatter) : planifie, délègue aux sous-agents via l'outil Agent, vérifie leurs résultats, puis termine par le rapport final.
