#!/bin/bash
# Uninstaller for the xbased add-on (xbased.sh installs it).
#   bash xbased_uninstall.sh            no questions (BUA runs it like this);
#                                       settings and saves are kept
#   bash xbased_uninstall.sh --ask      asks first, and whether to delete
#                                       settings and saves (F1 > xbased Uninstall)
#   bash xbased_uninstall.sh --purge    also deletes settings and saves
# Your games in /userdata/roms/xbox are never touched.
# XBASED_NO_ES_RESTART=1 skips restarting EmulationStation at the end.

APPNAME=xbased
ADDON=/userdata/system/add-ons/xbased
SERVICE=/userdata/system/services/xbased
DATA=/userdata/system/configs/xbased
ES_DIR=/userdata/system/configs/emulationstation
CONF=/userdata/system/batocera.conf
BUA_HISTORY=/userdata/system/add-ons/bua_history.json

ASK=0; PURGE=0
for a in "$@"; do
    case "$a" in --ask) ASK=1 ;; --purge) PURGE=1 ;; -y|--yes) ASK=0 ;; esac
done

if [ $ASK = 1 ]; then
    # questions come from the terminal even when this script is piped in
    exec 3</dev/tty 2>/dev/null || exec 3<&0
    echo "=== Uninstall xbased ==="
    echo "This removes xbased, its F1 menu entries and the xbased emulator"
    echo "under Original Xbox. Your games in /userdata/roms/xbox are not touched."
    echo
    read -r -u 3 -p "Uninstall xbased? [y/N] " ans
    case "$ans" in y|Y|yes|YES) ;; *) echo "Cancelled."; sleep 2; exit 0 ;; esac
    read -r -u 3 -p "Also delete xbased's settings, saves and states ($DATA)? [y/N] " ans
    case "$ans" in y|Y|yes|YES) PURGE=1 ;; esac
fi

echo "========================================="
echo "Uninstalling: $APPNAME"
echo "========================================="

pkill -f '/usr/bin/xbased( |$)' 2>/dev/null

# The service's symlinks (F1 menu, commands, emulator, ES options), then the service
if [ -f "$SERVICE" ]; then
    bash "$SERVICE" stop
    rm -f "$SERVICE"
fi
if command -v batocera-services >/dev/null; then
    batocera-services disable xbased >/dev/null 2>&1
elif command -v batocera-settings-set >/dev/null; then
    cur=$(batocera-settings-get system.services 2>/dev/null)
    batocera-settings-set system.services "$(echo " $cur " | sed 's/ xbased / /g' | xargs)" 2>/dev/null
fi
# whatever is left of them (an older version of the add-on, or a missing service)
rm -f /usr/share/applications/xbased.desktop /usr/share/applications/xbased-uninstall.desktop \
      "$ES_DIR/es_features_xbased.cfg"
for l in /usr/bin/xbased /usr/bin/xbased-update; do
    [ -L "$l" ] && case "$(readlink "$l")" in "$ADDON"/*) rm -f "$l" ;; esac
done
rm -rf /userdata/system/.local/lib/python3*/site-packages/batocera_launch_xbased \
       /userdata/system/.local/lib/python3*/site-packages/batocera_launch_xbased-*.dist-info \
       /usr/lib/python3*/site-packages/batocera_launch_xbased* \
       /usr/lib/python3*/site-packages/configgen/generators/xbased

# xbased out of the Original Xbox system (other add-ons' entries stay)
if [ -f "$ADDON/scripts/es-config.py" ]; then
    python3 "$ADDON/scripts/es-config.py" remove
elif [ -f "$ES_DIR/es_systems_xbox.cfg" ]; then
    python3 - "$ES_DIR/es_systems_xbox.cfg" <<'PY'
import sys, xml.etree.ElementTree as ET
path = sys.argv[1]
tree = ET.parse(path)
for emus in tree.iter('emulators'):
    for e in list(emus.findall('emulator')):
        if e.get('name') == 'xbased':
            emus.remove(e)
tree.write(path, encoding='UTF-8', xml_declaration=True)
PY
fi

# Games set to xbased go back to Batocera's default emulator
[ -f "$CONF" ] && sed -i -E '/^xbox(\["[^"]*"\])?\.(emulator|core)=xbased$/d' "$CONF"

# BUA's list of installed add-ons
if [ -f "$BUA_HISTORY" ]; then
    python3 - "$BUA_HISTORY" <<'PY' 2>/dev/null
import json, sys
path = sys.argv[1]
with open(path) as f:
    history = json.load(f)
if history.pop('xbased', None) is not None:
    with open(path, 'w') as f:
        json.dump(history, f, indent=2)
PY
fi

if [ -d "$ADDON" ]; then
    echo "Removing $ADDON"
    rm -rf "${ADDON:?}"
fi
[ $PURGE = 1 ] && rm -rf "${DATA:?}"

echo ""
echo "========================================="
echo "Uninstallation complete: $APPNAME"
[ $PURGE = 1 ] && echo "Settings and saves were deleted." \
               || echo "Your settings and saves in $DATA are kept."
echo "========================================="

[ $ASK = 1 ] && sleep 3
if [ "${XBASED_NO_ES_RESTART:-0}" != 1 ] && pidof emulationstation >/dev/null 2>&1; then
    killall -9 emulationstation
fi
exit 0
