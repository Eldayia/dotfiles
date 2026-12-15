# Charge les alias, rangés par thème dans aliases.d/
for _alias_file in "$HOME/.config/zsh/aliases.d/"*.zsh(N); do
    source "$_alias_file"
done
unset _alias_file
