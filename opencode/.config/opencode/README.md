# OpenCode V2 - setup multi-agents

Une equipe d'agents pilotee par un orchestrateur qui planifie, delegue, fait verifier et te rend un rapport en francais. Il ne code jamais lui-meme.

**Principe de repartition**
- Tout le code et toute la doc passent par tes abonnements : Z.ai, OpenCode Go, GitHub Copilot, ChatGPT, Claude.
- Ollama ne sert QUE pour les modeles uncensored (`local/*`). Rien ne part dans le cloud, et l'orchestrateur ne peut pas y envoyer de travail sans ton accord.

## Fournisseurs : ne pas se tromper de branchement

| Dans `/connect` | Provider | Facturation |
|---|---|---|
| **Z.AI Coding Plan** | `zai-coding-plan/...` | Ton abonnement GLM Coding Pro |
| Z.AI (tout court) | `zai/...` | Paiement a l'usage sur le solde API Z.ai |
| **OpenCode Go** | `opencode-go/...` | Ton abonnement Go (quotas 5 h / semaine / mois) |
| OpenCode Zen | `opencode/...` | Paiement au token, sauf les modeles `-free` |

La config n'utilise que les lignes en gras, plus le modele gratuit de Zen pour les titres.

**Repartition de la charge** : sur le Coding Plan, GLM-5.4 sert aux roles exigeants, GLM-5.3 a la norme et GLM-5.3-Flash aux taches mecaniques. Il porte maintenant `developer`, `42/norme`, `git`, `documentation`, `gamedev`, `ft-journey`, le tuteur et `orchestrator-zai`. Go garde l'orchestrateur, les relectures (DeepSeek et Qwen : une autre famille que GLM, donc un vrai second regard) et `developer-go` comme jumeau de secours.

## Agents principaux (Tab)

