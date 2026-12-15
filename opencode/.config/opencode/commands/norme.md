---
description: Corrige les erreurs norminette sans changer le comportement
agent: 42/norme
subagent: true
---

Fix all norminette errors in: $ARGUMENTS
(If empty: every .c and .h of the project.)

Current errors:
!`norminette 2>&1 | grep -v ": OK!" | head -60`
