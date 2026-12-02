# ~/.bashrc: executed by bash(1) for non-login shells.
# see /usr/share/doc/bash/examples/startup-files (in the package bash-doc)
# for examples

# If not running interactively, don't do anything
case $- in *i*) ;;
*) return ;;
esac

# Follow xdg standard paths
# https://specifications.freedesktop.org/basedir-spec/basedir-spec-latest.html
SCRIPT_PATH=$(dirname $(realpath -s "$BASH_SOURCE[0]"))
export MY_HOME="$SCRIPT_PATH"
echo "Proprietary .bashrc: Setting xdg home to ${MY_HOME}"
export XDG_CONFIG_HOME=$MY_HOME/.config
export XDG_DATA_HOME=$MY_HOME/.local/share
export XDG_CACHE_HOME=$MY_HOME/.cache
export XDG_STATE_HOME=$MY_HOME/.local/state
# export XDG_RUNTIME_DIR=$MY_HOME/.local/share # This is needed for wezterm daemon pid file allocation

# check the window size after each command and, if necessary,
# update the values of LINES and COLUMNS.
shopt -s checkwinsize

# If set, the pattern "**" used in a pathname expansion context will
# match all files and zero or more directories and subdirectories.
#shopt -s globstar

# make less more friendly for non-text input files, see lesspipe(1)
[ -x /usr/bin/lesspipe ] && eval "$(SHELL=/bin/sh lesspipe)"

# -----------------------------------------------------------------------------
# VIM
# -----------------------------------------------------------------------------

function vim() {
    # Set default visual editor to vim/nvim
    # if [[ -n ${SSH_CONNECTION} ]]; then
    # command vim -Nu ${XDG_CONFIG_HOME}/vim/vimrc -c "normal '0" "$@"
    # command vim -Nu ${XDG_CONFIG_HOME}/vim/vimrc "$@"
    # else
    command nvim "$@"
    # fi
}
export -f vim

export VISUAL="nvr_worktree"
export EDITOR="$VISUAL"
export SYSTEMD_EDITOR="$VISUAL"
export GIT_EDITOR="nvr_worktree --remote-wait-silent"

# Display elapsed seconds until interrupted with Ctrl-C.
timer() {
    local start=$(date +%s)
    watch -n 1 -t "printf '%s seconds elapsed\\n' \"\$((\$(date +%s) - $start))\""
}

# -----------------------------------------------------------------------------
# History
# -----------------------------------------------------------------------------
#
# TODO:
# - Don't propagate history to other shell instances, only load it on request

# Enable multiline command preservation
# https://stackoverflow.com/questions/38817144/easy-way-to-reopen-a-command-previously-written-with-ctrlx-ctrle-in-bash
# https://askubuntu.com/questions/1133015/multiline-command-chunks-in-bash-history-into-multiple-lines
shopt -s cmdhist
shopt -s lithist
# append to the history file instead of overwriting
shopt -s histappend

if [[ -n ${SSH_USER} ]]; then
	export HISTFILE="$HOME/.history_$SSH_USER"
fi

# Adapted from https://chemnitzer.linux-tage.de/2025/de/programm/beitrag/296
# don't put duplicate lines or track lines starting with space in the history.  # See bash(1) for more options
HISTCONTROL=ignoreboth
# for setting history length see HISTSIZE and HISTFILESIZE in bash(1)
HISTSIZE=30000          # default 1000
HISTFILESIZE=90000      # default 2000
HISTTIMEFORMAT='(%d.%m.%y) ' # default '%F %T ' 
HISTIGNORE="?:??:???:git status:gits:bash:clear:exit:man*:*--help"

# Don't use PROMPT_COMMAND since it would interfere with the implicitely used
# preexec and precmd from wezterm (check /etc/profile.d/wezterm.sh for details)
__append_reload_history() {
    history -a # append
    history -n # load new entries from histfile
}
precmd_functions+=(__append_reload_history)

__set_repo_root() {
    local root
    root=$(git rev-parse --show-toplevel 2>/dev/null) || root=
    if [[ -n "$root" ]]; then
        export r="$root"
    else
        unset r
    fi
}
precmd_functions+=(__set_repo_root)


# colored GCC warnings and errors
#export GCC_COLORS='error=01;31:warning=01;35:note=01;36:caret=01;32:locus=01:quote=01'

