# Zed et VSCodium

Deux éditeurs graphiques réglés pour ressembler à **Neovim** (Catppuccin Mocha,
mode Vim, menu Espace façon which-key, mêmes raccourcis) et offrir les outils de
**CLion** (clangd, CMake, LLDB, inlay hints, panneaux Git/structure/débogage).

| | Zed | VSCodium |
| :--- | :--- | :--- |
| Paquet | `zed` (pacman, commande `zeditor`) | `vscodium-bin` (AUR, commande `codium`) |
| Réglages | [`zed/.config/zed/`](../zed/.config/zed) | [`vscodium/.config/VSCodium/User/`](../vscodium/.config/VSCodium/User) |
| Extensions | `auto_install_extensions` dans `settings.json` | [vscodium-extensions.txt](vscodium-extensions.txt) (Open VSX) |
| Tâches 42 | `tasks.json` | `tasks.json` (tâches utilisateur) |
| Débogage | `debug.json` (CodeLLDB intégré) | `launch` dans `settings.json` (CodeLLDB) |

```bash
cd ~/dotfiles
bash scripts/stow-configs.sh   # lie les réglages
bash scripts/setup-ides.sh     # extensions VSCodium (Zed s'en charge au lancement)
```

## Extensions

**Zed** : Catppuccin + icônes + Catppuccin Blur (thème transparent), Norminette (LSP), neocmake, make, fish, lua, toml,
basedpyright, ruff, git-firefly. clangd et CodeLLDB sont fournis par Zed.

**VSCodium** : Catppuccin + icônes, Vim, Which Key, clangd, CMake Tools, CodeLLDB,
42 Header, Codam Norminette, Error Lens, GitLens, Git Graph, Project Manager,
Todo Tree, EditorConfig, Path Intellisense, Python + debugpy + basedpyright +
Ruff, Lua, ShellCheck, shell-format, fish, Even Better TOML, YAML.
cpptools (Microsoft) n'est pas utilisable dans VSCodium : clangd le remplace.

## Raccourcis communs (identiques à Neovim)

| Touche | Action |
| :--- | :--- |
| `Espace e` | Explorateur (`l`/`h` ouvrir/replier, `v`/`s` split, `a` `d` `r` `c` `m` `p`) |
| `Espace f f` / `f g` / `f b` / `f r` | Fichiers / texte dans le projet / buffers / récents |
| `Espace /` | Chercher dans le fichier |
| `Espace s s` / `s S` | Symboles du fichier / du projet |
| `K`, `gd`, `gD`, `gi`, `gT`, `gr` | Doc, définition, déclaration, implémentation, type, références |
| `Espace l r` / `l a` / `l d` / `l f` | Renommer / code action / diagnostic / formater |
| `]d` `[d` · `]h` `[h` | Diagnostic · hunk Git suivant/précédent |
| `Espace x x` | Liste des diagnostics |
| `Espace g g` | LazyGit |
| `Espace g p` / `g s` / `g r` / `g b` / `g d` | Hunk : aperçu / stage / restaurer · blame · diff |
| `Shift h` / `Shift l` · `Espace b d` / `b o` | Buffer précédent/suivant · fermer / fermer les autres |
| `Ctrl h/j/k/l` · `Alt h/j/k/l` | Changer de panneau · redimensionner |
| `Espace w v` / `w s` / `w q` / `w o` | Split vertical / horizontal / fermer / garder seul |
| `Ctrl \` · `Espace t t` | Terminal (fish) en bas |
| `Espace o r` / `o t` | Lancer une tâche / relancer la dernière |
| `F5` · `F9` · `F10` `F11` `F12` | Déboguer/continuer · point d'arrêt · passer / entrer / sortir |
| `Espace d u` / `d q` | Interface de débogage / arrêter |
| `Ctrl s` | Sauvegarder |

### 42

| Touche | Action |
| :--- | :--- |
| `F1` | Header 42 (Zed : script [`header42`](../local-bin/.local/bin/header42) ; VSCodium : extension 42 Header) |
| `F2` | `c_formatter_42` puis Norminette sur le fichier |
| `F3` | Norminette du fichier (sortie cliquable, `norm42`) |
| `Espace n` | Norminette de tout le projet |
| `Espace c` / `Espace r` | Compiler le fichier C (`-Wall -Wextra -Werror -g`) dans `/tmp` / l'exécuter |

Norminette tourne aussi en continu : extension LSP dans Zed, Codam Norminette
dans VSCodium. C, C++ et Makefile utilisent de vraies tabulations de 4 colonnes,
sans formatage à l'enregistrement. L'identité du header vient de `USER42`/`MAIL42`
(Zed) ou de `42header.username`/`42header.email` (VSCodium).

### Réflexes CLion

Zed utilise `base_keymap: JetBrains` sous la couche Vim. VSCodium reprend :
`Ctrl Shift A` (actions), `Alt 1` (projet), `Alt 7` (structure), `Alt 9` (Git),
`Alt F12` (terminal), `Ctrl F9` (build), `Shift F10` (exécuter), `Shift F9`
(déboguer), `Ctrl Alt L` (formater), `Shift F6` (renommer), `Alt Entrée` (correctifs),
`Alt O` (header ↔ source).

## Transparence

**VSCodium** : règle niri dans `niri/.config/niri/custom/effects.kdl`
(fenêtre à 93 % d'opacité + flou), comme pour CLion.

**Zed** :

Thème `Catppuccin Mocha (Blur)` : fond Mocha à ~84 % d'opacité, panneaux et
éditeur transparents, popups opaques. Le flou derrière la fenêtre vient de la
règle niri `dev.zed.Zed` (même fichier) (`background-effect { blur true }`). Variantes :
`Catppuccin Mocha (Blur) [Light]` (~60 %) et `[Heavy]` (~88 %) ;
`Catppuccin Mocha` pour revenir à l'opaque.

## À savoir

- Le débogage d'un fichier isolé recompile avec `-g -O0` vers `/tmp/zed42_<nom>`
  ou `/tmp/codium42_<nom>`. Pour un projet, ajouter `.zed/debug.json` ou
  `.vscode/launch.json` (Zed lit aussi ce dernier).
- Pour un projet CMake, `compile_commands.json` est exporté pour clangd.
- Les éditeurs réécrivent leurs fichiers quand on change un réglage dans
  l'interface : comme ce sont des liens Stow, les modifications arrivent dans le
  dépôt (`git diff` pour les relire).
- L'extension Norminette de Zed télécharge son serveur LSP depuis GitHub au
  premier lancement ; `norminette` doit être dans le PATH.
