import QtQuick

Item {
    id:dock
    required property Hub h
    readonly property var items:h.dockItems.filter(id=>h.shortcuts[id] || h.entry(id))
    readonly property real idealWidth:Math.min(14,items.length)*53+84
    readonly property bool shown:h.started && (hover.hovered || h.windows===0 || h.dockPin || !!h.dockMenu)
    property real reveal:shown?1:0
    width:idealWidth; height:96
    Behavior on reveal {NumberAnimation{duration:240*dock.h.speed;easing.type:Easing.OutCubic}}
    HoverHandler {id:hover}
    Rectangle {
        anchors.horizontalCenter:parent.horizontalCenter
        y:89; width:80; height:4; radius:2; color:"#bfffffff"; opacity:1-dock.reveal
    }
    Card {
        color:Qt.rgba(.035,.035,.035,dock.h.cfg.glass/100)
        x:5; y:98-67*dock.reveal; height:62; width:dock.width-10; radius:20
        component Button: Item {
            id:button
            required property string keyId
            readonly property var app:dock.h.entry(keyId)
            readonly property var shortcut:dock.h.shortcuts[keyId]
            readonly property bool hot:mouse.containsMouse
            width:53; height:54
            Rectangle {
                anchors.centerIn:parent; width:46; height:46; radius:14
                color:mouse.pressed?"#4fffffff":button.hot?"#26ffffff":"transparent"
            }
            Item {
                anchors.centerIn:parent
                anchors.verticalCenterOffset:button.hot?-3:0
                Behavior on anchors.verticalCenterOffset {NumberAnimation{duration:125*dock.h.speed}}
                width:button.app?31:23; height:width; scale:button.hot?1.18:1
                Behavior on scale {NumberAnimation{duration:145*dock.h.speed}}
                AppIcon {anchors.fill:parent; visible:!!button.app; h:dock.h; app:button.app}
                Glyph {
                    anchors.fill:parent; visible:!!button.shortcut
                    icon:button.keyId===":find"?"arch":button.keyId===":screenshot"?"shot":(button.shortcut?.[1]||"")
                }
            }
            MouseArea {
                id:mouse; anchors.fill:parent; hoverEnabled:true
                acceptedButtons:Qt.LeftButton|Qt.RightButton
                cursorShape:Qt.PointingHandCursor
                onEntered:{
                    dock.tip=dock.h.titleFor(button.keyId)
                    dock.tipX=button.mapToItem(dock,width/2,0).x
                }
                onExited:dock.tip=""
                onClicked:event=>{
                    dock.tip=""
                    if(event.button===Qt.LeftButton) dock.h.launch(button.keyId)
                    else dock.h.showContext(button.keyId,button.mapToItem(dock,width/2,0).x-dock.width/2)
                }
            }
        }
        ListView {
            id:list
            x:67; y:4; width:Math.max(0,parent.width-74); height:54
            orientation:ListView.Horizontal; clip:true; boundsBehavior:Flickable.StopAtBounds
            model:dock.items
            delegate:Button {required property string modelData; keyId:modelData}
            onCountChanged:if(count)Qt.callLater(()=>list.positionViewAtEnd())
            WheelHandler {
                target:null
                onWheel:event=>{
                    list.contentX=Math.max(0,Math.min(list.contentWidth-list.width,
                        list.contentX+(event.angleDelta.y>0?-53:53)))
                    dock.tip=""
                }
            }
        }
        Rectangle {
            visible:!!list.count; width:1; height:24; y:19
            x:62; color:"#4affffff"
        }
        Button {x:6; y:4; keyId:":find"}
    }
    property string tip:""
    property real tipX:0
    Rectangle {
        visible:!!dock.tip && !dock.h.dockMenu
        height:28; width:Math.min(dock.width,title.implicitWidth+22)
        x:Math.max(0,Math.min(dock.width-width,dock.tipX-width/2))
        color:"#141417"; radius:10; border.color:"#38ffffff"
        Label {id:title; anchors.centerIn:parent; width:parent.width-16; horizontalAlignment:Text.AlignHCenter; text:dock.tip; font.pixelSize:12}
    }
}
