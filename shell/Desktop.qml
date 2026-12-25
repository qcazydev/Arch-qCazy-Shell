import QtQuick
Item {
    id:desk
    required property Hub h
    MouseArea {
        anchors.fill:parent;acceptedButtons:Qt.RightButton
        onClicked:desk.h.route("drawer")
    }
    Image{anchors.fill:parent;source:"moon.png";fillMode:Image.PreserveAspectCrop;verticalAlignment:Image.AlignVCenter;horizontalAlignment:Image.AlignHCenter}
    Rectangle{anchors.fill:parent;color:"black";opacity:desk.h.mode==="Ночь"?.56:desk.h.windows>0?.30:0;Behavior on opacity{NumberAnimation{duration:360}}}
    Item{
        anchors.fill:parent;visible:desk.h.effects && desk.h.widgets && desk.h.windows===0
        Repeater{model:29
            Rectangle {
                id:dust
                required property int index
                width:1+index%3;height:width;radius:2;color:"white";opacity:.17+index%5*.08
                property real phase:0
                x:((index*137.6)%100)/100*desk.width + Math.sin(phase*6.28)*22
                y:(((index*.283+phase)%1)*desk.height)
                NumberAnimation on phase{from:0;to:1;duration:18000+dust.index*649;loops:Animation.Infinite;running:dust.parent.visible}
            }
        }
    }
    Item{
        id:stack
        width:426;height:480
        property bool big:desk.h.mode==="Музыка"
        scale:Math.min(1.13,desk.height/820,desk.width/1270)
        transformOrigin:Item.Left
        x:Math.max(18,desk.width*.023);y:(desk.height-height)*.5
        opacity:desk.h.started&&desk.h.widgets?1:0;visible:opacity>0
        Behavior on opacity{NumberAnimation{duration:270}}
        Card{
            id:info
            width:426;height:234;y:desk.h.started?0:34
            opacity:stack.big?0:1;visible:opacity>0
            Behavior on opacity{NumberAnimation{duration:220}}
            Behavior on y{NumberAnimation{duration:480;easing.type:Easing.OutCubic}}
            Canvas{
                x:24;y:50;width:128;height:130
                onPaint:{
                    let c=getContext("2d");c.strokeStyle="white";c.lineWidth=1.7;c.lineJoin="round"
                    c.beginPath();c.moveTo(63,3);c.lineTo(125,124);c.lineTo(86,102)
                    c.bezierCurveTo(83,61,45,61,42,102);c.lineTo(3,124);c.closePath();c.stroke()
                    c.beginPath();c.moveTo(46,37);c.lineTo(69,58);c.lineTo(43,44);c.stroke()
                }
            }
            Rectangle{x:178;y:27;width:1;height:180;color:"#454545"}
            Column{
                x:202;y:23;spacing:5
                Label{text:(desk.h.data.user||"qcazy")+"@"+(desk.h.data.host||"arch");font.bold:true;font.pixelSize:16;width:206}
                Rectangle{width:186;height:1;color:"#555"}
                Item{width:1;height:1}
                Repeater{
                    model:["OS","WM","CPU","GPU","RAM","HZ"]
                    Row{
                        required property int index
                        required property string modelData
                        Label{width:44;text:parent.modelData;color:"#aaa";font.family:"monospace";font.pixelSize:13}
                        Label{width:162;font.family:"monospace";font.pixelSize:13
                            text:["Arch Linux","Hyprland",desk.h.data.cpu||"…",desk.h.data.gpu||"…",(desk.h.data.ram||0)+" / "+(desk.h.data.mem||0)+" GiB",desk.h.data.hz||"…"][parent.index]}
                    }
                }
                Row{spacing:4
                    Repeater{model:7;Rectangle{required property int index;width:23;height:15;color:Qt.hsla(0,0,.19+.135*index,1)}}
                }
            }
        }
        Player{
            h:desk.h;width:426;y:stack.big?128:desk.h.started?252:328
            scale:stack.big?1.12:1;transformOrigin:Item.Left
            Behavior on y{NumberAnimation{duration:490;easing.type:Easing.OutCubic}}
            Behavior on scale{NumberAnimation{duration:340}}
        }
    }
}
