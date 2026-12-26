import QtQuick

Item {
    id: icon
    required property Hub h
    property var app
    property string fallback:""
    readonly property string title: app?.name || fallback
    readonly property string path: {
        if (!app) return ""
        for (const name of [app.icon, app.id, app.id?.toLowerCase(), app.name?.toLowerCase()]) {
            if (!name) continue
            const uri=h.iconPath(name)
            if (uri) return uri
        }
        return ""
    }
    Image {
        id: art
        anchors.fill:parent
        source:icon.path
        sourceSize.width:72
        asynchronous:true
        fillMode:Image.PreserveAspectFit
    }
    Rectangle {
        anchors.fill:parent
        visible:art.status!==Image.Ready
        radius:width*.3
        gradient:Gradient {
            GradientStop { position:0; color:Qt.hsla((icon.title.charCodeAt(0)||0)%31/31,.32,.49,1) }
            GradientStop { position:1; color:"#252631" }
        }
        border.color:"#38ffffff"
        Label {
            anchors.centerIn:parent
            font.pixelSize:parent.width*.5
            font.weight:Font.DemiBold
            text:icon.title.charAt(0).toUpperCase()
        }
    }
}
