import QtQuick
Item {
    id: h
    property var data: ({})
    property var bars: []
    property string mode: "Домой"
    readonly property var modes: ["Домой","Фокус","Код","Музыка","Ночь","Игра","Дзен"]
    property var cfg: ({wall:0,dim:5,glass:93,accent:0,position:0,size:100,motion:1,ash:true,pin:false,
        info:true,player:true,cycle:false,autoGame:true,quietGame:false,phone:false,steam:false,history:false})
    readonly property color accent: ["#f3f3f3","#b2cffb","#c2e9cc","#ffbfaa","#d0c0ff"][cfg.accent]
    readonly property bool effects: cfg.ash
    readonly property bool dockPin: cfg.pin
    readonly property string wall: {
        let n=cfg.cycle?(now.getHours()<7?1:now.getHours()<18?0:2):cfg.wall
        return n===3?(data.custom||"moon.png"):["moon.png","noir.png","ronin.png"][n]
    }
    readonly property bool rightSide: cfg.position===0 ? wall==="noir.png" : cfg.position===2
    readonly property real speed: [0.0,1.0,0.55][cfg.motion]
    property bool island:false
    property bool drawer:false
    property bool finder:false
    property bool tasks:false
    property bool panel:false
    property int page:0
    property bool started:false
    readonly property bool quiet: mode==="Игра" || mode==="Дзен"
    readonly property bool widgets: ["Домой","Музыка","Ночь"].indexOf(mode)>=0
    property string notice:""
    property string layoutName:""
    readonly property string layoutCode:{
        const n=layoutName.toLowerCase()
        if (/^(russian|русск|ru\b)/.test(n)) return "RU"
        if (/^(english|англ|us\b|gb\b|en\b)/.test(n)) return "EN"
        return layoutName.slice(0,2).toUpperCase()
    }
    function layoutChanged(name, notify) {
        const next=(name || "").trim()
        if (!next || next===layoutName) return
        layoutName=next
        if (notify) {
            layoutTip=layoutCode==="RU"?"Русская раскладка":
                      layoutCode==="EN"?"Английская раскладка":next
            hideLayout.restart()
        }
    }
    property string layoutTip:""
    Timer { id:hideLayout; interval:1150; onTriggered:h.layoutTip="" }
    property string saveText:""
    property int ws:1
    property int windows:0
    property date now: new Date()
    readonly property string identity: data.user && data.host ? data.user+"@"+data.host : "Рабочий стол"
    property string headline: data.title || "Музыка"
    property string subtitle: data.artist || data.player || "Запусти плеер"
    property var apps: []
    property var iconPath: name => ""
    property var launchApp: app => app.execute()
    readonly property var shortcuts: ({
        ":software":["Программы","software"], ":browser":["Браузер","browser"], ":term":["Терминал","term"],
        ":screenshot":["Снимок","screenshot"], ":code":["Редактор","code"],
        ":media":cfg.steam?["Steam","steam"]:["Плеер","island"],
        ":files":["Файлы","files"], ":find":["Пуск","find"]
    })
    readonly property var dockItems: cfg.dockItems || [":browser",":software",":screenshot",":media",":code",":files"]
    readonly property var hiddenApps:cfg.hiddenApps || []
    readonly property WindowGroups groups: WindowGroups {hub:h}
    property url captureUrl:""
    property string dockMenu:""
    property real dockOffset:0
    function showContext(id,offset){
        dismiss()
        dockOffset=offset
        dockMenu=id
    }
    function entry(id) { return apps.find(a=>a.id===id) }
    function titleFor(id) {
        if (id.startsWith(":window:")) return groups.windows(id)[0]?.appId || "Окно"
        return shortcuts[id]?.[0] || entry(id)?.name || id
    }
    function launch(id) {
        const shortcut=shortcuts[id]
        const app=entry(id)
        dismiss()
        if (shortcut) route(shortcut[1])
        else if (app) launchApp(app)
        else flash("Приложение недоступно")
    }
    function moveDock(id, delta) {
        const i=dockItems.indexOf(id)
        if (i<0 || i+delta<0 || i+delta>=dockItems.length) return
        const next=dockItems.slice()
        next.splice(i,1)
        next.splice(i+delta,0,id)
        put("dockItems",next)
    }
    function toggleItem(field,id) {
        const items=field==="dockItems"?dockItems:(cfg[field]||[])
        const max=field==="hiddenApps"?256:24
        if (!id || id.length>256) return "Некорректный ярлык"
        if (items.includes(id)) put(field,items.filter(x=>x!==id))
        else if (items.length>=max) return "Достигнут лимит · "+max
        else put(field,items.concat([id]))
        return ""
    }
    property string backMode:""
    property bool sawGame:false
    property string phoneId:""
    readonly property var selected: (data.phones||[]).find(p=>p.id===phoneId) || (data.phones||[])[0] || ({})
    signal command(string key)
    function put(key,value){
        if(cfg[key]===value)return
        let v=Object.assign({},cfg)
        v[key]=value;cfg=v
        saveText="Сохранение…"
        command("pref:"+JSON.stringify([key,value]))
        if(key==="autoGame")autoMode()
    }
    function dismiss(){tasks=false;dockMenu="";drawer=false;finder=false;island=false;panel=false}
    function openPage(i){
        dismiss();page=i;panel=true
        if(i===3)command("phones")
        if(i===4)command("copyinfo")
        if(i===6)command("notices")
    }
    function route(key) {
        const pages=["settings","parts","games","phone","copies","tools","events"]
        if(key==="files"){
            dismiss()
            const app=apps.find(a=>data.defaultFiles && !a.runInTerminal &&
                (a.id===data.defaultFiles || a.id===data.defaultFiles+".desktop") &&
                (a.categories || []).includes("FileManager"))
            if(app)app.execute()
            else command("files")
            return
        }
        if(key==="browser" || key==="code"){
            const id=key==="browser"?data.defaultBrowser:data.defaultEditor
            const app=id && apps.find(a=>!a.runInTerminal && (a.id===id || a.id===id+".desktop"))
            dismiss()
            if(app)app.execute()
            else command(key)
            return
        }
        if(key==="nextdevice"){let p=data.phones||[];if(p.length)phoneId=p[(p.findIndex(x=>x.id===selected.id)+1)%p.length].id;return}
        if(pages.includes(key)){
            const target=pages.indexOf(key)
            if(panel && page===target)dismiss()
            else openPage(target)
        } else if(key==="tasks"){
            if(!tasks){dismiss();tasks=true}
        } else if(["drawer","find","island"].includes(key)){
            const b=key==="find"?"finder":key
            let show=!h[b];dismiss();h[b]=show
        } else if(key==="zen")setMode(mode==="Дзен"?"Домой":"Дзен")
        else if(key==="gaming")setMode(mode==="Игра"?"Домой":"Игра")
        else if(key==="musicmode")setMode("Музыка")
        else if(key==="focus")setMode(mode==="Фокус"?"Домой":"Фокус")
        else if(key==="home")setMode("Домой")
        else if(key==="night")setMode(mode==="Ночь"?"Домой":"Ночь")
        else if(key==="close")dismiss()
        else {
            if(["software","lock","wifi","bluetooth","sound","screenshot","ocr","clip","record","kde","setwall","sendfile","backupfolder","display","translator","browser","steam","help","bindings","timer","packages"].includes(key) || key.startsWith("sendfile:"))dismiss()
            command(key)
        }
    }
    function switchMode(m){
        const old=mode
        mode=m
        if(old==="Игра" || m==="Игра")command(m==="Игра"?"ingame":"outgame")
        if(!quiet)flash("Режим  ·  "+m)
    }
    function setMode(m) {
        backMode=""
        dismiss()
        switchMode(m)
        if(m==="Код"){route("code");route("browser")}
    }
    function autoMode(){
        const active=cfg.autoGame && !!data.gameOn
        if(active===sawGame)return
        sawGame=active
        if(active && mode!=="Игра"){
            backMode=mode;dismiss();switchMode("Игра")
        }else if(!active && backMode){
            const old=backMode;backMode="";switchMode(old)
        }
    }
    property int pendingVolume:-1
    readonly property int displayVolume:pendingVolume>=0 ? pendingVolume : (data.volume ?? -1)
    function adjustVolume(step) {
        if (displayVolume<0) return
        pendingVolume=Math.max(0,Math.min(100,displayVolume+step))
        flash("Звук  ·  "+pendingVolume+"%")
        volumeSend.restart()
        volumeReset.restart()
    }
    Timer {id:volumeSend; interval:65; onTriggered:h.command("volume:"+h.pendingVolume)}
    Timer {id:volumeReset; interval:1800; onTriggered:h.pendingVolume=-1}
    function flash(s){notice=s;clear.restart()}
    function feed(d) {
        if(d.prefs){cfg=d.prefs;saveText=d.saved===false?"Не записано":"Сохранено"}
        if(d.saved!==undefined)saveText=d.saved?"Сохранено":"Ошибка записи"
        if(d.message)flash(d.message)
        let o=data
        if(d.volume!==undefined && o.volume!==undefined){
            if (!volumeSend.running && d.volume===pendingVolume) pendingVolume=-1
            if (pendingVolume>=0) { /* Keep the local wheel preview until wpctl catches up. */ }
            else if(d.muted!==o.muted || d.volume!==o.volume)flash(d.muted?"Без звука":"Звук  ·  "+d.volume+"%")
            else if(d.micOff!==o.micOff)flash(d.micOff?"Микрофон выключен":"Микрофон включён")
            else if(d.title && d.title!==o.title)flash(d.title)
        }
        if(d.bt===true && o.bt===false)flash("Bluetooth включён")
        data=Object.assign({},o,d)
        if(d.gameOn!==undefined||d.prefs)autoMode()
    }
    function fmt(v){let n=Math.floor(v||0);return Math.floor(n/60)+":"+("0"+n%60).slice(-2)}
    Timer{interval:1000;running:true;repeat:true;onTriggered:h.now=new Date()}
    Timer{interval:120;running:true;onTriggered:h.started=true}
    Timer{id:clear;interval:2650;onTriggered:h.notice=""}
}
