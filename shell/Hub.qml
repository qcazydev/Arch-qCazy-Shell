import QtQuick
Item {
    id: h
    property var data: ({})
    property var bars: []
    property string mode: "Домой"
    property var modes: ["Домой","Фокус","Код","Музыка","Ночь","Игра","Дзен"]
    property bool effects:true
    property bool island:false
    property bool drawer:false
    property bool finder:false
    property bool dockPin:false
    property bool started:false
    property bool quiet: mode==="Игра" || mode==="Дзен"
    property bool widgets: ["Домой","Музыка","Ночь"].indexOf(mode)>=0
    property string notice:""
    property int ws:1
    property int windows:0
    property date now: new Date()
    property string headline: data.title || "Музыка"
    property string subtitle: data.artist || data.player || "Запусти плеер"
    property var apps: []
    signal command(string key)
    function route(key) {
        if(key==="drawer"){finder=false;island=false;drawer=!drawer}
        else if(key==="find"){drawer=false;island=false;finder=!finder}
        else if(key==="island"){drawer=false;finder=false;island=!island}
        else if(key==="zen")setMode(mode==="Дзен"?"Домой":"Дзен")
        else if(key==="gaming")setMode("Игра")
        else if(key==="musicmode")setMode("Музыка")
        else if(key==="focus")setMode(mode==="Фокус"?"Домой":"Фокус")
        else if(key==="home")setMode("Домой")
        else if(key==="night")setMode(mode==="Ночь"?"Домой":"Ночь")
        else if(key==="close"){island=false;drawer=false;finder=false}
        else {if(["lock","wifi","bluetooth","sound","screenshot"].indexOf(key)>=0)route("close")
            command(key)}
    }
    function setMode(m) {
        mode=m;route("close")
        if(m==="Код")command("coding")
        if(!quiet)flash("Режим  ·  "+m)
    }
    function flash(s){notice=s;clear.restart()}
    function feed(d) {
        let o=data
        if(d.message){flash(d.message);return}
        if(d.volume!==undefined && o.volume!==undefined){
            if(d.muted!==o.muted || d.volume!==o.volume)flash(d.muted?"Без звука":"Звук  ·  "+d.volume+"%")
            else if(d.micOff!==o.micOff)flash(d.micOff?"Микрофон выключен":"Микрофон включён")
            else if(d.title && d.title!==o.title)flash(d.title)
        }
        if(d.bt===true && o.bt===false)flash("Bluetooth включён")
        data=Object.assign({},o,d)
    }
    function fmt(v){let n=Math.floor(v||0);return Math.floor(n/60)+":"+("0"+n%60).slice(-2)}
    Timer{interval:1000;running:true;repeat:true;onTriggered:h.now=new Date()}
    Timer{id:clear;interval:2100;onTriggered:h.notice=""}
    Timer{interval:120;running:true;onTriggered:h.started=true}
}
