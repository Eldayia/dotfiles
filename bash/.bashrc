#
# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

alias ls='ls --color=auto'
alias grep='grep --color=auto'
PS1='[\u@\h \W]\$ '

eval "$(atuin init bash)"


# Added by Antigravity CLI installer
export PATH="/home/eldayia/.local/bin:$PATH"
