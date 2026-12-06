"""xbased as a Batocera emulator (configgen / emulatorlauncher, Batocera 42 and 43).

configgen finds it by name: emulator "xbased" -> generators/xbased/xbasedGenerator.py.
The xbased add-on's service symlinks this folder into configgen at boot.
"""

from __future__ import annotations

from pathlib import Path

from ... import Command
from ...controller import generate_sdl_game_controller_config
from ..Generator import Generator

LAUNCHER = Path('/userdata/system/add-ons/xbased/launcher')
IMAGES = ('.iso', '.xiso', '.chd')


def game_path(rom: Path) -> Path:
    rom = Path(rom)
    if rom.is_dir() and not (rom / 'default.xbe').exists():
        for ext in IMAGES:
            found = sorted(rom.rglob(f'*{ext}'))
            if found:
                return found[0]
    return rom


def options(config) -> list[str]:
    opts = ['fullscreen=1']
    for key in sorted(config):
        if isinstance(key, str) and key.startswith('xbased_') and len(key) > 7:
            value = str(config.get(key, '') or '').strip()
            if value:
                opts.append(f'{key[7:]}={value}')
    return opts


class XbasedGenerator(Generator):

    def generate(self, system, rom, playersControllers, metadata, guns, wheels, gameResolution):
        command = [LAUNCHER, game_path(rom), *options(system.config)]
        environment = {
            'SDL_GAMECONTROLLERCONFIG': generate_sdl_game_controller_config(playersControllers),
            'XBASED_FROM_ES': '1',
            'SDL_JOYSTICK_HIDAPI': '0',
        }
        return Command.Command(array=command, env=environment)

    def getHotkeysContext(self):
        return {
            'name': 'xbased',
            'keys': {
                'exit': ['KEY_LEFTALT', 'KEY_F4'],
                'menu': 'KEY_F1',
                'pause': 'KEY_F2',
                'save_state': 'KEY_F5',
                'restore_state': 'KEY_F8',
                'fastforward': 'KEY_TAB',
            },
        }
