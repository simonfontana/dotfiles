# Options
setopt autocd               # type a folder name to cd into it
setopt interactive_comments # allow comments on the command line
setopt no_auto_remove_slash # keep the slash after a completed folder
setopt no_flow_control      # free Ctrl+S and Ctrl+Q

# History
HISTFILE=~/.local/state/zsh/history
HISTSIZE=100000
SAVEHIST=$HISTSIZE
setopt share_history        # save each command at once and read other shells' commands
setopt extended_history     # save a timestamp with each command
setopt hist_ignore_dups     # skip a command that repeats the one before
setopt hist_ignore_space    # skip a command that starts with a space
[[ -d ${HISTFILE:h} ]] || mkdir -p ${HISTFILE:h}

# vi mode
bindkey -v
KEYTIMEOUT=1

# Block cursor in normal mode, beam cursor otherwise
cursor_beam() { printf '\e[5 q' }
zle-keymap-select() {
    if [[ $KEYMAP == vicmd ]]; then
        printf '\e[1 q'
    else
        cursor_beam
    fi
}
zle -N zle-keymap-select
zle -N zle-line-init cursor_beam
autoload -Uz add-zsh-hook
add-zsh-hook preexec cursor_beam

# vim text objects, such as ci" and da(
autoload -Uz select-bracketed select-quoted
zle -N select-bracketed
zle -N select-quoted
for keymap in viopp visual; do
    for c in {a,i}${(s..)^:-'()[]{}<>bB'}; do
        bindkey -M $keymap $c select-bracketed
    done
    for c in {a,i}{\',\",\`}; do
        bindkey -M $keymap $c select-quoted
    done
done

# vim surround, such as cs"' and ds(
autoload -Uz surround
zle -N delete-surround surround
zle -N add-surround surround
zle -N change-surround surround
bindkey -M vicmd cs change-surround
bindkey -M vicmd ds delete-surround
bindkey -M vicmd ys add-surround
bindkey -M visual S add-surround

# Words stop at / . - and other punctuation, as in bash
autoload -Uz select-word-style
select-word-style bash

# Keys
# Fedora binds no Delete, Home, End, Insert or Page keys, unlike Ubuntu.
# Unbound, the Escape that starts their sequence switches to normal mode
# and the rest runs as normal mode commands: Delete sends ^[[3~, and 3~
# swaps the case of three characters.
for keymap in viins vicmd; do
    bindkey -M $keymap '^[[3~' delete-char                     # Delete
    bindkey -M $keymap '^[[H' beginning-of-line                # Home
    bindkey -M $keymap '^[[F' end-of-line                      # End
    bindkey -M $keymap '^[[5~' beginning-of-buffer-or-history  # Page Up
    bindkey -M $keymap '^[[6~' end-of-buffer-or-history        # Page Down
done
bindkey -M viins '^[[2~' overwrite-mode                        # Insert
bindkey -M vicmd '^[[2~' vi-insert
for keymap in viins vicmd; do
    bindkey -M $keymap '^A' beginning-of-line
    bindkey -M $keymap '^E' end-of-line
    bindkey -M $keymap '^U' backward-kill-line
    bindkey -M $keymap '^K' kill-line
    bindkey -M $keymap '^[[1;5D' backward-word                     # Ctrl+Left
    bindkey -M $keymap '^[[1;5C' forward-word                      # Ctrl+Right
    bindkey -M $keymap '^[[A' history-beginning-search-backward    # Up
    bindkey -M $keymap '^[[B' history-beginning-search-forward     # Down
    bindkey -M $keymap '^[j' history-beginning-search-backward     # Alt+J
    bindkey -M $keymap '^[k' history-beginning-search-forward      # Alt+K
done
bindkey -M viins '^?' backward-delete-char # Backspace past where insert mode started
bindkey -M viins '^H' backward-kill-word   # Ctrl+Backspace
bindkey -M viins '^[[3;5~' kill-word       # Ctrl+Delete
bindkey -M viins '^Q' push-input           # set the line aside for one command

# Ctrl+X Ctrl+E edits the line in $EDITOR
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey -M viins '^X^E' edit-command-line
bindkey -M vicmd '^X^E' edit-command-line

# Colours for ls and completion; Fedora has set them by now, Ubuntu hasn't
[[ -n $LS_COLORS ]] || eval "$(dircolors -b)"

# Completion: Tab opens a menu
zmodload zsh/complist
autoload -Uz compinit
[[ -d ~/.cache/zsh ]] || mkdir -p ~/.cache/zsh
compinit -d ~/.cache/zsh/zcompdump
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'   # lowercase also matches uppercase
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}    # colours as in ls
zstyle ':completion:*' group-name ''                     # group by kind, with headings
zstyle ':completion:*:descriptions' format '%F{yellow}%d%f'
zstyle ':completion:*' special-dirs true                 # complete the / after ..
bindkey -M menuselect h vi-backward-char
bindkey -M menuselect j vi-down-line-or-history
bindkey -M menuselect k vi-up-line-or-history
bindkey -M menuselect l vi-forward-char
bindkey -M menuselect '^[[Z' reverse-menu-complete      # Shift+Tab

