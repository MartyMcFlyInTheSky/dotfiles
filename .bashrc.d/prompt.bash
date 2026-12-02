# -----------------------------------------------------------------------------
# Prompt string
# -----------------------------------------------------------------------------

# set variable identifying the chroot you work in (used in the prompt below)
if [ -z "${debian_chroot:-}" ] && [ -r /etc/debian_chroot ]; then
	debian_chroot=$(cat /etc/debian_chroot)
fi

# set a fancy prompt (non-color, unless we know we "want" color)
case "$TERM" in
xterm-color | *-256color) color_prompt=yes ;;
esac

# uncomment for a colored prompt, if the terminal has the capability; turned
# off by default to not distract the user: the focus in a terminal window
# should be on the output of commands, not on the prompt
#force_color_prompt=yes

if [ -n "$force_color_prompt" ]; then
	if [ -x /usr/bin/tput ] && tput setaf 1 >&/dev/null; then
		# We have color support; assume it's compliant with Ecma-48
		# (ISO/IEC-6429). (Lack of such support is extremely rare, and such
		# a case would tend to support setf rather than setaf.)
		color_prompt=yes
	else
		color_prompt=
	fi
fi

# Add git branch if it's present to PS1
__parse_git_branch() {
    if [[ "$(git rev-parse --show-toplevel &>/dev/null)" == "$HOME" ]]; then
        local icon='' # is managed by dotfiles
    else
        local icon=''
    fi
	git branch 2>/dev/null | sed -e '/^[^*]/d' -e "s/* \(.*\)/ $icon \1/"
}

# Right-aligned status
__rclock() {
  # Measure the plain text, not the version with color escapes.
  local text=$1
  local text_colored=$2

  # terminal width; Bash keeps $COLUMNS up to date on resize
  local cols=${COLUMNS:-$(tput cols)}

  # position: last column minus visible length of TEXT (no color)
  local col=$(( cols - ${#text} + 1 ))
  (( col < 1 )) && col=1

  # save cursor, move to target column in current row, print, restore cursor
  printf '\e7\e[%dG%s\e8' "$col" "$text_colored"
}

__fg_rgb() { printf '\[\e[38;2;%d;%d;%dm\]' "$1" "$2" "$3"; }  # R G B
__bg_rgb() { printf '\[\e[48;2;%d;%d;%dm\]' "$1" "$2" "$3"; }
__rst()    { printf '\[\e[0m\]'; }

# Static color palette
__c_earth_yellow="$(__fg_rgb 228 178 103)"
__c_ghost_white="$(__fg_rgb 247 247 253)"
__c_dark_coldenrod="$(__fg_rgb 196 137 49)"

__crst="$(__rst)"
__c_error=(176 63 81)
__c_topaz=(65 224 209)
__c_dark_slate_blue=(0 54 82)
__c_light_yellow_green=(222 253 131)
__c_field_drab=(96 74 32)
__c_gray=(128 128 128)

# Static elements
__ps_rclock="$(__fg_rgb ${__c_gray[@]})%s${__crst}"
__ps_battery_ac="$(__fg_rgb ${__c_light_yellow_green[@]})%s${__crst}"
__ps_pyvenv="\e[7m$(__fg_rgb ${__c_topaz[@]})%s\e[27m${__crst}"
__ps_arrwx="$(__fg_rgb ${__c_topaz[@]})$(__bg_rgb ${__c_dark_slate_blue[@]})${__crst}"
__ps_cwd1="$(__fg_rgb 255 255 255)$(__bg_rgb ${__c_dark_slate_blue[@]}) \w ${__crst}"
__ps_cwd2="$(__fg_rgb ${__c_light_yellow_green[@]})$(__bg_rgb ${__c_dark_slate_blue[@]}) \w ${__crst}"
__ps_arrwxx="$(__fg_rgb ${__c_dark_slate_blue[@]})${__crst}"
__ps_branch="$(__fg_rgb ${__c_gray[@]})%s ${__crst}"
__ps_prompt1="$(__fg_rgb ${__c_light_yellow_green[@]}) $ ${__crst}"
__ps_prompt2="$(__fg_rgb ${__c_error[@]}) $ ${__crst}"

__evaluate_ps1() {
    local exitcode=$?

    # PS1 dynamic elements

    local clock right_text right_colored capacity ac_online battery battery_colored
    clock=$(date '+%H:%M:%S')   # change format if you like
    right_text=$clock
    printf -v right_colored "$__ps_rclock" "$clock"

    if [[ -r /sys/class/power_supply/BAT0/capacity ]] &&
        read -r capacity < /sys/class/power_supply/BAT0/capacity &&
        [[ $capacity =~ ^(100|[0-9]{1,2})$ ]]; then
        printf -v battery '%3s%%' "$capacity"
        printf -v right_colored "$__ps_rclock" " │ $clock"
        # Green means plugged in, even when the battery isn't actively charging.
        if [[ -r /sys/class/power_supply/AC/online ]] &&
            read -r ac_online < /sys/class/power_supply/AC/online &&
            [[ $ac_online == 1 ]]; then
            printf -v battery_colored "$__ps_battery_ac" "$battery"
        else
            printf -v battery_colored "$__ps_rclock" "$battery"
        fi
        right_text="$battery │ $clock"
        right_colored="$battery_colored$right_colored"
    fi
    local rclock="$(__rclock "$right_text" "$right_colored")"

    # Redefine prompt color if last command failed
    if [[ "$exitcode" != 0 ]]; then
        local prompt=$__ps_prompt2
    else
        local prompt=$__ps_prompt1
    fi

    local pyvenv=$(printf "$__ps_pyvenv" "${VIRTUAL_ENV_PROMPT+" $VIRTUAL_ENV_PROMPT "}")

    # Make projects in ~/dev visually pop
    if [[ "$(dirname "$PWD")" == ~/dev ]]; then
        local cwd=$__ps_cwd2
    else
        local cwd=$__ps_cwd1
    fi

    local branch="$(printf "$__ps_branch" "$(__parse_git_branch)")"

    PS1="${rclock}${pyvenv}${__ps_arrwx}${cwd}${__ps_arrwxx}${branch}\n${prompt}"
}


if [ "$color_prompt" = yes ]; then
    precmd_functions+=(__evaluate_ps1)
else
    # static
	PS1='${debian_chroot:+($debian_chroot)}\u@\h:\w$(parse_git_branch)\$ '
fi
unset color_prompt force_color_prompt

# If this is an xterm set the title to user@host:dir
case "$TERM" in
xterm* | rxvt*)
	PS1="\[\e]0;${debian_chroot:+($debian_chroot)}\u@\h: \w\a\]$PS1"
	;;
*) ;;
esac
