# dotfiles

My dotfiles repo. Not "production" ready, take everything with a grain of salt.

## Install

Install Git and make sure SSH access to the GitHub repository works. On the new machine, clone the repository as a bare repo, then configure it to use your home directory as its worktree:

```bash
git clone --bare git@github.com:MartyMcFlyInTheSky/dotfiles.git "$HOME/.myconfig"

git --git-dir="$HOME/.myconfig" config core.bare false
git --git-dir="$HOME/.myconfig" config core.worktree "$HOME"
git --git-dir="$HOME/.myconfig" config status.showUntrackedFiles no
git --git-dir="$HOME/.myconfig" config remote.origin.fetch '+refs/heads/*:refs/remotes/origin/*'
git --git-dir="$HOME/.myconfig" fetch origin
git --git-dir="$HOME/.myconfig" branch --set-upstream-to=origin/master master
git --git-dir="$HOME/.myconfig" --work-tree="$HOME" checkout master
```

If checkout reports conflicts with files already in your home directory, back those files up and retry; do not force checkout. After checkout, start a new shell or run `source ~/.bashrc` to load the `conf` alias.

This restores tracked configuration only. Install required applications separately, and transfer private keys and other secrets securely; they are not stored here.

## Managing dotfiles

The repo is initially cloned with `--bare`, then configured with `core.bare=false` and `$HOME` as its worktree; after setup, it is not technically bare. The `conf` alias is equivalent to `git --git-dir="$HOME/.myconfig" --work-tree="$HOME"`. Use it for dotfile Git operations, for example `conf status`, `conf add .bashrc.d/aliases.bash`, and `conf commit`.

Login shells that read `~/.profile` load readable files from `~/.profile.d/`, including hidden files. Keep these snippets compatible with POSIX `sh`. Put local secrets in `~/.profile.d/.envrc.secrets` and local Meteomatics settings in `~/.profile.d/.envrc.mm`; Git ignores both files.

Interactive Bash loads `*.bash` snippets, including hidden files, from `~/.bashrc.d/`. Keep these snippets independent of load order.