# enable programmable completion features (you don't need to enable
# this, if it's already enabled in /etc/bash.bashrc and /etc/profile
# sources /etc/bash.bashrc).
if ! shopt -oq posix; then
	if [ -f /usr/share/bash-completion/bash_completion ]; then
		. /usr/share/bash-completion/bash_completion
	elif [ -f /etc/bash_completion ]; then
		. /etc/bash_completion
	fi
fi

# butterfingers integration
eval "$(butterfingers init bash)"

# zoxide integration
eval "$(zoxide init bash)"

# fzf integration

export FZF_DEFAULT_OPTS="
--style minimal
--bind 'ctrl-/:change-preview-window(down|hidden|)'
--bind 'ctrl-d:preview-down,ctrl-u:preview-up'"

# export FZF_CTRL_T_OPTS="
# --walker-skip .git,node_modules,target
# --preview 'if file {} | grep -i 'text'; then head -100 {}; fi'
# --multi"

export FZF_ALT_C_OPTS="
--walker-skip .git,node_modules,target
--preview 'tree -C -L 2 {}'"

eval "$(fzf --bash)"

# wezterm integration
# (enabled by default by /etc/profile.d/wezterm.sh)

# docker integration
# eval "$(docker completion bash)"

# sbx integration
export PATH="$HOME/.docker/sbx/bin:$PATH"
# eval "$(sbx completion bash)"


# Source snippets, including hidden ones, without matching any file twice.
for __bashrc_snippet in "$MY_HOME"/.bashrc.d/[!.]*.bash "$MY_HOME"/.bashrc.d/.*.bash; do
	if [[ -f $__bashrc_snippet && -r $__bashrc_snippet ]]; then
		. "$__bashrc_snippet"
	fi
done
unset __bashrc_snippet

# Conda init for current shell depending on if we're in remote or local context
if [[ -n "${SSH_CONNECTION}" ]]; then
	echo "SSH_CONNECTION is set to ${SSH_CONNECTION}"

	# Also ssh should use the repo's config file
	alias ssh="ssh -F ${MY_HOME}/.ssh/config"

	# >>> conda initialize >>>
	# !! Contents within this block are managed by 'conda init' !!
	__conda_setup="$('/home/process/software/miniconda3/bin/conda' 'shell.bash' 'hook' 2>/dev/null)"
	if [ $? -eq 0 ]; then
		eval "$__conda_setup"
	else
		if [ -f "/home/process/software/miniconda3/etc/profile.d/conda.sh" ]; then
			. "/home/process/software/miniconda3/etc/profile.d/conda.sh"
		else
			export PATH="/home/process/software/miniconda3/bin:$PATH"
		fi
	fi
	unset __conda_setup
	# <<< conda initialize <<<
else
    # Disable software flow control XON/XOFF
    stty -ixon

    # Disable CAPSLOCK, remap to VoidSymbol
    setxkbmap -option caps:none

	ssh-add ~/.ssh/private_github
	ssh-add ~/.ssh/gitlab_private
    ssh-add ~/.ssh/beerberry
	ssh-add ~/.ssh/mm_gitlab
    ssh-add ~/.ssh/mm_hosts

	export PATH="$PATH:/opt/nvim-linux64/bin"

	eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"

	# Source nomad environment
	source /home/sbeer/dev/nomad-config/.envrc

    # Source node manager
    export NVM_DIR="$HOME/.config/nvm"
    [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"                   # This loads nvm
    [ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion" # This loads nvm bash_completion
fi

# nomad-config envrc
if [ -f "/home/sbeer/dev/nomad-config/.envrc" ]; then
  . "/home/sbeer/dev/nomad-config/.envrc"
fi
# nomad-config envrc

# Pi
export PATH="/home/sbeer/.local/share/pi-node/node-v22.23.1-linux-x64/bin:$PATH"

# Change directory to the repository selected in LazyGit after exit.
unalias lg 2>/dev/null || true
lg() {
    export LAZYGIT_NEW_DIR_FILE="$HOME/.lazygit/newdir"

    lazygit "$@"

    if [ -f "$LAZYGIT_NEW_DIR_FILE" ]; then
        cd "$(cat "$LAZYGIT_NEW_DIR_FILE")" || return
        rm -f "$LAZYGIT_NEW_DIR_FILE" > /dev/null
    fi
}