# fzf: Ctrl+R searches history, Ctrl+T inserts a path, Alt+C changes folder
# Paths come from fd, which skips what .gitignore ignores
FZF_CTRL_T_COMMAND='fd --hidden --follow --exclude .git'
FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'
source <(fzf --zsh)

# task is go-task, linked in ~/.local/bin. Fedora's package has no completion.
source <(task --completion zsh)

# Aliases
alias grep='grep --color=auto'
alias ls='ls --color=auto -F' # mark folders with / and programs with *
alias l=ls la='ls -a' ll='ls -lh' lla='ls -lha'
alias vi=nvim vim=nvim
alias history='history 0'     # all of it, not only the last 16
alias diff='diff --color=auto'
alias x='bsdtar -xf'          # tar.*, zip, 7z and more
wttr() { curl 'wttr.in/gothenburg?M&format=v2' }

# z jumps to a visited folder by part of its name, zi picks one with fzf
eval "$(zoxide init zsh)"

# Prompt: spaceship draws git and the other slow sections in the background
SPACESHIP_PROMPT_ORDER=(dir git venv exec_time jobs exit_code char)
SPACESHIP_PROMPT_ADD_NEWLINE=false
SPACESHIP_PROMPT_SEPARATE_LINE=false
SPACESHIP_DIR_COLOR=blue
SPACESHIP_EXIT_CODE_SHOW=true
source ~/.local/share/spaceship/spaceship.zsh

# Tell the terminal the folder and where each prompt and output start, so
# foot's Ctrl+Shift+N opens a terminal here and Ctrl+Shift+Z/X jump between
# prompts. The sequences come from foot's wiki; other terminals ignore them.
osc7-pwd() {
    (( ZSH_SUBSHELL )) && return # a cd inside ( ) doesn't move this shell
    emulate -L zsh
    setopt extendedglob
    local LC_ALL=C
    printf '\e]7;file://%s%s\e\\' $HOST ${PWD//(#m)([^@-Za-z&-;_~])/%${(l:2::0:)$(([##16]#MATCH))}}
}
osc133-prompt() { print -n '\e]133;D\e\\\e]133;A\e\\' } # output ended, prompt starts
osc133-output() { print -n '\e]133;C\e\\' }             # output starts
add-zsh-hook chpwd osc7-pwd
add-zsh-hook precmd osc133-prompt
add-zsh-hook preexec osc133-output

# Suggestions from history: → or Ctrl+E accepts, Ctrl+→ takes a word
source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh
bindkey -M viins '^L' autosuggest-accept
bindkey -M viins '^J' autosuggest-execute

# Syntax highlighting; must be last, after every widget and hook
source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
