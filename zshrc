# Zsh profiling, to measure:
# ZPROF=1 zsh -i -c exit
[[ -n $ZPROF ]] && zmodload zsh/zprof

#
# Executes commands at the start of an interactive session.
#

# Ensure path arrays do not contain duplicates.
typeset -U path cdpath fpath

# Filter out non-existent directories from fpath before loading plugins/compinit.
# (N-/): N enables nullglob, - follows symlinks, / restricts to directories.
# ${^fpath}(N-/) distributes the glob qualifier over every element.
# shellcheck disable=SC1036
fpath=(
  "$HOME/.local/share/zsh-completions"(N-/)
  /opt/homebrew/share/zsh/site-functions(N-/)
  ${^fpath}(N-/)
)

# Source Sheldon and Zsh base options (runs compinit before mise/zoxide/fzf).
if [[ -s "${ZDOTDIR:-$HOME}/.sheldon.zsh" ]]; then
    # shellcheck disable=SC1091
    source "${ZDOTDIR:-$HOME}/.sheldon.zsh"
fi

#
# Customize to your needs...
#

# Either `command -v` or `type` would work.
if_has() { command -v "$1" &>/dev/null; }

# shellcheck disable=SC1090
chk_src() { [[ -f "$1" ]] && source "$1"; }

# Cache static tool shell-init scripts under XDG_CACHE_HOME; auto-regenerate when the binary is newer (-nt).
_cached_init() {
    if_has "$1" || return 0
    local cache="${XDG_CACHE_HOME:-$HOME/.cache}/${1}_init.zsh"
    if [[ ! -s "$cache" || "${commands[$1]}" -nt "$cache" ]]; then
        local tmp="${cache}.tmp.$$"
        command mkdir -p "${cache:h}"
        "$@" >| "$tmp" 2>/dev/null \
            && [[ -s "$tmp" ]] \
            && command mv -f "$tmp" "$cache" \
            || command rm -f "$tmp"
    fi
    [[ -s "$cache" ]] || return 0
    # shellcheck disable=SC1090
    source "$cache"
}

#
# Exports
#

# Customize debug mode prompt for `set -x`
export PS4='$0:$LINENO++> '

# Let gpg-agent show the pinentry passphrase prompt in this terminal (SSH)
export GPG_TTY=$TTY

# FZF options
export FZF_DEFAULT_COMMAND="fd --type f --follow --hidden --exclude .git"
export FZF_DEFAULT_OPTS="
  --color=fg:#cdcdcd,fg+:#e0e0e0,bg:#202030,bg+:#404040
  --color=hl:#6bb6ff,hl+:#fc8f00,info:#eaeaae,marker:#74e560
  --color=prompt:#cba6f7,spinner:#af5fff,pointer:#af5fff
  --color=header:#87afaf,border:#505050,query:#e0e0e0
"
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_CTRL_T_OPTS="
--preview 'bat --color=always --style=auto --theme=OneHalfDark --line-range=:100 {}'
"
export FZF_ALT_C_COMMAND="fd --type d"

#
# Sources
#

# Do not cache `mise activate zsh`: it embeds snapshot PATH/MANPATH from the current shell.
if_has mise && eval "$(mise activate zsh)"
_cached_init zoxide init zsh
_cached_init fzf --zsh

chk_src "$HOME/.utils.zsh"
chk_src "$HOME/.alias.zsh"

#
# Others
#

# To boost ssh/scp completion speed, only consider hosts in the SSH config
if [[ -f $HOME/.ssh/config ]]; then
    # Parse ~/.ssh/config using pure zsh to avoid external forks (awk/sort).
    # Wrapped in an anonymous function to scope variables and options.
    # shellcheck disable=SC1009,SC1072,SC1073
    () {
        setopt localoptions EXTENDED_GLOB
        local l w
        local -a lines host_lines words hosts
        # Read file into array split by newlines (f)
        lines=(${(f)"$(<$HOME/.ssh/config)"})
        # Filter lines starting with case-insensitive 'Host ' (#i)
        host_lines=(${(M)lines:#(#i)[[:space:]]#host[[:space:]]##*})
        hosts=()
        for l in "${host_lines[@]}"; do
            words=(${=l}) # Split line by whitespace
            for w in "${words[@]:1}"; do
                # Exclude wildcard patterns (* and ?)
                [[ "$w" != *[*?]* ]] && hosts+=("$w")
            done
        done
        # (oiu): order alphabetically, ignore case, deduplicate
        zstyle ':completion:*:(ssh|scp|sftp|rsync):*' hosts ${(oiu)hosts}
    }
fi

# To boost command completion speed, only consider the following users
zstyle ':completion:*' users fei6409 root

# No more type freeze after ctrl-s:
# https://superuser.com/questions/1390977/pressing-ctrl-s-by-mistake-while-using-vim
# stty -ixon

# Set file mode permission mask
umask 022

# Starship for shell prompt - https://starship.rs
# if_has starship && eval "$(starship init zsh)"

# Terminal mouse reporting mode recovery for SSH, herdr, and tmux
_mouse_reset_cmds=(ssh herdr tmux)
_flag_mouse_reset_cmd() {
    local pat="^[[:space:]]*(${(j:|:)_mouse_reset_cmds})([[:space:]]|$)"
    [[ "$2" =~ "$pat" ]] && _need_mouse_reset=1
}

# Reset VT100/SGR mouse reporting (1000/1002/1003/1006) & restore cursor (25) to
# fix stuck 31;33M escape sequences after abnormal SSH/TUI exits
_reset_stuck_mouse_mode() {
    if (( _need_mouse_reset )); then
        printf '\e[?1000l\e[?1002l\e[?1003l\e[?1006l\e[?25h' 2>/dev/null
        _need_mouse_reset=0
    fi
}

autoload -Uz add-zsh-hook
add-zsh-hook preexec _flag_mouse_reset_cmd
add-zsh-hook precmd _reset_stuck_mouse_mode

# Customized Pure.zsh (loaded via Sheldon; fall back to local submodule if absent)
[[ -z "${fpath[(r)*/pure]}" && -d "$HOME/dotfiles/modules/pure" ]] && fpath+=("$HOME/dotfiles/modules/pure")
autoload -U promptinit; promptinit
prompt pure

# Local and work overrides
chk_src "$HOME/.work.zsh"
chk_src "$HOME/.env.local"

# Zsh profiling
if [[ -n $ZPROF ]]; then
    zprof
fi
