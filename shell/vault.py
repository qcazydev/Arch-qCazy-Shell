"""Private preferences and non-destructive, opt-in project archives."""
from pathlib import Path
import contextlib, datetime, fcntl, json, os, shutil, subprocess, sys, tarfile, tempfile, time
HOME=Path.home()
CONFIG=Path(os.environ.get("XDG_CONFIG_HOME") or HOME/".config")
STATE=HOME/".local/state/qcazy-black-3"
PREF=CONFIG/"qcazy-black-3"
SERVER=HOME/"Minecraft/server"
UNIT="qcazy-minecraft.service"
SETTINGS=PREF/"settings.json"
TARGET=PREF/"backup.json"
STAMP=STATE/"last-backup"
DEFAULT=dict(wall=0, dim=5, glass=93, accent=0, position=0, size=100, motion=1,
             ash=True,pin=False,info=True,player=True,cycle=False,autoGame=True,
             quietGame=False,phone=False,steam=False,history=False)
RANGES=dict(wall=(0,3),dim=(0,75),glass=(58,100),accent=(0,4),position=(0,2),
            size=(75,115),motion=(0,2))
def permitted(key,val):
    return (isinstance(key,str) and key in DEFAULT and type(val) is type(DEFAULT[key])
            and (key not in RANGES or RANGES[key][0]<=val<=RANGES[key][1]))
def load(path):
    try:
        val=json.loads(path.read_text())
        if isinstance(val,dict):return val
    except (ValueError,OSError):pass
    return {}
def load_prefs():
    cfg=DEFAULT.copy()
    cfg.update({k:v for k,v in load(SETTINGS).items() if permitted(k,v)})
    return cfg
def write(path,obj):
    path.parent.mkdir(mode=0o700,parents=True,exist_ok=True)
    with tempfile.NamedTemporaryFile(mode='w',dir=path.parent,delete=False) as f:
        json.dump(obj,f,ensure_ascii=False,indent=2)
        f.flush();os.fsync(f.fileno())
    os.replace(f.name,path)
def sources():
    return [(SERVER,'Minecraft/server'),(HOME/'Projects','Projects'),(CONFIG/'hypr','config/hypr'),(PREF,'config/qcazy-black-3')]
def destination(path):
    target=Path(path).resolve(strict=True)
    if not target.is_dir() or any(target.is_relative_to(src.resolve()) for src,_ in sources()):
        raise ValueError('Выбери другую папку вне источников копии')
    stats=target.stat()
    return dict(path=str(target),inode=stats.st_ino)
def service():
    p=subprocess.run(['systemctl','--user','show',UNIT,'-p','LoadState','-p','ActiveState'],
                     text=True,capture_output=True,timeout=6)
    return dict(x.split("=",1) for x in p.stdout.splitlines() if "=" in x)
def stopped():
    state=service()
    if state.get('LoadState')=='not-found' or state.get('ActiveState') in ('inactive','failed'):return
    raise ValueError("Останови сервер или проверь systemd --user")
@contextlib.contextmanager
def exclusive():
    STATE.mkdir(parents=True,exist_ok=True,mode=0o700)
    with (STATE/'action.lock').open("a") as f:
        try:fcntl.flock(f,fcntl.LOCK_EX|fcntl.LOCK_NB)
        except BlockingIOError:raise ValueError("Уже идёт копирование или запуск сервера")
        yield
def backup():
    with exclusive():
        dest=load(TARGET)
        if not dest.get("path") or destination(dest["path"])!=dest:raise ValueError("Повторно выбери папку резервных копий")
        folder=Path(dest["path"])
        if SERVER.exists():stopped()
        stamp=datetime.datetime.now().strftime("%Y-%m-%d_%H-%M-%S")
        name=folder/("qcazy-"+stamp+"-"+str(time.time_ns()%1000000)+".tar.gz")
        def keep(t):
            if not (t.isfile() or t.isdir()):return None
            return t
        tmp=None
        try:
            with tempfile.NamedTemporaryFile(dir=folder,prefix='.qcazy-',suffix='.partial',delete=False) as f:
                tmp=Path(f.name)
                with tarfile.open(fileobj=f,mode="w:gz",compresslevel=3,dereference=False) as tf:
                    for src,arc in sources():
                        if src.is_dir() and not src.is_symlink():tf.add(src,arcname=arc,filter=keep)
                f.flush();os.fsync(f.fileno())
            if SERVER.exists():stopped()
            # Reserve our own filename before committing, including on filesystems without links.
            name.touch(mode=0o600,exist_ok=False)
            os.replace(tmp,name)
            write(STAMP,dict(name=name.name,time=datetime.datetime.now().strftime('%d.%m.%Y  ·  %H:%M'),size=name.stat().st_size))
            return name
        finally:
            if tmp:tmp.unlink(missing_ok=True)
if __name__=="__main__":
    os.umask(0o077)
    try:print(backup())
    except (OSError,ValueError,subprocess.SubprocessError,tarfile.TarError) as e:
        print("Копия не создана.",e,file=sys.stderr);sys.exit(1)
