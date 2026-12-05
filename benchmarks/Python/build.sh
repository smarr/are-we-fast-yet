#!/bin/bash
set -e # make script fail on first error
set -o pipefail
SCRIPT_PATH="$(dirname "$0")"
# shellcheck source=SCRIPTDIR/../script.inc disable=SC1091
source "$SCRIPT_PATH/../script.inc"

if [[ "$1" = "style" ]]
then
  INFO Check style of Python benchmarks
  pushd "$SCRIPT_PATH" || exit 1
  if [[ "$2" != "skip-black-for-python" ]]; then
    python -m black --check --diff .
  fi
  python -m pylint ./*.py som
elif [[ "$1" = "pypy" ]]
then
  PYPY_VERSION=pypy3.12-v8.1.1
  ROOT_PATH="$(cd "$SCRIPT_PATH/../.." && pwd)"
  PYPY_PATH="$ROOT_PATH/.pypy"

  case "$(uname -s)-$(uname -m)" in
    Linux-x86_64)  PYPY_PLATFORM=linux64 ;;
    Linux-aarch64) PYPY_PLATFORM=aarch64 ;;
    Darwin-arm64)  PYPY_PLATFORM=macos_arm64 ;;
    Darwin-x86_64) PYPY_PLATFORM=macos_x86_64 ;;
    *)
      ERR "No $PYPY_VERSION binary available for $(uname -s) $(uname -m)."
      exit 1
      ;;
  esac
  PYPY_TAG="$PYPY_VERSION-$PYPY_PLATFORM"

  if [[ -x "$PYPY_PATH/bin/pypy3" ]] &&
     [[ "$(cat "$PYPY_PATH/.version" 2>/dev/null)" = "$PYPY_TAG" ]]
  then
    OK "$PYPY_TAG" is already installed in "$PYPY_PATH"
    exit 0
  fi

  check_for curl "Please install curl to download PyPy."
  check_for tar "Please install tar to extract PyPy."

  # extract next to the final location, and move it in place once complete
  TMP_PATH="$(mktemp -d "$ROOT_PATH/.pypy.XXXXXX")"
  trap '[[ -n "$TMP_PATH" ]] && rm -rf "$TMP_PATH"' EXIT
  INFO Download "$PYPY_TAG"
  curl -fsSL --retry 3 --retry-delay 2 "https://downloads.python.org/pypy/$PYPY_TAG.tar.gz" \
    | tar -xz --strip-components=1 -C "$TMP_PATH"
  if [[ ! -x "$TMP_PATH/bin/pypy3" ]]
  then
    ERR "The $PYPY_TAG archive does not contain bin/pypy3."
    exit 1
  fi
  echo "$PYPY_TAG" > "$TMP_PATH/.version"
  chmod 755 "$TMP_PATH"
  rm -rf "$PYPY_PATH"
  mv "$TMP_PATH" "$PYPY_PATH"
  TMP_PATH=""
  OK "$PYPY_TAG" is available at "$PYPY_PATH/bin/pypy3"
else
  exit 0
fi
