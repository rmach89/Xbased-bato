"""xbased as a Batocera emulator (batocera-launch, Batocera 44 and newer).

Registered through the batocera_launch.emulators entry point. The xbased
add-on's service symlinks this package into Python's site-packages at boot.
"""

from __future__ import annotations

from pathlib import Path
from typing import Final

from batocera_common.dataclasses import cached_dataclass, cached_property
from batocera_launch import Command, Emulator, HotkeysContext

_LAUNCHER: Final = Path('/userdata/system/add-ons/xbased/launcher')
_IMAGES: Final = ('.iso', '.xiso', '.chd')


def game_path(rom: Path) -> Path:
    """A disc image, or a folder with default.xbe (squashfs games are folders)."""
    if rom.is_dir() and not (rom / 'default.xbe').exists():
        for ext in _IMAGES:
            found = sorted(rom.rglob(f'*{ext}'))
            if found:
                return found[0]
    return rom


def options(config) -> list[str]:
    """fullscreen, plus any batocera.conf key xbased_<option> passed as <option>=<value>."""
    opts = ['fullscreen=1']
    for key in sorted(config):
        if isinstance(key, str) and key.startswith('xbased_') and len(key) > 7:
            value = str(config.get(key) or '').strip()
            if value:
                opts.append(f'{key[7:]}={value}')
    return opts


def game_ratio(get) -> float:
    """The picture's shape, for Batocera's bezels: 16:9 when it's set to 16:9 or
    stretched, or left to the game with the console set to widescreen."""
    aspect = get('xbased_aspect') or 'auto'
    if aspect in ('16:9', 'stretch') or (aspect == 'auto' and get('xbased_widescreen') == '1'):
        return 16 / 9
    return 4 / 3


@cached_dataclass
class Xbased(Emulator):
    needs_sdl_game_controller_config = True

    @cached_property
    def hotkeygen_context(self) -> HotkeysContext:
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

    @cached_property
    def in_game_ratio(self) -> float:
        return game_ratio(lambda key: self.config.get_str(key))

    async def configure(self) -> Command:
        return Command(
            [_LAUNCHER, game_path(Path(self.rom)), *options(self.config)],
            env={'XBASED_FROM_ES': '1', 'SDL_JOYSTICK_HIDAPI': '0'},
        )
