# xbased in Batocera Unofficial Add-ons (BUA)

BUA has its own version of xbased, kept in BUA's repository in an `xbased/` folder. It was merged into BUA on Dec 6, 2026 (#276); install it from the BUA menu under **Game Utilities > xbased**.

BUA only accepts add-ons whose files and links are in its own repository, so the BUA version is a separate copy of this add-on, following BUA's conventions. The emulator itself is the same, and so is where your settings and saves live.

## How the two versions differ

| | This repository (standalone) | BUA version |
|---|---|---|
| Install | `install.sh` over SSH | BUA menu, Game Utilities > xbased |
| Files and links | This repository | BUA's repository (`xbased/`) |
| How xbased starts | Through `launcher` in the root of `add-ons/xbased`, next to the AppImage | The same |
| Kept working at boot | The `xbased` Batocera service, with symlinks | BUA's way: F1 entries restored through `custom.sh` (run by BUA's `custom_service_handler`), emulator files written into Python's per-user folder |
| xbased updates | Newest release checked at every boot, or `scripts/update.sh` in the add-on folder | BUA's Updater, and xbased's own built-in updater |
| After a Batocera update moves to a new Python | The service relinks the emulator by itself | BUA Doctor finds it and reinstalls xbased |

Both versions give you:
- xbased next to xemu under Original Xbox, with xbased's own options
- CHD for xbased only
- the F1 entries, including the uninstaller with the red trashcan badge
- settings and saves in `/userdata/system/configs/xbased`

## Use one or the other

Both versions install to `/userdata/system/add-ons/xbased`, so only one is installed at a time. Each installer removes the other version first, so switching is just installing the one you want. Your settings and saves, and your choice of xbased as the emulator, are kept:
- **To the BUA version:** install xbased from the BUA menu. It removes this version's service and links first.
- **Back to this version:** run this repository's install command. It removes the BUA version's boot line from `custom.sh`, its restore script and its Xbox sync script first, and leaves other add-ons' lines in `custom.sh` alone.

## The BUA entry

[`apps_x86-entry.json`](apps_x86-entry.json) is xbased's entry in BUA's `app/apps_x86.json`, as it is in BUA. It passes BUA's `check_apps_json.py`, and BUA's version tracker maps it to `crazyriddler/xbased`.
