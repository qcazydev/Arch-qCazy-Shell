import QtQuick
Card{
    id:drawer
    required property Hub h
    property string confirm:""
    width:408;height:610;color:"#fa090909"
    onVisibleChanged:confirm=""
    Timer{id:powerTimer;interval:4000;onTriggered:drawer.confirm=""}
    function power(s){
        if(confirm===s){h.route(s);confirm=""}
        else {confirm=s;powerTimer.restart()}
    }
    MouseArea { anchors.fill:parent }
    Column{
        x:21;y:16;spacing:14
        Row{
            Label{width:330;height:36;text:"Управление";font.pixelSize:22;font.weight:Font.DemiBold}
            Key{icon:"close";onHit:drawer.h.route("close")}
        }
        Grid{
            columns:2;spacing:8
            Repeater{model:["Wi-Fi","Bluetooth","Микрофон","Не беспокоить"]
                Key{
                    required property string modelData;required property int index
                    width:179;height:44;label:modelData
                    base:"#222";lit:!![drawer.h.data.wifi,drawer.h.data.bt,drawer.h.data.micOk&&!drawer.h.data.micOff,drawer.h.data.dnd][index]
                    onHit:drawer.h.route(["wifi","bluetooth","microphone","dnd"][index])
                }
            }
        }
        Row{
            spacing:10
            Key{icon:drawer.h.data.muted?"mute":"volume";onHit:drawer.h.route("mute")}
            Item{
                id:slider;width:206;height:34
                property int percent:drag.pressed?Math.round(Math.min(1,Math.max(0,drag.mouseX/width))*100):Math.max(0,Math.min(100,drawer.h.data.volume||0))
                Rectangle{width:parent.width;height:7;radius:4;y:14;color:"#333"
                    Rectangle{height:7;width:parent.width*slider.percent/100;color:"white";radius:4}
                }
                MouseArea{id:drag;anchors.fill:parent;cursorShape:Qt.PointingHandCursor
                    onReleased:mouse=>drawer.h.route("volume:"+Math.round(Math.min(1,Math.max(0,mouse.x/width))*100))
                }
            }
            Label{height:34;width:48;text:slider.percent+"%"}
            Key{icon:"tune";onHit:drawer.h.route("sound")}
        }
        Card{
            width:366;height:77;color:"#151515";radius:13;border.color:"#282828"
            Row{anchors.centerIn:parent
                Repeater{
                    model:["CPU","GPU","RAM","SSD"]
                    Column{
                        required property string modelData;required property int index;spacing:5
                        Label{width:85;horizontalAlignment:Text.AlignHCenter;font.pixelSize:12;color:"#aaa"
                            text:parent.modelData+" "+([drawer.h.data.cpuTemp,drawer.h.data.gpuTemp,"",""][parent.index]||"")}
                        Label{width:85;horizontalAlignment:Text.AlignHCenter
                            text:[(drawer.h.data.cpuUse||0)+"%",drawer.h.data.gpuUse||"—",(drawer.h.data.ram||0)+" GiB",(drawer.h.data.space||0)+" GiB"][parent.index]}
                    }
                }
            }
        }
        Label{width:360;text:"РЕЖИМ";font.letterSpacing:2;font.pixelSize:11;color:"#bbb"}
        Grid{columns:4;spacing:6
            Repeater{model:drawer.h.modes
                Key{required property string modelData;width:87;height:37;label:modelData;lit:drawer.h.mode===modelData;base:"#202020";onHit:drawer.h.setMode(modelData)}
            }
            Key{width:87;height:37;label:drawer.h.wall==="noir.png"?"Дождь":"Пепел";lit:drawer.h.effects;base:"#202020";onHit:drawer.h.put("ash",!drawer.h.effects)}
        }
        Row{
            spacing:8
            Key{width:116;base:"#222";label:"Снимок";onHit:delay.start()}
            Key{width:117;base:"#222";label:"Док всегда";lit:drawer.h.dockPin;onHit:drawer.h.put("pin",!drawer.h.dockPin)}
            Key{width:117;base:"#222";label:"Блокировка";onHit:drawer.h.route("lock")}
        }
        Rectangle{width:366;height:1;color:"#333"}
        Row{
            spacing:8
            Key{width:179;height:40;base:"#222";label:drawer.confirm==="reboot"?"Подтвердить?":"Перезагрузка";lit:drawer.confirm==="reboot";onHit:drawer.power("reboot")}
            Key{width:179;height:40;base:"#222";label:drawer.confirm==="poweroff"?"Подтвердить?":"Выключение";lit:drawer.confirm==="poweroff";onHit:drawer.power("poweroff")}
        }
        Key{label:"Настройки    /    qCazy Shell 1.1.2";height:30;width:366;base:"#161616";onHit:drawer.h.route("settings")}
    }
    Timer{id:delay;interval:380;onRunningChanged:if(running)drawer.h.route("close");onTriggered:drawer.h.route("screenshot")}
}
