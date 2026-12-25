import QtQuick
Item {
    id:dock
    required property Hub h
    width:398;height:96
    property bool shown:h.started && (hover.hovered||h.windows===0||h.dockPin)
    property real reveal:shown?1:0
    Behavior on reveal{NumberAnimation{duration:240*dock.h.speed;easing.type:Easing.OutCubic}}
    HoverHandler{id:hover}
    Card{
        color:Qt.rgba(.035,.035,.035,dock.h.cfg.glass/100);x:5;y:96-71*dock.reveal;height:56;width:388
        Row{
            anchors.centerIn:parent;spacing:5
            Repeater{
                model:["browser","term","shot",dock.h.cfg.steam?"steam":"island","code","files","find"]
                Item{
                    id:appBtn
                    required property int index
                    required property string modelData
                    width:48;height:46
                    Key{
                        id:k
                        anchors.centerIn:parent;anchors.verticalCenterOffset:hot?-4:0
                        width:46;height:42;icon:appBtn.index===6?"arch":appBtn.modelData;size:hot?27:22
                        onHit:dock.h.route(appBtn.modelData==="shot"?"screenshot":appBtn.modelData)
                        
                        Behavior on size{NumberAnimation{duration:160}}
                    }
                    Rectangle{
                        anchors.bottom:parent.top;anchors.bottomMargin:10;anchors.horizontalCenter:parent.horizontalCenter
                        width:title.implicitWidth+20;height:27;color:"#111";radius:10;visible:k.hot
                        Label{id:title;anchors.centerIn:parent;font.pixelSize:12;text:["Браузер","Терминал","Снимок",dock.h.cfg.steam?"Steam":"Плеер","Редактор","Файлы","Поиск"][appBtn.index]}
                    }
                }
            }
        }
    }
}
