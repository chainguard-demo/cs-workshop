#!/usr/bin/env bash
SCRIPT_DIR=$(dirname "$(realpath "${BASH_SOURCE[0]}")")
export DOCKER_CLI_HINTS=false
export BATCAT="cat"
if [ -x "$(command -v bat)" ]; then
  export BATOPTS="--map-syntax='Dockerfile.*:Dockerfile'"
  export BATCAT="bat"
fi

export DIFFTOOL="diff --side-by-side --suppress-common-lines --color=always --width=80"
if [ -x "$(command -v delta)" ]; then
  export DELTA_FEATURES="side-by-side line-numbers diff-so-fancy"
  export DIFFTOOL="delta"
fi

function banner() {
  # get the length of $1 string
  length=${#1}
  echo
  echo " ╔═$(printf '═%.0s' $(seq 1 $length))═╗"
  echo " ║ ${1} ║"
  echo " ╚═$(printf '═%.0s' $(seq 1 $length))═╝"
}

. ${SCRIPT_DIR}/demo-magic.sh
TYPE_SPEED=60