| Agent | Modele | Role |
|---|---|---|
| orchestrator | opencode-go/kimi-k3.1-pro | Coordonne l'equipe (par defaut) |
| orchestrator-zai | zai-coding-plan/glm-5.4 | Meme chose, si Go est a sec |
| 42/tuteur | zai-coding-plan/glm-5.4 | Mode apprentissage : explique, questionne, ne donne jamais la solution |
| local/uncensored | Ollama PC fixe, Qwen3.6 35B-A3B abliterated | Assistant local sans filtre |
| local/uncensored-laptop | Ollama laptop, meme modele | Idem quand le PC fixe est eteint |
| local/cyber | Ollama PC fixe, Qwen3.8 27B abliterated | Securite offensive : CTF, labs, VMs (aussi appelable par l'orchestrateur, sur accord) |

## Sous-agents

**Equipe de base**

| Agent | Modele | Ecrit | Role |
|---|---|---|---|
| architect | opencode-go/qwen3.8-max | non | Plan decoupe en scopes paralleles |
| developer | zai-coding-plan/glm-5.4 | oui | Implementeur principal |
| developer-go | opencode-go/glm-5.3 | oui | Jumeau de secours / 2e scope |
| debugger | opencode-go/deepseek-v4-pro ** | oui | Reproduit, isole, corrige |
| tester | opencode-go/qwen3.8-flash | tests | Tests hors 42 |
| reviewer | opencode-go/deepseek-v4-pro | non | Revue du diff |
| security | opencode-go/qwen3.8-max | non | Audit defensif |
| documentation | zai-coding-plan/glm-5.3-flash | .md, docs/ | Doc |
| escalation-gpt | openai/gpt-6.1-sol#high | non | 2e avis, sur accord |
| escalation-claude | claude-agent/opus#high | non | Dernier recours, sur accord |

**Specialistes**

| Agent | Modele | Ecrit | Role |
|---|---|---|---|
| 42/sujet | opencode-go/qwen3.8-max | non | Lit le PDF du sujet et en tire le bloc CONSTRAINTS (fonctions autorisees, rendu, Makefile...) |
| 42/norme | zai-coding-plan/glm-5.3 | .c, .h | Corrige la norminette sans changer le comportement |
| 42/moulinette | opencode-go/deepseek-v4-pro | tests/ | Evaluateur strict : verdict OK / KO par fonction |
| git | zai-coding-plan/glm-5.3-flash | .gitignore, .git/info/exclude | Toutes les operations git, commits sur accord, force push interdit |
| infra | opencode-go/kimi-k3.1-pro | oui | Docker / Podman, Proxmox, NPM, Tailscale, systemd |
| gamedev | zai-coding-plan/glm-5.4 | oui | RPG Maker MZ, Godot, Unity |
| ft-journey | zai-coding-plan/glm-5.4 | oui | Expert du projet ft_journey (agent de projet, voir plus bas) |

\** Prevu pour GitHub Copilot : remplace par `github-copilot/<id>` quand tu l'as vu dans `/models`.

L'agent integre `explore` tourne sur `opencode-go/minimax-m3.1-flash`. `title` et `summary` tournent sur `opencode/deepseek-v4.1-flash-free`, un modele gratuit de Zen : les titres de session ne coutent rien et ne touchent pas tes quotas.

**Sur un projet 42, l'orchestrateur enchaine** : `42/sujet` -> developer (avec les contraintes dans le brief) -> `42/norme` -> `42/moulinette` -> reviewer -> `git` si tu as demande un commit.

## Commandes

| Commande | Agent | Ce qu'elle fait |
|---|---|---|
| `/42-check [fonctions autorisees]` | 42/moulinette | Evaluation complete, verdict PRET A RENDRE / A CORRIGER |
| `/norme [fichiers]` | 42/norme | Corrige la norminette |
| `/soutenance [focus]` | 42/tuteur | Simule un evaluateur, question par question |
| `/commit [consigne]` | git | Commit propre, attend ton accord, ne pousse pas |
| `/review [focus]` | reviewer | Revue du diff courant |
| `/archi <objectif>` | architect | Plan d'implementation |

## Installation

```fish
# 1. Installer (liens symboliques, sauvegarde automatique de l'existant)
bash scripts/install.sh --dry-run   # pour voir
bash scripts/install.sh             # ou --copy

# 2. Connexions dans OpenCode : /connect
#    OpenCode Go, Z.AI Coding Plan, GitHub Copilot,
#    OpenAI -> Sign in with ChatGPT, Claude Agent (apres `claude auth login`)

# 3. Verifier que tous les modeles existent (depuis ce dossier)
bash scripts/check-models.sh
```

`check-models.sh` interroge le catalogue Go, tes deux Ollama et `opencode models`. Il affiche `[ KO ]` avec des suggestions quand un ID n'existe pas. Corrige et relance jusqu'a zero KO.

`scripts/list-models.sh` liste au contraire tout ce que proposent tes fournisseurs (`opencode models`, API Go/Z.AI/Kimi, Ollama). Options : `--plain`, `--api-only`, `--save FICHIER`, `--check DIR`.

### MCP Obsidian

`opencode.jsonc` declare le serveur `obsidian` (plugin Local REST API d'Obsidian), limite au dossier `ft_journey`. Exporte la cle du plugin dans `OBSIDIAN_API_KEY` avant de lancer OpenCode, puis verifie avec `opencode mcp list`.

### Ollama (uncensored uniquement)

Dans `opencode.jsonc`, remplace `desktop` et `laptop` par les noms MagicDNS de tes machines (`tailscale status`). Les cles `qwen36-abl` / `qwen38-abl` sont des alias. Le vrai tag est dans `modelID` : adapte-le a ce que montre `ollama list`.

```fish
# PC fixe
ollama pull huihui_ai/Qwen3.6-abliterated:35b
ollama pull huihui_ai/Qwen3.8-abliterated
# laptop : le tag que tu y as installe (adapte modelID dans ollama-laptop)
```

Sur chaque machine qui sert Ollama :

```fish
sudo systemctl edit ollama
```
```ini
[Service]
# ecoute sur l'IP Tailscale uniquement, pas sur le LAN
Environment="OLLAMA_HOST=100.x.y.z:11434"
# un agent qui lit du code a besoin de contexte
Environment="OLLAMA_CONTEXT_LENGTH=32768"
```
```fish
sudo systemctl restart ollama
```

Garde `limit.context` aligne sur `OLLAMA_CONTEXT_LENGTH`. Le 27B dense deborde un peu des 16 Go de la 5080 : il est plus lent, c'est normal. Si tu veux de la vitesse pour `local/cyber`, mets-le sur `qwen36-abl`.

### Agent de projet ft_journey

`projects/ft_journey/` n'est pas installe globalement : l'agent n'existe que dans ce depot.

```fish
cp -r projects/ft_journey/.opencode projects/ft_journey/AGENTS.md ~/chemin/vers/ft_journey/
```

Remplis ensuite les `TODO` du `AGENTS.md` du projet : stack, commandes, regles, etat actuel. C'est la memoire de l'agent.
Si ft_journey est un projet 42, exclus ces fichiers du rendu :

```fish
printf '.opencode/\nAGENTS.md\n' >> ~/chemin/vers/ft_journey/.git/info/exclude
```

Pour un autre projet, copie le dossier et renomme l'agent.

## Utiliser les agents dans Open WebUI

`scripts/to-openwebui.py` transforme les agents en presets Open WebUI (Workspace > Models). Chaque preset reprend le prompt de l'agent, les regles globales et un preambule qui lui explique qu'il est dans un chat : il donne le code et les commandes au lieu de les executer.

Il genere aussi un preset **Aiguilleur** : tu lui decris ta demande, il te dit quel preset utiliser et te prepare le message a coller.

```fish
# 1. Voir les modeles de base disponibles dans ton Open WebUI
set -x OPENWEBUI_API_KEY ta_cle   # Settings > Account > API keys
python3 scripts/to-openwebui.py --list-base http://ton-openwebui:8080

# 2. Ajuster openwebui/mapping.json si besoin, puis verifier
python3 scripts/to-openwebui.py --check http://ton-openwebui:8080 --dry-run

# 3a. Importer directement
python3 scripts/to-openwebui.py --push http://ton-openwebui:8080
# 3b. Ou generer le fichier et l'importer a la main (Workspace > Models > Import)
python3 scripts/to-openwebui.py
```

`openwebui/mapping.json` decide quel modele de base Open WebUI sert chaque agent :
- **Ollama** : resolu tout seul a partir de `modelID` dans `opencode.jsonc`.
- **OpenCode Go** : ajoute `https://opencode.ai/inference/go/v1` comme connexion OpenAI dans Open WebUI, avec ta cle Go. Si tu donnes un prefixe a la connexion, reporte-le dans le mapping.
- **Z.ai, ChatGPT, Claude, Copilot** : a `null` par defaut. Ces abonnements sont prevus pour des outils de code, verifie leurs conditions avant de les brancher ailleurs. `agent_overrides` garde quand meme le tuteur, gamedev et ft-journey, sur des modeles Go.
- **Exclus par defaut** : l'orchestrateur, les escalades, `developer` (doublon de `developer-go`) et `local/uncensored-laptop`, car Open WebUI fusionne deja les modeles de meme ID sur plusieurs Ollama.

Relance le script apres chaque modification d'un agent : l'import met a jour les presets existants (meme `id`) sans rien supprimer.

Limite : dans Open WebUI, les presets ne se deleguent pas le travail entre eux et ne touchent pas a tes fichiers. Pour du code dans un depot, l'orchestrateur OpenCode reste le bon outil.

## Test de securite a faire une fois

Les regles shell sont comparees a la commande. La doc dit que chaque commande produite par le scanner est verifiee, mais ne precise pas si `a && b` est decoupe. Verifie-le :

> Lance exactement : `git status && echo test-decoupage`

- OpenCode te demande la permission : `&&` est bien decoupe, tout va bien.
- Ca passe sans rien demander : la regle `git status *` couvre toute la ligne. Dans ce cas, remplace les `*` des regles git par des formes plus precises.

## Limites a connaitre

- **Pas de bascule automatique de fournisseur.** Si un sous-agent renvoie une erreur de quota ou un 5xx, l'orchestrateur reroute vers son jumeau. Si c'est l'orchestrateur lui-meme qui est a sec, passe sur `orchestrator-zai` avec Tab.
- **Quota Go** : la limite sur 5 h vaut 20 % du mois et celle de la semaine 50 %. La plupart des sous-agents sont sur Go : surveille ta conso les premiers jours, et bascule des roles vers Z.ai ou Copilot si besoin.
- **Les permissions ne sont pas un sandbox.** `make` execute ce que le Makefile contient. Pour du code inconnu, lance OpenCode dans un conteneur.
- Un `AGENTS.md` global existe maintenant : OpenCode ne lira plus `~/.claude/CLAUDE.md` en secours.

## Historique

**v3.2**
- Catalogue du Coding Plan verifie (GLM-5.4, GLM-5.3, GLM-5.3-Flash) : GLM-5.4 pour developer, orchestrator-zai, tuteur, gamedev et ft-journey ; GLM-5.3 pour 42/norme ; GLM-5.3-Flash pour git et documentation.
- `42/norme`, `git` et `documentation` passent sur le Coding Plan Z.ai pour soulager le quota Go.
- Titres et resumes de session sur un modele gratuit de Zen.

**v3.1**
- Export des agents vers Open WebUI (`scripts/to-openwebui.py`, `openwebui/mapping.json`) et preset Aiguilleur.

**v3**
- Ollama reserve aux modeles uncensored : `documentation` passe sur Go, `qwen3.5` est retire. Nouveaux agents `local/uncensored`, `local/uncensored-laptop` et `local/cyber`. L'orchestrateur doit avoir ton accord pour appeler `local/*`.
- Agents 42 : `sujet`, `norme`, `moulinette`, `tuteur`.
- Agents `git` (force push interdit, commit sur accord), `infra` et `gamedev`, plus un modele d'agent de projet pour ft_journey.
- Commandes `/norme`, `/soutenance` et `/commit`. `/42-check` passe par `42/moulinette`.
- `check-models.sh` parcourt les sous-dossiers et resout les alias Ollama (`modelID`).

**v2 (corrections de la version ChatGPT)**
- `opencode-go/kimi-k2.7-code` n'existait pas dans le catalogue Go : remplace par `kimi-k3.1-pro`.
- `developer` tourne sur Z.ai, et `developer-go` est son jumeau sur Go.
- Les regles `git status *`, `ls *`, `make *`... ne matchaient pas la commande sans argument : ajoutees.
- `reviewer`, `security` et les escalades avaient tout le shell interdit, donc pas de `git diff` : ils ont maintenant un shell en lecture seule.
- `.env.example` n'est plus bloque. `grep *` et `find *` ne sont plus autorises sans demander.
- Escalades sur accord, roles imposes par les permissions, pas de sous-agents en cascade, `steps` par agent, second orchestrateur, prompts complets, scripts d'installation et de verification.
