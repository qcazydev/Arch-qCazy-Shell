"""User-selected Dunst styling. Never edit the user's main dunstrc."""
from pathlib import Path
import os

STYLE = '''# qCazy Shell
[global]
    origin = bottom-right
    offset = (18, 30)
    width = 356
    notification_limit = 3
    gap_size = 10
    corner_radius = 18
    frame_width = 1
    padding = 16
    horizontal_padding = 18
    font = Noto Sans 10
    max_icon_size = 38
    format = "<b>%a</b>\\n%s"

[urgency_low]
    background = "#141416"
    foreground = "#d4d4d8"
    frame_color = "#39393d"
    timeout = 4

[urgency_normal]
    background = "#101012"
    foreground = "#fafafa"
    frame_color = "#505055"
    timeout = 6

[urgency_critical]
    background = "#181215"
    foreground = "#ffffff"
    frame_color = "#ffadad"
    timeout = 0
'''.encode()


def location():
    config = Path(os.getenv("XDG_CONFIG_HOME") or Path.home()/".config")
    return config/"dunst/dunstrc.d/95-qcazy.conf"


def enabled():
    path = location()
    try:
        return not path.is_symlink() and path.is_file() and path.read_bytes() == STYLE
    except OSError:
        return False


def apply(enable, run):
    path = location()
    if path.is_symlink() or (path.exists() and not enabled()):
        raise ValueError("Файл 95-qcazy.conf изменён вручную")
    if enable == enabled():
        return
    if enable:
        path.parent.mkdir(parents=True, exist_ok=True)
        with path.open('xb') as f:
            f.write(STYLE)
    else:
        path.unlink()
    if run("dunstctl", "reload", timeout=4) is None:
        if enable and enabled():
            path.unlink()
        elif not enable:
            with path.open('xb') as f:
                f.write(STYLE)
        run("dunstctl", "reload", timeout=4)
        raise ValueError("Проверь, запущен ли Dunst")
    if enable:
        run("dunstify", "-a", "qCazy Shell", "Уведомления включены")
