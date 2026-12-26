"""Install or update the shell without a terminal, leaving authentication to Polkit."""
from pathlib import Path
import subprocess


def dialog(kind, message):
    return subprocess.run(["kdialog", "--title", "qCazy Shell", kind, message]).returncode


def main():
    root = Path(__file__).resolve().parent
    updating = (Path.home()/".local/share/qcazy-shell/control").is_file()
    prompt = ("Обновить qCazy Shell? Заверши запись экрана. Оболочка перезапустится. "
              "Предыдущая папка сохранится отдельно. Настройки останутся на месте."
              if updating else
              "Установить qCazy Shell в домашнюю папку и запустить без автозагрузки? "
              "Установка недостающих пакетов потребует отдельного подтверждения.")
    if dialog("--yesno", "qCazy Shell 1.1.3\n\n"+prompt):
        return
    command = ["bash","update.sh"] if updating else ["bash","install.sh","--gui"]
    job = subprocess.run(command, cwd=root, capture_output=True, text=True, errors="replace")
    if job.returncode:
        dialog("--error", "Операция отменена или недоступна.\n"+(job.stdout+job.stderr)[-1500:])
    else:
        dialog("--msgbox", "Готово. Для подключения нажми Wi-Fi. Другие программы можно установить "
               "в разделе «Инструменты».\n\nАвтозапуск доступен в «Виджеты и док» → «Клавиши и автозапуск».")


if __name__ == "__main__":
    main()
