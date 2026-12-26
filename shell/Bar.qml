import QtQuick
Item{
    id:bar
    required property Hub h
    height:54
    Card{
        color:Qt.rgba(.035,.035,.035,bar.h.cfg.glass/100);x:10;y:7;width:bar.width-20;height:39
        Row{
            id:leftSide; x:8;anchors.verticalCenter:parent.verticalCenter;spacing:4
            Rectangle {
                width:bar.width>=980?88:36; height:32; radius:11
                color:start.containsMouse?"#454548":"#262628"
                ArchLogo { x:9; y:7; width:18; height:18 }
                Label { visible:parent.width>40; x:35; height:32; text:"Пуск"; font.weight:Font.Medium }
                MouseArea {
                    id:start; anchors.fill:parent; hoverEnabled:true
                    cursorShape:Qt.PointingHandCursor; onClicked:bar.h.route("find")
                }
            }
            Repeater{model:bar.width>840?5:3
                Key{required property int index;label:String(index+1);lit:bar.h.ws===index+1;width:bar.width<900?26:39;height:24;anchors.verticalCenter:parent.verticalCenter;onHit:bar.h.route("ws:"+(index+1))}
            }
        }
        Island {
            h:bar.h
            anchors.verticalCenter:parent.verticalCenter
            room:rightSide.x-leftSide.x-leftSide.width-16
            x:Math.min(rightSide.x-width-8, Math.max(leftSide.x+leftSide.width+8,(parent.width-width)/2))
        }
        Row{
            id:rightSide; anchors.right:parent.right;anchors.rightMargin:9;anchors.verticalCenter:parent.verticalCenter;spacing:1
            Key{visible:bar.width>=1220 && bar.h.cfg.phone && !!bar.h.selected.id;label:bar.h.selected.battery>=0?"Тел. "+bar.h.selected.battery+"%":"Android";onHit:bar.h.route("phone")}
            Key{visible:bar.width>=980;label:bar.h.mode;onHit:bar.h.route("drawer")}
            Key{visible:bar.width>840;icon:"wifi";opacity:bar.h.data.wifi?1:.45;onHit:bar.h.route("wifi")}
            Key{visible:bar.width>840;icon:"bt";opacity:bar.h.data.bt?1:.45;onHit:bar.h.route("bluetooth")}
            Rectangle {
                visible:!!bar.h.layoutCode
                width:38; height:23; radius:7; color:"#29292c"
                anchors.verticalCenter:parent.verticalCenter
                Label { anchors.centerIn:parent; text:bar.h.layoutCode; font.pixelSize:12; font.weight:Font.DemiBold }
            }
            Key{icon:bar.h.data.muted?"mute":"volume";onHit:bar.h.route("mute")}
            Key {
                property real shown:bar.h.displayVolume
                Behavior on shown { NumberAnimation { duration:115*bar.h.speed } }
                width:58; label:shown>=0?Math.round(shown)+"%":"—"
                visible:bar.width>780; onHit:bar.h.route("sound")
                WheelHandler {
                    target:null
                    onWheel:event=>{if(event.angleDelta.y)bar.h.adjustVolume(event.angleDelta.y>0?2:-2)}
                }
            }
            Key{visible:bar.width>=980;icon:"bell";opacity:bar.h.data.dnd?.45:1;onHit:bar.h.route("events")}
            Key{icon:"tune";lit:bar.h.drawer;onHit:bar.h.route("drawer")}
            Key{icon:"gear";lit:bar.h.panel;onHit:bar.h.route("settings")}
        }
    }
}
