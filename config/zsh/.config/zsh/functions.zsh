# Remove zsh completion caches; the next shell rebuilds them
clear_completion_cache() {
    rm -rf -- "$XDG_CACHE_HOME"/zsh/completion "$XDG_CACHE_HOME"/zsh/zcompdump*(N) "$XDG_CACHE_HOME"/zcompdump*(N)
}

# Archive with sevenzip
archive() {
    if [ -z "$1" ]; then
        echo "Usage: archive <target_file_or_folder>"
        return 1
    fi

    local target="$1"
    local output_name="${2:-${target%/}.zip}"

    if [ ! -e "$target" ]; then
        echo "Error: '$target' does not exist."
        return 1
    fi

    7zz a -tzip -mx=9 "$output_name" "$target"
}

# Extract an archive with sevenzip
extract() {
    if [ -z "$1" ]; then
        echo "Usage: extract <archive>"
        return 1
    else
        7zz x "$1"
    fi
}

# Print csv nicely
csv() {
    if [ -z "$1" ]; then
        echo "Usage: csv <file.csv>"
        return 1
    else
        column -s, -t < "$1" | less -F -S -X -K
    fi
}

# Get IP info
ipinfo() {
    echo "Public IP"
    curl -fsSL https://ifconfig.me

    echo
    echo "Private IPv4"
    ifconfig | awk '
    /^[a-z]/ { iface=$1; sub(":", "", iface) }
    /inet / && $2 != "127.0.0.1" {
      printf "  %-10s %s\n", iface, $2
    }
  '
}

# Print json in readable format
print_json() { jq . "$1"; }

# Check process port
port() { lsof -i :"$1"; }

# -----------------------------------------------------------------------------
# fzf: pick processes / listening ports and kill them
#   fkill [-SIGNAL]   e.g. fkill, fkill -9      (default: TERM)
#   fport [-SIGNAL]   only TCP ports in LISTEN state owned by you
# TAB multi-select, ENTER kill, ctrl-r reload; fport: ctrl-o opens localhost:PORT
# -----------------------------------------------------------------------------
_fkill_list() { ps -axo pid,user,%cpu,%mem,etime,command; }

_fport_list() {
    print 'PORT    PID      PROCESS                ADDRESS'
    # +c 0: full process names; dedupe IPv4/IPv6 rows for the same port and pid
    lsof +c 0 -nP -iTCP -sTCP:LISTEN 2>/dev/null | awk 'NR > 1 {
        port = $9; sub(/.*:/, "", port)
        if (!seen[port " " $2]++) printf "%-7s %-8s %-22s %s\n", port, $2, $1, $9
    }' | sort -n
}

# Send a signal to the PIDs in column $2 of the fzf selection
_fzf_kill_selected() {
    local sig=$1 col=$2 selection=$3
    local -a pids=(${(u)${(f)"$(print -r -- "$selection" | awk -v c="$col" '{ print $c }')"}})
    (( $#pids )) || return 0
    kill "$sig" "${pids[@]}" && print "Sent ${sig#-} to PID ${(j:, :)pids}"
}

fkill() {
    local sig=${1:--TERM} selection
    selection=$(_fkill_list | fzf --multi --header-lines=1 --no-sort \
        --header "TAB select · ENTER send ${sig#-} · ctrl-r reload" \
        --preview 'ps -o pid,ppid,user,%cpu,%mem,etime,command -p {1}' \
        --preview-window 'down,4,wrap' \
        --bind 'ctrl-r:reload(ps -axo pid,user,%cpu,%mem,etime,command)') || return 0
    _fzf_kill_selected "$sig" 1 "$selection"
}

fport() {
    local sig=${1:--TERM} selection
    selection=$(_fport_list | fzf --multi --header-lines=1 \
        --header "TAB select · ENTER send ${sig#-} · ctrl-o open in browser · ctrl-r reload" \
        --preview 'ps -o pid,ppid,user,%cpu,%mem,etime,command -p {2}' \
        --preview-window 'down,4,wrap' \
        --bind 'ctrl-o:execute-silent(open http://localhost:{1})' \
        --bind "ctrl-r:reload(zsh -c 'source ${(q)XDG_CONFIG_HOME}/zsh/functions.zsh; _fport_list')") || return 0
    _fzf_kill_selected "$sig" 2 "$selection"
}

# md & cd into it
mkd() { mkdir -p "$1" && cd "$1"; }

# md & touch file then cd to it
mkfile() {
    local dir=$(dirname "$1")
    mkdir -p -- "$dir" && touch -- "$1" && cd -- "$dir"
}
