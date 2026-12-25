"""Install one delimited fragment. Keep any unrelated Hyprland edits."""
from pathlib import Path
import json, os, shutil, sys, tempfile, subprocess, time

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
    dest=Path.home()/'.local/state/qcazy-black-3'/str(time.time_ns())
    dest.mkdir(parents=True,mode=0o700)
    shutil.copy2(path,dest/path.name)
    print("Копия:",dest/path.name)
def ctl(cmd):
    try:
        job=subprocess.run(["hyprctl",cmd],text=True,capture_output=True,timeout=6)
    except (OSError,subprocess.TimeoutExpired):return None
    return job.stdout.strip() if job.returncode==0 else None
BINDINGS=[
    ("SUPER","A","drawer"),("SUPER","Z","focus"),("SUPER SHIFT","Z","zen"),
    ("SUPER","space","find"),("SUPER","I","island"),("SUPER","Return","term"),
    ("SUPER","S","servers"),("SUPER","N","events"),("SUPER","V","clip"),
    ("SUPER","T","ocr"),("SUPER","G","translator"),("SUPER","F2","settings"),
    ("SUPER","Q","scratch"),("CTRL SHIFT","Escape","tasks"),("SUPER SHIFT","R","record"),
    ("SUPER SHIFT","F10","saveclip"),("SUPER SHIFT","F9","replay"),("SUPER","F8","gaming")]
def fragment(suffix,preset,layout):
    lua=suffix==".lua"
    raw=(base/("theme"+suffix)).read_text()
    content=raw.partition("    for key," if lua else "bind =")[0]
    if layout=="ru":
        content+=('    hl.config({input={kb_layout="us,ru",kb_options="grp:alt_shift_toggle"}})\n' if lua
            else 'input {\n    kb_layout = us,ru\n    kb_options = grp:alt_shift_toggle\n}\n')
    occupied=set()
    if preset!="none":
        try:
            job=subprocess.run(["hyprctl","-j","binds"],capture_output=True,timeout=5,text=True)
            if job.returncode==0 and job.stdout.strip():
                occupied={(int(k.get('modmask',0)),str(k.get('key','')).lower()) for k in json.loads(job.stdout)}
        except (ValueError,TypeError,AttributeError,OSError,subprocess.TimeoutExpired):pass
        for mods,key,action in BINDINGS:
            if preset=="alt":mods+=" ALT"
            mask=sum(dict(SUPER=64,SHIFT=1,ALT=8,CTRL=4)[k] for k in mods.split())
            if (mask,key.lower()) in occupied:
                print("Уже занято, пропускаю",mods,key,action)
                continue
            if lua:
                seq=" + ".join(mods.split()+[key])
                content+=f'    hl.bind("{seq}",hl.dsp.exec_cmd(prefix.."{action}"))\n'
            else:content+=f"bind = {mods}, {key}, exec, bash ~/.local/share/qcazy-black-3/control {action}\n"
    return (content+("end\n--" if lua else "#")+" QC-BLACK END\n").encode()
def enable(preset="classic",layout="keep"):
    if preset not in ("classic","none","alt") or layout not in ("keep","ru"):stop("Неизвестный профиль")

    files=[f for f in (folder/'hyprland.lua',folder/'hyprland.conf') if f.is_file()]
    if saved.exists():stop("Уже включено. Для отката используй disable.")
    if len(files)!=1:stop("Ожидался один основной hyprland.conf или hyprland.lua. Конфиг не менялся. См. README.")
    path=files[0]
    old=path.read_bytes()
    if b'QC-BLACK' in old:stop('Уже найден блок QC-BLACK. Повторно не добавлен.')
    if ctl('configerrors')!='':stop('Проверь hyprctl configerrors до включения. Автозагрузка не изменена.')
    backup(path)
    patch=fragment(path.suffix,preset,layout)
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
    print("Готово. Кнопка с шестерёнкой открывает настройки.")
def disable():
    if not saved.exists():return
    path=Path(saved.read_text())
    old=path.read_bytes()
    marker=b'--' if path.suffix=='.lua' else b'#'
    a=b'\n'+marker+b' QC-BLACK BEGIN\n'
    b=marker+b' QC-BLACK END\n'
    if old.count(a)!=1 or old.count(b)!=1 or old.index(a)>old.index(b):
        stop('Границы блока изменены. Проверь конфиг вручную. Копии в ~/.local/state/qcazy-black-3.')
    backup(path)
    atomic(path,old[:old.index(a)]+old[old.index(b)+len(b):])
    saved.unlink()
    ctl('reload')
    print("Блок QC-BLACK убран.")
if __name__=='__main__':
    if sys.argv[1]=='enable':enable(*sys.argv[2:])
    elif sys.argv[1]=='disable':disable()
