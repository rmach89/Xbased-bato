#!/bin/bash
# xbased for Batocera: uninstall.
#   curl -L https://raw.githubusercontent.com/rmach89/Xbased-bato/main/uninstall.sh | bash
# Asks first when run from a terminal; otherwise (BUA, scripts) it doesn't.
#   -y       no questions (settings and saves are kept)
#   --purge  also delete settings and saves (/userdata/system/configs/xbased)
U=/userdata/system/add-ons/xbased/xbased_uninstall.sh
REF="${XBASED_BATO_REF:-main}"
args=("$@")
case " $* " in *" -y "*|*" --yes "*) ;; *)
    [ -t 1 ] && { : </dev/tty; } 2>/dev/null && args+=(--ask) ;;
esac
if [ -f "$U" ]; then
    exec bash "$U" "${args[@]}"
fi
curl -fsSL "https://github.com/rmach89/Xbased-bato/raw/$REF/xbased/xbased_uninstall.sh" | bash -s -- "${args[@]}"
