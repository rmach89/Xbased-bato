#!/bin/bash
# Removes the xbased add-on from Batocera.
#   curl -L https://raw.githubusercontent.com/rmach89/Xbased-bato/main/uninstall.sh | bash
#   bash uninstall.sh [-y] [--purge]
#     -y       no questions (settings and saves are kept)
#     --purge  also delete /userdata/system/configs/xbased
U=/userdata/system/add-ons/xbased/bin/xbased-uninstall

if [ ! -f "$U" ]; then
    echo "xbased isn't installed (no $U)."
    exit 0
fi

# piped through curl, the questions are read from the terminal instead
if [ -t 0 ]; then
    exec bash "$U" "$@"
elif [ -r /dev/tty ] && { : </dev/tty; } 2>/dev/null; then
    exec bash "$U" "$@" </dev/tty
else
    exec bash "$U" -y "$@"
fi
