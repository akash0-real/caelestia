# User fish config for Caelestia

# kimi-code
fish_add_path -g "/home/akash/.kimi-code/bin"

# Fuzzy history (Ctrl+R) & file search (Ctrl+T)
if status is-interactive
    command -v fzf &> /dev/null && fzf --fish | source
end

# Yazi wrapper: cd into the directory you exit from
function y
    set tmp (mktemp -t "yazi-cwd.XXXXXX")
    command yazi $argv --cwd-file="$tmp"
    if read -z cwd < "$tmp"; and [ "$cwd" != "$PWD" ]; and test -d "$cwd"
        builtin cd -- "$cwd"
    end
    rm -f -- "$tmp"
end

