import QtQuick
Card{
    id:find
    required property Hub h
    width:720; height:570; color:"#ed0b0b0e"
    property bool hiddenOnly:false
    property bool dockOnly:false
    MouseArea { anchors.fill: parent }
    readonly property var catalog: h.apps.map(a => ({label:a.name, app:a}))
        .sort((a,b) => a.label.localeCompare(b.label))
    readonly property var favorites: h.cfg.favorites || []
    property bool pinsOnly:true
    readonly property bool listing: !pinsOnly && !hiddenOnly && !dockOnly && !query.text.trim()
    function tab(name) {
        pinsOnly=name==="pins"
        hiddenOnly=name==="hidden"
        dockOnly=name==="dock"
        query.text=""
        query.forceActiveFocus()
        Qt.callLater(find.selectFirst)
    }
    function pinned(entry) {
        return !!entry && favorites.includes(entry.id)
    }
    function context(entry,point) {
        if (!entry) return
        popup.appId=entry.id
        popup.x=Math.max(10,Math.min(point.x,width-popup.width-10))
        popup.y=Math.max(10,Math.min(point.y,height-popup.height-10))
        popup.forceActiveFocus()
    }
    onVisibleChanged:if (!visible) popup.appId=""; else reset()
    readonly property var actions: [
        ["Настройки qCazy Shell","settings"], ["Виджеты и док","parts"],
        ["Телефон","phone"], ["Игры и запись","games"], ["Копии настроек","copies"],
        ["Уведомления","events"], ["Инструменты","tools"], ["Управление","drawer"],
        ["Режим фокуса","focus"], ["Ночной режим","night"], ["Снимок экрана","screenshot"],
        ["Подключиться к Wi-Fi","wifi"], ["Bluetooth","bluetooth"],
        ["Диспетчер задач","tasks"], ["Управление программами","software"],
        ["Установить приложения","packages"], ["Справка","help"],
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
        if (!s && dockOnly) {
            const ids=h.dockItems.concat(Object.keys(h.shortcuts).filter(id=>id!==":find" && !h.dockItems.includes(id)))
            return ids.map(id=>({id:id,label:h.titleFor(id),app:h.entry(id)}))
        }
        const shown=catalog.filter(r=>!h.hiddenApps.includes(r.app.id))
        if (!s && hiddenOnly) return catalog.filter(r=>h.hiddenApps.includes(r.app.id))
        if (!s) return pinsOnly ? shown.filter(r=>pinned(r.app)) : shown
        const rows = shown.filter(r => r.label.toLowerCase().includes(s) ||
                                     (r.app.id || "").toLowerCase().includes(s))
        const ops = actions.filter(r => r[0].toLowerCase().includes(s))
                           .map(r => ({label:r[0], key:r[1]}))
        return rows.concat(ops)
    }
    function choose(i){
        const r=matches[i];if(!r)return
        if(r.key==="answer")return
        if(r.id) {
            if (!h.shortcuts[r.id] && !r.app) return
            h.launch(r.id)
            return
        }
        h.route("close")
        if(r.key)h.route(r.key)
        else h.launchApp(r.app)
    }
    function selectFirst() {
        grid.currentIndex = grid.count ? 0 : -1
        grid.positionViewAtBeginning()
    }
    function reset() {
        tab("pins")
        selectFirst()
        query.forceActiveFocus()
    }
    ArchLogo { x:25; y:22; width:27; height:27 }
    Label {
        x:65; y:17; height:36
        text:"Пуск"; font.pixelSize:22; font.weight:Font.DemiBold
    }
    Row {
        x:find.width-452; y:18; spacing:6
        Key {label:"Диспетчер задач"; base:"#262629"; onHit:find.h.route("tasks")}
        Key {label:"Файлы"; base:"#262629"; onHit:find.h.route("files")}
        Key {icon:"software"; base:"#262629"; onHit:find.h.route("software")}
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
        Key {label:"Закреплённые"; height:30; lit:find.pinsOnly; onHit:find.tab("pins")}
        Key {label:"Все приложения"; height:30; lit:find.listing; onHit:find.tab("all")}
        Key {label:"Док"; height:30; lit:find.dockOnly; onHit:find.tab("dock")}
        Key {label:"Скрытые"; height:30; visible:find.h.hiddenApps.length>0 || find.hiddenOnly; lit:find.hiddenOnly; onHit:find.tab("hidden")}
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
        clip:true; cellWidth:find.listing?width:width/6; cellHeight:find.listing?53:112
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
            AppIcon {
                x:find.listing?54:(parent.width-width)/2
                y:find.listing?10:13
                width:find.listing?33:42; height:width; h:find.h; app:tile.modelData.app
                fallback:tile.modelData.id?tile.modelData.label:tile.modelData.key==="answer"?"=":"›"
            }
            Label {
                visible:find.listing; x:12; width:32; height:parent.height
                color:"#a0a0aa"; font.weight:Font.DemiBold
                horizontalAlignment:Text.AlignHCenter
                text:{
                    const initial=tile.modelData.label.charAt(0).toUpperCase()
                    const prev=find.matches[tile.index-1]?.label || ""
                    return initial===prev.charAt(0).toUpperCase()?"":initial
                }
            }
            Label {
                x:find.listing?103:6; y:find.listing?0:61
                width:parent.width-(find.listing?212:12); height:find.listing?parent.height:38
                font.pixelSize:find.listing?15:13
                text:tile.modelData.label; wrapMode:Text.Wrap; maximumLineCount:find.listing?1:2
                horizontalAlignment:find.listing?Text.AlignLeft:Text.AlignHCenter
            }
            Rectangle {
                visible:find.h.dockItems.includes(tile.modelData.id || tile.modelData.app?.id)
                x:find.listing?parent.width-86:(parent.width-width)/2
                y:find.listing?25:101; width:17; height:3; radius:2; color:find.h.accent
            }
            Label {
                visible:find.pinned(tile.modelData.app)
                anchors.right:parent.right; anchors.rightMargin:find.listing?48:12; y:find.listing?17:8
                text:"★"; color:find.h.accent; font.pixelSize:13
            }
            MouseArea {
                acceptedButtons:Qt.LeftButton | Qt.RightButton
                id:hit; anchors.fill:parent; hoverEnabled:true; cursorShape:Qt.PointingHandCursor
                onClicked:mouse=>{
                    if (mouse.button===Qt.RightButton) {
                        find.context(tile.modelData.id?tile.modelData:tile.modelData.app,hit.mapToItem(find,mouse.x,mouse.y))
                        return
                    }
                    grid.currentIndex=tile.index
                    query.forceActiveFocus()
                    if (tile.modelData.key) find.choose(tile.index)
                }
                onDoubleClicked:mouse=>{if (mouse.button===Qt.LeftButton && (tile.modelData.app || tile.modelData.id)) find.choose(tile.index)}
            }
            Key {
                visible:find.listing; label:"•••"; width:36; height:32
                anchors.right:parent.right; anchors.rightMargin:7; y:10
                onHit:find.context(tile.modelData.app,mapToItem(find,0,height))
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
        anchors.centerIn:grid; anchors.verticalCenterOffset:emptyButton.visible?-26:0
        visible:!grid.count
        text:query.text.trim()?"Ничего не найдено. Попробуй другое название.":find.pinsOnly?"Чтобы закрепить приложение, открой список и нажми •••":find.hiddenOnly?"Скрытых приложений нет":"Нет приложений в системном меню"
    }
    Key {
        id:emptyButton
        visible:!grid.count && find.pinsOnly && !query.text.trim()
        label:"Все приложения  →"; lit:true
        anchors.centerIn:grid; anchors.verticalCenterOffset:19
        onHit:find.tab("all")
    }
    Rectangle { x:22; y:parent.height-46; width:parent.width-44; height:1; color:"#333338" }
    Label {
        x:26; y:parent.height-44; height:42; width:parent.width-52; color:"#bbbcc2"; font.pixelSize:13
        text:find.h.saveText==="Ошибка записи"?"Не удалось сохранить настройки":grid.currentItem?.modelData.key==="answer" ? grid.currentItem.modelData.label :
            find.dockOnly && !query.text.trim()?"Полоска — в доке     ·     ПКМ — переместить, добавить или убрать":
            "Двойной клик или Enter — открыть     ·     ПКМ — действия     ·     Esc — закрыть"
    }
    MouseArea {
        anchors.fill:parent; visible:!!popup.appId
        acceptedButtons:Qt.AllButtons
        onClicked:popup.closed()
        onWheel:wheel=>wheel.accepted=true
    }
    AppMenu {
        id:popup; h:find.h; visible:!!appId; fromDock:find.dockOnly && !query.text.trim()
        onClosed:{appId="";query.forceActiveFocus()}
    }
}
