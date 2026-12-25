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
        apps:DesktopEntries.applications.values
        onCommand:key=>bridge.write(key+"\n")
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
        function ping():string{return "qcazy-shell-1.0.0"}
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
        implicitHeight:96;implicitWidth:398
        exclusionMode:ExclusionMode.Ignore
        mask:Region{x:0;y:Math.round((1-dock.reveal)*91);width:398;height:96-y}
        color:"transparent"
        WlrLayershell.namespace:"qcazy-dock"
        Dock{id:dock;h:stateHub}
    }
    PanelWindow{
        anchors.top:true
        margins.top:53
        exclusionMode:ExclusionMode.Ignore
        implicitWidth:430;implicitHeight:140;color:"transparent"
        visible:stateHub.island
        Player{width:430;compact:true;h:stateHub
            opacity:stateHub.island?1:0;Behavior on opacity{NumberAnimation{duration:200}}
        }
    }
    PanelWindow{
        id:controls
        anchors{top:true;right:true}
        margins{top:54;right:11}
        exclusionMode:ExclusionMode.Ignore
        implicitWidth:408;implicitHeight:610
        color:"transparent"
        visible:stateHub.drawer || drawerMove.running
        Drawer{
            h:stateHub;x:stateHub.drawer?0:416
            Behavior on x{NumberAnimation{id:drawerMove;duration:270*stateHub.speed;easing.type:Easing.OutCubic}}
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
    PanelWindow{
        anchors{top:true;bottom:true;left:true;right:true}
        WlrLayershell.layer:WlrLayer.Overlay
        exclusionMode:ExclusionMode.Ignore
        WlrLayershell.keyboardFocus:WlrKeyboardFocus.Exclusive
        visible:stateHub.finder
        color:"#65000000"
        onVisibleChanged:if(visible)Qt.callLater(function(){search.reset()})
        MouseArea{anchors.fill:parent;onClicked:stateHub.route("close")}
        Finder{id:search;h:stateHub;anchors.centerIn:parent}
    }
}
