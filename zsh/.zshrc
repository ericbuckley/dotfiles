ZDOTDIR=${ZDOTDIR:-$HOME}

# keep duplicate entries out of path
typeset -U path
# set default locale
export LANG=en_US.UTF-8
# path for local installs
export PATH="$HOME/.local/bin:$PATH"

# Set up Homebrew if installed, including a copy in the home directory.
for brew_path in /opt/homebrew/bin/brew /usr/local/bin/brew "$HOME/.local/homebrew/bin/brew"; do
    if [[ -x "$brew_path" ]]; then
        eval "$("$brew_path" shellenv zsh)"
        break
    fi
done
unset brew_path
# eza settings
_EZA_PARAMS=('--git' '--group' '--icons' '--group-directories-first' '--time-style=long-iso' '--color-scale=all')
# pure prompt settings
zstyle :prompt:pure:git:branch color green
zstyle :prompt:pure:git:dirty color magenta
# omz settings
DISABLE_AUTO_UPDATE="true"
# docker settings
zstyle ':omz:plugins:docker' legacy-completion yes

# initialize antidote
source "${ZDOTDIR}/.antidote/antidote.zsh"
source <(antidote init)
# Load eza and tmux plugins only when their commands are on PATH.
antidote bundle <<EOF
sindresorhus/pure

atuinsh/atuin
MichaelAquilina/zsh-you-should-use
$(if (( $+commands[eza] )); then print -r -- 'z-shell/zsh-eza'; fi)
fdellwing/zsh-bat
bigH/git-fuzzy path:bin kind:path

getantidote/use-omz
ohmyzsh/ohmyzsh path:plugins/git
ohmyzsh/ohmyzsh path:plugins/docker
$(if (( $+commands[tmux] )); then print -r -- 'ohmyzsh/ohmyzsh path:plugins/tmux'; fi)
ohmyzsh/ohmyzsh path:plugins/kubectl

zsh-users/zsh-syntax-highlighting
zsh-users/zsh-autosuggestions
EOF

# faster zsh completion startup
autoload -Uz compinit
compinit -u ${${ZDOTDIR}/.zcompdump(#qNmh+24):+-C}

# configure paths for mac homebrew setup
if type brew &>/dev/null; then
    # disable auto updates
    export HOMEBREW_NO_AUTO_UPDATE=1
    # configure golang paths
    export GOROOT="${HOMEBREW_PREFIX}/opt/go/libexec"
    export GOPATH="$HOME/.golang"
    export PATH="$GOPATH/bin:$GOROOT/bin:$PATH"
    # configure coreutils path
    export PATH="${HOMEBREW_PREFIX}/opt/coreutils/libexec/gnubin:$PATH"
    # configure grep path
    export PATH="${HOMEBREW_PREFIX}/opt/grep/libexec/gnubin:$PATH"
fi

# add Docker Desktop commands to PATH
if [[ -d "$HOME/.docker/bin" ]]; then
    export PATH="$PATH:/Users/buckley/.docker/bin"
fi

# configure mise
if type mise &>/dev/null; then
    eval "$(mise activate zsh)"
fi


# tty reset
stty sane
ttyctl -f
# Point GnuPG at this terminal when it is installed.
if [[ -t 0 ]] && (( $+commands[gpg-connect-agent] )); then
    export GPG_TTY=$(tty)
    gpg-connect-agent updatestartuptty /bye >/dev/null
fi
# default editor
export EDITOR='nvim'
# pi configuration
export PI_CODING_AGENT_DIR="$HOME/.config/pi/agent"
# Use bat when installed, otherwise use the system pager.
if (( $+commands[bat] )); then
    export PAGER='bat'
    export BAT_STYLE='changes,grid,header-filename,snip'
    export BAT_PAGING='never'
else
    export PAGER='less'
fi
# Force Emacs keybindings (overrides EDITOR=nvim default)
bindkey -e

# For a full list of active aliases, run `alias`.
[[ -f "$HOME/.aliases" ]] && source "$HOME/.aliases"
# Load host-specific Zsh settings kept outside the dotfiles repo.
[[ -f "${HOME}/.config/local/zshrc" ]] && source "${HOME}/.config/local/zshrc"
