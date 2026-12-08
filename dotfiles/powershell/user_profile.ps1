# set PowerShell to UTF-8
[console]::InputEncoding = [console]::OutputEncoding = New-Object System.Text.UTF8Encoding

Import-Module posh-git
# Gruvbox Material Light prompt; the old one is custom.omp.json
$omp_config = Join-Path $PSScriptRoot ".\gruvbox.omp.json"
oh-my-posh --init --shell pwsh --config $omp_config | Invoke-Expression

Import-Module -Name Terminal-Icons

# PSReadLine
Set-PSReadLineOption -EditMode Emacs
Set-PSReadLineOption -BellStyle None
Set-PSReadLineKeyHandler -Chord 'Ctrl+d' -Function DeleteChar
Set-PSReadLineOption -PredictionSource History
Set-PSReadLineKeyHandler -Chord 'Ctrl+f' -Function ForwardChar

Set-PsFzfOption -PSReadlineChordProvider 'Ctrl+Alt+f' -PSReadlineChordReverseHistory 'Ctrl+r'
Set-PSReadLineOption -PredictionSource History
#Set-PSReadLineOption -PredictionViewStyle ListView

# Command-line colours: Gruvbox Material Light (as nvim's gruvbox-material), as
# 24-bit escapes so they do not depend on the terminal's ANSI palette; the
# defaults (e.g. bright white numbers and predictions) vanish on a light background.
function Get-GruvboxColour([string]$hex, [switch]$Background, [string]$extra = '') {
  $c = [Convert]::ToInt32($hex.TrimStart('#'), 16)
  $layer = if ($Background) { 48 } else { 38 }
  "$([char]27)[$layer;2;$($c -shr 16);$(($c -shr 8) -band 255);$($c -band 255)$extra" + 'm'
}
Set-PSReadLineOption -Colors @{
  Default                = Get-GruvboxColour '#654735'
  Command                = Get-GruvboxColour '#6c782e'
  Parameter              = Get-GruvboxColour '#7c6f64'
  Operator               = Get-GruvboxColour '#c35e0a'
  Variable               = Get-GruvboxColour '#45707a'
  String                 = Get-GruvboxColour '#4c7a5d'
  Number                 = Get-GruvboxColour '#945e80'
  Type                   = Get-GruvboxColour '#b47109'
  Member                 = Get-GruvboxColour '#45707a'
  Keyword                = Get-GruvboxColour '#c14a4a'
  Comment                = Get-GruvboxColour '#928374' -extra ';3'
  Error                  = Get-GruvboxColour '#c14a4a'
  Emphasis               = Get-GruvboxColour '#c35e0a' -extra ';1'
  ContinuationPrompt     = Get-GruvboxColour '#928374'
  Selection              = Get-GruvboxColour '#e6d5ae' -Background
  InlinePrediction       = Get-GruvboxColour '#a89984' -extra ';3'
  ListPrediction         = Get-GruvboxColour '#b47109'
  ListPredictionSelected = Get-GruvboxColour '#e6d5ae' -Background
}
# Fzf
Import-Module PSFzf

# Env
$env:GIT_SSH = "C:\Windows\system32\OpenSSH\ssh.exe"

# Alias
Set-Alias -Name vim -Value nvim
function lla {
  Get-ChildItem . -Force
}
Set-Alias g git
Set-Alias grep findstr
Set-Alias tig 'C:\Program Files\Git\usr\bin\tig.exe'
Set-Alias less 'C:\Program Files\Git\usr\bin\less.exe'
# Set-Alias 'Ctrl+f' 'Right'

# Utilities
function which ($command) {
  Get-Command -Name $command -ErrorAction SilentlyContinue |
    Select-Object -ExpandProperty Path -ErrorAction SilentlyContinue
}
