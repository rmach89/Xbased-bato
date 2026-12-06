#!/bin/bash
# The F1 menu's "xbased Uninstall": a terminal that asks before removing.
U=/userdata/system/add-ons/xbased/xbased_uninstall.sh
for term in xterm foot alacritty; do
    if command -v "$term" >/dev/null; then
        case "$term" in
            xterm) exec xterm -fa Monospace -fs 14 -bg black -fg white -T "Uninstall xbased" -e bash "$U" --ask ;;
            *) exec "$term" -e bash "$U" --ask ;;
        esac
    fi
done
# no terminal: uninstall without questions (settings and saves are kept)
exec bash "$U"
