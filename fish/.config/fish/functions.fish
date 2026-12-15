# Charge les fonctions, rangées par thème dans functions.d/
#
# (functions/ est le dossier d'autoload de fish : un fichier = une fonction du
#  même nom. Il reste réservé aux fonctions locales créées avec funcsave.)
for file in $__fish_config_dir/functions.d/*.fish
    source $file
end
