#!/usr/bin/env bash
set -eu
umask 077
cd -- "$(dirname -- "$0")"
cfg="$HOME/.config"
if [[ -n "${XDG_CONFIG_HOME:-}" ]]; then cfg="$XDG_CONFIG_HOME"; fi
unit="$cfg/systemd/user"
gui=${2:-}
check(){
    if [[ $gui == --gui ]]; then
        kdialog --title "qCazy Shell" --yesno "$1" || exit 0
        return
    fi
    read -rp "$1 [y/N] " choice
    [[ "$choice" = y || "$choice" = Y ]] || exit 0
}
put(){
    mkdir -p "$unit"
    if [[ -e "$unit/$1" || -L "$unit/$1" ]]; then
        cmp -s "units/$1" "$unit/$1" || { echo "Уже существует другой файл $unit/$1"; exit 1; }
    else
        ( set -C; cat "units/$1" >"$unit/$1" )
    fi
}
case "$1" in
    bindings)
        if [[ -f ../.managed-path ]]; then
            check 'Убрать блок оформления и автозапуска из Hyprland и остановить панель?'
            bash ../control disable
        else
            preset=$(kdialog --menu 'Оформление окон, автозапуск и сочетания' classic 'Клавиша Win' alt 'Win + Alt' none 'Без новых клавиш') || exit 0
            layout=$(kdialog --menu 'Раскладки' keep 'Оставить как есть' ru 'Английская и русская, Alt + Shift') || exit 0
            check 'Подключить тему с резервной копией конфигурации Hyprland?'
            bash ../control enable "$preset" "$layout"
        fi;;
    timer)
        if systemctl --user is-enabled --quiet qcazy-shell-backup.timer; then
            check 'Отключить ежедневные копии?'
            systemctl --user disable --now qcazy-shell-backup.timer
            echo "Расписание отключено."
        else
            [[ -f "$cfg/qcazy-shell/backup.json" ]] || { echo 'Сначала выбери папку резервных копий.'; exit 1; }
            check 'Включить копирование каждый день в 04:00? Пропущенная копия возможна при входе. Архивы без шифрования и автоматической очистки.'
            put qcazy-shell-backup.service
            put qcazy-shell-backup.timer
            systemctl --user daemon-reload
            systemctl --user enable --now qcazy-shell-backup.timer
            echo "Расписание включено."
        fi;;
    packages) exec python desktop.py packages;;
    *) exit 2;;
esac
