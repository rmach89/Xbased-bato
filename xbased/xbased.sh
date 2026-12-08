#!/bin/bash
# =====================================================================
#  xbased for Batocera (x86_64): installer
#  Original Xbox emulator by crazyriddler: github.com/crazyriddler/xbased
#  Add-on: github.com/rmach89/Xbased-bato. Batocera Unofficial Add-ons (BUA)
#  has its own version (Game Utilities > xbased); install one or the other,
#  each removes the other first.
#
#  Sets up:
#   - F1 menu: xbased, and xbased Uninstall
#   - xbased as an emulator under Original Xbox in EmulationStation, next
#     to xemu, with its own options; games from /userdata/roms/xbox
#   - the newest xbased release, and a check for newer ones at every boot
#   - the Batocera service /userdata/system/services/xbased, which puts it
#     all back with symlinks at boot (no batocera-save-overlay)
#
#  Over SSH:  curl -L https://github.com/rmach89/Xbased-bato/raw/main/xbased/xbased.sh | bash
#  Running it again repairs or updates the install; settings are kept.
#  XBASED_NO_ES_RESTART=1 skips restarting EmulationStation at the end.
# =====================================================================

APPNAME=xbased
REF="${XBASED_BATO_REF:-main}"
BASE_URL="https://github.com/rmach89/Xbased-bato/raw/$REF/xbased"
ADDON=/userdata/system/add-ons/xbased
SERVICE=/userdata/system/services/xbased
ROMS=/userdata/roms/xbox
DATA=/userdata/system/configs/xbased
BUA_HISTORY=/userdata/system/add-ons/bua_history.json

# The add-on's files (paths under xbased/ in the repository)
FILES="
service
xbased_uninstall.sh
launcher
scripts/es-config.py
scripts/update.sh
scripts/make-uninstall-icon.py
scripts/uninstall-gui.sh
scripts/usercustomize.py
extra/xbased.desktop
extra/xbased-uninstall.desktop
extra/es_features_xbased.cfg
extra/trash-badge.png
launch/batocera_launch_xbased/__init__.py
launch/batocera_launch_xbased-1.0.dist-info/METADATA
launch/batocera_launch_xbased-1.0.dist-info/entry_points.txt
launch/batocera_launch_xbased-1.0.dist-info/top_level.txt
generator/xbased/__init__.py
generator/xbased/xbasedGenerator.py
"

say()  { echo; echo "==> $*"; }
fail() { echo; echo "ERROR: $*" >&2; echo "$APPNAME was not installed." >&2; exit 1; }

echo "========================================="
echo "Installing: $APPNAME"
echo "========================================="

# --------------------------------------------------------------------- checks
[ "$(uname -m)" = x86_64 ] || fail "xbased only runs on x86_64 PCs (this is $(uname -m))."
[ -d /userdata/system ] || fail "This doesn't look like Batocera (/userdata/system is missing)."
[ "$(id -u)" = 0 ] || fail "Run this as root (Batocera's SSH user)."
command -v python3 >/dev/null || fail "This Batocera has no python3."
version=$(batocera-version 2>/dev/null)
echo "Batocera: ${version:-unknown}"
if python3 -I -c 'import batocera_launch' 2>/dev/null; then
    echo "Launcher: batocera-launch (Batocera 44 and later)"
elif python3 -I -c 'import configgen' 2>/dev/null; then
    echo "Launcher: configgen (Batocera 43 and earlier)"
else
    fail "Batocera's emulator launcher (batocera-launch or configgen) wasn't found."
fi

# ------------------------------------------------------------- add-on files
say "Installing the add-on to $ADDON"
pkill -f '/usr/bin/xbased( |$)' 2>/dev/null
[ -f "$SERVICE" ] && bash "$SERVICE" stop >/dev/null 2>&1    # the old version's links
mkdir -p "$ADDON" "$ROMS" "$DATA" /userdata/system/services
# files from an earlier layout of this add-on
rm -rf "$ADDON/python" "$ADDON/share" "$ADDON/bin" "$ADDON/service"
for l in /usr/bin/xbased /usr/bin/xbased-update; do
    [ -L "$l" ] && case "$(readlink "$l")" in "$ADDON"/*) rm -f "$l" ;; esac
done
rm -f /usr/lib/python3*/site-packages/batocera_launch_xbased* /usr/lib/python3*/site-packages/configgen/generators/xbased

