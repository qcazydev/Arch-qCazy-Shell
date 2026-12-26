import QtQuick
import Quickshell.Wayland

Item {
    property var client
    readonly property bool ready: view.hasContent
    ScreencopyView {
        id:view
        anchors.centerIn:parent
        captureSource:parent.client || null
        live:true
        constraintSize:Qt.size(parent.width,parent.height)
    }
}
