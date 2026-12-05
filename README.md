# xbased for Batocera

Installs [xbased](https://github.com/crazyriddler/xbased), the original Xbox emulator by crazyriddler, on Batocera (x86_64). It's fully set up as a Batocera emulator.

- **F1 menu:** *xbased* opens the dashboard. *xbased Uninstall* removes it and shows the xbased icon with a red trashcan badge.
- **EmulationStation:** xbased is an emulator under **Original Xbox**, next to xemu. Games are read from `/userdata/roms/xbox`.
- **Always the newest xbased:** the installer downloads the latest release, and each boot checks for a newer one in the background.
- **No `batocera-save-overlay`:** a Batocera service puts everything back with symlinks at every boot.
- **Batocera versions:** 44 (`batocera-launch`) and 42/43 (configgen).

## Install

Connect to Batocera with SSH (user `root`, password `linux` by default) and run:

```bash
curl -L https://raw.githubusercontent.com/rmach89/Xbased-bato/main/install.sh | bash
```

Then restart EmulationStation (Main menu > Quit > Restart EmulationStation).

From a copy of this repository on the Batocera machine, run `bash install.sh` instead. It uses the files next to it rather than downloading them. Running the installer again repairs or updates the install and keeps your settings.

## Using it

- Pick xbased in **Original Xbox > Advanced options > Emulator**, either per game or for the whole system. xemu stays the default. To make xbased the default for every Xbox game:
  ```bash
  batocera-settings-set xbox.emulator xbased
  batocera-settings-set xbox.core xbased
  ```
- Supported games: `.iso`, `.xiso`, `.chd` and `.squashfs` in `/userdata/roms/xbox`. Only xbased plays CHD; xemu doesn't.
- Exit a game with **Hotkey + Start**. Hotkeys for menu, pause, save state and load state are mapped to xbased's own keys.
- Any xbased option can go in `batocera.conf` as `xbased_<option>`, for the system or for one game:
  ```
  xbox.xbased_scale=2
  xbox["Halo.iso"].xbased_crt=2
  ```
  Run `xbased --help` to see the available options.
- Settings, saves and states are kept in `/userdata/system/configs/xbased`.

## Updates

- `xbased-update` gets the newest xbased now. Add `--force` to download it again.
- Turn off the boot check with `touch /userdata/system/add-ons/xbased/no-auto-update`.
- Log: `/userdata/system/logs/xbased-update.log`

## Uninstall

Use **F1 > xbased Uninstall**, or over SSH:

```bash
curl -L https://raw.githubusercontent.com/rmach89/Xbased-bato/main/uninstall.sh | bash
```

It asks first. Your games aren't touched. Settings and saves are kept unless you choose to delete them: `-y` skips the questions and `--purge` also deletes the settings and saves.

## What's in this repository

| Path | What it does |
|---|---|
| `install.sh` | Installer: add-on files, newest xbased release, service |
| `uninstall.sh` | Runs the installed uninstaller (also works through `curl \| bash`) |
| `addon/service` | Boot service: symlinks, ES entry and the background update check |
| `addon/bin/xbased-launch` | Starts xbased (F1, ES and `/usr/bin/xbased`). Points its library at `/userdata/roms/xbox` |
| `addon/bin/xbased-update` | Downloads the newest xbased release from GitHub |
| `addon/bin/xbased-es-config` | Writes `es_systems_xbox.cfg` from Batocera's own Xbox entry, with xbased added |
| `addon/bin/xbased-make-uninstall-icon` | Puts the trashcan badge on the AppImage's icon |
| `addon/bin/xbased-uninstall`, `-gui` | The uninstaller, and the terminal it opens from F1 |
| `addon/python/v44/` | xbased emulator for `batocera-launch` (Batocera 44+), registered through an entry point |
| `addon/python/legacy/xbased/` | xbased generator for configgen (Batocera 42/43) |
| `addon/share/` | F1 menu entries and the trashcan badge |

On the Batocera machine, the add-on lives in `/userdata/system/add-ons/xbased` and the service in `/userdata/system/services/xbased`.

## License

The scripts and files in this repository are under the [MIT License](LICENSE).

xbased itself is GPL-3.0, by crazyriddler, and isn't included here: the installer downloads it from its GitHub releases.
