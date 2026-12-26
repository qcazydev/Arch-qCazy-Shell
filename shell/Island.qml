import QtQuick

Rectangle {
    id: pill
    required property Hub h
    required property real room
    readonly property bool music: !!h.data.playing && !h.notice && !h.data.capture && !h.island
    readonly property string clock: Qt.formatDateTime(h.now,"HH:mm")
    readonly property bool meter: h.notice.startsWith("Звук  ·")
    readonly property real progress: meter ? h.displayVolume/100 :
        music ? (h.data.pos||0)/Math.max(1,h.data.length||1) : 0
    height:32
    width:Math.max(0, Math.min(room,h.island?316:h.notice?274:music?302:h.data.capture?232:164))
    visible:room>=64
    radius:16
    color:hit.containsMouse?"#252529":"#050506"
    border.color:h.island?h.accent:"#424247"
    clip:true
    Behavior on width {NumberAnimation{duration:245*pill.h.speed; easing.type:Easing.OutCubic}}
    Behavior on color {ColorAnimation{duration:120*pill.h.speed}}

    Image {
        visible:pill.music; x:8; y:5; width:22; height:22
        sourceSize.width:64; fillMode:Image.PreserveAspectCrop
        source:visible?(pill.h.data.art||pill.h.wall):""
        asynchronous:true
    }
    Label {
        x:pill.music?40:10; height:30
        width:Math.max(0,parent.width-x-(pill.music?62:10))
        horizontalAlignment:Text.AlignHCenter
        font.pixelSize:13; font.weight:Font.Medium
        text:pill.h.notice || (pill.h.island?"Свернуть  ⌃":
             pill.h.data.capture?"●  "+pill.h.data.capture:
             pill.music?pill.h.headline:pill.clock+"   ·   "+pill.h.now.toLocaleString(Qt.locale("ru_RU"), "dd MMM"))
    }
    Label {
        visible:pill.music; anchors.right:parent.right; anchors.rightMargin:13
        height:30; font.pixelSize:12; color:pill.h.accent; text:pill.clock
    }
    Rectangle {
        visible:pill.meter || pill.music
        x:16; y:28; height:2; radius:1; color:pill.h.accent
        width:Math.max(0,parent.width-32)*Math.min(1,Math.max(0,pill.progress))
        Behavior on width {NumberAnimation{duration:130*pill.h.speed}}
    }
    MouseArea {
        id:hit; anchors.fill:parent; hoverEnabled:true
        acceptedButtons:Qt.LeftButton | Qt.RightButton
        cursorShape:Qt.PointingHandCursor
        onClicked:mouse=>{
            if(mouse.button===Qt.RightButton) pill.h.route("play-pause")
            else pill.h.route(pill.h.data.capture && !pill.h.island?"games":"island")
        }
        onWheel:wheel=>{
            if(wheel.angleDelta.y) pill.h.adjustVolume(wheel.angleDelta.y>0?2:-2)
        }
    }
}
