import QtQuick
Item{
    id:bar
    required property Hub h
    height:54
    Card{
        color:Qt.rgba(.035,.035,.035,bar.h.cfg.glass/100);x:10;y:7;width:bar.width-20;height:39
        Row{
            x:8;anchors.verticalCenter:parent.verticalCenter;spacing:4
            Key{icon:"arch";size:21;onHit:bar.h.route("find")}
            Repeater{model:bar.width>840?5:3
                Key{required property int index;label:String(index+1);lit:bar.h.ws===index+1;width:bar.width<900?26:39;height:24;anchors.verticalCenter:parent.verticalCenter;onHit:bar.h.route("ws:"+(index+1))}
            }
        }
        Key{
            id:pill
            height:31;anchors.centerIn:parent
            property bool showCover:!bar.h.notice && !bar.h.data.capture && !!bar.h.data.playing
            gutter:showCover?27:0
            Image{visible:pill.showCover;x:8;y:5;width:21;height:21;sourceSize.width:72;fillMode:Image.PreserveAspectCrop
                horizontalAlignment:Image.AlignRight;source:bar.h.data.art||bar.h.wall;asynchronous:true}
            Rectangle{height:2;y:28;x:15;radius:1;visible:pill.showCover && !!bar.h.data.length
                width:Math.max(0,pill.width-30)*Math.min(1,(bar.h.data.pos||0)/Math.max(1,bar.h.data.length||1));color:bar.h.accent}
            label:bar.h.notice || (bar.h.data.capture?"●  "+bar.h.data.capture:"") || (bar.h.island?"Свернуть":Qt.formatDateTime(bar.h.now,"HH:mm")+"    ·    "+bar.h.now.toLocaleString(Qt.locale("ru_RU"), "dd MMM"))
            width:Math.min(bar.width*.29,Math.max(164,implicitWidth+(bar.h.notice?55:0)))
            base:bar.h.notice?"#eeeeee":"#181818";lit:bar.h.notice!==""
            Behavior on width{NumberAnimation{duration:270*bar.h.speed;easing.type:Easing.OutCubic}}
            onHit:bar.h.route(bar.h.data.capture?"games":"island")
        }
        Row{
            anchors.right:parent.right;anchors.rightMargin:9;anchors.verticalCenter:parent.verticalCenter;spacing:1
            Key{visible:bar.width>=1220 && bar.h.cfg.phone && !!bar.h.selected.id;label:bar.h.selected.battery>=0?"Тел. "+bar.h.selected.battery+"%":"Android";onHit:bar.h.route("phone")}
            Key{visible:bar.width>=980;label:bar.h.mode;onHit:bar.h.route("drawer")}
            Key{visible:bar.width>840;icon:"wifi";opacity:bar.h.data.wifi?1:.45;onHit:bar.h.route("wifi")}
            Key{visible:bar.width>840;icon:"bt";opacity:bar.h.data.bt?1:.45;onHit:bar.h.route("bluetooth")}
            Key{icon:bar.h.data.muted?"mute":"volume";onHit:bar.h.route("mute")}
            Key{label:(bar.h.data.volume>=0?bar.h.data.volume+"%":"—");visible:bar.width>780;onHit:bar.h.route("sound")}
            Key{icon:"tune";lit:bar.h.drawer;onHit:bar.h.route("drawer")}
            Key{icon:"gear";lit:bar.h.panel;onHit:bar.h.route("settings")}
        }
    }
}
