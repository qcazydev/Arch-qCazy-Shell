import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland

ShellRoot {
    id:root
    Hub{
        id:stateHub
        ws:Hyprland.focusedWorkspace?.id ?? 1
        windows:Hyprland.focusedWorkspace?.toplevels.values.length ?? 0
        groups.clients:ToplevelManager.toplevels.values
        captureUrl:Qt.resolvedUrl("WindowCapture.qml")
        apps:DesktopEntries.applications.values
        iconPath:name=>name.startsWith("/")?"file://"+name:Quickshell.iconPath(name,true)
        launchApp:app=>{
            if (app.runInTerminal && app.command?.length)
                Quickshell.execDetached(["kitty","-e",...app.command])
            else app.execute()
        }
        onCommand:key=>bridge.write(key+"\n")
    }
    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name==="activelayout") {
                const comma=event.data.indexOf(",")
                if (comma>=0) stateHub.layoutChanged(event.data.slice(comma+1), true)
            } else if (event.name==="configreloaded") refreshLayout.restart()
        }
    }
    Timer { id:refreshLayout; interval:250; onTriggered:devices.running=true }
    Process {
        id:devices
        command:["timeout","3","hyprctl","-j","devices"]
        running:true
        stdout:StdioCollector {
            onStreamFinished:{
                try {
                    const keyboards=JSON.parse(text).keyboards
                    const kb=keyboards.find(k=>k.main && k.active_keymap) ||
                             keyboards.find(k=>k.active_keymap)
                    if (kb) stateHub.layoutChanged(kb.active_keymap,false)
                } catch (e) { console.warn("Раскладка недоступна",e) }
            }
        }
    }
    Process{
        id:bridge
        command:["python","-B","-u",Quickshell.shellPath("bridge.py")]
        stdinEnabled:true
        running:true
        stdout:SplitParser{onRead:line=>{try{stateHub.feed(JSON.parse(line))}catch(e){console.warn(e)}}}
    }
    Process{
        command:["cava","-p",Quickshell.shellPath("cava.conf")]
        running:stateHub.widgets && stateHub.windows===0 && (stateHub.cfg.player||stateHub.mode==="Музыка")
        stdout:SplitParser{onRead:line=>{stateHub.bars=line.split(";").slice(0,48).map(x=>Number(x)||0)}}
    }
    IpcHandler{
        target:"qcazy"
        function ping():string{return "qcazy-shell-1.1.3"}
        function toggle(what:string):void {stateHub.route(what)}
        function notify(app:string):void {if(!stateHub.data.dnd)stateHub.flash("Уведомление · "+app.slice(0,40))}
        function stop():void {Qt.quit()}
    }
    PanelWindow{
        anchors{top:true;bottom:true;left:true;right:true}
        exclusionMode:ExclusionMode.Ignore
        WlrLayershell.layer:WlrLayer.Bottom
        WlrLayershell.namespace:"qcazy-desktop"
        color:"black"
        Desktop{anchors.fill:parent;h:stateHub}
    }
    PanelWindow{
        visible:!stateHub.quiet
        anchors{top:true;left:true;right:true}
        implicitHeight:54
        exclusiveZone:50
        color:"transparent"
        WlrLayershell.namespace:"qcazy-bar"
        Bar{width:parent.width;h:stateHub}
    }
    PanelWindow{
        anchors.bottom:true
        visible:!stateHub.quiet && stateHub.mode!=="Фокус"
        implicitHeight:278;implicitWidth:Math.min(Math.max(288,dock.idealWidth),screen.width-20)
        exclusionMode:ExclusionMode.Ignore
        mask:Region {
            x:Math.round(dock.x); y:182+Math.round((1-dock.reveal)*91)
            width:dock.width; height:278-y
            Region {
                x:Math.round(dock.x+dock.previewX); y:0
                width:dock.previewOpen?288:0; height:209
            }
        }
        color:"transparent"
        WlrLayershell.namespace:"qcazy-dock"
        Dock {
            id:dock; h:stateHub; anchors.bottom:parent.bottom; anchors.horizontalCenter:parent.horizontalCenter
            width:Math.min(idealWidth,parent.width)
        }
    }
    PanelWindow {
        anchors{top:true;bottom:true;left:true;right:true}
        exclusionMode:ExclusionMode.Ignore
        WlrLayershell.layer:WlrLayer.Overlay
        WlrLayershell.keyboardFocus:visible?WlrKeyboardFocus.Exclusive:WlrKeyboardFocus.None
        visible:!!stateHub.dockMenu && !stateHub.quiet
        color:"transparent"
        MouseArea { anchors.fill:parent; onClicked:stateHub.dockMenu="" }
        AppMenu {
            h:stateHub; fromDock:true; appId:stateHub.dockMenu
            x:Math.max(8,Math.min(parent.width-width-8,(parent.width-width)/2+stateHub.dockOffset))
            y:parent.height-height-88
            focus:true
            onClosed:stateHub.dockMenu=""
        }
    }
    PanelWindow{
        anchors.top:true
        margins.top:53
        exclusionMode:ExclusionMode.Ignore
        implicitWidth:430;implicitHeight:140;color:"transparent"
        visible:stateHub.island || expanded.opacity>0
        mask:Region { width:stateHub.island?430:0; height:136 }
        Player {
            id:expanded; width:430; compact:true; h:stateHub
            transformOrigin:Item.Top
            opacity:stateHub.island?1:0
            scale:.8+.2*opacity
            Behavior on opacity { NumberAnimation{duration:215*stateHub.speed;easing.type:Easing.OutCubic} }
            Key {x:393; y:99; width:28; height:28; icon:"close"; size:14; onHit:stateHub.dismiss()}
        }
    }
    PanelWindow{
        id:controls
        anchors{top:true;bottom:true;left:true;right:true}
        exclusionMode:ExclusionMode.Ignore
        WlrLayershell.layer:WlrLayer.Overlay
        WlrLayershell.keyboardFocus:stateHub.drawer?WlrKeyboardFocus.Exclusive:WlrKeyboardFocus.None
        color:"transparent"
        visible:stateHub.drawer || drawerMove.running
        MouseArea { anchors.fill:parent; onClicked:stateHub.dismiss() }
        Drawer{
            h:stateHub
            transformOrigin:Item.TopRight
            scale:Math.min(1,(parent.height-62)/height,(parent.width-22)/width)
            y:54; x:stateHub.drawer?parent.width-width-11:parent.width
            focus:true
            Keys.onEscapePressed:stateHub.dismiss()
            Behavior on x{NumberAnimation{id:drawerMove;duration:220*stateHub.speed;easing.type:Easing.OutCubic}}
        }
    }
    PanelWindow{
        anchors{top:true;bottom:true;left:true;right:true}
        WlrLayershell.layer:WlrLayer.Overlay
        exclusionMode:ExclusionMode.Ignore
        WlrLayershell.keyboardFocus:stateHub.panel?WlrKeyboardFocus.Exclusive:WlrKeyboardFocus.None
        visible:stateHub.panel || surface.opacity>0
        color:"transparent"
        WlrLayershell.namespace:"qcazy-settings"
        Item{
            id:surface;anchors.fill:parent
            opacity:stateHub.panel?1:0
            Behavior on opacity{NumberAnimation{duration:190*stateHub.speed}}
            Rectangle{anchors.fill:parent;color:"#66000000"}
            MouseArea{anchors.fill:parent;onClicked:stateHub.dismiss()}
            Studio{
                id:studio;h:stateHub;anchors.centerIn:parent
                scale:(.96+.04*surface.opacity)*Math.min(1,(parent.width-32)/width,(parent.height-32)/height)
            }
        }
        onVisibleChanged:if(visible)Qt.callLater(function(){studio.forceActiveFocus()})
    }
    PanelWindow {
        anchors {top:true;bottom:true;left:true;right:true}
        exclusionMode:ExclusionMode.Ignore
        WlrLayershell.layer:WlrLayer.Overlay
        WlrLayershell.keyboardFocus:WlrKeyboardFocus.Exclusive
        visible:stateHub.tasks
        color:"#45000000"
        onVisibleChanged:if(visible)manager.reset()
        MouseArea {anchors.fill:parent;onClicked:manager.closeOrCancel()}
        TaskManager {
            id:manager; h:stateHub; anchors.centerIn:parent
            scale:Math.min(1,(parent.width-24)/width,(parent.height-24)/height)
            onTerminate:(pid,start)=>monitor.write(pid+" "+start+"\n")
        }
        Process {
            id:monitor
            command:["python","-B","-u",Quickshell.shellPath("tasks.py")]
            running:stateHub.tasks
            stdinEnabled:true
            stdout:SplitParser {
                onRead:line=>{
                    try {manager.load(JSON.parse(line))}
                    catch(e) {manager.message="Не удалось прочитать список процессов"}
                }
            }
            onExited:if(stateHub.tasks)manager.message="Сбор данных остановлен. Открой окно заново."
        }
    }
    PanelWindow{
        anchors{top:true;bottom:true;left:true;right:true}
        WlrLayershell.layer:WlrLayer.Overlay
        exclusionMode:ExclusionMode.Ignore
        WlrLayershell.keyboardFocus:WlrKeyboardFocus.Exclusive
        visible:stateHub.finder
        color:"#65000000"
        onVisibleChanged:if(visible)Qt.callLater(function(){search.reset()})
        MouseArea{anchors.fill:parent;onClicked:stateHub.route("close")}
        Finder{
            opacity:stateHub.finder?1:0
            anchors.verticalCenterOffset:18*(1-opacity)
            Behavior on opacity {NumberAnimation{duration:165*stateHub.speed;easing.type:Easing.OutCubic}}
            id:search; h:stateHub; anchors.centerIn:parent
            scale:Math.min(1,(parent.width-24)/width,(parent.height-24)/height)

        }
    }
    PanelWindow {
        anchors.top:true
        margins.top:58
        exclusionMode:ExclusionMode.Ignore
        WlrLayershell.layer:WlrLayer.Overlay
        mask:Region {}
        visible:stateHub.layoutTip!==""
        implicitWidth:252; implicitHeight:44; color:"transparent"
        Card {
            anchors.fill:parent
            Label {
                anchors.centerIn:parent; width:parent.width-24
                horizontalAlignment:Text.AlignHCenter
                text:stateHub.layoutCode+"    ·    "+stateHub.layoutTip
            }
        }
    }
}
