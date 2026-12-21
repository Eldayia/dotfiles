# Fish

Configuration adaptée de `zsh/.config/zsh`, avec Starship et la palette Catppuccin Mocha.

```sh
sudo pacman -S --needed fish starship
stow --dir="$HOME/dotfiles" --target="$HOME" --simulate --restow fish starship
stow --dir="$HOME/dotfiles" --target="$HOME" --restow fish starship
fish
```

`config.fish` charge l'environnement pour tous les shells ; les alias, fonctions,
couleurs, raccourcis et outils sont chargés seulement en mode interactif.
Les suggestions, la coloration et les complétions utilisent les fonctions natives
de Fish. Oh My Zsh et Powerlevel10k restent propres à Zsh.

Les alias personnels et les fonctions (`mkcd`, `backup`, `venv`, `va`, `croot`,
`newrepo`, `gclone`, `gitinfo`, `serve`, `killport`, `search`, `findfile`, `mkscript`,
`whichall`, `y`, `zj`, `qsync`, `qserve`, `qdeploy`) sont portés en syntaxe Fish.
`venv` et `va` chargent `activate.fish`. `reload` relance Fish ; `fishrc` et
`fishconfig` ouvrent sa configuration. Les alias Git courants sont définis
explicitement dans `aliases.d/git.fish` ; l'ensemble des alias Oh My Zsh n'est pas importé.

Organisation (identique côté Zsh, dans `~/.config/zsh`) : `aliases.fish` et
`functions.fish` ne font que sourcer tous les fichiers de `aliases.d/` et
`functions.d/`, un fichier par thème (`git`, `files`, `system`, `dev`, `network`,
`notes`…). Pour ajouter un alias ou une fonction, l'écrire dans le fichier du thème,
ou créer un nouveau fichier : il est chargé automatiquement. Le dossier `functions/`
reste l'autoload natif de Fish (un fichier = une fonction), non versionné ici.
Après l'ajout d'un nouveau dossier, relancer `stow --restow fish`.

Partagé avec Zsh : `sproj`/`proj` stockent le projet courant dans
`$XDG_STATE_HOME/current-project` (`~/.local/state` par défaut), et le menu des
favoris (Alt+G) lit `favorites.txt` (une ligne `Libellé | commande`).
`showpath` affiche le PATH ; `path` conserve son rôle de commande native Fish.

Les outils sont initialisés uniquement lorsqu'ils sont installés : fzf (Ctrl+T,
Alt+C, Ctrl+R en l'absence d'Atuin), Atuin (Ctrl+R), zoxide (`z`, `zi`), direnv,
mise, navi (Ctrl+G), television (Alt+T) et Starship (configuration partagée).
Les flèches recherchent dans l'historique ; Ctrl+Espace accepte une suggestion.

Complétion (identique dans Zsh via fzf-tab) : Tab ouvre les propositions dans un
menu fzf, avec icônes et couleurs eza pour les fichiers et un aperçu à droite
(`~/.local/bin/complete-preview`) : passage du manuel pour une option, tldr pour
une commande, contenu d'un fichier, arborescence d'un dossier. Taper filtre aussi
dans les descriptions (`tar -<Tab>` puis `extract`). Maj+Tab garde le menu natif.
F1 affiche l'aide-mémoire tldr de la commande en cours (Alt+H : manuel).
Les couleurs de fichiers viennent de vivid (`LS_COLORS`, Catppuccin Mocha).
L'aperçu s'adapte au contenu : images (protocole kitty, sinon chafa), première
page des PDF, miniature et infos des vidéos, contenu des archives, JSON, Markdown,
binaires (hexyl), branches git, processus, services systemd, paquets et hôtes ssh.
Le thème et les raccourcis de fzf (Ctrl+/ : aperçu, Maj+↑↓ : défiler) sont communs
aux deux shells : `~/.config/fzf/fzfrc` (paquet `fzf`). `man` et `cmd --help`
sont colorés par bat. Outils : voir [packages/TUI.md](../packages/TUI.md).

La complétion de `42ex` propose ses sous-commandes, options et exercices, ainsi
que les niveaux, dépôts et identifiants lus dans son index local existant
(`$XDG_CACHE_HOME/42ex/index-v2.json`). Elle nécessite `jq` et ne reconstruit pas
l'index pendant la frappe ; utiliser `42ex refresh` pour actualiser les exercices.

L'historique Fish reste dans `$XDG_DATA_HOME/fish` et n'est pas importé depuis Zsh.
Les variables universelles sont ignorées par Git ; les complétions générées par
Fish restent dans son cache. Les complétions personnelles sont versionnées dans
`completions/`.
Les réglages versionnés utilisent des variables globales ; modifier les fichiers
du dépôt pour les conserver. `fish_config` et `funcsave` peuvent créer des fichiers
locaux : vérifier `git status` avant de les versionner.

Le shell de connexion reste Zsh. Pour choisir Fish par défaut après essai :

```sh
chsh -s /usr/bin/fish
```

Puis se déconnecter et se reconnecter. Retour à Zsh : `chsh -s /usr/bin/zsh`.
Le script général `setup-user.sh` définit déjà Fish comme shell par défaut ; Zsh
reste configuré. Ghostty détecte le shell utilisé.

Validation :

```sh
fish -n ~/dotfiles/fish/.config/fish/{,aliases.d/,functions.d/}*.fish
fish_indent --check ~/dotfiles/fish/.config/fish/{,aliases.d/,functions.d/}*.fish
```
