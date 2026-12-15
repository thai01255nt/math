#!/usr/bin/env bash
# Translate text with translate-shell (`trans`, Google Translate backend).
# Vietnamese text goes to English; any other text goes to Vietnamese.
#   translate.sh --buffer   translate the newest tmux paste buffer, show it in less (q closes)
#   translate.sh            REPL: Enter translates, \ then Enter continues on a new line, a multi-line paste is one
#                           input, Up recalls, Ctrl-C drops the input and on an empty prompt closes, as Ctrl-D does

VI_CHARS='[ăâđêôơưàáạảãầấậẩẫằắặẳẵèéẹẻẽềếệểễìíịỉĩòóọỏõồốộổỗờớợởỡùúụủũừứựửữỳýỵỷỹĂÂĐÊÔƠƯÀÁẠẢÃẦẤẬẨẪẰẮẶẲẴÈÉẸẺẼỀẾỆỂỄÌÍỊỈĨÒÓỌỎÕỒỐỘỔỖỜỚỢỞỠÙÚỤỦŨỪỨỰỬỮỲÝỴỶỸ]'

translate() {
  local target=vi
  if LC_ALL=C.UTF-8 grep -q "$VI_CHARS" <<<"$1"; then
    target=en
  fi
  printf '\033[2m→ %s\033[0m\n' "$target"
  local out
  out=$(trans -b -no-ansi ":$target" "$1")
  if [[ -n ${out//[[:space:]]/} ]]; then
    printf '%s\n' "$out"
  else
    printf '\033[33m(no translation: Google is refusing this IP for now, e.g. behind WARP/VPN; try again in a few minutes)\033[0m\n'
  fi
}

if ! command -v trans >/dev/null; then
  echo "trans not found: sudo apt install translate-shell"
  read -r -n1
  exit 1
fi

if [ "${1:-}" = "--buffer" ]; then
  translate "$(tmux save-buffer -)" 2>&1 | less
  exit
fi

# Readline REPL, the same loop as lua/config/translate.lua in the nvim config. Enter ends a read (-d $'\r' with icrnl
# off), so a bracketed multi-line paste keeps its newlines in one input; Ctrl-C is a key that drops the input.
trap 'printf "\n"' INT
stty -icanon -icrnl intr undef 2>/dev/null
set -o history
HISTFILE=
bind 'TAB: tab-insert' 2>/dev/null
bind '"\C-c": "\C-e\C-v\C-c\r"' 2>/dev/null
printf '\033[2mEnter: translate · \\ Enter: new line · Ctrl-C: drop, on empty: close\033[0m\n'
while :; do
  text= prompt='tr> '
  while :; do
    if ! IFS= read -r -e -d $'\r' -p "$prompt" line; then # Ctrl-D on an empty line
      [[ -z $text ]] && exit 0
      break
    fi
    if [[ $line == *$'\003' ]]; then # Ctrl-C: drops the input; on an empty prompt it closes the popup
      [[ -z $text && $line == $'\003' ]] && exit 0
      text=
      break
    fi
    if [[ $line == *\\ ]]; then
      text+=${line%\\}$'\n' prompt='..> '
      continue
    fi
    text+=$line
    break
  done
  text=${text//$'\r'/$'\n'} # a pasted line break arrives as CR
  [[ -z ${text//[[:space:]]/} ]] && continue
  history -s -- "$text"
  stty -echo intr ^C 2>/dev/null
  translate "$text" </dev/null
  stty echo intr undef 2>/dev/null
  echo
done
