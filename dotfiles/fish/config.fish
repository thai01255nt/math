# Theme: one switch for fish, oh-my-posh and tmux, matching the terminal's scheme:
# echo gruvbox > ~/.config/dotfiles-theme   (Gruvbox Material Light)
# echo light > ~/.config/dotfiles-theme     (Solarized Light); default dark (Solarized Dark)
set -gx DOTFILES_THEME dark
if test -f ~/.config/dotfiles-theme
    read -l theme <~/.config/dotfiles-theme
    contains -- "$theme" light gruvbox; and set -gx DOTFILES_THEME $theme
end
# Globals shadow the universal colours in fish_variables (kept for dark).
set -l omp_config ~/.config/oh-my-posh/custom.omp.json
switch $DOTFILES_THEME
    case light
        fish_config theme choose "Solarized Light"
    case gruvbox
        # Gruvbox Material Light, as nvim's gruvbox-material and the PowerShell profile
        set -g fish_color_normal 654735
        set -g fish_color_command 6c782e
        set -g fish_color_keyword c14a4a
        set -g fish_color_quote 4c7a5d
        set -g fish_color_redirection c35e0a
        set -g fish_color_end c35e0a
        set -g fish_color_operator c35e0a
        set -g fish_color_error c14a4a
        set -g fish_color_param 45707a
        set -g fish_color_option 7c6f64
        set -g fish_color_escape 945e80
        set -g fish_color_comment 928374 --italics
        set -g fish_color_autosuggestion a89984
        set -g fish_color_valid_path --underline
        set -g fish_color_selection --background=e6d5ae
        set -g fish_color_search_match --background=e6d5ae
        set -g fish_color_history_current --bold
        set -g fish_color_cancel --reverse
        set -g fish_color_cwd 6c782e
        set -g fish_color_cwd_root c14a4a
        set -g fish_color_user 6c782e
        set -g fish_color_host 45707a
        set -g fish_color_host_remote b47109
        set -g fish_color_status c14a4a
        set -g fish_pager_color_prefix 654735 --bold --underline
        set -g fish_pager_color_completion 654735
        set -g fish_pager_color_description b47109 --italics
        set -g fish_pager_color_progress f2e5bc --background=7c6f64
        set -g fish_pager_color_selected_background --background=e6d5ae
        set omp_config ~/.config/oh-my-posh/gruvbox.omp.json
end

# Prompt
oh-my-posh init fish --config $omp_config | source

set fish_greeting ""

set -gx TERM xterm-256color

# theme
set -g theme_color_scheme terminal-dark
set -g fish_prompt_pwd_dir_length 1
set -g theme_display_user yes
set -g theme_hide_hostname no
set -g theme_hostname always

# aliases
alias ls "ls -p -G"
alias la "ls -A"
alias ll "ls -l"
alias lla "ll -A"
alias g git
command -qv nvim && alias vim nvim
nvm use lts

set -gx EDITOR nvim

set -gx PATH bin $PATH
set -gx PATH ~/bin $PATH
set -gx PATH ~/.local/bin $PATH

# NodeJS
set -gx PATH node_modules/.bin $PATH

# Go
set -g GOPATH $HOME/go
set -gx PATH $GOPATH/bin $PATH

switch (uname)
    case Darwin
        source (dirname (status --current-filename))/config-osx.fish
    case Linux
        source (dirname (status --current-filename))/config-linux.fish
    case '*'
        source (dirname (status --current-filename))/config-windows.fish
end

set LOCAL_CONFIG (dirname (status --current-filename))/config-local.fish
if test -f $LOCAL_CONFIG
    source $LOCAL_CONFIG
end
