# shellcheck shell=sh
# Shells de connexion POSIX (sh, bash -l). Fish et Zsh ont leur propre env.

# JetBrains Toolbox
export PATH="$PATH:$HOME/.local/share/JetBrains/Toolbox/scripts"

# Scripts utilisateur (dotfiles local-bin, pipx, Antigravity CLI…)
case ":$PATH:" in
    *":$HOME/.local/bin:"*) ;;
    *) export PATH="$HOME/.local/bin:$PATH" ;;
esac
