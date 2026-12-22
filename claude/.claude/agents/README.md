# Équipe d'agents Claude Code

Claude délègue seul selon les règles de [`../CLAUDE.md`](../CLAUDE.md). Pour forcer un agent : `@agent-<nom>`, ou le nommer dans la demande.

| Entrée | Usage |
| :--- | :--- |
| `/dev <tâche>` | Tâche de dev complète : conception, code, tests, relecture |
| `/infra <symptôme>` | Diagnostic en lecture seule, puis réparation après accord |
| `/42-check [dossier]` | Évaluation d'un projet 42 avant rendu |
| `claude --agent orchestrator` | Session entière pilotée par l'orchestrateur |
| `claude --agent 42-tuteur` | Tutorat ou soutenance blanche, sans solution |

| Dossier | Agents |
| :--- | :--- |
| racine | orchestrator, architect, researcher, coder, tester, debugger, reviewer, security-auditor, docs-writer, git-ops |
| `dev/` | dev-c, dev-python, dev-rust, dev-web, dev-dotnet, database, mcp-builder, ci-engineer, e2e-tester, gamedev |
| `infra/` | infra-doctor, docker-ops, debian-admin, web-ops, arch-admin, windows-admin, dotfiles-keeper |
| `42/` | 42-sujet, 42-norme, 42-moulinette, 42-tuteur |
| `outils/` | obsidian-keeper, claude-config, cyber-lab |

## À savoir

- **Modèles** : opus pour concevoir, déboguer, relire et auditer ; sonnet pour produire ; haiku pour Git et la documentation.
- **Inventaire privé** : les agents d'infra lisent `~/.claude/infra.md`. Ce fichier reste local, car ce dépôt est public ; à copier à la main sur chaque machine, sans secret dedans.
- **Lecture seule** : `infra-doctor` passe par [`../hooks/readonly-guard.sh`](../hooks/readonly-guard.sh), qui bloque les commandes de modification courantes. C'est un filet, pas un bac à sable.
- **MCP à la demande** : Context7 (agents de dev, `architect`, `researcher`), Playwright (`e2e-tester`) et ft_journey (`obsidian-keeper`) ne démarrent qu'avec leur agent. Le plugin `context7` officiel n'est pas utilisé : son adresse exige une connexion, pas celle-ci.
- **Ajouter un agent** : un fichier avec `name` unique et une description courte, puis `claude plugin validate ~/dotfiles/claude/.claude/agents` (le chemin réel, pas le lien). Les sous-dossiers servent seulement au rangement.
- **Mesurer** : `/session-report:session-report` montre la consommation par agent, `/context` celle de la session.
