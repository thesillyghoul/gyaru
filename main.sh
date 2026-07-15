#!/usr/bin/env bash

cmd="${1:-}"
shift

acc=""
opt=""

while getopts ":ow" tmp; do
  case "$tmp" in
  o | w) acc="$tmp" ;;
  *) opt="$tmp" ;;
  esac
done
shift $((OPTIND - 1))

arg="${1:-}"
[[ -z "$arg" && "$cmd" =~ ^(build|clone|init|new|run|sync)$ ]] && {
  echo "Error: Project Name Required"
  exit
}

cd "$HOME/Projects"
shift

if [[ -d "$arg" ]]; then
  [[ "$cmd" =~ ^(clone|new)$ ]] && {
    echo "Error: Duplicate Project Found"
    exit
  }
  cd -- "$arg"
elif [[ "$cmd" =~ ^(build|init|run|sync)$ ]]; then
  echo "Error: Project Not Found"
  exit
fi

case "$acc" in
o)
  mail="mail@example"
  repo="https://github.com/$arg.git"
  ;;
w)
  mail="mail@work"
  repo="git@git-hub:username/$arg.git"
  ;;
*)
  mail="mail@home"
  repo="git@github:username/$arg.git"
  ;;
esac

case "$cmd" in
"build")
  if [[ -f "Containerfile" ]]; then
    podman compose build "$@"
  elif [[ -f "Makefile" ]]; then
    make build ARGS="$*"
  else
    echo "Error: Project Not Supported"
  fi
  ;;

"clone")
  if git clone --filter=blob:none "$repo" "$@"; then
    [[ -d "$1" ]] && arg="$1"
    cd -- "$arg" && {
      git config user.email "$mail"
      echo "Using Email: $mail"
    }
    echo "Cloned Into: $arg"
  else
    echo "Error: Repository Not Cloned"
  fi
  ;;

"code") exec nvim ;;

"init")
  if git rev-parse --is-inside-work-tree >/dev/null 2>/dev/null; then
    echo "Error: Work Tree Found"
  else
    git init
    git config user.email "$mail"
    git remote add origin "$repo"
    git add .
    git commit -m "init: hello world"
    git push origin main
    echo "Project Commit Complete"
  fi
  ;;

"new")
  mkdir -p -- "$arg" && cd -- "$arg"
  case "$opt" in
  *) exit ;;
  esac
  echo "Project Scaffold Complete"
  ;;

"run")
  if [[ -f "compose.yml" ]]; then
    podman compose up "$@"
  elif [[ -f "Makefile" ]]; then
    make dev ARGS="$*"
  else
    echo "Error: Project Not Supported"
  fi
  ;;

"sync")
  if [[ -f "compose.yml" ]]; then
    podman system prune "$@"
  elif [[ -f "Makefile" ]]; then
    make sync ARGS="$*"
  else
    echo "Error: Project Not Supported"
  fi
  ;;

*) echo "Usage: gyaru <cmd> <opt> <arg>" ;;
esac
