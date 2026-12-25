#!/usr/bin/env bash
set -eu
umask 077
cd -- "$(dirname -- "$0")"
cfg="$HOME/.config"
if [[ -n "${XDG_CONFIG_HOME:-}" ]]; then cfg="$XDG_CONFIG_HOME"; fi
unit="$cfg/systemd/user"
check(){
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
        if systemctl --user is-enabled --quiet qcazy-backup.timer; then
            check 'Отключить ежедневные копии?'
            systemctl --user disable --now qcazy-backup.timer
        else
            [[ -f "$cfg/qcazy-black-3/backup.json" ]] || { echo 'Сначала выбери папку резервных копий.'; exit 1; }
            echo 'В 04:00 по местному времени. Пропущенный запуск возможен при входе.'
            echo 'Архивы содержат файлы целиком, без шифрования и автоматической очистки.'
            check 'Включить ежедневные копии в systemd пользователя?'
            put qcazy-backup.service
            put qcazy-backup.timer
            systemctl --user daemon-reload
            systemctl --user enable --now qcazy-backup.timer
        fi;;
    mcsetup)
        command -v java >/dev/null || { echo 'Сначала установи Java, подходящую для версии сервера.'; exit 1; }
        [[ -f "$HOME/Minecraft/server/server.jar" ]] || { echo 'Положи свой проверенный сервер в ~/Minecraft/server/server.jar. См. README.'; exit 1; }
        cat units/qcazy-minecraft.service
        check 'Создать службу пользователя без запуска и без автозагрузки?'
        put qcazy-minecraft.service
        systemctl --user daemon-reload
        echo 'Готово. Открой вкладку «Серверы» ещё раз.';;
    packages)
        echo '1. Android · KDE Connect'
        echo '2. Запись экрана и MangoHud'
        echo '3. OCR и перевод'
        echo '4. История буфера'
        echo '5. Экран'
        echo '6. Prism Launcher'
        read -rp 'Номер группы, Enter для выхода > ' n
        case "$n" in
            1) list=(kdeconnect);;
            2) list=(gpu-screen-recorder mangohud xdg-desktop-portal-hyprland);;
            3) list=(tesseract tesseract-data-eng tesseract-data-rus dialect);;
            4) list=(cliphist wofi);;
            5) list=(wdisplays);;
            6) list=(prismlauncher);;
            *) exit 0;;
        esac
        printf 'Пакеты из официальных репозиториев Arch  %s\n' "${list[*]}"
        check 'Показать транзакцию pacman?'
        sudo pacman -S --needed "${list[@]}";;
    *) exit 2;;
esac
