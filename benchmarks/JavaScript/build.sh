#!/bin/bash
set -e # make script fail on first error
SCRIPT_PATH="$(dirname "$0")"
source "$SCRIPT_PATH/../script.inc"

INFO Build Node.js Benchmarks
pushd "$SCRIPT_PATH"

if [[ "$1" = "style" ]]
then
  INFO Check format
  npm run format:check
  FMT_EXIT=$?

  INFO Check style
  npm run lint
  LNT_EXIT=$?
  exit $((FMT_EXIT != 0 || LNT_EXIT != 0))
elif [[ "$1" = "format" ]]
then
  INFO Format code
  npx eslint . --fix
  npm run format
else
  if [[ ! -d "node_modules" ]]
  then
    npm install
  fi
  npm run webpack
fi
