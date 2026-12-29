#!/bin/zsh -f
set -eu
cd -P -- "${0:A:h}"
exec /usr/bin/caffeinate -i /usr/bin/python3 -I -B "$PWD/wd.py" restore
