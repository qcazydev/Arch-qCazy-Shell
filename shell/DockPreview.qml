import QtQuick

Card {
    id:preview
    required property Hub h
    required property string appId
    property int page:0
    readonly property var clients:h.groups.windows(appId)
    readonly property var client:clients[page] || clients[0] || null
    readonly property bool hovered:hover.hovered
    signal done()
    width:288; height:191; radius:18; color:"#f20e0e12"; clip:true
    onAppIdChanged:page=0
    HoverHandler {id:hover}
    Label {
        x:14; y:4; height:32; width:clients.length>1?143:224
        text:preview.client?.title || preview.h.titleFor(preview.appId)
        font.pixelSize:13; font.weight:Font.Medium
    }
    Row {
        x:159; y:5; visible:preview.clients.length>1
        Key {label:"‹"; width:27; height:30; onHit:preview.step(-1)}
        Label {width:45;height:30;horizontalAlignment:Text.AlignHCenter;font.pixelSize:12
            text:(preview.clients.indexOf(preview.client)+1)+" / "+preview.clients.length}
        Key {label:"›"; width:27; height:30; onHit:preview.step(1)}
    }
    Key {x:253; y:5; width:28; height:30; icon:"close"; onHit:preview.client?.close()}
    function step(delta) {
        const n=clients.length
        if(n) page=(clients.indexOf(client)+n+delta)%n
    }
    Rectangle {
        x:9; y:40; width:270; height:142; radius:11; color:"#222229"; clip:true
        AppIcon {
            width:52;height:52;anchors.centerIn:parent;h:preview.h
            app:preview.h.entry(preview.appId);fallback:preview.h.titleFor(preview.appId)
            visible:!capture.item?.ready
        }
        Loader {
            id:capture; anchors.fill:parent
            active:preview.visible && !!preview.client && !!preview.h.captureUrl.toString()
            source:preview.h.captureUrl
            onLoaded:item.client=Qt.binding(()=>preview.client)
        }
        MouseArea {
            anchors.fill:parent; cursorShape:Qt.PointingHandCursor
            onClicked:{preview.h.groups.focus(preview.client);preview.done()}
            onWheel:event=>preview.step(event.angleDelta.y>0?-1:1)
        }
    }
}
