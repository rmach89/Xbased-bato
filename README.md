# xbased for Batocera

Installs [xbased](https://github.com/crazyriddler/xbased), the original Xbox emulator by crazyriddler, on Batocera (x86_64). It's fully set up as a Batocera emulator.

- **F1 menu:** *xbased* opens the dashboard. *xbased Uninstall* removes it and shows the xbased icon with a red trashcan badge.
- **EmulationStation:** xbased is an emulator under **Original Xbox**, next to xemu. Games are read from `/userdata/roms/xbox`.
- **Always the newest xbased:** the installer downloads the latest release, and each boot checks for a newer one in the background.
- **No `batocera-save-overlay`:** a Batocera service puts everything back with symlinks at every boot.
- **Batocera versions:** 44 (`batocera-launch`) and 42/43 (configgen).
- **Batocera Unofficial Add-ons (BUA):** BUA has its own version of xbased, kept in BUA's repository (pull request open). This standalone version shares EmulationStation's files with BUA add-ons and passes BUA Doctor. Install one version or the other, not both: see [`bua/`](bua/README.md).

## Install

Connect to Batocera with SSH (user `root`, password `linux` by default) and run:

```bash
curl -L https://raw.githubusercontent.com/rmach89/Xbased-bato/main/install.sh | bash
```

EmulationStation restarts by itself at the end so the new emulator shows up.

Once the BUA version is in BUA, you can install it instead from the BUA menu under **Game Utilities > xbased**. See [`bua/`](bua/README.md) for how the two versions differ, and uninstall this one first.

From a copy of this repository on the Batocera machine, run `bash install.sh` instead. It uses the files next to it rather than downloading them. Running the installer again repairs or updates the install and keeps your settings.

## Using it

- Pick xbased in **Original Xbox > Advanced options > Emulator**, either per game or for the whole system. xemu stays the default. To make xbased the default for every Xbox game:
  ```bash
  batocera-settings-set xbox.emulator xbased
  batocera-settings-set xbox.core xbased
  ```
- Supported games: `.iso`, `.xiso`, `.chd` and `.squashfs` in `/userdata/roms/xbox`. Only xbased plays CHD; xemu doesn't.
- When xbased is the chosen emulator, its options appear in the same Advanced options menu: internal resolution, aspect ratio, upscaling (bilinear or FSR), FXAA, downsampling, shader compilation, frame rate unlock and limit, online mode, console language and network.
- Exit a game with **Hotkey + Start**. Hotkeys for menu, pause, save state and load state are mapped to xbased's own keys.
- Any xbased option, including ones not in the menu, can go in `batocera.conf` as `xbased_<option>`, for the system or for one game:
  ```
  xbox.xbased_scale=2
  xbox["Halo.iso"].xbased_crt=2
  ```
  Run `xbased --help` to see the available options.
- Settings, saves and states are kept in `/userdata/system/configs/xbased`.

## Updates

- `bash /userdata/system/add-ons/xbased/scripts/update.sh` gets the newest xbased now. Add `--force` to download it again.
- Turn off the boot check with `touch /userdata/system/add-ons/xbased/no-auto-update`.
- Log: `/userdata/system/logs/xbased-update.log`

## Uninstall

Use **F1 > xbased Uninstall**, or over SSH:

```bash
curl -L https://raw.githubusercontent.com/rmach89/Xbased-bato/main/uninstall.sh | bash
```

From F1 or a terminal it asks first; run from a script, it doesn't. Your games aren't touched, and settings and saves are kept unless you choose to delete them: `-y` skips the questions and `--purge` also deletes the settings and saves.

## What's in this repository

| Path | What it does |
|---|---|
| `install.sh`, `uninstall.sh` | One-line install and uninstall. They run the scripts in `xbased/` |
| `xbased/xbased.sh` | The installer: add-on files, newest xbased release, service |
| `xbased/xbased_uninstall.sh` | The uninstaller. `--ask` asks first, `--purge` deletes saves too |
| `xbased/service` | Boot service: symlinks for F1, emulator and ES options, the Xbox system entry, and the update check |
| `xbased/launcher` | Starts xbased (F1 and ES). It sits next to the AppImage in the add-on folder and points xbased's library at `/userdata/roms/xbox` |
| `xbased/scripts/update.sh` | Downloads the newest xbased release from GitHub |
| `xbased/launch/` | xbased emulator for `batocera-launch` (Batocera 44+), registered through an entry point |
| `xbased/generator/xbased/` | xbased generator for configgen (Batocera 42/43), found through BUA's Python hook |
| `xbased/scripts/` | Updater, ES Xbox entry, uninstaller icon, F1 uninstaller terminal, fallback Python hook |
| `xbased/extra/` | F1 menu entries, ES options (`es_features_xbased.cfg`) and the trashcan badge |
| `bua/` | How this version differs from BUA's, and xbased's entry in BUA's app list |

On the Batocera machine:

| What | Where |
|---|---|
| xbased (`xbased.AppImage`) and its `launcher` | `/userdata/system/add-ons/xbased/`, side by side in the root of the add-on folder |
| The rest of the add-on (`scripts/`, `launch/`, `generator/`, `extra/`) | Also under `/userdata/system/add-ons/xbased/` |
| The service | `/userdata/system/services/xbased` |
| Settings, saves and states | `/userdata/system/configs/xbased/` |

Nothing goes in `/usr/bin` or any other `bin/` folder.

## License

The scripts and files in this repository are under the [MIT License](LICENSE).

xbased itself is GPL-3.0, by crazyriddler, and isn't included here: the installer downloads it from its GitHub releases.
