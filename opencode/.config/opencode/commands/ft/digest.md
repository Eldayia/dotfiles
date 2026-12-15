---
description: ft_journey - digest des news en attente dans l'inbox
agent: ft-journey
subagent: false
---

Periode ou filtre : $ARGUMENTS (par defaut : toutes les notes type news en status inbox).

1. Liste les notes de ft_journey/inbox avec type: news et status: inbox.
2. Cree ft_journey/news/digest-AAAA-MM-JJ.md (type: digest) avec, pour chaque news :
   - titre + lien source
   - resume en 2 ou 3 phrases
   - "Pour moi :" une phrase sur l'interet pour Camille (42, dev web, gamedev, IA)
   Regroupe par theme.
3. Passe chaque note traitee en status: traite et ajoute un [[lien]] vers le digest.
