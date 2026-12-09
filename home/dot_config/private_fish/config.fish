# config.fish runs after every conf.d snippet. The image's ublue-brew.fish moves Homebrew
# behind the system directories in PATH, and aliases must not leak into vendor snippets.
/home/linuxbrew/.linuxbrew/bin/brew shellenv fish | source
fish_add_path --global ~/.local/bin

if status is-interactive
    alias apb="ansible-playbook"
    alias cat="bat"
    alias k="kubectl"
    alias kdr="kubectl drain --ignore-daemonsets --delete-emptydir-data"
    alias kuc="kubectl uncordon"
    alias la="ll"
    alias ll="ls -lAhvX --color=auto --group-directories-first --time-style=+'%Y-%m-%d %H:%M:%S'"
end
