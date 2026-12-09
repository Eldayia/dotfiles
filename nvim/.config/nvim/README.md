# Neovim 42 - configuration complète

## Installation

Sauvegarde l'ancienne config :

```bash
mv ~/.config/nvim ~/.config/nvim.backup
```

Copie ce dossier :

```bash
mkdir -p ~/.config
cp -r nvim-42-complete ~/.config/nvim
```

Puis lance :

```bash
nvim
```

## Dépendances

Vérifie :

```bash
git --version
make --version
rg --version
python3 --version
zsh --version
norminette --version
c_formatter_42 --help
```

Si nécessaire :

```bash
python3 -m pip install --user -U norminette c-formatter-42
```

Dans `~/.zshrc` :

```bash
export PATH="$HOME/.local/bin:$PATH"
export USER42="ton_login"
export MAIL42="ton_login@student.42.fr"
```

Puis :

```bash
source ~/.zshrc
```

## 42

- `F1` : header 42
- `F2` : `c_formatter_42` sur le fichier courant
- `F3` : Norminette sur le fichier courant
- `Space n` : Norminette sur tous les `.c` et `.h` du projet, récursivement

## Explorer

- `Space e` : afficher/masquer Neo-tree
- `l` / `Enter` : ouvrir ou développer
- `h` : replier
- `v` : ouvrir en split vertical
- `s` : ouvrir en split horizontal

Neo-tree s'ouvre automatiquement avec `nvim` ou `nvim .`.

## Terminal

- `Ctrl+\` : terminal horizontal en bas
- `Space tt` : idem
- zsh est utilisé automatiquement s'il existe
- `Esc Esc` : mode normal du terminal
- `Ctrl+h/j/k/l` : naviguer entre les fenêtres, y compris depuis le terminal

## Telescope

- `Space ff` : fichiers
- `Space fg` : recherche dans le projet
- `Space fb` : buffers
- `Space fr` : fichiers récents
- `Space fh` : aide
- `Space /` : recherche dans le buffer courant

## clangd / LSP

- `K` : documentation
- `gd` : définition
- `gD` : déclaration
- `gi` : implémentation
- `gT` : définition de type
- `gr` : références
- `Space ss` : symboles du fichier
- `Space sS` : symboles du projet
- `Space cr` : renommer
- `Space ca` : code action
- `Space cd` : diagnostic
- `]d` / `[d` : diagnostic suivant/précédent
- `Ctrl+k` en insertion : signature

## blink.cmp

- `Ctrl+n` : suggestion suivante
- `Ctrl+p` : suggestion précédente
- `Tab` / `Shift+Tab` : naviguer
- `Enter` : accepter
- `Ctrl+Space` : ouvrir la complétion
- `Ctrl+e` : fermer

## UI

- `Space rn` : numéros relatifs
- `Space tl` : caractères invisibles
- `Space xx` : diagnostics
- `Shift+l` / `Shift+h` : buffer suivant/précédent

## Lazy.nvim

`Not Loaded` dans `:Lazy` est normal pour un plugin chargé à la demande.

Vérifications utiles :

```vim
:Lazy
:Mason
:LspInfo
:checkhealth
:checkhealth vim.lsp
```


## Débogage, formatage, tâches et tests

La configuration `lua/plugins/workflow.lua` ajoute DAP/LLDB, Conform, Overseer et
Neotest/pytest. Voir [les raccourcis et prérequis](../../../packages/EXTENSIONS.md).
F2 et Norminette restent les références pour le formatage C/42.

## Autocomplétion (blink.cmp)

Le menu s'ouvre automatiquement pendant la frappe (LSP, snippets, chemins, buffer).

- `Tab` : accepte la proposition surlignée (la 1re par défaut)
  - menu fermé → vraie tabulation (norme 42)
  - mot déjà complet (ex : `int`) → ferme le menu et insère une tabulation
  - dans un snippet → champ suivant (`Shift+Tab` : précédent)
- `Ctrl+n` / `Ctrl+p` / flèches : naviguer
- `Entrée` : accepte seulement si tu as navigué dans le menu, sinon nouvelle ligne
- `Ctrl+y` : accepter · `Ctrl+e` : fermer · `Ctrl+Space` : ouvrir / doc
- `Ctrl+b` / `Ctrl+f` : défiler la documentation

## Interface

- Thème Catppuccin Mocha (transparent), statusline Lualine, onglets Bufferline
- Breadcrumbs en haut des fenêtres (dropbar), contexte de fonction collant
- Cmdline en popup et notifications (noice + snacks)
- Guides d'indentation animés, parenthèses arc-en-ciel, couleurs `#hex` affichées
- `Space th` : afficher/masquer les inlay hints LSP
- `Space ft` : chercher les TODO/FIXME

LSP installés via Mason : clangd, lua_ls, pyright, bashls, jsonls, html, cssls, ts_ls, marksman.
