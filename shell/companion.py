"""Desktop integrations. No incoming network service. Phone actions require KDE pairing."""
import json, os, re, shutil, signal, subprocess as sp, threading as th, time
from pathlib import Path
import vault as v

HERE=Path(__file__).resolve().parent
EXTRA=HERE.parent/'extras'
def game_active(windows):
    return any(isinstance(c,dict) and c.get('mapped',True) and not c.get("hidden")
               and any(re.match(r'^(steam_app_[0-9]+$|minecraft(?: |$|[.])|gamescope$|gamescope-wayland|net\.minecraft\.client\.main\.main$)',str(c.get(k,'')),re.I)
                       for k in ('class','initialClass')) for c in windows)
def paired(run):
    result=[]
    for line in (run("kdeconnect-cli","--list-available","--id-name-only",timeout=5) or '').splitlines():
        ident,_,name=line.partition(' ')
        if not name or not re.fullmatch('[a-zA-Z0-9_]{8,100}',ident):continue
        txt=run("busctl","--user","get-property","org.kde.kdeconnect","/modules/kdeconnect/devices/"+ident+"/battery",
                "org.kde.kdeconnect.device.battery","charge") or ''
        level=txt.split()[-1] if txt else ''
        result.append(dict(id=ident,name=name[:60],battery=int(level) if level.isdigit() and int(level)<=100 else -1))
    return result
def events(raw):
    out=[]
    try:
        data=json.loads(raw or '{}')['data']
        for item in (data[0] if data and isinstance(data[0],list) else data)[:30]:
            def val(k):
                x=item.get(k,'')
                return str(x.get('data','') if isinstance(x,dict) else x).replace('\n',' ')[:115]
            out.append(dict(app=val("appname") or "Приложение",text=val("summary")))
    except (ValueError,KeyError,AttributeError,TypeError,IndexError):pass
    return out
