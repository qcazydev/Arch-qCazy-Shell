import QtQuick
Rectangle {
    id:k
    property int gutter:0
    property string label:""
    property string icon:""
    property int size:18
    property bool lit:false
    property bool hot:mouse.containsMouse
    property color base:"transparent"
    signal hit()
    implicitHeight:34;implicitWidth:label ? title.implicitWidth+24+gutter : 36
    radius:Math.min(height/2,11)
    color:lit ? "#f8f8f8" : hot ? "#37ffffff" : base
    scale:mouse.pressed ? .93 : 1
    Behavior on scale {NumberAnimation{duration:110}}
    Behavior on color {ColorAnimation{duration:150}}
    Label{id:title;anchors.centerIn:parent;anchors.horizontalCenterOffset:k.gutter/2;width:Math.min(implicitWidth,parent.width-8-k.gutter);text:k.label;color:k.lit?"#090909":"#eeeeee";font.weight:Font.Medium;font.pixelSize:13}
    Glyph{visible:!!k.icon;anchors.centerIn:parent;width:k.size;height:width;icon:k.icon;ink:k.lit?"#101010":"#f5f5f5"}
    MouseArea{id:mouse;anchors.fill:parent;hoverEnabled:true;cursorShape:Qt.PointingHandCursor;onClicked:k.hit()}
}
