"""Small local adapter. No sockets, root operations, downloaded code or shell eval."""
import getpass
import sys, os, json, shutil, subprocess as sp, threading as th, time, re
from pathlib import Path
from urllib.parse import urlparse, unquote

ROOT = Path(__file__).resolve().parent
SINK, MIC = '@DEFAULT_AUDIO_SINK@', '@DEFAULT_AUDIO_SOURCE@'
lock = th.Lock()
refresh = th.Event()
proc = None
def emit(**args):
    with lock:
        try:
            print(json.dumps(args, ensure_ascii=False), flush=True)
        except (BrokenPipeError, OSError):
            return

def run(*args, timeout=1.6):
    try:
        job = sp.run(args, stdin=sp.DEVNULL, capture_output=True, timeout=timeout,
                     env=dict(os.environ, LC_ALL='C.UTF-8'), text=True, errors='replace')
        return job.stdout.strip() if job.returncode == 0 else None
    except (OSError, sp.TimeoutExpired):
        return None

def launch(*args):
    if not shutil.which(args[0]):
        emit(message='Нет программы · '+args[0])
        return
    try:
        sp.Popen(args,cwd=Path.home(),stdin=sp.DEVNULL,stdout=sp.DEVNULL,stderr=sp.DEVNULL,start_new_session=True)
    except OSError:
        emit(message='Ошибка запуска · '+args[0])

def read(path):
    try:
        return Path(path).read_text().strip()
    except OSError:
        return ''

def system():
    cpu = next((l.partition(':')[2].strip() for l in read('/proc/cpuinfo').splitlines() if l.startswith('model name')), '—')
    cpu = re.sub(r'\s+\d+-Core Processor.*','',cpu).replace('AMD ', '')
    gpu = (run('nvidia-smi','--query-gpu=name','--format=csv,noheader',timeout=4) or '').split('\n')[0]
    if not gpu:
        gpu = next((l.split(': ',1)[-1] for l in (run('lspci') or '').splitlines() if 'VGA' in l), '—')
    hz = '—'
    try:
        monitors=json.loads(run('hyprctl','-j','monitors') or '[]')
        hz=str(round(monitors[0]['refreshRate']))+' Hz'
    except (ValueError, KeyError, IndexError, TypeError):
        pass
    browser=(run("xdg-settings","get","default-web-browser") or "").removesuffix(".desktop")
    editor=(run("xdg-mime","query","default","text/plain") or "").removesuffix(".desktop")
    files=(run("xdg-mime","query","default","inode/directory") or "").removesuffix(".desktop")
    return dict(defaultFiles=files,defaultBrowser=browser,defaultEditor=editor,cpu=cpu,gpu=gpu.replace('NVIDIA GeForce ',''),hz=hz,host=os.uname().nodename,user=getpass.getuser())

def metrics():
    last=None
    temps=[p.parent/'temp1_input' for p in Path('/sys/class/hwmon').glob('*/name') if read(p) in ('k10temp','coretemp','zenpower')]
    nvidia=bool(shutil.which('nvidia-smi'))
    amd=next((p.parent for p in Path('/sys/class/hwmon').glob('*/name') if read(p)=='amdgpu'),None)
    while True:
        ticks=list(map(int,read('/proc/stat').splitlines()[0].split()[1:9]))
        now=sum(ticks),ticks[3]+ticks[4]
        pct=0 if not last else max(0, min(100,round(100*(1-(now[1]-last[1])/max(1,now[0]-last[0])))))
        last=now
        mem={k:int(v) for k,v in re.findall(r'(\w+):\s+(\d+)',read('/proc/meminfo'))}
        total=mem.get('MemTotal',1)
        ram=round((total-mem.get('MemAvailable',0))/1048576,1)
        gpu=run('nvidia-smi','--query-gpu=temperature.gpu,utilization.gpu','--format=csv,noheader,nounits') if nvidia else ''
        g=gpu.splitlines()[0].split(',') if gpu else []
        if not g and amd:
            temp=read(amd/'temp1_input')
            g=[str(round(int(temp)/1000)) if temp.isdigit() else '', read(amd/'device/gpu_busy_percent')]
        tmp=read(temps[0]) if temps else ''
        emit(cpuUse=pct,cpuTemp=str(round(int(tmp)/1000))+'°' if tmp.isdigit() else '',
             gpuTemp=g[0].strip()+'°' if g and g[0].strip().isdigit() else '',
             gpuUse=g[1].strip()+'%' if len(g)>1 and g[1].strip().isdigit() else '—',
             ram=ram,mem=round(total/1048576,1),space=round(shutil.disk_usage('/').free/1073741824))
        time.sleep(3)

def track():
    fmt='␟'.join('{{'+s+'}}' for s in ('playerName','status','title','artist','mpris:artUrl','position','mpris:length'))
    rows=(run('playerctl','-a','metadata','--format',fmt) or '').splitlines()
    items=[s.split('␟') for s in rows if s.count('␟')==6]
    if not items:
        return dict(title='',artist='',playing=False,art='',pos=0,length=0,player='')
    player,status,title,artist,art,pos,length=next((x for x in items if x[1]=='Playing'),items[0])
    def secs(v):
        try:return max(0,int(float(v)/1000000))
        except (ValueError,OverflowError):return 0
    # Only use local cover artwork. Do not fetch arbitrary URLs from player metadata.
    parsed=urlparse(art)
    if parsed.scheme!='file' or parsed.netloc or not Path(unquote(parsed.path)).is_file():art=''
    return dict(title=title[:120],artist=artist[:120],playing=status=='Playing',art=art,
                pos=secs(pos),length=secs(length),player=player[:64])

