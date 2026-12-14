#!/usr/bin/env bash
# Translate text with translate-shell (`trans`, Google Translate backend).
# Vietnamese text goes to English; any other text goes to Vietnamese.
#   translate.sh --buffer   translate the newest tmux paste buffer, show it in less (q closes)
#   translate.sh            paste text, Enter then Ctrl-D translates; repeat; Ctrl-D on empty input exits

VI_CHARS='[ăâđêôơưàáạảãầấậẩẫằắặẳẵèéẹẻẽềếệểễìíịỉĩòóọỏõồốộổỗờớợởỡùúụủũừứựửữỳýỵỷỹĂÂĐÊÔƠƯÀÁẠẢÃẦẤẬẨẪẰẮẶẲẴÈÉẸẺẼỀẾỆỂỄÌÍỊỈĨÒÓỌỎÕỒỐỘỔỖỜỚỢỞỠÙÚỤỦŨỪỨỰỬỮỲÝỴỶỸ]'

translate() {
  local target=vi
  if LC_ALL=C.UTF-8 grep -q "$VI_CHARS" <<<"$1"; then
    target=en
  fi
  printf '\033[2m→ %s\033[0m\n' "$target"
  trans -b -no-ansi ":$target" "$1"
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

while true; do
  printf '\033[2mDán text, Enter rồi Ctrl-D để dịch; Ctrl-D khi trống để thoát\033[0m\n'
  text=$(cat)
  [ -z "${text//[[:space:]]/}" ] && exit 0
  echo
  translate "$text"
  echo
done
