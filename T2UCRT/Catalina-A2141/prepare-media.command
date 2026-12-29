#!/bin/zsh -f
# Manual only. Never starts when a device is attached. Never repartitions a disk.
set -eu
cd -P -- "${0:A:h}"
exec /usr/bin/caffeinate -im /usr/bin/python3 -I -B prepare_media.py
