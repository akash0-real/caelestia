# User fish config for Caelestia

# kimi-code
fish_add_path -g "/home/akash/.kimi-code/bin"

# Fuzzy history (Ctrl+R) & file search (Ctrl+T)
if status is-interactive
    command -v fzf &> /dev/null && fzf --fish | source
end

