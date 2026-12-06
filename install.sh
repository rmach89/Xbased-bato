#!/bin/bash
# xbased for Batocera: install or update.
#   curl -L https://raw.githubusercontent.com/rmach89/Xbased-bato/main/install.sh | bash
# The add-on lives in xbased/ (the same folder Batocera Unofficial Add-ons
# installs it from); this runs xbased/xbased.sh, from beside this script when
# this is a copy of the repository, otherwise from GitHub.
# XBASED_BATO_REF=v1.0.0 installs that tag of the repository instead of main.
REF="${XBASED_BATO_REF:-main}"
HERE=""
if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]}" ]; then
    HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
fi
if [ -n "$HERE" ] && [ -f "$HERE/xbased/xbased.sh" ]; then
    exec bash "$HERE/xbased/xbased.sh" "$@"
fi
curl -fsSL "https://github.com/rmach89/Xbased-bato/raw/$REF/xbased/xbased.sh" | bash -s -- "$@"
