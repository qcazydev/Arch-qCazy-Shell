#!/usr/bin/env bash
set -e
umask 077
cd -- "$(dirname -- "$0")"
dir="$HOME/.local/share/qcazy-shell"
if (( EUID==0 )); then echo 'Не запускай установщик через sudo.'; exit 1; fi
if [[ -z "$WAYLAND_DISPLAY" || -z "$HYPRLAND_INSTANCE_SIGNATURE" ]]; then
    echo "Запусти в терминале из своего рабочего стола Hyprland после установки Arch."; exit 1
fi
if [[ -e "$dir" || -L "$dir" ]]; then
    echo "Для обновления с 1.0.0 используй bash update.sh. Ничего не перезаписано. Запуск: bash ~/.local/share/qcazy-shell/control start"; exit 1
fi
pkgs=(quickshell python qt6-declarative qt6-wayland noto-fonts ttf-jetbrains-mono-nerd kitty xdg-utils mousepad
    wireplumber pipewire-pulse playerctl cava dunst blueman pavucontrol networkmanager grim slurp wl-clipboard hyprlock kdialog)
# Respect configured desktop applications; provide fallbacks on fresh installations.
if ! xdg-mime query default inode/directory 2>/dev/null | grep -q '[.]desktop$'; then
    pkgs+=(dolphin)
fi
if ! xdg-settings get default-web-browser 2>/dev/null | grep -q '[.]desktop$'; then
    pkgs+=(firefox)
fi
missing=()
for pkg in "${pkgs[@]}"; do pacman -Q "$pkg" &>/dev/null || missing+=("$pkg"); done
if (( ${#missing[@]} )); then
    printf "Нужны пакеты из репозиториев Arch: %s\n" "${missing[*]}"
    if [[ ${1:-} == --gui ]]; then
        python -c 'from extras.desktop import install; import sys; install(sys.argv[1:])' "${missing[@]}"
        for pkg in "${missing[@]}"; do pacman -Q "$pkg" &>/dev/null || exit 1; done
    else
        read -rp "Показать транзакцию pacman и установить их? [y/N] " choice
        [[ "$choice" = y || "$choice" = Y ]] || exit 1
        sudo pacman -S --needed "${missing[@]}"
    fi
fi
mkdir -p "$HOME/.local/share"
mkdir "$dir"
cp -R shell extras control README.md "$dir/"
if [[ -f docs/guide.md ]]; then cp docs/guide.md "$dir/README.md"; fi
chmod 700 "$dir/control"
chmod 700 "$dir/extras/island-notify"
echo "Пробный запуск. Автозагрузка пока выключена. Шестерёнка справа открывает настройки."
bash "$dir/control" start
printf '\nДля остановки: bash ~/.local/share/qcazy-shell/control stop\n'
echo 'Чтобы подключить тему и сочетания клавиш, запусти позже:'
echo 'bash ~/.local/share/qcazy-shell/control enable'
