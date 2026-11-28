set -gx LANG en_US.UTF-8
set -gx USER42 camjouan
set -gx MAIL42 camjouan@learner.42.tech
set -gx EDITOR nvim
set -gx VISUAL nvim
set -gx PAGER less
set -gx LESS -R
set -gx BROWSER zen-browser

set -q XDG_CONFIG_HOME; or set -gx XDG_CONFIG_HOME $HOME/.config
set -q XDG_CACHE_HOME; or set -gx XDG_CACHE_HOME $HOME/.cache
set -q XDG_DATA_HOME; or set -gx XDG_DATA_HOME $HOME/.local/share
set -q XDG_STATE_HOME; or set -gx XDG_STATE_HOME $HOME/.local/state

set -gx CARGO_HOME $HOME/.cargo
set -gx RUSTUP_HOME $HOME/.rustup
set -gx GOPATH $HOME/go
set -gx PNPM_HOME $HOME/.local/share/pnpm
fish_add_path --global --path $HOME/.local/bin $HOME/bin $CARGO_HOME/bin $GOPATH/bin $PNPM_HOME

set -gx RIPGREP_CONFIG_PATH $XDG_CONFIG_HOME/ripgrep/config
set -gx LESSHISTFILE $XDG_STATE_HOME/less/history
set -gx CLICOLOR 1
set -gx COLORTERM truecolor

set -gx DO_NOT_TRACK 1
