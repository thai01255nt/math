# Light/dark: one switch for fish, oh-my-posh and tmux. On a machine whose terminal
# uses a light scheme (Solarized Light): echo light > ~/.config/dotfiles-theme
set -gx DOTFILES_THEME dark
if test -f ~/.config/dotfiles-theme; and string match -q light <~/.config/dotfiles-theme
    set -gx DOTFILES_THEME light
    # Globals shadow the universal colours in fish_variables (kept for dark).
    fish_config theme choose "Solarized Light"
end

# Themes
oh-my-posh init fish | source
oh-my-posh init fish --config ~/.config/oh-my-posh/custom.omp.json | source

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
