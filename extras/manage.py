"""Install one delimited fragment. Keep any unrelated Hyprland edits."""
from pathlib import Path
import os, shutil, sys, tempfile, subprocess, time

base=Path(__file__).resolve().parent
folder=Path(os.environ.get("XDG_CONFIG_HOME") or Path.home()/".config")/"hypr"
saved=base.parent/".managed-path"
def stop(message):raise SystemExit(message)
def atomic(path,data):
    if path.is_symlink() or not path.is_file() or path.stat().st_nlink>1:
        stop("Конфиг отсутствует или является ссылкой. Автоправка отменена.")
    with tempfile.NamedTemporaryFile(dir=path.parent,delete=False) as out:
        out.write(data)
    shutil.copymode(path,out.name)
    os.replace(out.name,path)
def backup(path):
    dest=Path.home()/'.local/state/qcazy-black-1'/str(time.time_ns())
    dest.mkdir(parents=True,mode=0o700)
    shutil.copy2(path,dest/path.name)
    print("Копия:",dest/path.name)
def ctl(cmd):
    try:
        job=subprocess.run(["hyprctl",cmd],text=True,capture_output=True,timeout=6)
    except (OSError,subprocess.TimeoutExpired):return None
    return job.stdout.strip() if job.returncode==0 else None
def enable():
    files=[f for f in (folder/'hyprland.lua',folder/'hyprland.conf') if f.is_file()]
    if saved.exists():stop("Уже включено. Для отката используй disable.")
    if len(files)!=1:stop("Ожидался один основной hyprland.conf или hyprland.lua. Конфиг не менялся. См. README.")
    path=files[0]
    old=path.read_bytes()
    if b'QC-BLACK' in old:stop('Уже найден блок QC-BLACK. Повторно не добавлен.')
    if ctl('configerrors')!='':stop('Проверь hyprctl configerrors до включения. Автозагрузка не изменена.')
    backup(path)
    patch=(base/('theme'+path.suffix)).read_bytes()
    new=old+b'\n'+patch
    saved.write_text(str(path))
    try:
        atomic(path,new)
    except BaseException:
        saved.unlink()
        raise
    time.sleep(.5)
    status=ctl("reload")
    time.sleep(.6)
    err=ctl('configerrors')
    if status is None or err!='':
        if path.read_bytes()==new:
            atomic(path,old)
            saved.unlink()
            ctl("reload")
            stop("Hyprland не подтвердил конфиг. Восстановлен исходный файл. "+str(err))
        stop("Конфиг изменился параллельно, проверь его вручную. "+str(err))
    print("Готово. Win+A открывает панель, Win+Space запускает поиск.")
def disable():
    if not saved.exists():return
    path=Path(saved.read_text())
    old=path.read_bytes()
    marker=b'--' if path.suffix=='.lua' else b'#'
    a=b'\n'+marker+b' QC-BLACK BEGIN\n'
    b=marker+b' QC-BLACK END\n'
    if old.count(a)!=1 or old.count(b)!=1 or old.index(a)>old.index(b):
        stop('Границы блока изменены. Проверь конфиг вручную. Копии в ~/.local/state/qcazy-black-1.')
    backup(path)
    atomic(path,old[:old.index(a)]+old[old.index(b)+len(b):])
    saved.unlink()
    ctl('reload')
    print("Блок QC-BLACK убран.")
if __name__=='__main__':
    if sys.argv[1]=='enable':enable()
    elif sys.argv[1]=='disable':disable()
