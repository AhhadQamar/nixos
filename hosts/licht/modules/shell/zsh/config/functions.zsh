# ─── NIX ─────────────────────────────────────────────────────────
# Try a package in a throwaway shell (nothing persists)
i() { nix shell "nixpkgs#$1"; }

# Fuzzy-pick any tracked file in the flake and edit it.
#   rmconf          pick from everything
#   rmconf kitty    pre-filled search; opens directly if only one match
rmconf() {
  local file
  file=$(git -C "$NH_FLAKE" ls-files |
    grep -Ev '\.(png|jpe?g|webp|gif|svg|ttf|otf)$' |
    fzf --query="$*" --select-1 --exit-0 \
        --preview 'bat --color=always --style=numbers "$NH_FLAKE"/{}') || return
  ( cd "$NH_FLAKE" && ${EDITOR:-nvim} "$file" )
}

# ─── FILES & NAVIGATION ──────────────────────────────────────────
# Yazi wrapper: cd into the last folder on exit
function y() {
    local tmp cwd
    tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
    command yazi "$@" --cwd-file="$tmp"
    IFS= read -r -d '' cwd < "$tmp"
    [ "$cwd" != "$PWD" ] && [ -d "$cwd" ] && builtin cd -- "$cwd"
    \rm -f -- "$tmp" >/dev/null 2>&1
}

mkcd() {
    mkdir -p "$1" && cd "$1"
}

fcd() {
    local dir
    dir=$(find "${1:-.}" -type d 2>/dev/null | fzf +m) && cd "$dir"
}

extract() {
    if [ -f "$1" ]; then
        case "$1" in
            *.tar.bz2)   tar xjf "$1"    ;;
            *.tar.gz)    tar xzf "$1"    ;;
            *.tar.xz)    tar xJf "$1"    ;;
            *.tar.zst)   tar --zstd -xf "$1" ;;
            *.bz2)       bunzip2 "$1"    ;;
            *.gz)        gunzip "$1"     ;;
            *.tar)       tar xf "$1"     ;;
            *.tbz2)      tar xjf "$1"    ;;
            *.tgz)       tar xzf "$1"    ;;
            *.zip)       unzip "$1"      ;;
            *.Z)         uncompress "$1" ;;
            *.7z)        7zz x "$1"      ;;
            *.zst)       unzstd "$1"     ;;
            *)           echo "'$1' cannot be extracted via extract()" ;;
        esac
    else
        echo "'$1' is not a valid file"
    fi
}

backup() {
    cp "$1" "${1}.bak.$(date +%Y%m%d_%H%M%S)"
}

# ─── GIT ─────────────────────────────────────────────────────────
# Pick a branch (newest first, with its recent commits on the right) and switch
gb() {
    local b
    b=$(git branch --sort=-committerdate --format='%(refname:short)' |
        fzf --preview 'git log --oneline --color=always -20 {}') || return
    git switch "$b"
}

# Pick a commit and fold the staged changes into it (then `gri --autosquash`)
gfix() {
    local c
    c=$(git log --oneline -30 | fzf --preview 'git show --color=always --stat {1}') || return
    git commit --fixup "${c%% *}"
}

gitignore() {
    curl -sL "https://www.toptal.com/developers/gitignore/api/$*"
}

# ─── SYSTEM ──────────────────────────────────────────────────────
sysinfo() {
    echo "── System ──────────────────────────────"
    uname -a
    echo "── CPU ─────────────────────────────────"
    grep 'model name' /proc/cpuinfo | head -1 | cut -d: -f2 | xargs
    echo "── Memory ──────────────────────────────"
    free -h
    echo "── Disk ────────────────────────────────"
    df -h /
    echo "── Uptime ──────────────────────────────"
    uptime -p
}

# ─── TMUX SESSIONIZER ────────────────────────────────────────────
# Directories that ARE projects, and folders that CONTAIN projects
SESSIONIZER_PROJECTS=("$HOME/nixos")
SESSIONIZER_PARENTS=("$HOME/Projects/work" "$HOME/Projects/personal")

# ts           pick a project, make (or reuse) its tmux session, go there
# ts <path>    same, for a specific folder (ts . = current folder)
ts() {
  local dir name d
  local -a parents=()

  if [[ -n $1 ]]; then
    dir=${1:A}                                   # absolute path of the argument
  else
    for d in $SESSIONIZER_PARENTS; do [[ -d $d ]] && parents+=("$d"); done
    dir=$({
        print -rl -- $SESSIONIZER_PROJECTS
        (( $#parents )) && find "${parents[@]}" -mindepth 1 -maxdepth 1 -type d
      } 2>/dev/null |
      fzf --prompt='project > ' \
          --preview 'eza --tree --level=1 --icons --color=always {}') || return
  fi

  [[ -d $dir ]] || { print -u2 "ts: not a directory: $dir"; return 1 }

  name=${${dir:t}//[.:]/_}                       # folder name, tmux-safe

  # "=name" means exact match (without it tmux matches by prefix)
  tmux has-session -t "=$name" 2>/dev/null || tmux new-session -ds "$name" -c "$dir"

  if [[ -n $TMUX ]]; then
    tmux switch-client -t "=$name"
  else
    tmux attach -t "=$name"
  fi
}

# ─── MEDIA ───────────────────────────────────────────────────────
say() {
    edge-tts --voice en-US-AriaNeural --file "$1" --write-media /dev/stdout | mpv -
}

# Download audio for the Quickshell player: m4a with tags and a square cover,
# filed as ~/Music/Artist/Album/Title. Settings: ~/.config/yt-dlp/music.conf.
# With the player running, the job goes into its download queue (progress shows
# in the panel and the library refreshes by itself). Without it, yt-dlp runs
# right here, as before.
_ytm() {
  yt-dlp --ignore-config --config-locations ~/.config/yt-dlp/music.conf "$@" || return
  qs ipc call music rescan >/dev/null 2>&1 || true
}
_ytq() {  # _ytq <track|album> <url or ytsearch1:words>
  qs ipc call music download "$2" "$1" >/dev/null 2>&1 && { echo "queued in the music player"; return 0; }
  if [ "$1" = album ]; then
    _ytm --yes-playlist --parse-metadata "playlist_index:%(track_number)s" "$2"
  else
    _ytm --no-playlist "$2"
  fi
}
ytm()  { _ytq track "$1"; }                  # one track (URL)
ytal() { _ytq album "$1"; }                  # album / playlist, numbered in order
ytms() { _ytq track "ytsearch1:$*"; }        # search, take the top result
