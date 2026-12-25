import QtQuick
Item{
    id:bar
    required property Hub h
    height:54
    Card{
        x:10;y:7;width:bar.width-20;height:39
        Row{
            x:8;anchors.verticalCenter:parent.verticalCenter;spacing:4
            Key{icon:"arch";onHit:bar.h.route("find")}
            Repeater{model:bar.width>840?5:3
                Key{required property int index;label:String(index+1);lit:bar.h.ws===index+1;width:bar.width<900?26:39;height:24;anchors.verticalCenter:parent.verticalCenter;onHit:bar.h.route("ws:"+(index+1))}
            }
        }
        Key{
            id:pill
            height:31;anchors.centerIn:parent
            label:bar.h.notice || (bar.h.island?"Свернуть":Qt.formatDateTime(bar.h.now,"HH:mm")+"    ·    "+bar.h.now.toLocaleString(Qt.locale("ru_RU"), "dd MMM"))
            width:Math.min(bar.width*.34,Math.max(164,implicitWidth+(bar.h.notice?55:0)))
            base:bar.h.notice?"#eeeeee":"#181818";lit:bar.h.notice!==""
            Behavior on width{NumberAnimation{duration:270;easing.type:Easing.OutCubic}}
            onHit:bar.h.route("island")
        }
        Row{
            anchors.right:parent.right;anchors.rightMargin:9;anchors.verticalCenter:parent.verticalCenter;spacing:1
            Key{visible:bar.width>=980;label:bar.h.mode;onHit:bar.h.route("drawer")}
            Key{visible:bar.width>840;icon:"wifi";opacity:bar.h.data.wifi?1:.45;onHit:bar.h.route("wifi")}
            Key{visible:bar.width>840;icon:"bt";opacity:bar.h.data.bt?1:.45;onHit:bar.h.route("bluetooth")}
            Key{icon:bar.h.data.muted?"mute":"volume";onHit:bar.h.route("mute")}
            Key{label:(bar.h.data.volume>=0?bar.h.data.volume+"%":"—");visible:bar.width>780;onHit:bar.h.route("sound")}
            Key{icon:"tune";lit:bar.h.drawer;onHit:bar.h.route("drawer")}
            Key{icon:"power";onHit:bar.h.route("drawer")}
        }
    }
}
