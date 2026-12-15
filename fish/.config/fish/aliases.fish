# Charge les alias, rangés par thème dans aliases.d/
for file in $__fish_config_dir/aliases.d/*.fish
    source $file
end
