import QtQuick
Card{
    id:find
    required property Hub h
    width:720; height:570; color:"#fc101012"
    property var resolveIcon: name => ""
    MouseArea { anchors.fill: parent }
    readonly property var catalog: h.apps.map(a => ({label:a.name, app:a}))
        .sort((a,b) => a.label.localeCompare(b.label))
    readonly property var favorites: h.cfg.favorites || []
    property bool pinsOnly:false
    function pinned(entry) {
        return !!entry && favorites.includes(entry.id)
    }
    function togglePin(entry) {
        if (!entry || !entry.id) return
        if (pinned(entry)) h.put("favorites", favorites.filter(id=>id!==entry.id))
        else if (favorites.length<24) h.put("favorites", favorites.concat([entry.id]))
        else { limit.restart(); return }
        if (!favorites.length) pinsOnly=false
    }
    Timer { id:limit; interval:2300 }
    readonly property var actions: [
        ["Настройки qCazy Shell","settings"], ["Виджеты и док","parts"],
        ["Телефон","phone"], ["Игры и запись","games"], ["Копии настроек","copies"],
        ["Уведомления","events"], ["Инструменты","tools"], ["Управление","drawer"],
        ["Режим фокуса","focus"], ["Ночной режим","night"], ["Снимок экрана","screenshot"],
        ["Файлы","files"], ["Терминал","term"], ["Заблокировать","lock"],
        ["Браузер","browser"], ["Редактор","code"], ["Плеер","island"],
        ["Вернуть рабочий стол","home"], ["Режим «Музыка»","musicmode"],
        ["Режим «Игра»","gaming"], ["Выдвижной терминал","scratch"]
    ]
    property var matches:{
        const s=query.text.trim().toLowerCase()
        const m=s.match(/^(-?\d{1,12}(?:[.,]\d{1,8})?)\s*([+\-*/])\s*(-?\d{1,12}(?:[.,]\d{1,8})?)$/)
        if(m){
            const a=Number(m[1].replace(",",".")), b=Number(m[3].replace(",","."))
            let result=m[2]==="+"?a+b:m[2]==="-"?a-b:m[2]==="*"?a*b:a/b
            return [{label:"= "+(isFinite(result)?Number(result.toPrecision(12)):"Деление на ноль"),key:"answer"}]
        }
        if (!s) return pinsOnly ? catalog.filter(r=>pinned(r.app)) :
            catalog.filter(r=>pinned(r.app)).concat(catalog.filter(r=>!pinned(r.app)))
        const rows = catalog.filter(r => r.label.toLowerCase().includes(s) ||
                                     (r.app.id || "").toLowerCase().includes(s))
        const ops = actions.filter(r => r[0].toLowerCase().includes(s))
                           .map(r => ({label:r[0], key:r[1]}))
        return rows.concat(ops)
    }
    function choose(i){
        const r=matches[i];if(!r)return
        if(r.key==="answer")return
        h.route("close")
        if(r.key)h.route(r.key)
        else r.app.execute()
    }
    function selectFirst() {
        grid.currentIndex = grid.count ? 0 : -1
        grid.positionViewAtBeginning()
    }
    function reset() {
        pinsOnly=false
        query.text = ""
        selectFirst()
        query.forceActiveFocus()
    }
    ArchLogo { x:25; y:22; width:27; height:27 }
    Label {
        x:65; y:17; height:36
        text:"Приложения"; font.pixelSize:22; font.weight:Font.DemiBold
    }
    Row {
        x:find.width-295; y:18; spacing:6
        Key {label:"Файлы"; base:"#262629"; onHit:find.h.route("files")}
        Key {icon:"term"; base:"#262629"; onHit:{find.h.dismiss();find.h.route("term")}}
        Key {icon:"lock"; base:"#262629"; onHit:find.h.route("lock")}
    }
    Key { x:find.width-98; y:18; icon:"gear"; onHit:find.h.route("settings") }
    Key { x:find.width-57; y:18; icon:"close"; onHit:find.h.dismiss() }
    Rectangle {
        x:22; y:68; width:parent.width-44; height:46; radius:13
        color:"#202023"; border.color:query.activeFocus?"#77777c":"#404045"
        TextInput {
            id:query
            anchors { left:parent.left; right:parent.right; margins:16; verticalCenter:parent.verticalCenter }
            font.pixelSize:16; color:"white"; clip:true; focus:true; selectByMouse:true
            Label {
                anchors.fill:parent; visible:!query.text && !query.preeditText
                text:"Поиск приложений, команд или вычислений"; color:"#bdbdc4"
            }
            Keys.onEscapePressed:find.h.dismiss()
            Keys.onUpPressed:grid.moveCurrentIndexUp()
            Keys.onDownPressed:grid.moveCurrentIndexDown()
            Keys.onPressed: event => {
                if (text.length || (event.key!==Qt.Key_Left && event.key!==Qt.Key_Right)) return
                if (event.key===Qt.Key_Left) grid.moveCurrentIndexLeft()
                else grid.moveCurrentIndexRight()
                event.accepted = true
            }
            onAccepted:find.choose(grid.currentIndex)
        }
    }
    Row {
        x:22; y:122; spacing:7; visible:!query.text.trim()
        Key {label:"Все"; height:30; lit:!find.pinsOnly; onHit:find.pinsOnly=false}
        Key {label:"Закреплённые"; height:30; lit:find.pinsOnly; onHit:find.pinsOnly=true}
    }
    Label {
        x:26; y:125; height:26; visible:!!query.text.trim(); text:"Результаты"
    }
    Label {
        anchors.right:parent.right; anchors.rightMargin:27; y:125; height:26
        color:"#bdbdc4"; font.pixelSize:13; text:"Найдено   "+grid.count
    }
    GridView {
        id:grid
        x:18; y:162; width:parent.width-36; height:parent.height-y-56
        clip:true; cellWidth:width/6; cellHeight:112
        model:find.matches
        onModelChanged:Qt.callLater(find.selectFirst)
        highlightMoveDuration:0
        boundsBehavior:Flickable.StopAtBounds
        delegate:Item {
            id:tile
            required property var modelData
            required property int index
            width:grid.cellWidth; height:grid.cellHeight
            readonly property bool chosen: GridView.isCurrentItem
            Rectangle {
                anchors.fill:parent; anchors.margins:3; radius:13
                color:tile.chosen?"#29292d":hit.containsMouse?"#202023":"transparent"
                border.color:tile.chosen?find.h.accent:"transparent"
                Behavior on color { ColorAnimation { duration:100*find.h.speed } }
            }
            Image {
                id:art
                anchors.horizontalCenter:parent.horizontalCenter; y:13
                width:42; height:42; sourceSize.width:64; asynchronous:true
                fillMode:Image.PreserveAspectFit
                source:tile.modelData.app?.icon ? find.resolveIcon(tile.modelData.app.icon) : ""
            }
            Rectangle {
                visible:art.status!==Image.Ready
                anchors.fill:art; radius:13; color:"#393940"
                Label {
                    anchors.centerIn:parent; font.pixelSize:21
                    text:tile.modelData.key ? (tile.modelData.key==="answer"?"=":"›") : tile.modelData.label.charAt(0).toUpperCase()
                }
            }
            Label {
                x:6; y:61; width:parent.width-12; height:38; font.pixelSize:13
                text:tile.modelData.label; wrapMode:Text.Wrap; maximumLineCount:2
                horizontalAlignment:Text.AlignHCenter
            }
            Label {
                visible:find.pinned(tile.modelData.app)
                anchors.right:parent.right; anchors.rightMargin:12; y:8
                text:"★"; color:find.h.accent; font.pixelSize:13
            }
            MouseArea {
                acceptedButtons:Qt.LeftButton | Qt.RightButton
                id:hit; anchors.fill:parent; hoverEnabled:true; cursorShape:Qt.PointingHandCursor
                onClicked:mouse=>{
                    if (mouse.button===Qt.RightButton) {
                        find.togglePin(tile.modelData.app)
                        return
                    }
                    grid.currentIndex=tile.index
                    query.forceActiveFocus()
                    if (tile.modelData.key) find.choose(tile.index)
                }
                onDoubleClicked:mouse=>{if (mouse.button===Qt.LeftButton && tile.modelData.app) find.choose(tile.index)}
            }
        }
    }
    Rectangle {
        x:parent.width-13; radius:2; width:4; color:"#85858b"
        visible:grid.visibleArea.heightRatio<1
        y:grid.y+grid.visibleArea.yPosition*grid.height
        height:Math.max(12,grid.visibleArea.heightRatio*grid.height)
    }
    Label {
        anchors.centerIn:grid
        visible:!grid.count
        text:query.text.trim()?"Ничего не найдено. Попробуй другое название.":find.pinsOnly?"Во вкладке «Все» нажми правой кнопкой на приложение":"Нет приложений в системном меню"
    }
    Rectangle { x:22; y:parent.height-46; width:parent.width-44; height:1; color:"#333338" }
    Label {
        x:26; y:parent.height-44; height:42; width:parent.width-52; color:"#bbbcc2"; font.pixelSize:13
        text:limit.running?"Можно закрепить до 24 приложений":grid.currentItem?.modelData.key==="answer" ? grid.currentItem.modelData.label :
            "Двойной клик или Enter — открыть     ·     ПКМ — закрепить / убрать     ·     Esc — закрыть"
    }
}
