# History config
HISTFILE=~/.histfile
HISTSIZE=1000
SAVEHIST=1000

# Adding binaries to path
export PATH="$HOME/.local/bin:$PATH"

# Key bindings to skip words
bindkey -e
bindkey '^[[3;5~' kill-word
bindkey '^[[1;5C' forward-word
bindkey '^[[1;5D' backward-word

# Exclude / from word boundries
WORDCHARS=''


# This is the double escape sudo
sudo-command-line() {
    [[ -z $BUFFER ]] && return

    if [[ $BUFFER != sudo\ * ]]; then
        BUFFER="sudo $BUFFER"
        CURSOR=$(( CURSOR + 5 ))
    fi
}

zle -N sudo-command-line
bindkey '\e\e' sudo-command-line
# Terminal colors highlighting 
alias ls='eza --icons --color=auto'
autoload -Uz compinit
compinit
# End of lines added by compinstall
eval "$(starship init zsh)"
fastfetch

# tab completition for for case insensitive
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'

# These are syntax highlighting and autosuggestion plug-ins
source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh








































































































# >>> Chromasync Zsh autosuggestions >>>
[[ -r "$HOME/.config/hypr/palette/zsh-autosuggestions.zsh" ]] && source "$HOME/.config/hypr/palette/zsh-autosuggestions.zsh"
# <<< Chromasync Zsh autosuggestions <<<
source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh

