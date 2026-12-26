"""Small graphical actions for machines that already have KDialog installed."""
from pathlib import Path
import os
import re
import shutil
import subprocess as sp
import sys

ROOT = Path(__file__).resolve().parent
GROUPS = {
    "editor": ("Текстовый редактор Mousepad", ["mousepad"]),
    "files": ("Файловый менеджер Dolphin", ["dolphin"]),
    "network": ("Редактор сетевых подключений", ["nm-connection-editor"]),
    "phone": ("Телефон · KDE Connect", ["kdeconnect"]),
    "capture": ("Запись экрана и MangoHud", ["gpu-screen-recorder", "mangohud", "xdg-desktop-portal-hyprland"]),
    "ocr": ("Распознавание и перевод", ["tesseract", "tesseract-data-eng", "tesseract-data-rus", "dialect"]),
    "clipboard": ("История буфера", ["cliphist", "wofi"]),
    "screen": ("Настройка мониторов", ["wdisplays"]),
    "software": ("Центр приложений Discover", ["discover"]),
}


def run(*args, **kwargs):
    return sp.run(args, capture_output=True, text=True, errors="replace", **kwargs)


def dialog(*args):
    result = run("kdialog", "--title", "qCazy Shell", *args)
    if result.returncode:
        raise SystemExit(0)
    return result.stdout.rstrip("\n")


def menu(title, choices):
    return dialog("--menu", title, *(value for pair in choices for value in pair))


def install(packages):
    # Only the system package manager runs with elevated privileges.
    preview = run("/usr/bin/pacman", "-Sp", "--needed", "--print-format", "%n %v", *packages)
    if preview.returncode:
        raise ValueError("Не удалось получить список пакетов.\n"+preview.stderr[-500:])
    if not preview.stdout.strip():
        return
    if len(preview.stdout)>1200:
        import tempfile
        with tempfile.NamedTemporaryFile(mode="w", encoding="utf-8") as file:
            file.write(preview.stdout)
            file.flush()
            dialog("--textbox",file.name,"640","480")
        description=", ".join(packages)+" и зависимости из показанного списка"
    else:
        description=preview.stdout
    if not shutil.which("pkexec"):
        raise ValueError("Для установки требуется Polkit и графический агент авторизации.")
    dialog("--yesno", "Установить пакеты из настроенных репозиториев Arch?\n\n"+
           description+"\nДля продолжения потребуется системное подтверждение.")
    result = run("pkexec", "--disable-internal-agent", "/usr/bin/pacman",
                 "-S", "--needed", "--noconfirm", *packages)
    if result.returncode:
        raise ValueError("Установка отменена или недоступна. Проверь подключение и графический агент Polkit.\n"+
                         result.stderr[-500:])


def open_tool(key):
    tools = {
        "editor": ["code","kate","kwrite","gedit","gnome-text-editor","mousepad","xed","leafpad"],
        "files": ["dolphin","nautilus","thunar","nemo","pcmanfm-qt","pcmanfm","caja"],
        "software": ["pamac-manager","plasma-discover","gnome-software","octopi"],
        "network": ["nm-connection-editor"],
    }[key]
    program = next((name for name in tools if shutil.which(name)), None)
    if not program:
        install(GROUPS[key][1])
        program = next((name for name in tools if shutil.which(name)), None)
    if not program:
        raise ValueError("Приложение не найдено после установки.")
    args = [str(Path.home())] if key=="files" else []
    sp.Popen([program,*args], cwd=Path.home(), start_new_session=True)


def networks(raw):
    # nmcli escapes colons and backslashes in terse mode.
    rows = []
    for line in raw.splitlines():
        fields = [re.sub(r"\\(.)", r"\1", field) for field in
                  re.findall(r"((?:\\.|[^:\\])*)(?::|$)", line)[:-1]]
        if len(fields)!=5:
            continue
        active, signal, security, bssid, name = fields
        if not name or not re.fullmatch(r"(?:[\da-fA-F]{2}:){5}[\da-fA-F]{2}", bssid):
            continue
        rows.append((bssid, name, security, signal, active=="*"))
    return rows


def wifi():
    radio = run("nmcli","radio","wifi",env=dict(os.environ,LC_ALL="C"))
    if radio.returncode:
        raise ValueError("NetworkManager недоступен. Проверь, включена ли служба сети.")
    if radio.stdout.strip()=="disabled":
        dialog("--yesno","Включить Wi-Fi?")
        if run("nmcli","radio","wifi","on").returncode:
            raise ValueError("Не удалось включить Wi-Fi. Проверь режим полёта.")
    while True:
        scan = run("nmcli","-t","-f","IN-USE,SIGNAL,SECURITY,BSSID,SSID",
                   "device","wifi","list","--rescan","yes",timeout=25)
        rows = networks(scan.stdout)
        choices = [(str(i),f'{"✓ " if active else ""}{name}   ·   {signal}%   ·   {sec or "Открытая"}')
                   for i,(_,name,sec,signal,active) in enumerate(rows)]
        choices += [("refresh","Обновить список"),("edit","Профили сети и дополнительные настройки"),
                    ("off","Выключить Wi-Fi")]
        choice = menu("Выбери сеть" if rows else "Сети не найдены. Проверь адаптер Wi-Fi.", choices)
        if choice=="refresh":
            continue
        if choice=="edit":
            return open_tool("network")
        if choice=="off":
            dialog("--yesno","Отключить Wi-Fi на компьютере?")
            if run("nmcli","radio","wifi","off").returncode:
                raise ValueError("Не удалось выключить Wi-Fi.")
            return
        bssid, _, security, _, active = rows[int(choice)]
        if active:
            return dialog("--msgbox","Эта сеть уже подключена.")
        if "802.1X" in security:
            return open_tool("network")
        if not security or security=="--":
            dialog("--yesno","Подключиться к открытой сети без пароля?")
        cmd = ["device","wifi","connect",bssid]
        # Try saved secrets first. Never pass a password through argv or the log.
        result = run("nmcli","--wait","12",*cmd,input="",timeout=18)
        if result.returncode and security and security!="--":
            password = dialog("--password","Пароль выбранной сети Wi-Fi")
            if not password:
                return
            result = run("nmcli","--ask","--wait","25",*cmd,input=password+"\n",timeout=32)
        if result.returncode:
            raise ValueError("Не удалось подключиться. Проверь пароль или открой профили сети.")
        return dialog("--msgbox","Подключение установлено.")


def main(key):
    if key=="wifi":
        wifi()
    elif key=="packages":
        choice = menu("Дополнительные приложения", [(k,v[0]) for k,v in GROUPS.items()])
        install(GROUPS[choice][1])
        dialog("--msgbox","Готово. Программы доступны в системе.")
    elif key in ("bindings","timer"):
        result = run("bash",str(ROOT/"setup.sh"),key,"--gui")
        note = (result.stdout+result.stderr).strip()
        if result.returncode:
            raise ValueError(note[-900:] or "Действие не выполнено.")
        if note:
            dialog("--msgbox",note[-900:])
    elif key=="help":
        dialog("--textbox", str(ROOT.parent/"README.md"),"850","650")
    else:
        open_tool(key)


if __name__=="__main__":
    try:
        main(sys.argv[1])
    except (ValueError,OSError,sp.SubprocessError) as error:
        dialog("--error",str(error))