# The BUA version (Batocera Unofficial Add-ons) uses the same folder; take
# its traces out first so the two don't fight: its boot line in custom.sh
# (removed by writing the file back in place, not sed -i: on Batocera 43+
# custom.sh is a link to custom_service), its restore script, desktop copy
# and Xbox sync script. Its F1 entry, Python files and Xbox entry are
# replaced below. Settings and saves are kept.
bua_restore="$DATA/restore_desktop_entry.sh"
if [ -f "$bua_restore" ] || [ -f "$ADDON/es_xbox.py" ]; then
    say "Removing the BUA version of xbased first (settings and saves are kept)"
    CUSTOM_SH=/userdata/system/custom.sh
    if [ -f "$CUSTOM_SH" ] && grep -qF "$bua_restore" "$CUSTOM_SH"; then
        # grep exits 1 when no line is left, which is fine; 2 is an error
        grep -vF "$bua_restore" "$CUSTOM_SH" > "$CUSTOM_SH.tmp"
        [ $? -le 1 ] && cat "$CUSTOM_SH.tmp" > "$CUSTOM_SH"
        rm -f "$CUSTOM_SH.tmp"
    fi
    rm -f "$bua_restore" "$DATA/xbased.desktop" "$ADDON/es_xbox.py" "$ADDON/launcher" "$ADDON/extra/icon.png"
    rm -rf /userdata/system/.local/lib/python3*/site-packages/batocera_launch_xbased \
           /userdata/system/.local/lib/python3*/site-packages/batocera_launch_xbased-*.dist-info
    # and BUA's record of it, so BUA doesn't take this one for its own
    [ -f "$BUA_HISTORY" ] && python3 - "$BUA_HISTORY" <<'PY' 2>/dev/null
import json, sys
path = sys.argv[1]
with open(path) as f:
    history = json.load(f)
if history.pop('xbased', None) is not None:
    with open(path, 'w') as f:
        json.dump(history, f, indent=2)
PY
fi

# Beside this script (a copy of the repository), or from GitHub
HERE=""
if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]}" ]; then
    HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
fi
STAGE=$(mktemp -d /tmp/xbased-install.XXXXXX)
trap 'rm -rf "$STAGE"' EXIT
for f in $FILES; do
    mkdir -p "$STAGE/$(dirname "$f")"
    if [ -n "$HERE" ] && [ -f "$HERE/$f" ]; then
        cp -f "$HERE/$f" "$STAGE/$f"
    else
        curl -fsSL --retry 3 --connect-timeout 20 -o "$STAGE/$f" "$BASE_URL/$f" \
            || fail "Couldn't download $BASE_URL/$f"
    fi
done
cp -rf "$STAGE/." "$ADDON/"
mv -f "$ADDON/service" "$SERVICE"
chmod +x "$SERVICE" "$ADDON/xbased_uninstall.sh" "$ADDON/launcher" "$ADDON"/scripts/*
find "$ADDON" -name __pycache__ -prune -exec rm -rf {} + 2>/dev/null

# ------------------------------------------------------------------- xbased
say "Getting the newest xbased release from GitHub"
"$ADDON/scripts/update.sh" || fail "Couldn't download xbased (see /userdata/system/logs/xbased-update.log)."
xbased_version=$(cat "$ADDON/VERSION" 2>/dev/null)

say "Pointing xbased's game library at $ROMS"
INI="$DATA/xbased.ini"
grep -qxF "gamedir=$ROMS" "$INI" 2>/dev/null || {
    [ -s "$INI" ] || echo "# xbased options, one a line (the command line's come after and win)" > "$INI"
    echo "gamedir=$ROMS" >> "$INI"
}

# ------------------------------------------------------------------ service
say "Setting up the xbased service (symlinks at every boot)"
if command -v batocera-services >/dev/null; then
    batocera-services enable xbased >/dev/null 2>&1
elif command -v batocera-settings-set >/dev/null; then
    cur=$(batocera-settings-get system.services 2>/dev/null)
    case " $cur " in *" xbased "*) ;; *) batocera-settings-set system.services "$(echo "$cur xbased" | xargs)" ;; esac
fi
bash "$SERVICE" start --no-update
bash "$SERVICE" status || fail "Some parts couldn't be set up (see above)."

cat <<EOF

=========================================
Installation complete: $APPNAME ${xbased_version}

 F1 menu  : xbased (the dashboard), xbased Uninstall
 ES       : Original Xbox > Advanced options > Emulator > xbased
            (xbased's own options appear there too). Games: $ROMS
            (.iso .xiso .chd .squashfs; CHD is xbased only)
 Default  : batocera-settings-set xbox.emulator xbased
            batocera-settings-set xbox.core xbased
 Updates  : newest xbased checked at every boot; now:
            bash $ADDON/scripts/update.sh
 Data     : $DATA (settings, saves, states)
 Exit game: Hotkey + Start
=========================================
EOF

# EmulationStation reads its system and option files only when it starts
if [ "${XBASED_NO_ES_RESTART:-0}" != 1 ] && pidof emulationstation >/dev/null 2>&1; then
    echo "Restarting EmulationStation..."
    killall -9 emulationstation
fi
exit 0
