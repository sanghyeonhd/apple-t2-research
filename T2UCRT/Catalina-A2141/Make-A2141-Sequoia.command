#!/bin/zsh -f
set -eu
cd -P -- "${0:A:h}"
exec /usr/bin/caffeinate -im /usr/bin/python3 -I -B "$PWD/sequoia_target.py" terminal
