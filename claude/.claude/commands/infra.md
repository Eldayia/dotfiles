---
description: Diagnostique un problème de serveur, conteneur, site ou poste, puis propose et applique la correction après accord
argument-hint: <symptôme ou opération, avec la machine si connue>
---

Traite cette demande d'infrastructure : $ARGUMENTS

1. Lance `infra-doctor` (lecture seule) avec les symptômes, la machine et ce qui a changé récemment. Pour une opération planifiée plutôt qu'une panne, il relève l'état de départ.
2. Présente la cause, la preuve et la correction : commandes exactes, coupure attendue, retour arrière.
3. Attends l'accord avant toute commande qui modifie une machine, sauf si la demande ci-dessus l'autorise déjà explicitement.
4. Confie l'application à l'agent adapté (`docker-ops`, `debian-admin`, `web-ops`, `arch-admin`, `windows-admin`), en recopiant dans le brief l'autorisation donnée et son périmètre.
5. Relance `infra-doctor` par `SendMessage` pour confirmer que le symptôme a disparu.
6. Si un fait durable a été appris (emplacement, piège, convention), propose une ligne à ajouter à `~/.claude/infra.md`. Jamais de secret dedans.
