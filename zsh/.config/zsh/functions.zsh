# Charge les fonctions, rangées par thème dans functions.d/
for _function_file in "$HOME/.config/zsh/functions.d/"*.zsh(N); do
    source "$_function_file"
done
unset _function_file
