# Charge les alias, rangés par thème dans aliases.d/
for _alias_file in "$HOME/.config/zsh/aliases.d/"*.zsh(N); do
    source "$_alias_file"
done
unset _alias_file

# Table alias → commande pour complete-preview (aperçus de fzf-tab)
() {
    local name
    local -a table
    for name in ${(k)aliases}; do
        table+=("$name=${${(z)aliases[$name]}[1]}")
    done
    export COMPLETE_PREVIEW_ALIASES="${(F)table}"
}
