#!/bin/bash
set -e # make script fail on first error
SCRIPT_PATH="$(dirname "$0")"
source "$SCRIPT_PATH/../script.inc"
pushd "$SCRIPT_PATH" > /dev/null

check_for dart "Please install the Dart SDK, see https://dart.dev/get-dart"

DART="dart --suppress-analytics"

case "$1" in
  style)
    INFO Check style of Dart Benchmarks
    $DART analyze --fatal-infos --fatal-warnings .
    $DART format --output=none --set-exit-if-changed .
    ;;
  jit)
    INFO Build Dart Benchmarks as kernel for the JIT
    $DART compile kernel harness.dart -o harness.dill
    ;;
  aot)
    INFO Build Dart Benchmarks with AOT
    $DART compile exe harness.dart -o harness
    ;;
  "" | dart)
    INFO Build Dart Benchmarks for JIT and AOT
    $DART compile kernel harness.dart -o harness.dill
    $DART compile exe harness.dart -o harness
    ;;
  *)
    ERR "Unknown argument '$1'. Usage: build.sh [style|jit|aot|dart]"
    exit 1
    ;;
esac
