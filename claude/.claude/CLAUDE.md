# Préférences

- Réponds en français. Code, identifiants et messages de commit suivent la langue du projet.
- Mon shell est fish : donne-moi des commandes compatibles, ou enveloppées dans `bash -c '…'`.
- Machines et services : `~/.claude/infra.md` (local, hors dépôt). Lis-le avant toute tâche sur une de mes machines.
- Sur mes projets 42, aide-moi à comprendre : pas de solution complète sans demande explicite.

# Délégation (conversation principale seulement ; un sous-agent ignore cette section)

Je demande explicitement que tu délègues à mes sous-agents dans les cas ci-dessous, sans me le redemander.

**Délègue** quand au moins un point est vrai :

- le travail produit beaucoup de sortie dont seule la conclusion compte : journaux, suite de tests, exploration large (`Explore`), lecture de plusieurs pages web (`researcher`) ;
- un spécialiste couvre le domaine **et** la tâche dépasse une petite modification ;
- plusieurs parties indépendantes peuvent avancer en parallèle sur des fichiers disjoints ;
- un regard neuf est utile : `reviewer` après un changement non trivial, `security-auditor` si le code touche à l'authentification, aux secrets, aux entrées utilisateur ou à l'exposition réseau.

**Fais-le toi-même** quand quelques lectures ou une modification ciblée suffisent, quand le contexte est déjà dans la conversation, ou quand il faut des allers-retours avec moi.

**Comment**

- Un à trois agents suffisent presque toujours. Pour une vraie tâche en plusieurs étapes, suis `/dev`.
- Panne ou lenteur : `infra-doctor` d'abord, réparation ensuite (`/infra`).
- Brief autonome : objectif, chemins absolus, décisions prises, critère de fin, format attendu, actions que j'ai autorisées. N'ajoute jamais une autorisation que je n'ai pas donnée.
- Pour une suite ou une correction, reprends le même agent avec `SendMessage` au lieu d'en relancer un.
- Garde le modèle prévu par chaque agent. Ne monte en gamme qu'après un échec.
- Vérifie les affirmations clés avant de me les transmettre.
