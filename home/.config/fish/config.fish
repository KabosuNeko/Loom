# loom-shell writes $foreground and $color0..15 from the wallpaper
if test -f ~/.cache/loom/colors.fish
    source ~/.cache/loom/colors.fish
end

if set -q foreground
    set fish_color_normal $foreground
    set fish_color_command $color4
    set fish_color_keyword $color5
    set fish_color_quote $color3
    set fish_color_redirection $color6
    set fish_color_end $color3
    set fish_color_error $color1
    set fish_color_param $color2
    set fish_color_comment $color8
    set fish_color_match --background=$color4
    set fish_color_selection --background=$color8
    set fish_color_search_match --background=$color8
    set fish_color_history_current --bold
    set fish_color_operator $color6
    set fish_color_escape $color5
    set fish_color_cwd $color4
    set fish_color_cwd_root $color1
    set fish_color_valid_path --underline
    set fish_color_autosuggestion $color8
    set fish_color_user $color2
    set fish_color_host $color4
    set fish_color_cancel $color1 --reverse
    set fish_color_option $color3

    set fish_pager_color_background $background
    set fish_pager_color_completion $foreground
    set fish_pager_color_description $color8
    set fish_pager_color_prefix $color4
    set fish_pager_color_progress $color8

    set fish_pager_color_secondary_background $background
    set fish_pager_color_secondary_completion $foreground
    set fish_pager_color_secondary_description $color8
    set fish_pager_color_secondary_prefix $color4

    set fish_pager_color_selected_background --background=$color8
    set fish_pager_color_selected_completion $foreground
    set fish_pager_color_selected_description $color8
    set fish_pager_color_selected_prefix $color4
end

function fish_greeting
    echo
    set -l current_time (date +"%-I:%M%P")
    set -l uptime_text (uptime -p | string replace -r '^up ' '')
    set -l kernel (uname -r)

    set_color -b black
    printf " "

    set_color brblack
    printf "it's  "
    set_color blue
    printf "%s  " $current_time
    set_color green
    printf "%s  " "$uptime_text"
    set_color magenta
    printf "%s " $kernel

    set_color normal
    echo
end

function fish_prompt
    echo

    set -l shell_path /bin/fish
    set -l user_name "$USER"
    set -l cwd (prompt_pwd)

    set_color -b black brwhite
    printf " %s " $shell_path

    set_color -b brblack brwhite
    printf " %s " $user_name

    set_color -b blue black
    printf " %s " $cwd

    set_color normal
    set_color blue
    printf " ❯ "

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

alias sudachi='bash -c "$(curl -sL https://raw.githubusercontent.com/KabosuNeko/sudachi/main/sudachi.sh)"'

if type -q eza
    alias ls='eza -al --color=always --group-directories-first --icons'
    alias la='eza -a --color=always --group-directories-first --icons'
    alias ll='eza -l --color=always --group-directories-first --icons'
    alias lt='eza -aT --color=always --group-directories-first --icons'
end

if not pgrep -u (whoami) ssh-agent >/dev/null
    eval (ssh-agent -c) >/dev/null
end

ssh-add -l >/dev/null 2>&1
or ssh-add ~/.ssh/id_ed25519 >/dev/null 2>&1
