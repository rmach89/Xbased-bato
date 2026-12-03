#!/bin/bash
# =====================================================================
#  xbased for Batocera (x86_64): installer (always the newest release)
#  Original Xbox emulator by crazyriddler: github.com/crazyriddler/xbased
#
#  Adds:
#   - xbased + "xbased Uninstall" (red trashcan) to the F1 menu
#   - xbased as an emulator under Original Xbox in EmulationStation,
#     next to xemu, using the games in /userdata/roms/xbox
#   - a Batocera service that puts it all back with symlinks at boot
#     (no batocera-save-overlay)
#
#  Run over SSH as root:
#    curl -L https://raw.githubusercontent.com/rmach89/Xbased-bato/main/install.sh | bash
#  or from a copy of this repository:   bash install.sh
#  Running it again repairs or updates the install.
# =====================================================================
set -e

REPO_URL="https://github.com/rmach89/Xbased-bato"
REF="${XBASED_BATO_REF:-main}"     # branch or tag of this repository to install
ADDON=/userdata/system/add-ons/xbased
SERVICE=/userdata/system/services/xbased
ROMS=/userdata/roms/xbox

say() { printf '\n\033[1;32m==> %s\033[0m\n' "$*"; }
die() { printf '\n\033[1;31mERROR: %s\033[0m\n' "$*" >&2; exit 1; }

[ "$(uname -m)" = x86_64 ] || die "xbased only runs on x86_64 (this is $(uname -m))."
[ -d /userdata/system ] || die "This doesn't look like Batocera (/userdata/system is missing)."
[ "$(id -u)" = 0 ] || die "Run this as root (the default Batocera SSH user)."
command -v batocera-version >/dev/null && echo "Batocera $(batocera-version)"


# ---------------------------------------------------------------------
say "Installing to $ADDON"
pkill -x xbased 2>/dev/null || true
[ -f "$SERVICE" ] && bash "$SERVICE" stop >/dev/null 2>&1 || true
rm -rf "$ADDON/bin" "$ADDON/python" "$ADDON/share"
mkdir -p "$ADDON" "$ROMS" /userdata/system/services /userdata/system/configs/xbased

# the add-on's own files: from beside this script (a copy of the repository),
# otherwise downloaded from GitHub
HERE=""
[ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]}" ] && HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
if [ -n "$HERE" ] && [ -f "$HERE/addon/service" ]; then
    SRC="$HERE/addon"
else
    TMP=$(mktemp -d /tmp/xbased-bato.XXXXXX)
    trap 'rm -rf "$TMP"' EXIT
    TARBALL="$REPO_URL/archive/$REF.tar.gz"
    curl -fsSL --retry 3 --connect-timeout 20 -o "$TMP/src.tar.gz" "$TARBALL" \
        || wget -q --tries=3 -O "$TMP/src.tar.gz" "$TARBALL" \
        || die "Couldn't download the add-on files: $TARBALL"
    tar -xzf "$TMP/src.tar.gz" -C "$TMP" --strip-components=1 || die "The add-on download is damaged."
    [ -f "$TMP/addon/service" ] || die "The download has no addon/ folder ($REF)."
    SRC="$TMP/addon"
fi
cp -a "$SRC/." "$ADDON/"
find "$ADDON" -name __pycache__ -prune -exec rm -rf {} + 2>/dev/null || true
mv -f "$ADDON/service" "$SERVICE"
chmod +x "$ADDON"/bin/* "$SERVICE"
# leftovers from older versions of this add-on
rm -f /usr/lib/python3*/site-packages/batocera_launch_xbased-*.dist-info 2>/dev/null || true

# ---------------------------------------------------------------------
say "Getting the newest xbased release from GitHub"
"$ADDON/bin/xbased-update" || die "Couldn't download xbased (see /userdata/system/logs/xbased-update.log)."
VERSION=$(cat "$ADDON/VERSION")

# ---------------------------------------------------------------------
say "Point xbased's game library at $ROMS"
INI=/userdata/system/configs/xbased/xbased.ini
grep -qxF "gamedir=$ROMS" "$INI" 2>/dev/null || {
    [ -s "$INI" ] || echo "# xbased options, one a line (the command line's come after and win)" > "$INI"
    echo "gamedir=$ROMS" >> "$INI"
}

# ---------------------------------------------------------------------
say "Enabling the xbased service (symlinks at every boot)"
if command -v batocera-services >/dev/null; then
    batocera-services enable xbased >/dev/null
elif command -v batocera-settings-set >/dev/null; then
    cur=$(batocera-settings-get system.services 2>/dev/null || true)
    case " $cur " in *" xbased "*) ;; *) batocera-settings-set system.services "$(echo "$cur xbased" | xargs)" ;; esac
else
    echo "WARNING: couldn't enable the service; enable 'xbased' in System settings > Services."
fi
bash "$SERVICE" start
bash "$SERVICE" status || die "Some links are missing (see above)."

cat <<EOF

=====================================================================
 xbased $VERSION is installed.

 F1 menu  : "xbased" opens the dashboard; "xbased Uninstall" removes it
 ES       : Original Xbox > (game or system) Advanced options > Emulator
            > xbased. Games are read from $ROMS
            (.iso .xiso .chd .squashfs, CHD is xbased only)
 Default  : to make xbased the default for every Xbox game:
              batocera-settings-set xbox.emulator xbased
              batocera-settings-set xbox.core xbased
 Options  : any xbased option can be set in batocera.conf as
              xbox.xbased_<option>=<value>    e.g. xbox.xbased_scale=2
 Updates  : every boot, the newest release is fetched in the background
            (log: /userdata/system/logs/xbased-update.log). Update now:
              xbased-update    (or: bash $ADDON/bin/xbased-update)
            Turn off: touch $ADDON/no-auto-update
 Data     : settings, saves and states in /userdata/system/configs/xbased
 Exit game: Hotkey + Start (as with every Batocera emulator)
 Uninstall: F1 > xbased Uninstall, or
              bash $ADDON/bin/xbased-uninstall
            or: curl -L https://raw.githubusercontent.com/rmach89/Xbased-bato/main/uninstall.sh | bash

 Restart EmulationStation (Main menu > Quit > Restart EmulationStation)
 so it picks up the new emulator.
=====================================================================
EOF
exit 0
