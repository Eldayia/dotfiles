source $__fish_config_dir/env.fish

if status is-interactive
    set -g fish_greeting
    function fish_greeting --description 'Dashboard Arch trans au démarrage de Kitty'
        if isatty stdout; and test "$TERM" = xterm-kitty -o -n "$KITTY_WINDOW_ID"
            if command -q fastfetch
                command fastfetch
            end
        end
    end
    fish_default_key_bindings
    for config_file in theme aliases functions keybindings tools ai
        source $__fish_config_dir/$config_file.fish
    end
    bind \eg favorites_menu
    bind alt-u 'commandline -a " &| haste"; commandline -f execute'
end

if status is-interactive
    atuin init fish | source
end
source ~/.config/coach/coach-shell.fish
source ~/.config/coach/coach-shell.fish
source ~/.config/coach-shell.fish
