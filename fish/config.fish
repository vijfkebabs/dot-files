if status is-interactive
    # command-line colors
    test -f ~/.config/fish/wallust-colors.fish && source ~/.config/fish/wallust-colors.fish

    # Starship custom prompt
    command -v starship &>/dev/null && starship init fish | source

    # Direnv + Zoxide
    command -v direnv &>/dev/null && direnv hook fish | source
    command -v zoxide &>/dev/null && zoxide init fish --cmd cd | source

    # Better ls
    command -v eza &>/dev/null && alias ls='eza --links --header --git --icons --group-directories-first -1'

    # Better cat 
    command -v bat &>/dev/null && alias cat='bat'

    # Better grep 
    command -v grep &>/dev/null && alias grep='rg'

    # Better find 
    command -v find &>/dev/null && alias find='fd'

    # reload fish on clear
    command -v clear &>/dev/null && alias clear='clear && exec fish'

    #ram altman
    alias ram-altman='~/ram-altman/ram-altman.sh'

    # always start copilot with allow-all permissions
    function copilot --wraps copilot --description 'Copilot CLI with all permissions'
        command copilot --allow-all $argv
    end

    # redthread
    function rt --description 'Run redthread'
        command $HOME/redthread/redthread $argv
    end

    # yazi y shell wrapper
    function y
        set tmp (mktemp -t "yazi-cwd.XXXXXX")
        command yazi $argv --cwd-file="$tmp"
        if read -z cwd <"$tmp"; and test -n "$cwd"; and test "$cwd" != "$PWD"
            builtin cd -- "$cwd"
        end
        rm -f -- "$tmp"
    end

    # recorder
    function rec
    wf-recorder -g (slurp) --audio=(pactl get-default-sink).monitor -f ~/Videos/rec-(date +%F_%H-%M-%S).mp4
    en
    # Abbrs
    abbr lg lazygit
    abbr gd 'git diff'
    abbr ga 'git add .'
    abbr gc 'git commit -am'
    abbr gl 'git log'
    abbr gs 'git status'
    abbr gst 'git stash'
    abbr gsp 'git stash pop'
    abbr gp 'git push'
    abbr gpl 'git pull'
    abbr gsw 'git switch'
    abbr gsm 'git switch main'
    abbr gb 'git branch'
    abbr gbd 'git branch -d'
    abbr gco 'git checkout'r
    abbr gsh 'git show'
    abbr wb-reload 'pkill waybar; waybar & disown'
    abbr l ls
    abbr ll 'ls -l'
    abbr la 'ls -a'
    abbr lla 'ls -la'
    abbr tempest 'tempest -s 10'
    abbr fetch 'fetch --frames 0 -l arch -s 2'
    abbr c 'copilot'
    abbr oc 'opencode'
    abbr qs-reload 'pkill -x qs; 
                    pkill -x quickshell;
                    qs -c wallpaper-picker -d;
                    qs -c music-popup -d;
                    qs -c clipboard-picker -d;
                    qs -c desktop-clock -d'

end

fish_add_path "$HOME/.local/bin"
