import QtQuick

Card {
    id: menu
    required property Hub h
    property string appId:""
    property bool fromDock:false
    readonly property bool isStart:appId===":find"
    readonly property bool running:fromDock && h.groups.windows(appId).length>0
    readonly property bool transientWindow:appId.startsWith(":window:")
    property string warning:""
    signal closed()
    readonly property var app: h.entry(appId)
    readonly property int slot:h.dockItems.indexOf(appId)
    readonly property bool favorite:(h.cfg.favorites||[]).includes(appId)
    readonly property bool hidden:h.hiddenApps.includes(appId)
    width:266; height:rows.height+20
    color:"#151519"; radius:17
    onAppIdChanged:warning=""
    Keys.onEscapePressed:closed()
    function toggle(field) {
        warning=h.toggleItem(field,appId)
        if (!warning) closed()
    }
    MouseArea {anchors.fill:parent}
    component Option: Rectangle {
        required property string title
        required property string symbol
        signal chosen()
        width:246; height:36; radius:9
        color:mouse.containsMouse?"#34343b":"transparent"
        Label {x:9; width:24; height:36; horizontalAlignment:Text.AlignHCenter; text:parent.symbol; color:menu.h.accent}
        Label {x:42; width:200; height:36; text:parent.title; font.pixelSize:13}
        MouseArea {
            id:mouse; anchors.fill:parent; hoverEnabled:true
            cursorShape:Qt.PointingHandCursor
            onClicked:parent.chosen()
        }
    }
    Column {
        id:rows; x:10; y:10; spacing:2
        Item {
            width:246; height:41
            ArchLogo {visible:menu.isStart; x:10; y:6; width:26; height:26}
            AppIcon {visible:!menu.isStart; x:8; y:4; width:30; height:30; app:menu.app; h:menu.h; fallback:menu.h.titleFor(menu.appId)}
            Label {x:48; height:38; width:192; font.weight:Font.DemiBold; text:menu.h.titleFor(menu.appId)}
        }
        Rectangle {width:238; x:4; height:1; color:"#393940"}
        Option {visible:menu.running || !!menu.app || !!menu.h.shortcuts[menu.appId]
            title:menu.running?"Перейти к окну":"Открыть"; symbol:"↗"
            onChosen:{
                if(menu.running) menu.h.groups.next(menu.appId)
                else menu.h.launch(menu.appId)
                menu.closed()
            }
        }
        Option {
            visible:menu.running && !menu.transientWindow
            title:"Открыть новое окно"; symbol:"+"
            onChosen:{menu.h.groups.newWindow(menu.appId);menu.closed()}
        }
        Option {
            visible:menu.running
            title:"Закрыть окно"; symbol:"×"
            onChosen:{menu.h.groups.closeOne(menu.appId);menu.closed()}}
        Option {
            visible:menu.isStart
            title:"Диспетчер задач"; symbol:"▥"
            onChosen:{menu.h.route("tasks");menu.closed()}
        }
        Option {
            visible:!menu.isStart && !menu.transientWindow
            title:menu.slot>=0?"Открепить от дока":"Закрепить в доке"
            symbol:menu.slot>=0?"−":"+"
            onChosen:menu.toggle("dockItems")
        }
        Option {
            visible:!!menu.app && !menu.hidden
            title:menu.favorite?"Открепить от «Пуска»":"Закрепить в «Пуске»"
            symbol:menu.favorite?"★":"☆"
            onChosen:menu.toggle("favorites")
        }
        Option {
            visible:!menu.isStart && menu.fromDock && menu.slot>0
            title:"Сдвинуть влево"; symbol:"←"
            onChosen:{menu.h.moveDock(menu.appId,-1);menu.closed()}
        }
        Option {
            visible:!menu.isStart && menu.fromDock && menu.slot>=0 && menu.slot<menu.h.dockItems.length-1
            title:"Сдвинуть вправо"; symbol:"→"
            onChosen:{menu.h.moveDock(menu.appId,1);menu.closed()}
        }
        Option {
            visible:!!menu.app && !menu.fromDock
            title:menu.hidden?"Вернуть в «Пуск»":"Скрыть из «Пуска»"; symbol:menu.hidden?"↶":"×"
            onChosen:menu.toggle("hiddenApps")
        }
        Option {
            visible:!!menu.app && !menu.fromDock
            title:"Управление программами"; symbol:"⚙"
            onChosen:{menu.h.dismiss();menu.h.command("software");menu.closed()}
        }
        Label {visible:!!menu.warning; width:240; height:28; text:menu.warning; color:"#ffbca8"}
    }
}
