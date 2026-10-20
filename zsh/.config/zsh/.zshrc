#!/bin/zsh

# Detect OS and distribution
case "$OSTYPE" in
    darwin*)
        OS="macos"
        ;;
    linux-gnu*)
        OS="linux"
        if [ -f /etc/os-release ]; then
            . /etc/os-release
            DISTRO="$ID"
        fi
        ;;
    *)
        OS="unknown"
        ;;
esac

# p10k instant prompt (macOS only, requires powerlevel10k theme)
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
    source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

export ZSH="$HOME/.oh-my-zsh"
export GOPATH=$HOME/go
export PATH=$PATH:$GOPATH/bin
export PATH=$HOME/bin:/usr/local/bin:$PATH
# Obsidian CLI (its installer writes ~/.zprofile, which ZDOTDIR makes zsh skip)
export PATH="$PATH:/Applications/Obsidian.app/Contents/MacOS"

autoload -U compinit; compinit
if [ -f ~/projects/fzf-tab/fzf-tab.plugin.zsh ]; then
    source ~/projects/fzf-tab/fzf-tab.plugin.zsh
fi

if command -v register-python-argcomplete &> /dev/null; then
    eval "$(register-python-argcomplete pipx)"
fi

ZSH_THEME="robbyrussell"
setopt NO_BANG_HIST

plugins=(
git
zsh-syntax-highlighting
zsh-autosuggestions
zsh-completions
brew
battery
branch
copypath
docker
docker-compose
golang
postgres
thefuck
web-search
jsontools
fzf-tab
sudo
)

source $ZSH/oh-my-zsh.sh

# Show full path on the right side of the prompt
RPROMPT='%F{240}%3~%f'

export LANG=en_US.UTF-8
export EDITOR='nvim'

alias ga="git add"
alias gc="git commit -m"
alias gcb="git checkout -b"
alias gst="git status"
alias gb="git branch"
alias gps="git push"
alias gpso="git push origin"
alias gpl="git pull"
alias grm="git rm -r"
alias clr="clear"
alias dockerUp="docker-compose up -d"
alias dockerDown="docker-compose down -v"
alias dockerUBuild="docker-compose up -d --build"
alias bi="brew install"
alias ld="lazydocker"
alias lg="lazygit"
alias ljj="lazyjj"
alias l='eza -l --icons --git --header --group-directories-first'
alias lt='eza --tree --level=2 --icons'



# OS-specific configurations
case "$OS" in
    macos)
        # macOS-specific exports
        export PATH="/usr/local/opt/php@8.0/bin:$PATH"
        export PATH="/usr/local/opt/php@8.0/sbin:$PATH"
        export PATH="/opt/homebrew/bin:$PATH"
        export PATH="/usr/local/opt/python/libexec/bin:$PATH"
        export M2_HOME="/Users/banon/Downloads/apache-maven-3.6.3"
        export PATH="${M2_HOME}/bin:${PATH}"
        export CGO_CFLAGS="-I/usr/local/include/libxls"
        
        # macOS application aliases
        alias subl="'/Applications/Sublime Text.app/Contents/SharedSupport/bin/subl'"
        alias intj="'/Applications/IntelliJ IDEA.app/Contents/MacOS/idea'"
        alias dockerd="'/Applications/Docker.app'"
        alias postman="'/Applications/Postman.app'"
        alias spotify="'/Applications/Spotify.app'"
        alias whatsapp="'/Applications/WhatsApp.app'"
        
        # macOS-specific tools
        [ -d "$HOME/Surge" ] && export PATH="$PATH:$HOME/Surge/"
        [ -f ~/.p10k.zsh ] && source ~/.p10k.zsh
        ;;
    
    linux)
        # Linux-specific exports
        export PATH="$PATH:/usr/local/go/bin"
        
        # Homebrew on Linux
        [ -d "/home/linuxbrew/.linuxbrew" ] && eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
        
        # Distribution-specific configurations
        case "$DISTRO" in
            ubuntu)
                # Ubuntu-specific: Fix terminal colors for tmux + SSH
                export TERM=xterm-256color
                export COLORTERM=truecolor
                ;;
            *)
                # Other Linux distributions
                ;;
        esac
        ;;
esac

export PATH="$PATH:$HOME/.local/bin"
export PATH="$PATH:$(go env GOPATH)/bin"


# edit command buffer 
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey '^X^E' edit-command-line


if command -v zoxide &> /dev/null; then
    eval "$(zoxide init --cmd cd zsh)"
fi

if command -v direnv &> /dev/null; then
    eval "$(direnv hook zsh)"
fi

[ -f $ZDOTDIR/.zsh_secrets ] && source $ZDOTDIR/.zsh_secrets
[ -f $ZDOTDIR/.zsh_work ] && source $ZDOTDIR/.zsh_work


# K9s autologin
k9s() {
    aws sts get-caller-identity --profile "programmable-network-staging" &> /dev/null || aws sso login --profile "programmable-network-staging"
    aws sts get-caller-identity --profile "programmable-network-production" &> /dev/null || aws sso login --profile "programmable-network-production"
    aws sts get-caller-identity --profile "operations-staging" &> /dev/null || aws sso login --profile "operations-staging"
    aws sts get-caller-identity --profile "operations-production" &> /dev/null || aws sso login --profile "operations-production"
    command k9s
}

# Posting (HTTP TUI) launcher.
# `posting`                -> hive collection, local env
# `posting <env>`          -> hive collection for that env (local|staging|production|development):
#                             layers posting.env + envs/<env>.env + secrets/<env>.env and
#                             fetches a fresh token per env (client-credentials). Runs from anywhere.
# Real subcommands (import/locate/sponsors/--help) are passed straight through.
posting() {
    case "$1" in
        import|locate|sponsors|--help|-h) command posting "$@"; return ;;
        rsp)
            # RSP direct (mTLS). The client cert is read at launch and can't be
            # switched via Ctrl+P, so pick the node here.
            # usage: posting rsp [production-ldn|production-ams|staging-ldn|staging-ams]
            local node="${2:-production-ldn}"
            ( cd "$HOME/projects/prognet/hive-posting-collections" && command posting default -c . -e "envs/rsp-${node}.env" )
            return
            ;;
    esac
    # cd into the collection (subshell) so Ctrl+P -> "environment: Load env file"
    # roots its picker at envs/. Switch env in-app; token auto-fetches per env.
    ( cd "$HOME/projects/prognet/hive-posting-collections" && command posting default -c . "$@" )
}

# jj (jujutsu) completions
source <(jj util completion zsh)

if command -v starship &> /dev/null; then
    export STARSHIP_CONFIG="$HOME/.config/starship/starship.toml"
    eval "$(starship init zsh)"
fi
