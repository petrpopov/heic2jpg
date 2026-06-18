#!/bin/zsh
set -u
SCRIPT_DIR="${0:A:h}"
source "$SCRIPT_DIR/heic2jpg-common.zsh"
heic2jpg_convert_all folder "$@"
