# xbased in Batocera Unofficial Add-ons (BUA)

BUA has its own version of xbased, kept in BUA's repository in an `xbased/` folder. The pull request adding it is open from the `add-xbased` branch of [rmach89/batocera-unofficial-addons](https://github.com/rmach89/batocera-unofficial-addons/tree/add-xbased). Once it's merged, install xbased from the BUA menu under **Game Utilities > xbased**.

BUA only accepts add-ons whose files and links are in its own repository, so the BUA version is a separate copy of this add-on, following BUA's conventions. The emulator itself is the same, and so is where your settings and saves live.

## How the two versions differ

| | This repository (standalone) | BUA version |
|---|---|---|
| Install | `install.sh` over SSH | BUA menu, Game Utilities > xbased |
| Files and links | This repository | BUA's repository (`xbased/`) |
| How xbased starts | `bin/xbased` in the add-on folder, also linked as the `xbased` command | `launcher` in the root of `add-ons/xbased`, next to the AppImage |
| Kept working at boot | The `xbased` Batocera service, with symlinks | BUA's way: F1 entries restored through `custom.sh` (run by BUA's `custom_service_handler`), emulator files written into Python's per-user folder |
| xbased updates | Newest release checked at every boot, or `xbased-update` | BUA's Updater, and xbased's own built-in updater |
| After a Batocera update moves to a new Python | The service relinks the emulator by itself | BUA Doctor finds it and reinstalls xbased |

Both versions give you:
- xbased next to xemu under Original Xbox, with xbased's own options
- CHD for xbased only
- the F1 entries, including the uninstaller with the red trashcan badge
- settings and saves in `/userdata/system/configs/xbased`

## Use one or the other

Both versions install to `/userdata/system/add-ons/xbased`, so install only one. To switch from this standalone version to the BUA version, uninstall this one first. Your settings and saves are kept:

```bash
curl -L https://raw.githubusercontent.com/rmach89/Xbased-bato/main/uninstall.sh | bash
```

Otherwise this version's service keeps putting its own links back at every boot.

## The BUA entry

[`apps_x86-entry.json`](apps_x86-entry.json) is xbased's entry in BUA's `app/apps_x86.json`, as it is in the pull request. It passes BUA's `check_apps_json.py`, and BUA's version tracker maps it to `crazyriddler/xbased`.
