# Adding xbased to Batocera Unofficial Add-ons (BUA)

xbased is set up as a BUA add-on. Its files stay in this repository, the way RGSX's do, so updates here reach BUA users without another BUA change. Once the entry below is in BUA's app list, xbased shows in the BUA menu under **Game Utilities**. From there it installs, uninstalls and shows as installed, and BUA Doctor can check and repair it.

## The entry

[`apps_x86.json`](apps_x86-entry.json) is xbased's entry for BUA's `app/apps_x86.json`, and passes BUA's own check (`.github/scripts/check_apps_json.py`). xbased is x86_64 only, so it isn't added to the arm64 list.

```json
{
  "name": "xbased",
  "description": "xbased Original Xbox emulator - selectable alongside xemu in EmulationStation, plays CHD too.",
  "categories": [
    "Game Utilities"
  ],
  "install": "curl -L https://github.com/rmach89/Xbased-bato/raw/main/xbased/xbased.sh | bash",
  "uninstall": "curl -Ls https://github.com/rmach89/Xbased-bato/raw/main/xbased/xbased_uninstall.sh | bash",
  "logo": "https://raw.githubusercontent.com/crazyriddler/xbased/main/native/app/win/icon256.png"
}
```

## Sending it to BUA

1. Fork https://github.com/batocera-unofficial-addons/batocera-unofficial-addons
2. In your fork, edit `app/apps_x86.json` and paste the entry into the `"apps"` list, after the `Riverhorse` entry. Add a comma after Riverhorse's closing `}`.
3. Optionally, add a line at the top of the `"changelog"` text in the same file:
   `- Added xbased - Original Xbox emulator, selectable alongside xemu for Xbox games (Batocera 42 to 44)`
4. Open a pull request. BUA asks for evidence that an add-on works, so include a photo or video of xbased in the F1 menu and of a game started from EmulationStation with xbased chosen.

## How it fits BUA's conventions

| BUA convention | xbased |
|---|---|
| `<name>/<name>.sh` and `<name>/<name>_uninstall.sh` | `xbased/xbased.sh` and `xbased/xbased_uninstall.sh`. BUA Doctor finds the installer through this path when it needs to reinstall |
| Add-on folder `/userdata/system/add-ons/<name>` | `/userdata/system/add-ons/xbased`, so BUA sees it as installed |
| Scripts run without anyone at the keyboard | Neither script asks anything unless given `--ask` (the F1 uninstaller does) |
| `bin/` linked into `/usr/bin` by BUA's `symlink_manager` | `bin/` holds only the `xbased` and `xbased-update` commands, which the xbased service links the same way |
| Emulators for Batocera 44 in Python's per-user folder, registered through `batocera_launch.emulators` | `launch/`, linked into `~/.local/lib/python3.*/site-packages` |
| Generators for Batocera 42/43 in `add-ons/<name>/generator`, found through BUA's `usercustomize.py` | `generator/xbased`. The installer adds BUA's hook if it's missing |
| Shared `es_systems_<system>.cfg` with only the parts an add-on changes | `es_systems_xbox.cfg`: xbased is added to the emulators, and other add-ons' entries are kept on install and uninstall |
| `es_features_<name>.cfg` for the emulator's ES options | `es_features_xbased.cfg` |
| Uninstall keeps settings and saves | Kept in `/userdata/system/configs/xbased` unless `--purge` |
| Restart EmulationStation after install and uninstall | Done, unless `XBASED_NO_ES_RESTART=1` |
| BUA Doctor checks | Passes: F1 entries, service, emulator registration (44 and 43), ES files, old-Python leftovers |
| `bua_history.json` | Also updated when xbased is installed or removed over SSH, so BUA's list stays right |

The xbased service (`/userdata/system/services/xbased`) puts the F1 entries, the commands and the emulator registration back with symlinks at every boot, including after a Batocera update moves to a new Python. It doesn't need BUA's `custom_service_handler` or `custom.sh`, which Batocera 43+ no longer runs by itself.
