# TODO:
# - refactor(venv-toggle): Use the save and restore readline to show command so readline is not destoryed
# - feat(venv-toggle): work with conda as well

# shellcheck disable=SC2155
#
# ----- Aliases -----

# Quick open aliases
alias ba="vim ~/.bash_aliases"
alias brc="vim ~/.bashrc"
alias hist="history | tail -20"
alias hists="history | cut -d ' ' -f 6-"

alias rl="readlink -f"
alias rp="realpath"

# Git
alias gitroot='cd $(git rev-parse --show-toplevel)'
alias gits='git status'
alias gitr='git reflog --format="%C(yellow)%h%C(reset) %gs %C(green)%ad%C(reset) %C(blue)[%ar]%C(reset)"'
alias conf='git --git-dir="$HOME/.myconfig" --work-tree="$HOME"'

# Gitlab
mrstart() {
    glab api "$(glab mr view -F json | jq -r '"projects/\(.project_id)/merge_requests/\(.iid)/commits"')" |
        jq -r '.[-1] | "\(.short_id) \(.author_name) \(.title)"'
}

# Docker
alias dps='docker ps --format "{{.ID}}\t{{.Names}}"'
alias dlast='docker ps -a --format "{{.ID}}\t{{.Names}}\t{{.Status}}" | head -n 10'

# mm specific
alias cfmt='/home/sbeer/dev/cpp-components/templates/clang_format_check/clang-format-check.sh'
conanls() {
	conan graph info . --format=json 2>/dev/null |
		jq -r '.graph.nodes[] | select(.ref and .ref!="conanfile") | .ref' |
		sort -u |
		awk -F '#' '{ print $1 }'
}

# enable color support of ls and also add handy aliases
if [ -x /usr/bin/dircolors ]; then
	test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
	alias ls='ls --color=auto'
	#alias dir='dir --color=auto'
	#alias vdir='vdir --color=auto'

	alias grep='grep --color=auto'
	alias fgrep='fgrep --color=auto'
	alias egrep='egrep --color=auto'
fi

# some more ls aliases
alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'

# Some common greps
alias cg='crontab -l | grep -i'
alias pg='ps aux | grep -i'

# Add an "alert" alias for long running commands.  Use like so:
#   sleep 10; alert
alias alert='notify-send --urgency=low -i "$([ $? = 0 ] && echo terminal || echo error)" "$(history|tail -n1|sed -e '\''s/^\s*[0-9]\+\s*//;s/[;&|]\s*alert$//'\'')"'

alias rgf='rg --files | rg'

# Some stuff I picked up on the internet
alias please='sudo !!'
alias cl='clear'
alias rr='curl -s -L https://raw.githubusercontent.com/keroserene/rickrollrc/master/roll.sh | bash'
alias update='sudo apt-get update && sudo apt-get upgrade'

# Copy using osc52 copy command
# alias cpy='echo -en "\x1b]52;c;$(base64 -w0 -)\x07"'
alias cpy='xclip -selection clipboard'

# ----- Keybindings -----

# Toggle nvimsesh
bind -x '"\C-s":"nvimsesh"'

# Helper commands to work with readline bindings
_save_readline() {
	READLINE_LINE_OLD="$READLINE_LINE"
	READLINE_POINT_OLD="$READLINE_POINT"
	READLINE_LINE=
	READLINE_POINT=0
}

bind -x '"\204":"_save_readline"'

_restore_readline() {
	READLINE_LINE="$READLINE_LINE_OLD"
	READLINE_POINT="$READLINE_POINT_OLD"
}

bind -x '"\201":"_restore_readline"'

# Go up one directory
bind '"\eh":"\204cd ..\n\201"'

# Go to previous directory
bind '"\C-^":"\204cd - >/dev/null\n\201"'

# Rotate pushed directories
# dirstack_next() {
#     pushd +1 >/dev/null
# }
#
# dirstack_prev() {
#     pushd -0 >/dev/null
# }
# bind -x '"\202":"_save_readline; dirstack_next"'
# bind '"\ek":"\202\n\201"'
# bind -x '"\203":"_save_readline; dirstack_prev"'
# bind '"\ej":"\203\n\201"'

bind '"\C-x\C-i":"pushd "'
bind '"\C-x\C-f":"find . -type f -iname \""'
bind '"\C-xb":"\204bf ls\n\201"'
bind -x '"\C-xn":"nvr_worktree"'
bind -x '"\C-xl":"lg"'
bind -x '"\C-xo":"opencode"'

# Tune in and out of virtual python envs

toggle_virtual_env() {
	# Figure out if we're in a virtual env either activate or deactivate it
	if [[ -n "${VIRTUAL_ENV-}" ]]; then
		deactivate
	else
		if [[ ! -f ".venv/bin/activate" ]]; then
			return
		fi
		. .venv/bin/activate
	fi
	# Send siginterrupt
	kill -SIGINT $(ps -o tpgid= -p $$)
}

bind -x '"\e[1;7\x00":"toggle_virtual_env"'

# Copy current readline

copy_readline_osc52() {
	# using OSC 52
	printf "\e]52;c;%s\a" "$(printf %s "$READLINE_LINE" | openssl base64 -A)"
}

bind -x '"\e[99;6u": copy_readline_osc52'

bash_command() {
	printf '%s\0%s\0' "$1" "$2"
}

__bash_command_complete() {
	local -a entries=() candidates=()
	local selected index i

	# Source the registry in a clean child shell so its helper and entries stay local.
	mapfile -d '' -t entries < <(
		bash --noprofile --norc -c '
			bash_command() { printf "%s\0%s\0" "$1" "$2"; }
			. "$HOME/.config/bash/bash_commands.bash"
		'
	)

	for ((i = 0; i < ${#entries[@]}; i += 2)); do
		candidates+=("$((i / 2))"$'\t'"${entries[i]}")
	done

	selected=$(printf '%s\n' "${candidates[@]}" | fzf --delimiter=$'\t' --with-nth=2.. --no-multi --prompt='command> ')
	[[ -n "$selected" ]] || return

	index=${selected%%$'\t'*}
	COMPREPLY=("${entries[index * 2 + 1]}")
	compopt -o noquote -o nospace
}

complete -F __bash_command_complete -E
