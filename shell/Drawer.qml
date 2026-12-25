import QtQuick
Card{
    id:drawer
    required property Hub h
    width:408;height:376;color:"#fa090909"
    Column{
        x:20;y:16;spacing:16
        Row{
            width:368;height:38
            Row{width:63;spacing:7;y:14
                Repeater{model:3;Rectangle{width:8;height:8;radius:4;color:"#777"}}
            }
            Label{width:268;height:36;text:"Быстрые настройки";font.pixelSize:17;font.family:"monospace"}
            Key{icon:"close";onHit:drawer.h.route("close")}
        }
        Grid{columns:2;spacing:8
            Repeater{model:["Wi-Fi","Bluetooth","Уведомления","Ночной режим"]
                Key{
                    required property int index;required property string modelData
                    width:180;height:54;label:modelData;base:"#242424"
                    lit:!![drawer.h.data.wifi,drawer.h.data.bt,!drawer.h.data.dnd,drawer.h.mode==="Ночь"][index]
                    onHit:drawer.h.route(["wifi","bluetooth","dnd","night"][index])
                }
            }
        }
        Repeater{model:["Громкость","Яркость фона"]
            Item{
                id:slider;required property int index;required property string modelData
                width:368;height:52
                property int percent:drag.pressed?Math.round(Math.min(1,Math.max(0,drag.mouseX/width))*100):
                    (index===0?Math.max(0,Math.min(100,drawer.h.data.volume||0)):drawer.h.light)
                Label{width:290;text:slider.modelData;font.pixelSize:15}
                Label{anchors.right:parent.right;text:slider.percent+"%";font.family:"monospace"}
                Rectangle{y:34;width:368;height:8;color:"#373737";radius:4
                    Rectangle{height:8;radius:4;width:368*slider.percent/100;color:"white"}
                }
                MouseArea{
                    id:drag;anchors.fill:parent;cursorShape:Qt.PointingHandCursor
                    onReleased:m=>{
                        let n=Math.round(Math.min(1,Math.max(0,m.x/width))*100)
                        if(slider.index===0)drawer.h.route("volume:"+n)
                        else drawer.h.light=n
                    }
                }
            }
        }
    }
}
