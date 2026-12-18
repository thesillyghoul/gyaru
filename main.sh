#!/usr/bin/env bash

fatal() { echo -e "\e[31mgyaru: error: ${1:-}\e[0m" && exit 1; }
scope() { [[ "${1:-}" == /* ]] || [[ "${1:-}" == .* ]]; }

cmd="${1:-}"
vcl="^(build|clone|code|commit|help|init|list|new|rm|run|status|sync|test)$"

[[ ! $cmd =~ $vcl ]] && fatal "invalid cmd: ${cmd:-missing cmd}"
shift

case $cmd in
new) flg="" ;;
clone | init) flg="ow" ;;
commit | run) flg="p" ;;
list | status) flg="v" ;;
rm | sync) flg="f" ;;
esac

while getopts ":$flg" tmp; do
  case $tmp in
  \?) fatal "invalid opt: $OPTARG" ;;
  *) opt="$tmp" ;;
  esac
done
shift $((OPTIND - 1))

arg="${1:-}"
base="$HOME/Projects"

if [[ $cmd =~ ^(help|list)$ ]]; then
  [[ -n $arg ]] && fatal "invalid option: $arg"
else
  [[ -z $arg ]] && fatal "project not specified"
  scope "$arg" && fatal "invalid target: $arg"
fi

shift
cd -- "$base"

if [[ -d $arg ]]; then
  [[ $cmd == new ]] && fatal "duplicate project found: $arg"
  [[ ! $cmd =~ ^(clone|rm) ]] && cd -- "$arg"
elif [[ -f $arg ]]; then
  [[ $cmd != code ]] && fatal "invalid target: $arg"
elif [[ ! $cmd =~ ^(clone|help|new|list)$ ]]; then
  fatal "project not found: $arg"
fi

gwt=0
git rev-parse --is-inside-work-tree >/dev/null 2>&1 && gwt=1

if [[ $cmd =~ ^(clone|init)$ ]]; then
  [[ $cmd == init ]] && ((gwt)) && fatal "work tree found: $arg"
  case $opt in
  o)
    mail="mail@mail"
    repo="https://github.com/$arg"
    ;;
  w)
    mail="mail@work"
    repo="git@git-hub-1:user/$arg"
    ;;
  *)
    mail="mail@home"
    repo="git@git-hub-0:user/$arg"
    ;;
  esac
elif [[ $cmd == commit ]] && !((gwt)); then
  fatal "work tree not found: $arg"
fi

case $cmd in
build)
  if [[ -f Makefile ]]; then
    make build arg="$*"
  fi
  ;;

clone)
  dest="${1:-$arg}"
  { [[ -d "$dest" ]] || scope "$dest"; } && fatal "invalid destination: $dest"
  git clone --filter=blob:none "$repo" "$dest" && {
    cd -- "$dest" && git config user.email "$mail"
  }
  ;;

code)
  if [[ -f $arg ]]; then
    dir="${arg%/*}"
    [[ $dir == "$arg" ]] && dir="."
    cd -- "$dir" && exec nvim "${arg##*/}"
  else
    exec nvim
  fi
  ;;

commit)
  msg="${1:-}"
  [[ -z $msg && $opt != p ]] && fatal "commit message required"
  gct=$(git rev-list --count @{u}..HEAD || echo 0)
  git add .
  git diff --cached --quiet && !((gct)) && fatal "changes not found"
  [[ -n $msg ]] && git commit --message "$msg"
  [[ $opt == p ]] && git push origin HEAD
  ;;

help)
  echo -e """\e[33mgyaru: usage: gyaru <cmd> <opt> <arg>\e[0m
  build <project>
  clone -[ow] <repository>
  code <project>
  commit -[p] <project> <message>
  help
  init -[ow] <project>
  list
  new -[] <project>
  rm -[f] <project>
  run -[p] <project>
  status -[v] <project>
  sync -[f] <project>
  test <project>"""
  ;;

init)
  git init -b "${1:-main}"
  git config user.email "$mail"
  git remote add origin "$repo"
  git add .
  git commit --message "init: hello world"
  ;;

list)
  echo -e "\e[33msize\tname\e[0m"
  du -sh -- * 2>/dev/null | sort -rh

  [[ $opt == v ]] && {
    for d in */; do
      name="${d%/}"
      [[ -L $name ]] && continue
      echo -e "\n\e[36m--->$name\e[0m"
      (cd "$name" && du -sh -- * .[!.]* 2>/dev/null | sort -rh)
    done
  }
  ;;

new)
  mkdir -p -- "$arg" && cd -- "$arg"
  case $opt in
  *) touch README.md ;;
  esac
  ;;

rm)
  if [[ $opt == f ]]; then
    rm -rf -- "$arg"
  else
    gio trash -- "$arg"
  fi
  ;;

run)
  if [[ $opt == p ]]; then
    if [[ -f Makefile ]]; then
      make start arg="$*"
    fi
  else
    if [[ -f Makefile ]]; then
      make dev arg="$*"
    fi
  fi
  ;;

status)
  ((gwt)) && git status
  echo -e "\e[33msize\tname\e[0m"
  du -sh -- * .[!.]* 2>/dev/null | sort -rh
  [[ $opt == v ]] && {
    ((gwt)) && git diff --ignore-all-space HEAD
    if [[ -f Makefile ]]; then
      make status arg="$*"
    fi
  }
  ;;

sync)
  if [[ $opt == f ]]; then
    if [[ -f Makefile ]]; then
      make update arg="$*"
    fi
  else
    if [[ -f Makefile ]]; then
      make sync arg="$*"
    fi
  fi
  ;;

test)
  if [[ -f Makefile ]]; then
    make test arg="$*"
  fi
  ;;

esac
