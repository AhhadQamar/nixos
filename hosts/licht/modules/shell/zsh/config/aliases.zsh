# ─── NAVIGATION ──────────────────────────────────────────────────
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias -- -='cd -'

# ─── LISTING (eza) ───────────────────────────────────────────────
alias ls='eza --color=always --group-directories-first --icons=always'
alias ll='eza -la --color=always --group-directories-first --icons --git'
alias la='eza -a --color=always --group-directories-first --icons=always'
alias lt='eza --tree --level=2 --color=always --icons=always'
alias llt='eza --tree --level=3 --color=always --icons -la'

# ─── CORE COMMAND WRAPPERS ───────────────────────────────────────
alias cat='bat --style=numbers,changes'
alias grep='grep --color=auto'
alias df='df -h'
alias free='free -h'
alias top='btop'
alias vim='nvim'
alias mkdir='mkdir -pv'
alias cp='cp -iv'
alias mv='mv -iv'
alias rm='rm -Iv'
alias ln='ln -iv'
alias ping='ping -c 5'

# ─── NIX ─────────────────────────────────────────────────────────
alias u='"$NH_FLAKE"/rebuild'
alias ub='nh os boot'
alias ut='nh os test'
alias uu='nix flake update --flake "$NH_FLAKE" && u'
alias nhc='nh clean all --keep 3'
alias nhs='nh search'

# ─── GIT ─────────────────────────────────────────────────────────
alias g='git'
alias ga='git add'
alias gaa='git add --all'
alias gc='git commit -m'
alias gca='git commit --amend'
alias gco='git checkout'
alias gcob='git checkout -b'
alias gd='git diff'
alias gds='git diff --staged'
alias gl='git log --oneline --graph --decorate --all'
alias gp='git push'
alias gpf='git push --force-with-lease'
alias gpl='git pull'
alias gs='git status -sb'
alias gst='git stash'
alias grb='git rebase'
alias gri='git rebase -i'
alias gsw='git switch'
alias lg='lazygit'
alias ghd='gh dash'

# ─── EDITING & RELOADING ─────────────────────────────────────────
alias zshrc='$EDITOR $NH_FLAKE/hosts/licht/modules/shell/zsh/config/zshrc'
alias zshrcs='source ~/.zshrc'

# ─── SYSTEM & NETWORK ────────────────────────────────────────────
alias hyprlog='hyprctl rollinglog | tail -50'
alias myip='curl -s ifconfig.me && echo'
alias path='echo -e ${PATH//:/\\\\n}'

# ─── SHORTCUTS FOR LONG NAMES ────────────────────────────────────
alias q='exit'
alias c='clear'
alias hist='history | fzf'
alias ytd='yt-dlp'
alias tre='trash-empty'
alias trl='trash-list'
alias nmc='nmcli'
alias ae='aerc'
alias pn='pnpm'

# miscellaneous
alias cheat ='tldr'