class Session:
    def __init__(self,run,launch,emit):
        self.run,self.launch,self.emit=run,launch,emit
        self.cfg=v.load_prefs()
        self.lock=th.RLock()
        self.capture=None;self.rec_mode=''
        self.watch=None
        self.paused=False;self.game=False
        self.closed=th.Event()
    def tell(self,s):
        self.emit(message=s)
    def prefs(self):
        path=v.PREF/'wallpaper'
        return dict(prefs=self.cfg,custom=path.as_uri()+'?v='+str(path.stat().st_mtime_ns) if path.is_file() else '')
    def change(self,key,val):
        if not v.permitted(key,val):return
        with self.lock:
            cfg=dict(self.cfg);cfg[key]=val
            try:
                v.write(v.SETTINGS,cfg)
                self.cfg=cfg
            except OSError:
                self.emit(**self.prefs(),saved=False);return
            self.emit(saved=True)
            if key=='quietGame':self.game_mode(self.game)
            if key=='history':self.clip_watch()
            if key=='phone' and val:self.async_action("phones")
            if key=='phone' and not val:self.emit(phones=[])
    def game_mode(self,yes):
        with self.lock:
            self.game=yes
            if yes and self.cfg["quietGame"]:
                if self.run("dunstctl","is-paused")=="false":
                    self.paused=self.run("dunstctl","set-paused","true") is not None
            elif self.paused:
                self.run("dunstctl","set-paused","false")
                self.paused=False
    def tools(self):
        self.emit(**{k:bool(shutil.which(x)) for k,x in dict(recTool="gpu-screen-recorder",displayTool="wdisplays",kdeTool="kdeconnect-cli").items()})
    def serverinfo(self):
        try:state=v.service()
        except (OSError,sp.SubprocessError):state={}
        ready=state.get("LoadState")=="loaded"
        activity=state.get("ActiveState")
        label={"active":"Запущен","activating":"Запуск","deactivating":"Остановка","inactive":"Остановлен","failed":"Сбой"}.get(activity,"Нет данных") if ready else "Не подключён"
        stamp=v.load(v.STAMP)
        self.emit(mcReady=ready,mcOn=ready and activity not in ('inactive','failed'),mcText=label,
                  destination=v.load(v.TARGET).get('path',''),backupText='Последняя копия  ·  '+stamp['time'] if 'time' in stamp else '')
    def poll(self):
        n=0
        while not self.closed.is_set():
            try:
                game=False
                if self.cfg['autoGame']:
                    result=self.run('hyprctl','-j','clients')
                    game=game_active(json.loads(result)) if result else None
                if game is not None:self.emit(gameOn=game)
                if n%6==0:
                    self.tools()
                    if n:
                        try:
                            info=json.loads(self.run('hyprctl','-j','monitors') or '[]')
                            if info:self.emit(hz=str(round(info[0]['refreshRate']))+" Hz")
                        except (TypeError,ValueError,KeyError,IndexError):pass
                    if self.cfg['phone']:self.async_action('phones')
                    if n and self.cfg['history'] and not self.watch:self.clip_watch()
                with self.lock:
                    if self.capture and self.capture.poll() is not None:self.ended()
                    if self.watch and self.watch.poll() is not None:
                        self.watch=None;self.tell("История буфера остановилась")
            except (OSError,ValueError,TypeError):pass
            self.closed.wait(2);n+=1
    def clip_watch(self):
        if self.watch and not self.cfg['history']:
            self.watch.terminate();self.watch=None
        if self.cfg['history'] and not self.watch:
            if not all(map(shutil.which,('cliphist','wl-paste','wofi'))):
                self.tell('Установи cliphist и wofi');self.change('history',False);self.emit(**self.prefs());return
            self.watch=sp.Popen(['wl-paste','--type','text','--watch','cliphist','store'],stdin=sp.DEVNULL,stdout=sp.DEVNULL,stderr=sp.DEVNULL)
    def ended(self):
        status=self.capture.poll()
        self.emit(recMode='',capture='')
        self.tell('Захват завершён' if status==0 else 'Захват завершён. Проверь журнал записи')
        self.capture=None;self.rec_mode=''
    def record(self,key):
        with self.lock:
            if self.capture and self.capture.poll() is not None:self.ended()
            if key=='saveclip':
                if self.capture and self.rec_mode=='replay':
                    self.capture.send_signal(signal.SIGUSR1)
                    self.tell('Запрошено сохранение клипа')
                else:self.tell('Сначала включи буфер в настройках игр')
                return
            if self.capture:
                if self.rec_mode!=key:self.tell("Останови текущий захват");return
                self.capture.send_signal(signal.SIGINT)
                self.emit(capture="Остановка…")
                return
            if not shutil.which("gpu-screen-recorder"):self.tell("Нужен gpu-screen-recorder");return
            folder=v.HOME/'Videos/qCazy'
            folder.mkdir(mode=0o700,parents=True,exist_ok=True)
            v.STATE.mkdir(parents=True,exist_ok=True)
            opts=['gpu-screen-recorder','-w','portal','-f','60','-a','default_output','-c','mp4']
            if key=="replay":opts+=['-r','30','-o',str(folder)]
            else:opts+=['-o',str(folder/('capture-'+str(time.time_ns())+'.mp4'))]
            with (v.STATE/'capture.log').open('w') as log:
                self.capture=sp.Popen(opts,stdin=sp.DEVNULL,stdout=log,stderr=log)
            self.rec_mode=key
            self.emit(recMode=key,capture="Захват · буфер 30 с" if key=='replay' else 'Захват · видео')
    def start(self):
        self.emit(**self.prefs());self.clip_watch()
        th.Thread(target=self.poll,daemon=True).start()
    def stop(self):
        self.closed.set()
        with self.lock:
            if self.capture and self.capture.poll() is None:self.capture.send_signal(signal.SIGINT)
            if self.watch and self.watch.poll() is None:self.watch.terminate()
            self.game_mode(False)
    def async_action(self,key):
        th.Thread(target=self.safe,args=(key,),daemon=True).start()
    def safe(self,key):
        try:self.extra(key)
        except (OSError,sp.SubprocessError,ValueError) as e:
            self.tell('Не удалось выполнить действие · '+str(e)[:54])
    def copy(self,blob):
        sp.run(['wl-copy'],input=blob,check=True)
    def dialog(self,folder=False):
        if not shutil.which('kdialog'):raise ValueError('Установи kdialog')
        time.sleep(.28)
        return self.run('kdialog','--getexistingdirectory' if folder else '--getopenfilename',str(v.HOME),timeout=300)
    def extra(self,key):
        if key in ('timer','packages','mcsetup','bindings'):
            self.launch('kitty','--hold','-e','bash',str(EXTRA/'setup.sh'),key)
        elif key=='help':self.launch('kitty','-e','less',str(HERE.parent/'README.md'))
        elif key in ('ingame','outgame'):self.game_mode(key=='ingame')
        elif key=='setwall':
            choice=self.dialog()
            if not choice:return
            src=Path(choice)
            if not src.is_file() or src.stat().st_size>40*1024*1024:raise ValueError("Файл до 40 МБ")
            with src.open('rb') as f:header=f.read(8)
            if not header.startswith((b'\x89PNG\r\n\x1a\n',b'\xff\xd8\xff')):raise ValueError("Нужен PNG или JPEG")
            v.PREF.mkdir(parents=True,exist_ok=True,mode=0o700)
            import tempfile
            with tempfile.NamedTemporaryFile(dir=v.PREF,delete=False) as dest:
                with src.open('rb') as f:shutil.copyfileobj(f,dest)
            os.replace(dest.name,v.PREF/'wallpaper')
            self.change('wall',3);self.change('cycle',False)
            self.emit(**self.prefs())
        elif key=='phones':self.emit(phones=paired(self.run))
        elif key.startswith(('ring:','sendfile:')):
            method,ident=key.split(':',1)
            if ident not in {x['id'] for x in paired(self.run)}:raise ValueError('Телефон недоступен')
            args=['--ring']
            if method=='sendfile':
                file=self.dialog()
                if not file or not Path(file).is_file():return
                if self.run("kdialog","--yesno","Отправить "+Path(file).name+" на устройство "+ident+"?",timeout=90) is None:return
                args=['--share',file]
            ok=self.run('kdeconnect-cli','--device',ident,*args,timeout=120)
            self.tell("Запрос передан KDE Connect" if ok is not None else "Проверь сопряжение и плагины")
        elif key=='serverinfo':self.serverinfo()
        elif key in ('mcstart','mcstop'):
            with v.exclusive():
                ok=self.run("systemctl","--user","start" if key=='mcstart' else "stop",v.UNIT,timeout=110)
            if ok is None:self.tell('Проверь журнал сервера')
            self.serverinfo()
        elif key=='serverlog':self.launch('kitty','-e','journalctl','--user','-fu',v.UNIT)
        elif key=='backupfolder':
            folder=self.dialog(True)
            if folder:v.write(v.TARGET,v.destination(folder));self.serverinfo()
        elif key=='backup':
            self.emit(busy=True,backupText='Копирование…')
            try:
                v.backup()
                self.tell("Резервная копия готова")
            except Exception as e:
                self.tell("Ошибка копии · "+str(e)[:55])
            finally:self.emit(busy=False);self.serverinfo()
        elif key in ('record','replay','saveclip'):
            if not self.capture and key!='saveclip':time.sleep(.32)
            if not self.closed.is_set():self.record(key)
        elif key=='mango':
            self.copy(b'mangohud %command%');self.tell('Скопировано · mangohud %command%')
        elif key=='mcgame':
            cmd=next((x for x in ('prismlauncher','minecraft-launcher') if shutil.which(x)),'prismlauncher')
            self.launch(cmd)
        elif key=='notices':self.emit(events=events(self.run("dunstctl","history")))
        elif key=='clip':
            if not self.cfg['history']:self.tell('Включи историю в «Инструментах»');return
            time.sleep(.26)
            rows=sp.check_output(['cliphist','list'],timeout=4)
            pick=sp.run(['wofi','--dmenu','--prompt','Буфер обмена'],input=rows,capture_output=True,timeout=90)
            if pick.returncode==0 and pick.stdout.strip():
                self.copy(sp.check_output(['cliphist','decode'],input=pick.stdout,timeout=4))
        elif key=='ocr':
            time.sleep(.3)
            region=self.run('slurp',timeout=90)
            if not region:return
            shot=sp.check_output(['grim','-g',region,'-'],timeout=8)
            out=sp.check_output(['tesseract','stdin','stdout','-l','rus+eng'],input=shot,timeout=60)
            if out.strip():self.copy(out.strip());self.tell('Текст скопирован')
            else:self.tell('Текст не найден')
        elif key in ('display','tasks','translator','kde','steam'):
            self.launch(*dict(display=['wdisplays'],tasks=['kitty','-e','htop'],translator=['dialect'],kde=['kdeconnect-app'],steam=['steam'])[key])
