import QtQuick

Item {
    id:dock
    required property Hub h
    readonly property var pins:h.dockItems.filter(id=>h.shortcuts[id] || h.entry(id))
    // Keep delegates alive when another window joins an existing group.
    readonly property string itemKeys:JSON.stringify(pins.concat(Array.from(h.groups.byId.keys()).filter(id=>!pins.includes(id))))
    readonly property var items:JSON.parse(itemKeys)
    property string hoveredId:""
    property string previewId:""
    readonly property bool previewOpen:preview.visible
    readonly property real previewX:preview.x
    property int dropIndex:-1
    property string dragging:""
    property real dragX:0
    function drop(id,index) {
        const order=h.dockItems.slice()
        const target=order.indexOf(pins[index])
        const from=order.indexOf(id)
        if(from>=0) {
            if(target>=0 && target!==from) h.moveDock(id,target-from)
        } else if(h.entry(id)) {
            if(order.length>=24){h.flash("В доке уже 24 ярлыка");return}
            order.splice(target<0?order.length:target,0,id)
            h.put("dockItems",order)
        }
    }
    function cancelHover() {
        delay.stop(); hide.stop(); previewId=""; hoveredId=""; tip=""
    }
    Timer {
        id:delay; interval:350
        onTriggered:if(dock.hoveredId && !dock.h.dockMenu && !dock.dragging)
            dock.previewId=dock.hoveredId
    }
    Timer {
        id:hide; interval:240
        onTriggered:if(!preview.hovered && !dock.hoveredId)dock.previewId=""
    }
    onVisibleChanged:if(!visible)cancelHover()
    onItemKeysChanged:if(dragging || hoveredId || previewId){
        dragging=""; dropIndex=-1
        cancelHover()
    }
    readonly property real idealWidth:Math.min(14,items.length)*53+84
    readonly property bool shown:h.started && (hover.hovered || previewOpen || !!dragging || h.windows===0 || h.dockPin || !!h.dockMenu)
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
            readonly property var clients:dock.h.groups.windows(keyId)
            readonly property bool active:clients.some(w=>w.activated)
            width:53; height:54
            opacity:dock.dragging===keyId ? 0.48 : 1
            Rectangle {
                anchors.horizontalCenter:parent.horizontalCenter; y:50; height:3; radius:2
                visible:button.clients.length>0
                width:button.active?22:button.clients.length>1?12:5
                color:button.active?dock.h.accent:"#acffffff"
                Behavior on width {NumberAnimation{duration:140*dock.h.speed}}
            }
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
                AppIcon {anchors.fill:parent; visible:!button.shortcut; h:dock.h; app:button.app; fallback:dock.h.titleFor(button.keyId)}
                Glyph {
                    anchors.fill:parent; visible:!!button.shortcut
                    icon:button.keyId===":find"?"arch":button.keyId===":screenshot"?"shot":(button.shortcut?.[1]||"")
                }
            }
            MouseArea {
                id:mouse; anchors.fill:parent; hoverEnabled:true
                acceptedButtons:Qt.LeftButton|Qt.RightButton
                cursorShape:Qt.PointingHandCursor
                property real origin:0
                property bool moved:false
                preventStealing:true
                onEntered:{
                    if(dock.dragging)return
                    dock.cancelHover()
                    dock.hoveredId=button.keyId
                    dock.tip=dock.h.titleFor(button.keyId)
                    dock.tipX=button.mapToItem(dock,width/2,0).x
                    if(button.clients.length)delay.restart()
                }
                onExited:{dock.tip="";dock.hoveredId="";delay.stop();hide.restart()}
                onPressed:event=>{
                    dock.cancelHover()
                    moved=false
                    origin=mapToItem(list,event.x,0).x
                }
                onPositionChanged:event=>{
                    if(!(pressedButtons & Qt.LeftButton) || (!button.app && !dock.pins.includes(button.keyId)))return
                    const x=mapToItem(list,event.x,0).x
                    if(!moved && Math.abs(x-origin)<7)return
                    moved=true
                    dock.dragging=button.keyId
                    dock.dragX=Math.min(dock.width-26,Math.max(26,mapToItem(dock,event.x,0).x))
                    const last=dock.pins.length-(dock.pins.includes(button.keyId)?1:0)
                    dock.dropIndex=Math.max(0,Math.min(last,Math.floor((x+list.contentX)/53)))
                }
                onCanceled:{dock.dragging="";dock.dropIndex=-1}
                onReleased:event=>{
                    if(!moved)return
                    const target=dock.dropIndex
                    dock.dragging="";dock.dropIndex=-1
                    if(target>=0 && event.y>-25 && event.y<height+25)dock.drop(button.keyId,target)
                }
                onClicked:event=>{
                    if(moved)return
                    if(event.button===Qt.LeftButton) dock.h.groups.next(button.keyId)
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
            Rectangle {
                parent:list.contentItem
                visible:dock.dropIndex>=0
                x:dock.dropIndex*53+2; y:2; width:49; height:50; radius:14
                color:"#24ffffff"; border.color:dock.h.accent
            }
            WheelHandler {
                target:null
                onWheel:event=>{
                    list.contentX=Math.max(0,Math.min(list.contentWidth-list.width,
                        list.contentX+(event.angleDelta.y>0?-53:53)))
                    dock.cancelHover()
                }
            }
        }
        Rectangle {
            visible:!!list.count; width:1; height:24; y:19
            x:62; color:"#4affffff"
        }
        Button {x:6; y:4; keyId:":find"}
    }
    Rectangle {
        visible:!!dock.dragging
        x:dock.dragX-24; y:19; width:48; height:48; radius:14
        color:"#ed26262c"; border.color:"#80ffffff"
        AppIcon {anchors.centerIn:parent;width:32;height:32;h:dock.h
            visible:!dock.h.shortcuts[dock.dragging];app:dock.h.entry(dock.dragging)}
        Glyph {anchors.centerIn:parent;width:25;height:25;visible:!!dock.h.shortcuts[dock.dragging]
            icon:dock.dragging===":screenshot"?"shot":(dock.h.shortcuts[dock.dragging]?.[1]||"")}
    }
    property string tip:""
    property real tipX:0
    Rectangle {
        visible:!!dock.tip && !dock.h.dockMenu && !dock.previewOpen
        height:28; width:Math.min(dock.width,title.implicitWidth+22)
        x:Math.max(0,Math.min(dock.width-width,dock.tipX-width/2))
        color:"#141417"; radius:10; border.color:"#38ffffff"
        Label {id:title; anchors.centerIn:parent; width:parent.width-16; horizontalAlignment:Text.AlignHCenter; text:dock.tip; font.pixelSize:12}
    }
    DockPreview {
        id:preview; h:dock.h; appId:dock.previewId
        visible:!!appId && !!client && !dock.h.dockMenu && !dock.h.quiet
        x:dock.width<width?(dock.width-width)/2:Math.max(0,Math.min(dock.width-width,dock.tipX-width/2))
        y:-172
        onHoveredChanged:{if(hovered)hide.stop();else hide.restart()}
        onDone:dock.cancelHover()
    }
}
