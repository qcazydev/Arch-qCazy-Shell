"""Optional PySide6 smoke test. Run with QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software."""
from PySide6.QtCore import QUrl,Qt,QPoint
from PySide6.QtQuick import QQuickView
from PySide6.QtGui import QGuiApplication
from PySide6.QtTest import QTest
from pathlib import Path
import tempfile,shutil
app=QGuiApplication([])
tmp=tempfile.TemporaryDirectory()
d=Path(tmp.name)
shutil.copytree(Path(__file__).resolve().parents[1]/'shell',d/'shell')
p=d/'shell/Test.qml'
p.write_text('''import QtQuick
Rectangle {
 width:1100;height:700;color:"#555"
 Image {anchors.fill:parent;source:"ronin.png"; fillMode:Image.PreserveAspectCrop; opacity:.5}
 function moveLeft(){hub.moveDock("Discord",-1)}
 function removeDiscord(){hub.apps=hub.apps.filter(a=>a.id!=="Discord")}
 property int dockVisible:dock.items.length
 property bool isList:menu.listing
 property bool tasksOpen:hub.tasks
 property int launches:0
 function showTasks(){
    hub.route("tasks")
    hub.feed({cpuUse:18,cpuTemp:"53°",ram:10.4,mem:32,gpuUse:"21%",gpuTemp:"49°",space:182,diskTotal:931})
    manager.load({rows:["Firefox","Discord","Steam","Dolphin","quickshell","pipewire"].map(
        (name,i)=>({name:name,pid:1504+37*i,state:i?"S":"R",rss:[1204,514,392,187,86,17][i],
                    cpu:[12,5.4,1.8,0,1.1,0.2][i],allowed:i!==4,start:12}))})
 }
 TaskManager {id:manager;anchors.centerIn:parent;h:hub;visible:hub.tasks;onVisibleChanged:if(visible)reset()}

 property string lastCommand:""
 property int dockCount:hub.dockItems.length
 property string lastDock:hub.dockItems[hub.dockItems.length-1]
 property int hiddenCount:hub.hiddenApps.length
 Dock {id:dock; h:hub; anchors.bottom:parent.bottom; anchors.horizontalCenter:parent.horizontalCenter}
 property bool contextOpen:!!hub.dockMenu
 AppMenu {x:235;y:275;h:hub;fromDock:true;appId:hub.dockMenu;visible:!!appId;onClosed:hub.dockMenu=""}
 property int pinned:(hub.cfg.favorites||[]).length
 function wheel(){hub.adjustVolume(2);hub.adjustVolume(2)}
 function demo(){hub.feed({title:"Midnight",playing:true,volume:42,pos:24,length:90})}
 Studio {visible:hub.panel;h:hub;anchors.centerIn:parent}
 property alias code:hub.layoutCode
 property alias tip:hub.layoutTip
 property alias open:hub.finder
 function layout(n,b){hub.layoutChanged(n,b)}
 function showMenu(){hub.route("find"); menu.reset()}
 Drawer {visible:false;h:hub}
 Hub {id:hub; onCommand:key=>lastCommand=key; finder:true; apps:["Firefox","Dolphin","Discord","Hub","Steam","Kitty","Текстовый редактор","Калькулятор","Открыть файл","Параметры системы"].map(n=>({name:n,id:n,execute:()=>launches++}))}
 Bar {width:parent.width;h:hub}
 Finder {id:menu;anchors.centerIn:parent;h:hub;visible:hub.finder}
 Component.onCompleted:menu.reset()
}''')
v=QQuickView()
v.setSource(QUrl.fromLocalFile(str(p)))
v.show()
QTest.qWait(200)
r=v.rootObject()
r.layout('English (US)',False)
assert r.property('code')=='EN' and not r.property('tip')
r.layout('Russian',True)
assert r.property('code')=='RU' and r.property('tip')
QTest.qWait(1300)
assert not r.property('tip')
r.demo()
QTest.qWait(350)
pos=QPoint(260,265)
for k in 'DISCORD': QTest.keyClick(v,ord(k))
QTest.qWait(150)
QTest.mouseClick(v,Qt.RightButton,Qt.NoModifier,pos)
QTest.qWait(120)
def click(x,y):
    QTest.mouseClick(v,Qt.LeftButton,Qt.NoModifier,QPoint(x,y))
    QTest.qWait(120)
def context():
    QTest.qWait(170)
    QTest.mouseClick(v,Qt.RightButton,Qt.NoModifier,pos)
    QTest.qWait(120)
assert r.property('pinned')==0
if __import__('os').getenv('QC_PREVIEW'):
    v.grabWindow().save('/tmp/discord-menu.png')
click(330,374)
assert r.property('lastDock')=='Discord' and r.property('dockCount')==7
context()
click(330,412)
QTest.keyClick(v,Qt.Key_A,Qt.ControlModifier)
QTest.keyClick(v,Qt.Key_Backspace)
QTest.qWait(150)
assert r.property('pinned')==1 and r.property('lastCommand').startswith('pref:')
if __import__('os').getenv('QC_PREVIEW'):
    v.grabWindow().save(__import__('os').environ['QC_PREVIEW'])
context()
click(330,412)
assert r.property('pinned')==0
click(442,203)
assert r.property('isList')
if __import__("os").getenv("QC_PREVIEW"): v.grabWindow().save("/tmp/listqc.png")
pos=QPoint(260,254)
QTest.mouseClick(v,Qt.LeftButton,Qt.NoModifier,pos)
assert not r.property('launches')
QTest.mouseDClick(v,Qt.LeftButton,Qt.NoModifier,pos)
QTest.qWait(50)
assert r.property('launches')==1 and not r.property('open')
click(747,658)
assert r.property('launches')==2
r.showMenu()
for k in 'HUB': QTest.keyClick(v,ord(k))
QTest.qWait(100)
QTest.keyClick(v,Qt.Key_Return)
assert r.property('launches')==3
click(358,658)
assert r.property("open") and not r.property("isList")
click(442,203)
assert r.property("isList")
context()
click(330,374)
assert r.property('dockCount')==6
context()
click(330,450)
assert r.property('hiddenCount')==1
r.wheel()
QTest.qWait(180)
assert r.property('lastCommand')=='volume:46'
click(560,203)
context()
click(330,412)
assert r.property('hiddenCount')==0
click(442,203)
context()
click(330,374)
assert r.property('dockVisible')==7
r.moveLeft()
assert r.property('lastDock')==':files'
r.removeDiscord()
assert r.property('dockVisible')==6
QTest.keyClick(v,Qt.Key_Escape)
assert not r.property("open")
click(35,25)
assert not r.property("open") and r.property("lastCommand")=="ws:1"
pos=QPoint(385,658)
context()
assert r.property("contextOpen") and not r.property("tasksOpen")
click(330,387)
assert r.property("tasksOpen") and not r.property("contextOpen")
QTest.keyClick(v,Qt.Key_Escape)
assert not r.property("tasksOpen")
r.showTasks()
r.showTasks()
QTest.qWait(120)
if __import__("os").getenv("QC_PREVIEW"): v.grabWindow().save("/tmp/tasksqc.png")
assert r.property("tasksOpen")
QTest.keyClick(v,Qt.Key_Escape)
assert not r.property("tasksOpen")
print("OK")
