<div align="center">

# ✦ Dotfiles

**Un environnement Arch Linux, du premier terminal au bureau.**

`Arch Linux` · `CachyOS` · `Niri-Spicy` · `DankMaterialShell` · `Hyprland` · `Noctalia` · `Fish` · `Catppuccin`

Configurations personnelles, logiciels et scripts de mise en place,
réunis dans un dépôt et déployés avec **GNU Stow**.

[Installation](#-installer-son-environnement) · [Scripts](#-les-scripts-du-dépôt) · [Stow](#-utiliser-stow-au-quotidien) · [Dépannage](#-dépannage)

</div>

---

## 🧭 Le principe

Le dépôt contient les fichiers de référence. **Stow crée des liens symboliques dans ton dossier personnel** pour que les applications les utilisent directement.

```text
~/dotfiles/ghostty/.config/ghostty/config
                     ▲
                     │ lien symbolique
                     │
             ~/.config/ghostty/config
```

Modifier le fichier depuis `~/.config` ou depuis le dépôt revient donc à modifier la même configuration. Git conserve l’historique ; Stow s’occupe de son emplacement.

> **Garde le dépôt à un emplacement stable**, idéalement `~/dotfiles`. Le déplacer ou le supprimer casserait les liens des applications.

### Ce que tu retrouves ici

| Ensemble | Contenu |
| :--- | :--- |
| **Bureau** | Niri-Spicy, effets de flou, DankMaterialShell, écran de connexion greetd/DMS |
| **Terminal** | Ghostty, Kitty (secours), Zsh, [Fish](fish/README.md), Oh My Zsh, Starship, complétions, raccourcis et [outils CLI](packages/TUI.md) |
| **Apparence** | Catppuccin, GTK, Qt, Kvantum, Cava et Fastfetch |
| **Développement** | Git, GitHub CLI, Neovim, [Zed et VSCodium](packages/EDITORS.md), CLion, Lazygit, GitFourchette, Lazydocker, Claude Code ([agents et commandes](claude/.claude/agents/README.md)) et OpenCode |
| **Fichiers** | Nautilus et ses scripts, Yazi, TermSCP, Okular, Glow, aperçus et archives |
| **Système** | Listes Pacman/AUR, scripts d’installation et de diagnostic, associations MIME, dossiers XDG, keyd, udev et Snapper |
| **Scripts perso** | `local-bin` : outils 42 (`42ex`, `norm42`, `header42`, `publish-42`), sauvegardes Obsidian/Proton, `hdr-brightness`, aperçus fzf ; `coach` : client du coach 42 (secret dans `~/.config/coach.env`, jamais versionné) |
| **Divers** | Qalculate, chess-tui, JuhRadial (MX Master) |

## 💻 Plusieurs machines

Un seul dépôt et une seule branche servent aux deux PC. Chaque machine a un **profil** dans [hosts/](hosts/) :

| Profil | Hostname | Système | Bureau | Paquets Stow réservés |
| :--- | :--- | :--- | :--- | :--- |
| [laptop](hosts/laptop.conf) | `arch` | Arch Linux | Niri-Spicy + DankMaterialShell | `niri`, `dms`, `command-center` |
| [desktop](hosts/desktop.conf) | `cachyos` | CachyOS | Hyprland + Noctalia | `hyprland`, `noctalia` |

Les scripts choisissent le profil d’après `hostnamectl hostname`. `DOTFILES_HOST=laptop` ou `DOTFILES_HOST=desktop` force un profil, par exemple avant d’avoir renommé la machine.

- **Configurations** : un paquet Stow cité dans aucun profil est **commun** et déployé partout (shells, git, éditeurs, terminaux, outils CLI…). Ceux de la liste `STOW` d’un profil ne sont déployés que sur cette machine. À l’inverse, `SKIP_STOW` exclut un paquet commun d’une machine, qui garde alors sa propre version locale (sur le desktop, `btop`, dont Noctalia réécrit le thème).
- **Logiciels** : `packages/common/` sert aux deux machines, `packages/laptop/` et `packages/desktop/` complètent chacune.
- **Système** : `SYSTEM_FILES` et `SERVICES` du profil indiquent les fichiers de `system/` et les services propres à la machine (keyd et lecteur d’empreintes sur le laptop).
- **Une différence de quelques lignes** dans une config commune se règle dans la config elle-même, pas en la dupliquant : `includeIf` pour Git, `test (hostname) = cachyos` en Fish, `[[ $HOST == cachyos ]]` en Zsh.

### Mettre en place le desktop

Depuis le desktop, une fois le dépôt cloné dans `~/dotfiles` :

```bash
cd ~/dotfiles
# 1. Importer ses configurations actuelles dans les paquets réservés
bash scripts/import-config.sh hyprland ~/.config/hypr
bash scripts/import-config.sh noctalia ~/.config/noctalia
# 2. Relier les configurations communes (simulation d'abord)
bash scripts/stow-configs.sh --check
bash scripts/stow-configs.sh
# 3. Compléter packages/desktop/ avec ce que signale le bilan
bash scripts/doctor.sh
```

À l’étape 2, une config locale qui existe aussi dans le dépôt provoque un conflit (voir [Résoudre un conflit](#résoudre-un-conflit)). Pour une app partagée, garde la version du dépôt. Pour une app propre au desktop, importe-la avec `import-config.sh` et ajoute son paquet à `STOW` dans `hosts/desktop.conf`.

## 🚀 Installer son environnement

### 1 · Préparer Arch Linux

Ces scripts commencent **après l’installation du système de base et son premier démarrage**. Ils ne partitionnent pas le disque et ne configurent pas le chargeur d’amorçage, le chiffrement, les locales ou le fuseau horaire.

Pendant l’installation d’Arch, prépare :

- un système amorçable avec une connexion réseau fonctionnelle ;
- un utilisateur normal disposant de `sudo` ;
- des miroirs Pacman et les dépôts adaptés à la machine.

Le [guide d’installation Arch](https://wiki.archlinux.org/title/Installation_guide) couvre cette première partie.

**Connecte-toi ensuite avec ton utilisateur**, dans un TTY ou une session existante. Ne lance pas les scripts depuis l’ISO, dans `arch-chroot`, ni avec `sudo bash` : ils utilisent `$HOME` pour placer les configurations et appellent eux-mêmes `sudo` lorsque nécessaire.

Installe les outils de départ :

```bash
sudo pacman -Syu --needed git base-devel stow
```

### 2 · Récupérer et personnaliser le dépôt

```bash
git clone https://github.com/Eldayia/dotfiles.git "$HOME/dotfiles"
cd "$HOME/dotfiles"
```

Si le dépôt est privé, authentifie-toi auprès de GitHub. Avec une clé SSH déjà configurée, tu peux utiliser `git@github.com:Eldayia/dotfiles.git` à la place de l’URL HTTPS.

**Avant d’installer la liste complète, adapte ces fichiers :**

| Fichier | À vérifier |
| :--- | :--- |
| [hosts/](hosts/) | Le profil de la machine : hostname, bureau, paquets Stow réservés |
| [packages/common/](packages/common/) | Logiciels des deux machines (`pacman.txt`, `aur.txt`) |
| `packages/<profil>/` | Noyaux, pilotes, bureau et matériel propres à la machine |
| [git/.config/git/config](git/.config/git/config) | Ton nom et ton adresse Git |
| [niri/.config/niri/dms/outputs.kdl](niri/.config/niri/dms/outputs.kdl) | Noms des écrans, résolution et positionnement |
| [desktop/.config/user-dirs.dirs](desktop/.config/user-dirs.dirs) | Noms et chemins des dossiers personnels |

Cette sélection correspond à une machine **Intel** et contient notamment Steam et des bibliothèques 32 bits. Active `[multilib]` dans `/etc/pacman.conf` si tu conserves ces paquets, puis effectue une mise à jour complète avec `sudo pacman -Syu`.

Les listes incluent aussi des paquets issus de dépôts tiers configurés sur la machine d’origine, comme `chatgpt-bin`. Les scripts ne configurent pas ces dépôts : **un nom introuvable est signalé puis ignoré**, sans interrompre l’installation. Ajoute le dépôt correspondant ou retire la ligne.

> **Niri-Spicy fait partie de cette configuration.** Le fichier `custom/effects.kdl` utilise ses effets de flou. Remplacer simplement le paquet par Niri standard peut rendre la configuration invalide.

### 3 · Installer les paquets et services

Depuis `~/dotfiles` :

```bash
bash scripts/install-system.sh
```

Le script :

1. vérifie que le système est Arch et que l’utilisateur n’est pas root ;
2. lance `sudo pacman -Syu`, puis installe les paquets `pacman.txt` commun et du profil (les noms introuvables sont signalés et écartés) ;
3. compile et installe `paru` s’il est absent ;
4. installe `niri-spicy-git` et vérifie qu’il fournit la dépendance `niri` ;
5. sur le laptop seulement, installe `dux-shell` (DMS), puis, partout, les paquets `aur.txt` encore disponibles dans l’AUR ;
6. active NetworkManager, Bluetooth, `power-profiles-daemon`, smartd, Ollama, keyd et `fstrim.timer` (une unité absente est signalée, pas bloquante) ;
7. installe les fichiers de `system/etc` : remappage keyd de Super gauche et règle udev du lecteur d’empreintes ;
8. crée les dossiers XDG.

DMS est volontairement installé après Niri-Spicy. Si la vérification du fournisseur `niri` échoue, le script s’arrête avant d’installer DMS.

Lis les transactions et les recettes proposées par l’outil AUR. Les scripts s’arrêtent sur une erreur : corrige la cause avant de les relancer. `--needed` évite de réinstaller les paquets déjà à jour, mais ce parcours n’est pas une transaction globale avec annulation automatique.

### 4 · Préparer les liens Stow

Avant l’initialisation de la session, déploie les configurations du dépôt :

```bash
bash scripts/stow-configs.sh
```

Le script fait **une simulation complète**, puis applique les liens uniquement si elle réussit. `--check` s’arrête après la simulation ; des noms de paquets en argument limitent le déploiement à ceux-ci. Sur une nouvelle installation, des fichiers créés par le shell ou `xdg-user-dirs-update` peuvent déjà occuper les chemins attendus.

Si Stow signale un conflit, suis la procédure [Résoudre un conflit](#résoudre-un-conflit). Relance ensuite cette étape jusqu’à ce que la simulation passe.

Cette étape permet notamment à `setup-user.sh` de trouver la configuration Niri existante et d’éviter qu’une génération DMS préalable crée des fichiers concurrents.

### 5 · Initialiser la session utilisateur

```bash
bash scripts/setup-user.sh
```

Le script prépare les dossiers utilisateur, installe **Oh My Zsh**, **fzf-tab** et **Powerlevel10k**, relance `stow-configs.sh`, puis définit Fish comme shell par défaut si nécessaire (Zsh reste configuré). Il est relançable : chaque étape vérifie ce qui est déjà en place.

Il traite aussi :

- Rust stable, uniquement si `rustup` est déjà installé et sans toolchain active ;
- la base `pkgfile`, si l’outil est disponible ;
- les plugins Neovim/DMS verrouillés, les widgets et les hooks pre-commit du dépôt ;
- les extensions VSCodium et le plugin Catppuccin de CLion ;
- l’initialisation DMS/Niri, en conservant la configuration Niri déjà présente ;
- les scripts et préférences Nautilus via `setup-nautilus.sh` ;
- l’association du service utilisateur DMS à Niri ;
- l’activation des services utilisateur pueue, Open WebUI, Elephant et Syncthing ;
- l’ajout de l’utilisateur au groupe `docker`, si ce groupe existe ;
- la validation de Zsh, Fish et Niri.

Lance cette étape depuis une vraie connexion utilisateur pour disposer du gestionnaire de services utilisateur et de D-Bus. **Déconnecte-toi puis reconnecte-toi** pour appliquer le shell, les variables de session et l’appartenance aux groupes. `exec fish` recharge seulement le shell courant.

### 6 · Tester Niri avant l’écran de connexion

Depuis un TTY, hors d’une autre session graphique :

```bash
niri validate
niri-session -l
```

Vérifie le clavier, les écrans, Ghostty et DMS. Une fois la session testée, tu peux configurer l’écran de connexion :

```bash
cd "$HOME/dotfiles"
bash scripts/setup-greeter.sh
```

Ce script demande si Niri fonctionne : répondre **`y`** pour continuer. Il exécute `dms-greeter enable`, synchronise les réglages avec `dms-greeter sync`, puis active `greetd.service` au démarrage.

Si un autre gestionnaire de connexion est déjà activé, désactive-le avant de passer à greetd. Le script ne choisit pas à ta place lequel remplacer. Redémarre ensuite lorsque tu es prêt.

### 7 · Terminer les intégrations personnelles

Pour préparer les instantanés de la racine Btrfs :

```bash
sudo bash "$HOME/dotfiles/scripts/setup-snapper.sh"
```

La politique est versionnée sous `system/snapper/`. Le script conserve `/etc`
indépendant du dossier personnel ; les configurations utilisateur utilisent Stow.
Consulte [les limites et la rétention](packages/EXTENSIONS.md) avant une restauration.


| Fonction | Étape restante sur une nouvelle machine |
| :--- | :--- |
| **Docker / Lazydocker** | Si souhaité : `sudo systemctl enable --now docker.service`, puis vérifier `docker info` après reconnexion. Le script utilisateur configure le groupe, mais ne démarre pas Docker. Le groupe Docker donne un accès équivalent à root. |
| **WireGuard** | Importer un vrai profil client dans NetworkManager ; voir [TUI.md](packages/TUI.md). |
| **Pika Backup** | Choisir une destination, le chiffrement et éventuellement une planification dans l’application. |
| **Comptes et SSH** | Configurer tes accès Git, tes clés SSH et tes connexions applicatives localement. |
| **Nautilus** | Après les copies en cours, quitter avec `nautilus -q`, puis rouvrir Fichiers pour charger les extensions. |

## 🛠 Les scripts du dépôt

Tous les exemples se lancent avec **Bash**, même lorsque ton shell habituel est Fish.

| Script | Quand l’utiliser | Action principale |
| :--- | :--- | :--- |
| [install-system.sh](scripts/install-system.sh) | Après le premier démarrage d’Arch | Paquets Pacman/AUR et services système |
| [stow-configs.sh](scripts/stow-configs.sh) | Avant l’initialisation, puis après ajout de configurations | Simulation et déploiement de tous les paquets Stow détectés (`--check` : simulation seule) |
| [import-config.sh](scripts/import-config.sh) | Versionner une config existante | Déplace un dossier de `$HOME` dans un paquet Stow, puis le relie |
| [doctor.sh](scripts/doctor.sh) | À tout moment, avant un commit | Bilan sans modification, pour le profil courant : conflits et liens cassés, fichiers non suivis, écart des listes de paquets, nouveaux dossiers `~/.config` |
| [setup-user.sh](scripts/setup-user.sh) | Initialisation de l’utilisateur | Shell, DMS, liens, Nautilus et validations |
| [setup-greeter.sh](scripts/setup-greeter.sh) | Laptop, une fois Niri testé | Écran de connexion greetd/DMS |
| [setup-nautilus.sh](scripts/setup-nautilus.sh) | Installation ou modification des actions Nautilus | Stow du paquet Nautilus, puis application des préférences |
| [setup-snapper.sh](scripts/setup-snapper.sh) | Après installation de Snapper, avec sudo | Instantanés racine Btrfs et rétention |
| [setup-dms-plugins.sh](scripts/setup-dms-plugins.sh) | Laptop : restaurer Phone Connect, Intel GPU Monitor et Command Runner | Versions verrouillées, préférences et widgets DMS |
| [setup-dev-tools.sh](scripts/setup-dev-tools.sh) | Initialiser le dépôt et Neovim | Hooks pre-commit (gitleaks, ruff, shellcheck) et plugins Neovim aux versions de `lazy-lock.json` |
| [setup-ides.sh](scripts/setup-ides.sh) | Restaurer VSCodium, Zed et CLion | Extensions, plugin Catppuccin et configurations Stow |

Les fonctions communes (affichage, lecture des listes, activation des services, détection des paquets Stow, profils machine) sont dans [lib.sh](scripts/lib.sh).

## 🔗 Utiliser Stow au quotidien

### Déployer toutes les configurations

```bash
cd "$HOME/dotfiles"
bash scripts/stow-configs.sh
```

Le script détecte tout dossier de premier niveau contenant une entrée cachée (`.config`, `.local`, `.claude`, `.zshrc`…). `scripts`, `packages`, `system` et `tests` n’en contiennent pas et ne sont donc pas déployés dans `$HOME`. Nautilus est lié fichier par fichier (`--no-folding`).

Il crée les liens ; **il n’installe aucun logiciel** et n’applique pas lui-même les préférences GSettings. Pour Nautilus, utilise aussi :

```bash
bash scripts/setup-nautilus.sh
```

### Déployer un seul paquet

```bash
cd "$HOME/dotfiles"

# Prévisualiser les changements
stow --target="$HOME" --simulate --restow ghostty

# Appliquer
stow --target="$HOME" --restow ghostty
```

`--restow` recalcule les liens d’un paquet déjà déployé. Ajouter `--no-folding` permet de créer des liens fichier par fichier plutôt que de lier un dossier complet ; cette option est utilisée par le script Nautilus.

### Retirer les liens d’un paquet

```bash
cd "$HOME/dotfiles"
stow --target="$HOME" --simulate --delete ghostty
stow --target="$HOME" --delete ghostty
```

Les fichiers du dépôt restent en place. Cela ne désinstalle pas Ghostty et ne restaure pas les réglages qui existaient avant Stow.

### Résoudre un conflit

Un conflit signifie généralement qu’un vrai fichier existe déjà à l’endroit où Stow souhaite créer un lien. **Compare les versions, puis déplace uniquement le fichier ou dossier concerné dans une sauvegarde.**

Exemple pour une configuration Ghostty locale que tu as choisi de remplacer par celle du dépôt :

```bash
# Vérifier les chemins et comparer avant tout déplacement
ls -ld "$HOME/.config/ghostty"
diff -ru "$HOME/.config/ghostty" "$HOME/dotfiles/ghostty/.config/ghostty"

# Seulement si ~/.config/ghostty est un dossier local, pas un lien Stow
backup_dir="$HOME/.local/state/dotfiles-backups/$(date +%Y%m%d-%H%M%S)"
mkdir -p "$backup_dir"
mv "$HOME/.config/ghostty" "$backup_dir/ghostty"

cd "$HOME/dotfiles"
stow --target="$HOME" --restow ghostty
```

Applique le même principe aux chemins exacts signalés, par exemple `.zshrc` ou `.config/user-dirs.dirs`. Évite de déplacer tout `~/.config` : il contient aussi les données d’autres applications.

`stow --adopt` importe les fichiers locaux dans le dépôt et peut remplacer tes versions de référence. Ce n’est donc pas le raccourci à utiliser pour simplement faire disparaître un conflit.

### Ajouter une nouvelle application

Reproduis son chemin relatif à `$HOME` dans un nouveau paquet :

```text
dotfiles/
└── mon-app/
    └── .config/
        └── mon-app/
            └── config.toml
```

Place ta configuration dans ce dossier, sauvegarde toute version locale concurrente, puis :

```bash
cd "$HOME/dotfiles"
stow --target="$HOME" --simulate mon-app
stow --target="$HOME" mon-app
```

Ajoute également le logiciel à `pacman.txt` ou `aur.txt`, dans `packages/common/` ou dans le dossier de la machine. Si la config ne concerne qu’une machine, ajoute le paquet Stow à `STOW` dans son profil `hosts/`. `bash scripts/import-config.sh mon-app ~/.config/mon-app` fait le déplacement et le lien en une fois. Un paquet contenant uniquement `.local` (comme `local-bin` ou `coach`) est détecté comme les autres.

Pour savoir quoi ajouter, `bash scripts/doctor.sh` liste les dossiers de `~/.config` apparus depuis le dernier tri. Versionne-les dans un nouveau paquet, ou ajoute leur nom à [packages/unmanaged.txt](packages/unmanaged.txt) s’il s’agit d’état d’application (comptes, caches, profils).

## 📦 Entretenir les listes de paquets

Les listes décrivent un environnement personnel complet. Elles peuvent évoluer indépendamment des configurations Stow.

Pour comparer les listes à la machine actuelle, sans rien modifier :

```bash
bash scripts/doctor.sh
```

Il signale les paquets installés mais non listés, ceux listés mais pas installés, et ceux rangés dans la mauvaise liste. Corrige les fichiers à la main : régénérer les listes avec `pacman -Qqe` retirerait les paquets prévus mais pas encore installés et ajouterait les paquets `-debug`. Voir [packages/README.md](packages/README.md).

## 🌿 Modifier et synchroniser son environnement

```bash
cd "$HOME/dotfiles"
git status --short
git diff
```

Après modification d’une configuration, recharge l’application concernée. Un lien existant voit immédiatement le contenu modifié ; relance Stow surtout pour les nouveaux fichiers ou les changements d’arborescence.

Pour récupérer une mise à jour, une fois tes modifications locales examinées et enregistrées :

```bash
git pull --ff-only
bash scripts/stow-configs.sh
bash scripts/setup-nautilus.sh
bash scripts/doctor.sh
niri validate
```

Si les listes de logiciels ont changé, examine leur différence avant de relancer l’installation système. Un `git pull` n’installe pas les nouveaux paquets.

Ne versionne pas les clés SSH/WireGuard, profils VPN privés, mots de passe, sessions ou profils de sauvegarde. Le `.gitignore` fournit quelques exclusions, mais ne remplace pas une relecture de `git diff --cached` avant un commit.

## 🩺 Dépannage

| Symptôme | Vérification ou action |
| :--- | :--- |
| `target not found` pendant l’installation | Vérifier les dépôts, `[multilib]` et le nom du paquet dans les listes. |
| Stow refuse de créer un lien | Suivre [Résoudre un conflit](#résoudre-un-conflit), puis relancer la simulation. |
| DMS génère une configuration concurrente | Déployer d’abord les configurations Niri/Ghostty du dépôt avec Stow. |
| `niri validate` échoue sur les effets | Vérifier `niri --version`, Niri-Spicy et les fichiers inclus dans `custom/`. |
| `Failed to connect to bus` | Relancer depuis une vraie session de l’utilisateur, hors root/chroot. |
| Les groupes ou variables ne changent pas | Fermer complètement la session et se reconnecter. |
| Lazydocker ne joint pas Docker | Vérifier `systemctl status docker` et `id -nG`, puis l’activation du service. |
| Les extensions Nautilus n’apparaissent pas | Quitter Nautilus après les copies en cours, puis rouvrir Fichiers. |
| Un script échoue à mi-parcours | Lire la première erreur ; les étapes précédentes peuvent déjà avoir été appliquées. Les scripts sont relançables. |
| Doute sur l’état général | `bash scripts/doctor.sh` : liens, fichiers non suivis, paquets, nouvelles configs. |

## 📚 Aller plus loin

- [Outils terminal, raccourcis et WireGuard](packages/TUI.md)
- [Nautilus, extensions et scripts de fichiers](packages/NAUTILUS.md)
- [Inventaire des paquets](packages/README.md)
- [Configuration Neovim](nvim/.config/nvim/README.md)
- [Système, développement, audio et jeux](packages/EXTENSIONS.md)
- [Inventaire des plugins Neovim et DMS](packages/plugins.md)

---

<div align="center">

**Installer les paquets → déployer les liens → initialiser la session → personnaliser.**

</div>

## Command Center

[Command Center : installation, raccourcis et configuration](packages/COMMAND-CENTER.md)