def status():
    global player
    emit(**system())
    n=0
    while True:
        refresh.clear()
        sink=run('wpctl','get-volume',SINK) or ''
        mic=run('wpctl','get-volume',MIC) or ''
        v=re.search(r'Volume:\s*([\d.]+)',sink)
        try:
            media=track()
            player=media['player']
            emit(volume=round(float(v[1])*100) if v else -1, muted='MUTED' in sink,
                 micOff='MUTED' in mic,micOk=bool(mic),**media)
        except (ValueError,OSError):pass
        if n%4==0:
            emit(wifi=run('nmcli','radio','wifi')=='enabled',
                 bt='Powered: yes' in (run('bluetoothctl','show') or ''),
                 dnd=run('dunstctl','is-paused')=='true')
        n+=1
        if refresh.wait(1.25):n=0

def action(s):
    if s in ('play-pause','previous','next'):
        if run('playerctl',*(['-p',player] if player else []),s) is None:
            emit(message='Открой плеер или вкладку с музыкой')
    elif s.startswith('volume:') and s[7:].isdigit():
        run('wpctl','set-volume',SINK,str(min(100,int(s[7:])))+'%')
    elif s in ('mute','microphone'):
        run('wpctl','set-mute',SINK if s=='mute' else MIC,'toggle')
    elif re.fullmatch('ws:[1-9]',s):
        n=s[-1]
        if run('hyprctl','dispatch','hl.dsp.focus({ workspace = "'+n+'" })') not in ('ok',''):
            run('hyprctl','dispatch','workspace',n)
    elif s=='wifi':launch('kitty','-e','nmtui')
    elif s=='bluetooth':launch('blueman-manager')
    elif s=='sound':launch('pavucontrol')
    elif s=='dnd':
        if run('dunstctl','set-paused','toggle') is None:emit(message='Запусти dunst для уведомлений')
    elif s=='files':
        managers = ('dolphin', 'nautilus', 'thunar', 'nemo', 'pcmanfm-qt', 'pcmanfm', 'caja')
        manager = next((name for name in managers if shutil.which(name)), None)
        if manager:
            launch(manager, str(Path.home()))
        else:
            emit(message='Установи Dolphin или Thunar')
    elif s=='scratch':
        try:
            clients=json.loads(run('hyprctl','-j','clients') or '[]')
            exists=any(c.get('workspace',{}).get('name')=='special:qcazy' for c in clients)
            ok=run('hyprctl','dispatch','hl.dsp.workspace.toggle_special("qcazy")')
            if ok not in ('ok',''):ok=run('hyprctl','dispatch','togglespecialworkspace','qcazy')
            if ok not in ('ok',''):action('term')
            elif not exists:launch('kitty','--class','qcazy-terminal','--config',str(ROOT/'kitty.conf'))
        except (ValueError,TypeError,AttributeError):action('term')
    elif s=='term':launch('kitty','--config',str(ROOT/'kitty.conf'))
    elif s=='browser':
        browser=next((x for x in ('firefox','chromium','brave','google-chrome','vivaldi') if shutil.which(x)),None)
        if browser:launch(browser)
        else:emit(message="Выбери браузер в меню приложений")
    elif s=='code':
        editor=next((x for x in ('code','kate','gedit','gnome-text-editor','mousepad') if shutil.which(x)),None)
        if editor:launch(editor)
        else:launch('kitty','-e','nano')
    elif s=='lock':launch('hyprlock','-c',str(ROOT/'hyprlock.conf'))
    elif s=='screenshot':
        time.sleep(.24)
        region=run('slurp',timeout=60)
        if region:
            try:
                shot=sp.run(['grim','-g',region,'-'],capture_output=True,check=True)
                sp.run(['wl-copy','--type','image/png'],input=shot.stdout,check=True)
                emit(message='Снимок в буфере обмена')
            except (OSError,sp.SubprocessError):emit(message='Не удалось сделать снимок')
    elif s in ('poweroff','reboot'):
        if run('systemctl',s) is None:emit(message='Операция недоступна')
    refresh.set()

player=''
if __name__=='__main__':
    import signal
    from companion import Session
    os.umask(0o077)
    signal.signal(signal.SIGTERM,lambda *_:sys.exit(0))
    session=Session(run,launch,emit)
    session.start()
    try:
        for job in (metrics,status):th.Thread(target=job,daemon=True).start()
        for line in sys.stdin:
            key=line.strip()
            if key.startswith("pref:"):
                try:
                    k,val=json.loads(key[5:])
                    session.change(k,val)
                except (TypeError,ValueError):pass
            elif key in ('ingame','outgame'):session.safe(key)
            elif key=='screenshot':th.Thread(target=action,args=(key,),daemon=True).start()
            elif key.split(':')[0] in ('timer','packages','bindings','help','setwall','phones','ring','sendfile','copyinfo','backupfolder','backup','record','replay','saveclip','mango','toast-on','toast-off','notices','clip','ocr','display','tasks','translator','kde','steam'):session.async_action(key)
            else:action(key)
    finally:session.stop()
