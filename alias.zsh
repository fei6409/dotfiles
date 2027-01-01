# Either `command -v` or `type` would work.
if_has() { command -v "$1" &>/dev/null; }

#
# General alias
#

alias l='ls -1A'
alias ll='ls -lhA'
alias rm='rm -i'
alias rg='rg -S'
alias diff='diff --color'
alias ta='tmux attach -t'
alias rsync='rsync --verbose --progress --human-readable --compress --archive'
alias reboot='echo $FG[red]You shall not reboot :P$FG[none]'     # no reboot via commands!
alias shutdown='echo $FG[red]You shall not shutdown :P$FG[none]' # no shutdown via commands!
alias clera='clear'
alias cl='clear'
alias fixmouse="printf '\e[?1000l\e[?1002l\e[?1003l\e[?1006l\e[?25h'"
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
alias ga='git add'
alias gama='git am --abort'
alias gamc='git am --continue'
alias gams='git am --skip'
alias gab='git absorb -r'
alias gau='git add -u'
alias gb='git branch'
alias gbu='git branch -u'
alias gc='git commit --verbose'
alias gca='git commit --amend'
alias gcf='git commit --fixup'
alias gcnv='git commit --amend --no-verify'
alias gco='git checkout'
alias gcs='git commit --amend --no-verify --signoff'
alias gcp='git cherry-pick --ff --empty=drop'
alias gcpa='git cherry-pick --abort'
alias gcpc='git cherry-pick --continue'
alias gcps='git cherry-pick --skip'
alias gd='git diff'
alias gdc='git diff --cached'
alias gdh='git diff HEAD'
alias gdhh='git diff HEAD~'
alias gds='git diff --staged'
alias gf='git fetch'
alias gfix='git log --pretty=fixes -1'
alias gl='git log'
alias glf='git log --follow'
alias glg='git log --grep'
alias gll='git log -p'
alias glo='git log --pretty=compact'
alias gloa='git log --pretty=verbose'
alias glp='git log -p'
alias gls='git log --stat'
alias gnp='git --no-pager'
alias gp='git pull'
alias grb='git rebase --interactive'
alias grba='git rebase --abort'
alias grbc='git rebase --continue'
alias grbs='git rebase --skip'
alias gref='git reflog --pretty=reflog'
alias grh='git reset --hard'
alias grs='git reset --soft'
alias gsh='git show'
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
