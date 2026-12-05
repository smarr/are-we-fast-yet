#!/bin/bash
set -e # make script fail on first error
SCRIPT_PATH="$(dirname "$0")"
# shellcheck source=SCRIPTDIR/../script.inc disable=SC1091
source "$SCRIPT_PATH/../script.inc"

if [[ "$1" = "style" ]]
then
  INFO Check style of Lua benchmarks
  pushd "$SCRIPT_PATH" || exit 1
  luacheck ./*.lua
elif [[ "$1" = "luajit" ]]
then
  ROOT_PATH="$(cd "$SCRIPT_PATH/../.." && pwd)"
  LUAJIT_PATH="$ROOT_PATH/.luajit"

  if [[ -x "$LUAJIT_PATH/src/luajit" ]]
  then
    OK LuaJIT is already built in "$LUAJIT_PATH"
    exit 0
  fi

  check_for git "Please install git to download LuaJIT."
  check_for make "Please install make and a C compiler to build LuaJIT."
  if [[ "$(uname -s)" = "Darwin" ]]
  then
    MACOSX_DEPLOYMENT_TARGET="${MACOSX_DEPLOYMENT_TARGET:-$(sw_vers -productVersion | cut -d. -f1,2)}"
    export MACOSX_DEPLOYMENT_TARGET
  fi
  JOBS="$(nproc 2>/dev/null || sysctl -n hw.ncpu 2>/dev/null || echo 1)"

  # build next to the final location, and move it in place once complete
  TMP_PATH="$(mktemp -d "$ROOT_PATH/.luajit.XXXXXX")"
  trap '[[ -n "$TMP_PATH" ]] && rm -rf "$TMP_PATH"' EXIT
  load_git_repo https://github.com/LuaJIT/LuaJIT.git "$TMP_PATH" v2.1
  INFO Build LuaJIT
  make -C "$TMP_PATH" -j"$JOBS"
  if [[ ! -x "$TMP_PATH/src/luajit" ]]
  then
    ERR "LuaJIT build did not produce src/luajit."
    exit 1
  fi
  chmod 755 "$TMP_PATH"
  rm -rf "$LUAJIT_PATH"
  mv "$TMP_PATH" "$LUAJIT_PATH"
  TMP_PATH=""
  OK LuaJIT is available at "$LUAJIT_PATH/src/luajit"
else
  exit 0
fi
