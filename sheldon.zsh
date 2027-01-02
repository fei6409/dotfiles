# Zsh base options and Sheldon plugin loader (replacing Prezto)

#
# History
#

HISTFILE="${HISTFILE:-${ZDOTDIR:-$HOME}/.zsh_history}"
HISTSIZE=10000
SAVEHIST=10000
setopt BANG_HIST EXTENDED_HISTORY SHARE_HISTORY
setopt HIST_EXPIRE_DUPS_FIRST HIST_IGNORE_ALL_DUPS
setopt HIST_FIND_NO_DUPS HIST_IGNORE_SPACE HIST_SAVE_NO_DUPS HIST_VERIFY

#
# General Behavior
#

setopt AUTO_CD COMBINING_CHARS COMPLETE_IN_WORD ALWAYS_TO_END MULTIOS EXTENDED_GLOB INTERACTIVE_COMMENTS
unsetopt CLOBBER FLOW_CONTROL HUP CHECK_JOBS
[[ -t 0 ]] && stty -ixon 2>/dev/null

# Skip interactive ZLE bindings, completions, and ANSI plugins on dumb terminals
[[ "$TERM" == dumb ]] && return 0

#
# Editor (Emacs keybindings + `....` -> `../..` dot expansion)
#

# Remove '/' so Ctrl-W deletes one path segment at a time
WORDCHARS="${WORDCHARS/\//}"

bindkey -e
_expand_dots() {
    if [[ $LBUFFER == *.. ]]; then
        LBUFFER+='/..'
    else
        LBUFFER+='.'
    fi
}
# Widget name must not start with '_' so zsh-autosuggestions wraps it.
zle -N expand-dots _expand_dots
bindkey '.' expand-dots
bindkey -M isearch '.' self-insert

# Delete, Home/End (CSI, SS3, tmux), Shift-Tab, Ctrl/Option + Left/Right
() {
    local k
    for k in "${terminfo[kdch1]}" '^[[3~'; do [[ -n "$k" ]] && bindkey "$k" delete-char; done
    for k in "${terminfo[khome]}" '^[[H' '^[OH' '^[[1~'; do [[ -n "$k" ]] && bindkey "$k" beginning-of-line; done
    for k in "${terminfo[kend]}" '^[[F' '^[OF' '^[[4~'; do [[ -n "$k" ]] && bindkey "$k" end-of-line; done
    for k in "${terminfo[kcbt]}" '^[[Z'; do [[ -n "$k" ]] && bindkey "$k" reverse-menu-complete; done
    for k in '^[[1;5C' '^[[1;3C'; do bindkey "$k" forward-word; done
    for k in '^[[1;5D' '^[[1;3D'; do bindkey "$k" backward-word; done
}

#
# Completion Styles
#

# Keep fallback colors local so eza/ls keep their own themes when LS_COLORS is unset.
() {
    local ls_colors="${LS_COLORS:-di=34:ln=35:so=32:pi=33:ex=31:bd=36;01:cd=33;01:su=31;40;07:sg=36;40;07:tw=32;40;07:ow=33;40;07}"
    zstyle ':completion:*' list-colors ${(s.:.)ls_colors}
}
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format '[%d]'
zstyle ':completion:*' squeeze-slashes true
zstyle ':completion::complete:*' use-cache on
zstyle ':completion::complete:*' cache-path "${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompcache"

#
# Plugin Pre-Load Configuration
#

ZSH_AUTOSUGGEST_STRATEGY=(history completion)
ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=20

ZSH_HIGHLIGHT_HIGHLIGHTERS=(main brackets)
typeset -gA ZSH_HIGHLIGHT_STYLES
ZSH_HIGHLIGHT_STYLES=(
    arg0 'fg=green,bold'
    unknown-token 'fg=red,bold'
    precommand 'fg=green,bold,underline'
    autodirectory 'fg=green,bold,underline'
    globbing 'fg=yellow,bold'
)

#
# Sheldon Plugin Loader
#

# Resolve real sheldon binary (bypassing mise shim), update cache if stale, then source at top-level.
_sheldon_cache="${XDG_CACHE_HOME:-$HOME/.cache}/sheldon_init.zsh"
() {
    setopt localoptions extendedglob bareglobqual
    local cfg="${XDG_CONFIG_HOME:-$HOME/.config}/sheldon/plugins.toml"
    local lock="${XDG_DATA_HOME:-$HOME/.local/share}/sheldon/plugins.lock"
    local bin="${commands[sheldon]}"
    if [[ -z "$bin" || "$bin" == */mise/shims/* ]]; then
        local base="${XDG_DATA_HOME:-$HOME/.local/share}/mise/installs/sheldon"
        local -a found=("$base"/latest/sheldon(N-.x) "$base"/*/{,bin/}sheldon(N-.xom))
        (( $#found )) && bin="$found[1]"
    fi
    if [[ ! -x "$bin" || ! -s "$cfg" ]]; then
        _sheldon_cache=""
        return
    fi
    if [[ ! -s "$_sheldon_cache" || ! -s "$lock" || "$bin" -nt "$_sheldon_cache" || "$cfg" -nt "$_sheldon_cache" || "$lock" -nt "$_sheldon_cache" ]]; then
        command mkdir -p "${_sheldon_cache:h}"
        local tmp="${_sheldon_cache}.tmp.$$"
        "$bin" --non-interactive source >| "$tmp" 2>/dev/null && [[ -s "$tmp" ]] \
            && command mv -f "$tmp" "$_sheldon_cache" \
            || command rm -f "$tmp"
    fi
}
# shellcheck disable=SC1090
[[ -s "$_sheldon_cache" ]] && source "$_sheldon_cache"
unset _sheldon_cache

#
# Completion Init (after Sheldon adds zsh-completions/src to fpath)
#

() {
    setopt localoptions extendedglob bareglobqual
    autoload -Uz compinit
    local zcompdump="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump"
    command mkdir -p "${zcompdump:h}"
    # Rebuild zcompdump at most once per day; touch keeps mtime fresh even if compinit skips rewriting.
    local -a stale=("${zcompdump}"(Nmh+24))
    if [[ -s "$zcompdump" && ${#stale} -eq 0 ]]; then
        compinit -C -d "$zcompdump"
    else
        compinit -i -d "$zcompdump" && [[ -f "$zcompdump" ]] && command touch "$zcompdump"
    fi
}

#
# History Substring Search Keybindings
#

if (( $+widgets[history-substring-search-up] )); then
    () {
        local k
        for k in "${terminfo[kcuu1]}" '^[[A' '^[OA' '^P'; do [[ -n "$k" ]] && bindkey "$k" history-substring-search-up; done
        for k in "${terminfo[kcud1]}" '^[[B' '^[OB' '^N'; do [[ -n "$k" ]] && bindkey "$k" history-substring-search-down; done
    }
fi
