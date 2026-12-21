# Listes de paquets

| Fichier | Contenu |
| :--- | :--- |
| `common/pacman.txt` | Paquets des dépôts officiels (et `[multilib]`) des deux machines |
| `common/aur.txt` | Paquets AUR des deux machines, installés par `paru` |
| `laptop/`, `desktop/` | Même format, propres à une machine : noyaux, pilotes, bureau, matériel |
| `vscodium-extensions.txt`, `clion-plugins.txt` | Extensions installées par `setup-ides.sh` |
| `unmanaged.txt` | Dossiers de `~/.config` volontairement hors du dépôt (lu par `doctor.sh`) |

Une entrée par ligne, triée ; `#` commence un commentaire. Seuls les paquets installés
explicitement sont listés : les dépendances sont résolues à l’installation.
Les scripts utilisent `common/` plus le dossier du profil de la machine (voir `hosts/`).

## Vérifier l’écart avec la machine

```sh
bash scripts/doctor.sh
```

Le bilan signale les paquets installés mais absents des listes, ceux listés mais pas
installés, et les paquets rangés dans un `aur.txt` alors qu’ils viennent des dépôts
officiels. Corrige les listes à la main : c’est plus sûr que de les régénérer.

Pour un inventaire brut (à relire avant de remplacer quoi que ce soit) :

```sh
pacman -Qqen | LC_ALL=C sort -u   # dépôts configurés
pacman -Qqem | LC_ALL=C sort -u   # étrangers : AUR, paquets locaux, -debug
```

N’ajoute pas les paquets `-debug` (sous-produits de compilation) ni les paquets
locaux sans source AUR.

## Paquets particuliers

- `dux-shell` (DMS, laptop) est installé à part, après `niri-spicy-git` qui doit fournir `niri`.
- `chatgpt-bin` vient d’un dépôt tiers configuré sur la machine d’origine.
- `greetd-dms-greeter-bin` a été retiré de l’AUR : `install-system.sh` l’ignore avec un
  avertissement tant qu’aucune source ne le fournit.
- `install-system.sh` écarte de la même façon tout nom introuvable au lieu d’échouer.

Les profils de navigateur, sessions, caches, clés et identifiants restent hors du dépôt.
