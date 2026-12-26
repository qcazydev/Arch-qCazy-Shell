import QtQuick

Card {
    id: manager
    required property Hub h
    property var rows:[]
    property var selected:null
    property var confirm:null
    property string message:""
    property string order:"rss"
    property bool descending:true
    property bool ready:false
    signal terminate(int pid, double start)
    width:820; height:578; radius:22
    color:Qt.rgba(.032,.032,.043,Math.max(.83,h.cfg.glass/100))
    border.color:"#54ffffff"
    readonly property var d:h.data
    readonly property var shown:{
        const term=query.text.trim().toLowerCase()
        return rows.filter(r=>r.name.toLowerCase().includes(term) || String(r.pid).includes(term))
            .sort((a,b)=>{
                const diff=order==="name"?a.name.localeCompare(b.name):(a[order]??-1)-(b[order]??-1)
                return (descending?-diff:diff)||a.pid-b.pid
            })
    }
    function reset(){
        rows=[]; ready=false; selected=null; confirm=null; message=""
        query.text=""; query.forceActiveFocus()
    }
    function load(snapshot){
        rows=snapshot.rows
        ready=true
        if(selected && !rows.some(r=>r.pid===selected.pid && r.start===selected.start)) {
            selected=null; confirm=null
        }
        if(snapshot.message) {message=snapshot.message; clear.restart()}
    }
    function closeOrCancel(){if(confirm)confirm=null;else h.dismiss()}
    Timer{id:clear; interval:3200; onTriggered:manager.message=""}
    MouseArea {anchors.fill:parent}
    Label {x:26;y:20;height:34;text:"Диспетчер задач";font.pixelSize:23;font.weight:Font.DemiBold}
    Label {x:307;y:24;height:26;width:425;horizontalAlignment:Text.AlignRight;color:"#bebec6";text:manager.h.identity}
    Key {x:762;y:20;icon:"close";base:"#2a2a30";onHit:manager.h.dismiss()}
    Row {
        x:24; y:74; spacing:12
        Repeater {
            model:[
                ["Процессор",manager.d.cpuUse===undefined?"—":manager.d.cpuUse+"%",manager.d.cpuTemp||"",manager.d.cpuUse],
                ["Оперативная память",manager.d.ram===undefined?"—":manager.d.ram+" ГиБ",manager.d.mem?"из "+manager.d.mem:"",100*manager.d.ram/manager.d.mem],
                ["Видеокарта",manager.d.gpuUse||"—",manager.d.gpuTemp||"",parseFloat(manager.d.gpuUse)],
                ["Свободно на диске /",manager.d.space===undefined?"—":manager.d.space+" ГиБ","",100*manager.d.space/manager.d.diskTotal]
            ]
            Rectangle {
                required property var modelData
                width:184; height:92; radius:15; color:"#16ffffff"; border.color:"#18ffffff"
                Label{x:14;y:12;text:parent.modelData[0];font.pixelSize:13;color:"#d1d1d7"}
                Label{x:14;y:36;text:parent.modelData[1];font.pixelSize:20;font.weight:Font.DemiBold}
                Label{anchors.right:parent.right;anchors.rightMargin:13;y:42;text:parent.modelData[2];font.pixelSize:12;color:"#cacacf"}
                Rectangle {
                    x:14;y:74;width:156;height:4;radius:2;color:"#35ffffff"
                    property real ratio:parent.modelData[3] || 0
                    Rectangle {
                        width:parent.width*Math.min(1,Math.max(0,parent.ratio/100));height:4;radius:2;color:manager.h.accent
                        Behavior on width {NumberAnimation{duration:240*manager.h.speed}}
                    }
                }
            }
        }
    }
    Rectangle {
        x:24;y:184;width:508;height:40;radius:12;color:"#19ffffff";border.color:"#45ffffff"
        TextInput {
            id:query; x:14;width:parent.width-28;anchors.verticalCenter:parent.verticalCenter
            color:"white";font.pixelSize:15;clip:true;focus:true;selectByMouse:true
            readOnly:!!manager.confirm
            onTextChanged:manager.selected=null
            Keys.onEscapePressed:manager.closeOrCancel()
            Label {anchors.fill:parent;visible:!query.text;color:"#babac1";text:"Поиск по названию или PID"}
        }
    }
    Label{x:542;y:184;width:252;height:40;horizontalAlignment:Text.AlignRight
        text:"Процессы   "+manager.shown.length+" / "+manager.rows.length;color:"#c4c4cd"}
    Row {
        x:24;y:232
        Repeater {
            model:[["Процесс","name",323],["PID","pid",90],["Состояние","state",120],["ЦП","cpu",100],["Память","rss",139]]
            Key {
                required property var modelData
                width:modelData[2]; label:modelData[0]+(manager.order===modelData[1]?(manager.descending?"  ↓":"  ↑"):"")
                base:manager.order===modelData[1]?"#28ffffff":"transparent"
                onHit:{
                    const key=modelData[1]
                    manager.descending=manager.order===key?!manager.descending:key==="rss"||key==="cpu"
                    manager.order=key
                }
            }
        }
    }
    ListView {
        id:list;x:24;y:274;width:772;height:234;clip:true;model:manager.shown
        boundsBehavior:Flickable.StopAtBounds
        delegate:Rectangle {
            id:task
            required property var modelData
            width:772;height:39;radius:9
            color:manager.selected?.pid===modelData.pid?"#38ffffff":hit.containsMouse?"#20ffffff":"transparent"
            component Cell: Label {height:39; horizontalAlignment:Text.AlignHCenter; font.pixelSize:13}
            Row {
                Cell {width:323;leftPadding:12;horizontalAlignment:Text.AlignLeft;text:task.modelData.name}
                Cell {width:90;color:"#bfbfc5";text:task.modelData.pid}
                Cell {width:120;text:({S:"Ожидает",R:"Активен",I:"Простой",D:"Ввод-вывод",T:"Остановлен",Z:"Завершён"})[task.modelData.state]||task.modelData.state}
                Cell {width:100;text:task.modelData.cpu===null?"—":task.modelData.cpu+"%"}
                Cell {width:139;text:task.modelData.rss+" МиБ"}
            }
            MouseArea {id:hit;anchors.fill:parent;hoverEnabled:true;onClicked:manager.selected=task.modelData}
        }
        Label {anchors.centerIn:parent;visible:!list.count;text:manager.ready?"Нет совпадений":"Загрузка процессов…"}
    }
    Rectangle{x:24;y:516;width:772;height:1;color:"#33ffffff"}
    Label{x:28;y:527;height:37;width:540;color:"#c4c4cd";font.pixelSize:13
        text:manager.message || (manager.selected ? manager.selected.name+"   ·   "+manager.selected.pid+(manager.selected.allowed?"":"   ·   Только просмотр"):"Обновление каждые 2 с   ·   100% ЦП в списке = одно ядро")}
    Key {x:597;y:528;width:199;label:"Завершить задачу";enabled:!!manager.selected?.allowed
        opacity:enabled?1:.45;base:"#35353a";onHit:manager.confirm=manager.selected}
    Rectangle {
        anchors.fill:parent;radius:22;color:"#a0000000";visible:!!manager.confirm
        MouseArea {anchors.fill:parent;onClicked:manager.confirm=null}
        Card {
            anchors.centerIn:parent;width:436;height:168;color:"#17171b"
            MouseArea {anchors.fill:parent}
            Label{x:22;y:22;width:390;text:"Завершить "+(manager.confirm?.name||"")+"?";font.pixelSize:19}
            Label{x:22;y:64;text:"Несохранённые изменения могут пропасть.";color:"#c8c8ce"}
            Key{x:129;y:108;width:125;label:"Отмена";base:"#333338";onHit:manager.confirm=null}
            Key{x:264;y:108;width:150;label:"Завершить";base:"#863540";onHit:{
                manager.terminate(manager.confirm.pid,manager.confirm.start)
                manager.confirm=null
            }}
        }
    }
}
