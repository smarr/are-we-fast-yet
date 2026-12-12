#!/bin/bash
set -e # make script fail on first error
SCRIPT_PATH="$(dirname "$0")"
source "$SCRIPT_PATH/../script.inc"

pushd "$SCRIPT_PATH"

if [[ "$1" = "style" ]]
then
    INFO Check Format
    ./build.sh check-format
    FMT_EXIT=$?    
elif [[ "$1" = "format" ]]
then
    crystal tool format
elif [[ "$1" = "check-format" ]]
then
    crystal tool format --check
fi

INFO Build Crystal Benchmarks
crystal build --release --no-debug harness.cr
