# all of this is for a terminal; loom-shell runs fish -c to set the colours
status is-interactive; or return

# colours: pywal16's colors.fish, set as universal variables by loom-shell on each change, so every open fish
# takes them at once

set -g fish_greeting

function fish_prompt
    set -l last $status
    echo
    if set -q SSH_CONNECTION
        set_color brblack
        printf '%s ' $hostname
    end
    set_color blue
    printf '%s' (prompt_pwd -D 2)
    set_color brblack
    fish_git_prompt ' %s'
    if test $last -eq 0
        set_color blue
    else
        set_color e5484d # Theme.danger: the palette's red can be any colour
    end
    printf ' ❯ '
    set_color normal
end

fish_add_path -gP ~/.local/bin

if type -q bat
    set -gx MANROFFOPT -c
    set -gx MANPAGER "sh -c 'col -bx | bat -l man -p'"
end

# conf.d/done.fish notifies when a command this long (ms) ends
set -g __done_min_cmd_duration 10000
set -g __done_notification_urgency_level low

# Functions needed for !! and !$ https://github.com/oh-my-fish/plugin-bang-bang
function __history_previous_command
    switch (commandline -t)
        case "!"
            commandline -t $history[1]
            commandline -f repaint
        case "*"
            commandline -i !
    end
end

function __history_previous_command_arguments
    switch (commandline -t)
        case "!"
            commandline -t ""
            commandline -f history-token-search-backward
        case "*"
            commandline -i '$'
    end
end
bind ! __history_previous_command
bind '$' __history_previous_command_arguments

# short commands: they expand as you type a space or Enter, so the real one shows before it runs
abbr -a i yay -S
abbr -a r yay -Rns
abbr -a s yay -Ss
abbr -a u yay -Syu
abbr -a cl yay -Yc
abbr -a gcl git clone
abbr -a v nvim
abbr -a ... cd ../..

if type -q eza
    alias ls='eza -al --color=always --group-directories-first --icons'
    alias la='eza -a --color=always --group-directories-first --icons'
    alias ll='eza -l --color=always --group-directories-first --icons'
    alias lt='eza -aT --color=always --group-directories-first --icons'
end

# 2: no agent answers; openssh's user socket has a fixed address, so every login finds the same one
ssh-add -l >/dev/null 2>&1
if test $status -eq 2
    set -gx SSH_AUTH_SOCK $XDG_RUNTIME_DIR/ssh-agent.socket
    systemctl --user start ssh-agent.socket
end

ssh-add -l >/dev/null 2>&1
or ssh-add ~/.ssh/id_ed25519 >/dev/null 2>&1
