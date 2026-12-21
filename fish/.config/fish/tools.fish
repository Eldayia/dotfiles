if command -q fzf
    # Thème et options communes : ~/.config/fzf/fzfrc (paquet stow « fzf »)
    set -gx FZF_DEFAULT_OPTS_FILE $HOME/.config/fzf/fzfrc
    set -gx FZF_CTRL_T_COMMAND 'fd --type f --type l --hidden --follow --exclude .git'
    set -gx FZF_ALT_C_COMMAND 'fd --type d --hidden --follow --exclude .git'
    set -gx FZF_CTRL_T_OPTS "--preview 'complete-preview {}' --border-label=' fichiers '"
    set -gx FZF_ALT_C_OPTS "--preview 'complete-preview {}' --border-label=' dossiers '"
    fzf --fish | source
end

if command -q zoxide
    zoxide init fish | source
end

if command -q atuin
    atuin init fish --disable-up-arrow | source
end

if command -q direnv
    direnv hook fish | source
end

if command -q mise
    mise activate fish | source
end

if command -q navi
    navi widget fish | source
end

if command -q tv
    bind alt-t __dotfiles_tv
end

if command -q starship
    starship init fish | source
end
