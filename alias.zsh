# Either `command -v` or `type` would work.
if_has() { command -v "$1" &>/dev/null; }

#
# General alias
#

alias l='ls -1A'
alias ll='ls -lhA'
alias cp='cp -i'
alias ln='ln -i'
alias mkdir='mkdir -p'
alias mv='mv -i'
alias rm='rm -i'

alias diff='diff --color'
alias grep='grep --color=auto'
alias rg='rg -S'
alias rsync='rsync --verbose --progress --human-readable --compress --archive'
alias type='type -a'

alias cl='clear'
alias clera='clear'
alias fixmouse="printf '\e[?1000l\e[?1002l\e[?1003l\e[?1006l\e[?25h'"
alias ta='tmux attach -t'
alias reboot="printf '\033[31mYou shall not reboot :P\033[0m\n'"     # no reboot via commands!
alias shutdown="printf '\033[31mYou shall not shutdown :P\033[0m\n'" # no shutdown via commands!
# some commands like mv are aliased to `nocorrect $cmd` and sudo can't handle nocorrect
# so just don't use that?
# https://unix.stackexchange.com/questions/260563/sudo-nocorrect-command-not-found
# https://superuser.com/questions/749314/how-do-you-set-alias-sudo-nocorrect-sudo-correctly
# alias sudo='sudo ' # https://linuxhandbook.com/run-alias-as-sudo/

#
# Git alias
#

alias git='LANG=en_US.UTF-8 git'
alias g='git'
alias gco='git checkout'
alias gnp='git --no-pager'
alias gsh='git show'

alias ga='git add'
alias gau='git add -u'
alias gab='git absorb -r'
alias gama='git am --abort'
alias gamc='git am --continue'
alias gams='git am --skip'

alias gb='git branch'
alias gbd='git branch --delete'
alias gbX='git branch --delete --force'
alias gbl='git branch --verbose'
alias gbr='git branch --move'
alias gbu='git branch -u'

alias gc='git commit --verbose'
alias gca='git commit --amend'
alias gcf='git commit --fixup'
alias gcnv='git commit --amend --no-verify'
alias gcs='git commit --amend --no-verify --signoff'

alias gcp='git cherry-pick --ff --empty=drop'
alias gcpa='git cherry-pick --abort'
alias gcpc='git cherry-pick --continue'
alias gcps='git cherry-pick --skip'

alias gd='git diff'
alias gdh='git diff HEAD'
alias gdhh='git diff HEAD~'
alias gds='git diff --staged'

alias gf='git fetch'
alias gp='git pull'

alias gfix='git log --pretty=fixes -1'
alias gl='git log'
alias glf='git log --follow'
alias glg='git log --grep'
alias gll='git log -p'
alias glo='git log --pretty=compact'
alias gloa='git log --pretty=verbose'
alias glp='git log -p'
alias gls='git log --stat'
alias gref='git reflog --pretty=reflog'

alias gr='git rebase'
alias gra='git rebase --abort'
alias grc='git rebase --continue'
alias gri='git rebase --interactive'
alias grs='git rebase --skip'

alias grH='git reset --hard'
alias grS='git reset --soft'

alias gs='git stash'
alias gsp='git stash pop'
alias gss='git stash save --include-untracked'

alias gst='git status'
alias gsti='git status --ignored'

#
# Jujutsu alias
#
alias j='jj'
alias jab='jj abandon'
alias jc='jj commit'
alias jca='jj desc'
alias jd='jj diff'
alias je='jj edit'
alias jeh='jj eh'
alias jl='jj log'
alias jll='jj ll'
alias jls='jj log --stat'
alias jnp='jj --no-pager'
alias jrb='jj rb'
alias jrba='jj rba'
alias jrbt='jj rbt'
alias jsh='jj show'
alias jsp='jj split'
alias jsq='jj squash'
alias jst='jj status'
alias jtug='jj tug'

#
# Conditional alias
#

if if_has nvim; then
    # use nvim where possible
    export EDITOR='nvim'
    export VISUAL='nvim'
    alias vim='nvim'
    alias vimdiff='nvim -d'
else
    # workaround for slow "xsmp init" on start
    alias vim='vim -X'
    # nvim fall back to vim
    alias nvim='vim'
fi
if_has bat && alias cat='bat -p'
if_has tmx2 && alias tmux='tmx2'
if_has duf && alias df='duf'
if_has dust && alias du='dust'
if_has eza && alias ls='eza -F --icons=never'
if_has ipython && alias ipy='ipython'
if if_has python; then
    alias py='python'
elif if_has python3; then
    alias py='python3'
fi

#
# OS specific
#

# macOS
if [[ "$OSTYPE" =~ ^darwin ]]; then
    # Use commands from coreutils
    if_has gtimeout && alias timeout='gtimeout'
    if_has gdate && alias date='gdate'
fi
