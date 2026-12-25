import QtQuick
Card {
    id:p
    required property Hub h
    property bool compact:false
    color:Qt.rgba(.035,.035,.035,p.h.cfg.glass/100)
    height:compact?136:224
    property int artSize:compact?95:116
    Image {
        x:19;y:19;width:p.artSize;height:width;sourceSize.width:360;fillMode:Image.PreserveAspectCrop
        source:p.h.data.art || p.h.wall
        horizontalAlignment: Image.AlignRight
        asynchronous:true
        MouseArea{anchors.fill:parent;cursorShape:Qt.PointingHandCursor;onClicked:p.h.route("play-pause")}
    }
    Item {
        x:p.artSize+37;y:17;width:p.width-x-18;height:p.artSize
        Label{width:parent.width;text:p.h.headline;font.pixelSize:17;font.weight:Font.DemiBold}
        Label{y:26;width:parent.width;text:p.h.subtitle;color:"#bbb";font.pixelSize:12}
        Rectangle{y:p.compact?50:58;width:parent.width;height:3;radius:2;color:"#484848"
            Rectangle{width:parent.width*Math.min(1,(p.h.data.pos||0)/Math.max(p.h.data.length||1,1));height:3;radius:2;color:p.h.accent}
        }
        Label{visible:!p.compact;y:64;text:p.h.fmt(p.h.data.pos);font.pixelSize:10;color:"#ccc"}
        Label{visible:!p.compact;y:64;anchors.right:parent.right;text:p.h.fmt(p.h.data.length);font.pixelSize:10;color:"#ccc"}
        Row{
            anchors.horizontalCenter:parent.horizontalCenter;y:p.compact?60:82;spacing:9
            Key{icon:"previous";onHit:p.h.route("previous")}
            Key{icon:p.h.data.playing?"pause":"play";size:21;onHit:p.h.route("play-pause")}
            Key{icon:"next";onHit:p.h.route("next")}
        }
    }
    Row{
        visible:!p.compact;x:19;y:149;spacing:3;height:54
        Repeater{model:48
            Rectangle {
                required property int index
                anchors.bottom:parent.bottom
                width:(p.width-38-47*3)/48
                height:Math.max(3,Math.min(54,(p.h.bars[index]||0)*.54))
                radius:1;color:p.h.accent
                Behavior on height{NumberAnimation{duration:55}}
            }
        }
    }
}
