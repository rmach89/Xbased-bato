#!/bin/bash
# Gets the newest xbased release from GitHub (crazyriddler/xbased) if the
# installed AppImage isn't already it. Run by the installer and, in the
# background, by the xbased service at every boot.
#   update.sh          check and update
#   update.sh --force  download the newest even if it's installed
ADDON=/userdata/system/add-ons/xbased
REPO=crazyriddler/xbased
APP="$ADDON/xbased.AppImage"
LOG=/userdata/system/logs/xbased-update.log
FORCE=0; [ "$1" = --force ] && FORCE=1

mkdir -p "$(dirname "$LOG")"
log() { echo "$(date '+%F %T') $*" | tee -a "$LOG"; }

# newest release tag: GitHub's /releases/latest redirect (no API limit),
# then the API as a fallback
latest_tag() {
    local url tag
    url=$(curl -fsSL --connect-timeout 15 -o /dev/null -w '%{url_effective}' \
          "https://github.com/$REPO/releases/latest" 2>/dev/null)
    tag=${url##*/tag/}
    if [ -z "$tag" ] || [ "$tag" = "$url" ]; then
        tag=$(curl -fsSL --connect-timeout 15 "https://api.github.com/repos/$REPO/releases/latest" 2>/dev/null \
              | grep -m1 '"tag_name"' | sed -E 's/.*"tag_name"[^"]*"([^"]+)".*/\1/')
    fi
    if [ -z "$tag" ] && command -v git >/dev/null; then
        # last resort: the highest vX.Y.Z tag in the repository
        tag=$(timeout 30 git ls-remote --tags --refs "https://github.com/$REPO" 2>/dev/null \
              | sed -E 's#.*refs/tags/##' | grep -E '^v[0-9]+(\.[0-9]+)*$' | sort -V | tail -1)
    fi
    echo "$tag"
}

asset_url() {   # $1 = tag
    local ver=${1#v} url
    url="https://github.com/$REPO/releases/download/$1/xbased-$ver-x86_64.AppImage"
    if curl -fsIL --connect-timeout 15 -o /dev/null "$url" 2>/dev/null; then
        echo "$url"; return
    fi
    # the file's name changed: take the release's x86_64 AppImage, whatever it's called
    curl -fsSL --connect-timeout 15 "https://api.github.com/repos/$REPO/releases/tags/$1" 2>/dev/null \
        | grep -o '"browser_download_url"[^,]*x86_64[^"]*\.AppImage"' | head -1 | sed -E 's/.*"(https[^"]+)"/\1/'
}

refresh_icon() {   # the F1 icon, from inside the AppImage
    local X; X=$(mktemp -d)
    ( cd "$X" && "$APP" --appimage-extract 'usr/share/icons/hicolor/256x256/apps/xbased.png' >/dev/null 2>&1 \
        && cp -f squashfs-root/usr/share/icons/hicolor/256x256/apps/xbased.png "$ADDON/extra/xbased.png" )
    [ -s "$ADDON/extra/xbased.png" ] || \
        curl -fsL -o "$ADDON/extra/xbased.png" "https://raw.githubusercontent.com/$REPO/${TAG:-main}/native/app/win/icon256.png"
    rm -rf "$X"
    python3 "$ADDON/scripts/make-uninstall-icon.py"
}

TAG=$(latest_tag)
if [ -z "$TAG" ]; then
    log "Couldn't reach GitHub to check for a new xbased (offline?)."
    [ -x "$APP" ] && [ ! -s "$ADDON/extra/xbased.png" ] && refresh_icon
    [ -x "$APP" ] && exit 0 || exit 1
fi
VER=${TAG#v}
HAVE=$(cat "$ADDON/VERSION" 2>/dev/null)

if [ $FORCE = 0 ] && [ -x "$APP" ] && [ "$HAVE" = "$VER" ]; then
    [ -s "$ADDON/extra/xbased.png" ] || refresh_icon
    [ -s "$ADDON/extra/xbased-uninstall.png" ] || python3 "$ADDON/scripts/make-uninstall-icon.py"
    log "xbased $VER is the newest; nothing to do."
    exit 0
fi

URL=$(asset_url "$TAG")
[ -n "$URL" ] || { log "Release $TAG has no Linux x86_64 AppImage."; [ -x "$APP" ]; exit $?; }

log "Downloading xbased $VER ($URL)"
TMP="$APP.download"
rm -f "$TMP"
if ! curl -fL --retry 3 --connect-timeout 20 -o "$TMP" "$URL"; then
    rm -f "$TMP"; log "Download failed."; [ -x "$APP" ]; exit $?
fi
if ! head -c 4 "$TMP" | grep -q ELF; then
    rm -f "$TMP"; log "The download isn't an AppImage."; [ -x "$APP" ]; exit $?
fi
chmod +x "$TMP"
mv -f "$TMP" "$APP"          # a running xbased keeps its old file until it closes
echo "$VER" > "$ADDON/VERSION"

refresh_icon

log "xbased updated: ${HAVE:-none} -> $VER"
