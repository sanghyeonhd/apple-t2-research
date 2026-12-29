#!/bin/zsh -f
set -eu
cd -P -- "${0:A:h}"
exec /usr/bin/python3 -I -B "$PWD/WD-only.py" remove-wd-oc
