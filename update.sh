#!/usr/bin/env bash
# Run from the unpacked release in a Hyprland terminal.
set -euo pipefail
umask 077
cd -- "$(dirname -- "$0")"
app="$HOME/.local/share/qcazy-shell"
if (( EUID == 0 )) || [[ -z ${WAYLAND_DISPLAY:-} || -z ${HYPRLAND_INSTANCE_SIGNATURE:-} ]]; then
    echo "Запусти без sudo в Hyprland."; exit 1
fi
if [[ -L $app || ! -f $app/control || ! -f $app/shell/shell.qml || $app -ef . ]]; then
    echo "Запусти из распакованного архива. Для первой установки используй bash install.sh."; exit 1
fi
grep -Eq 'qcazy-shell-1\.([01]\.0|1\.[12]-preview|1\.2)' "$app/control" || {
    echo "Обновление предназначено для qCazy Shell 1.0.0, 1.1.0, 1.1.1-preview и 1.1.2-preview, а также 1.1.2."; exit 1
}
command -v qs >/dev/null
test -f extras/desktop.py
test -f shell/AppMenu.qml
test -f shell/WindowGroups.qml
test -f shell/DockPreview.qml
test -f shell/WindowCapture.qml
test -f shell/TaskManager.qml
test -f shell/tasks.py
test -f shell/AppIcon.qml
test -f shell/Island.qml
test -f shell/notifications.py
exec 9>"$app.update.lock"
flock -n 9 || exit 1
stage=$(mktemp -d "$app.update.XXXXXXXX")
echo "Копия предыдущей версии будет в $stage/previous"
mkdir "$stage/new"
cp -a shell extras control "$stage/new/"
cp docs/guide.md "$stage/new/README.md"
chmod 700 "$stage/new/control" "$stage/new/extras/island-notify"
if [[ -f $app/.managed-path ]]; then cp -a "$app/.managed-path" "$stage/new/"; fi
ping_shell() { timeout 3 qs -p "$app/shell/shell.qml" ipc call qcazy ping 9>&-; }
stop_shell() {
    bash "$app/control" stop 9>&-
    for _ in {1..30}; do
        if ! ping_shell >/dev/null 2>&1; then return 0; fi
        sleep .2
    done
    echo "Не удалось остановить оболочку."; return 1
}
stop_shell
restore() {
    trap - EXIT
    if [[ -d $stage/previous ]]; then
        if [[ -d $app ]]; then
            stop_shell || exit 1
            mv -T "$app" "$stage/failed"
        fi
        mv -T "$stage/previous" "$app"
        echo "Возвращена предыдущая версия."
        bash "$app/control" start 9>&-
    fi
    exit 1
}
trap restore EXIT
mv -T "$app" "$stage/previous"
mv -T "$stage/new" "$app"
bash "$app/control" start 9>&-
sleep 1
[[ $(ping_shell) == qcazy-shell-1.1.3 ]]
trap - EXIT
echo "qCazy Shell 1.1.3 запущена."
