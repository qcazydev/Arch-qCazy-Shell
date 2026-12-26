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
 property int launches:0
 property string lastCommand:""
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
QTest.mouseClick(v,Qt.RightButton,Qt.NoModifier,pos)
QTest.qWait(120)
assert r.property('pinned')==1 and r.property('lastCommand').startswith('pref:')
if __import__('os').getenv('QC_PREVIEW'):
    v.grabWindow().save(__import__('os').environ['QC_PREVIEW'])
QTest.mouseClick(v,Qt.RightButton,Qt.NoModifier,pos)
QTest.qWait(150)
assert r.property('pinned')==0
QTest.mouseClick(v,Qt.LeftButton,Qt.NoModifier,pos)
assert not r.property('launches')
QTest.mouseDClick(v,Qt.LeftButton,Qt.NoModifier,pos)
QTest.qWait(50)
assert r.property('launches')==1 and not r.property('open')
r.showMenu()
for k in 'HUB': QTest.keyClick(v,ord(k))
QTest.qWait(100)
QTest.keyClick(v,Qt.Key_Return)
assert r.property('launches')==2
r.wheel()
QTest.qWait(180)
assert r.property('lastCommand')=='volume:46'
print('OK')
