# Fallback Python hook for Batocera 42/43 (configgen), used only when BUA's
# own usercustomize.py can't be downloaded. Like BUA's, it lets configgen
# find the generators that add-ons keep in /userdata/system/add-ons/*/generator.
import os

try:
    import configgen.generators as _generators

    _root = '/userdata/system/add-ons'
    for _name in sorted(os.listdir(_root)) if os.path.isdir(_root) else []:
        _dir = os.path.join(_root, _name, 'generator')
        if os.path.isdir(_dir) and _dir not in _generators.__path__:
            _generators.__path__.append(_dir)
except Exception:
    pass
