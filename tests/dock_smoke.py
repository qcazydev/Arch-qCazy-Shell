"""Offscreen dock tests with synthetic Wayland clients and a mock frame."""
import os
from pathlib import Path
import shutil
import tempfile
from PySide6.QtCore import QUrl, Qt, QPoint
from PySide6.QtGui import QGuiApplication
from PySide6.QtQuick import QQuickView
from PySide6.QtTest import QTest

app = QGuiApplication([])
tmp = tempfile.TemporaryDirectory()
root = Path(tmp.name) / "shell"
shutil.copytree(Path(__file__).resolve().parents[1] / "shell", root)
(root / "MockFrame.qml").write_text('''import QtQuick
Image { property var client; readonly property bool ready:status===Image.Ready
        source:"moon.png";fillMode:Image.PreserveAspectCrop }
''')
(root / "Test.qml").write_text('''import QtQuick
Rectangle {
    id:test
    width:900;height:480;color:"#252529"
    Image {anchors.fill:parent;source:"ronin.png";fillMode:Image.PreserveAspectCrop;opacity:0.65}
    property string action:""
    property string last:""
    property string keys:dock.itemKeys
    property bool preview:dock.previewOpen
    property bool shown:dock.shown
    property string menu:hub.dockMenu
    function fake(id,name,active){
        return {appId:id,title:name,activated:active,activate:()=>action="focus"+name,close:()=>action="close"+name}
    }
    property var mock:[fake("firefox","Mozilla",false),fake("chat","A",true),fake("chat","B",false)]
    function unknown(){mock=[fake("unregistered","External",false)]}
    function clear(){mock=[];hub.windows=1}
    Hub {
        id:hub
        groups.clients:test.mock
        captureUrl:Qt.resolvedUrl("MockFrame.qml")
        apps:[{id:"org.mozilla.firefox",name:"Firefox"},{id:"Discord",name:"Discord",startupClass:"Chat",
            actions:[{id:"new-window",execute:()=>test.action="new"}]}]
        onCommand:key=>test.last=key
        Component.onCompleted:feed({defaultBrowser:"org.mozilla.firefox"})
    }
    Dock {id:dock; h:hub; anchors.bottom:parent.bottom; anchors.horizontalCenter:parent.horizontalCenter}
    AppMenu {x:400;y:40;h:hub;fromDock:true;appId:hub.dockMenu;visible:!!appId;onClosed:hub.dockMenu=""}
}
''')
v = QQuickView()
v.setSource(QUrl.fromLocalFile(str(root / "Test.qml")))
v.show()
QTest.qWait(550)
r = v.rootObject()
get = r.property

def click(x, y, button=Qt.LeftButton):
    QTest.mouseClick(v, button, Qt.NoModifier, QPoint(x,y))
    QTest.qWait(90)

assert get("keys").endswith('":files","Discord"]'), get("keys")
click(320,445)
assert get("action")=="focusMozilla", get("action")
click(640,445)
assert get("action")=="focusB", get("action")
QTest.mouseMove(v,QPoint(450,240))
QTest.qWait(60)
QTest.mouseMove(v,QPoint(640,445))
QTest.qWait(470)
assert get("preview")
if os.getenv("QC_PREVIEW"):
    v.grabWindow().save("/tmp/dock113.png")
click(520,319)
assert get("action")=="focusA" and not get("preview")
for y, expected in [(150,"new"),(188,"closeA"),(226,"closeA")]:
    click(640,445,Qt.RightButton)
    assert get("menu")=="Discord"
    click(480,y)
    assert get("action")==expected and not get("menu"), (get("action"),get("menu"))
assert get("last").startswith('pref:["dockItems"')
QTest.mousePress(v, Qt.LeftButton, Qt.NoModifier, QPoint(640,445))
QTest.mouseMove(v,QPoint(530,445),60)
QTest.mouseRelease(v, Qt.LeftButton, Qt.NoModifier, QPoint(530,445))
QTest.qWait(100)
assert get("keys").endswith('"Discord",":code",":files"]'),get("keys")
assert get("last").endswith('"Discord",":code",":files"]]'),get("last")
r.unknown()
QTest.qWait(100)
assert ':window:unregistered' in get("keys")
click(670,445)
assert get("action")=="focusExternal"
QTest.mouseMove(v,QPoint(30,40))
r.clear()
QTest.qWait(500)
assert not get("shown") and ':window:' not in get("keys")
QTest.mouseMove(v,QPoint(450,478))
QTest.qWait(300)
assert get("shown")
print("Dock OK")
