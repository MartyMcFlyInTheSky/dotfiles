# ~/.profile: executed by the command interpreter for login shells.
# This file is not read by bash(1), if ~/.bash_profile or ~/.bash_login
# exists.
# see /usr/share/doc/bash/examples/startup-files for examples.
# the files are located in the bash-doc package.

# the default umask is set in /etc/profile; for setting the umask
# for ssh logins, install and configure the libpam-umask package.
#umask 022

# Include ordinary and hidden files once, even if Bash's dotglob is enabled.
for __profile_snippet in "$HOME"/.profile.d/[!.]* "$HOME"/.profile.d/.[!.]* "$HOME"/.profile.d/..?*; do
    if [ -f "$__profile_snippet" ] && [ -r "$__profile_snippet" ]; then
        . "$__profile_snippet"
    fi
done
unset __profile_snippet

# if running bash
if [ -n "$BASH_VERSION" ]; then
    # include .bashrc if it exists
    if [ -f "$HOME/.bashrc" ]; then
	. "$HOME/.bashrc"
    fi
fi
