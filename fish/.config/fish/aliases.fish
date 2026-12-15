# Charge les alias, rangés par thème dans aliases.d/
for file in $__fish_config_dir/aliases.d/*.fish
    source $file
end

# Table alias → commande pour complete-preview (aperçus du menu Tab)
set -gx COMPLETE_PREVIEW_ALIASES (alias | string replace -r '^alias (\S+) \'?([^\s\']+).*' '$1=$2' | string collect)
