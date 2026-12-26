import QtQuick
Canvas {
    property string icon: ""
    property color ink: "#fafafa"
    onIconChanged: requestPaint()
    onInkChanged: requestPaint()
    Loader {
        anchors.fill: parent
        active: parent.icon === "arch"
        sourceComponent: ArchLogo {}
    }
    onPaint: {
        var c=getContext("2d"); c.reset();c.save(); c.scale(width/24,height/24)
        if (icon === "arch") { c.restore(); return }
        c.lineWidth=1.85;c.strokeStyle=ink;c.fillStyle=ink;c.lineJoin="round";c.lineCap="round"
        function line(p,fill) {
            c.beginPath();c.moveTo(p[0],p[1])
            for(var i=2;i<p.length;i+=2)c.lineTo(p[i],p[i+1])
            if(fill){c.closePath();c.fill()}else c.stroke()
        }
        function circle(x,y,r,fill){c.beginPath();c.arc(x,y,r,0,Math.PI*2);if(fill)c.fill();else c.stroke()}
        function arc(x,y,r,a,b){c.beginPath();c.arc(x,y,r,a,b);c.stroke()}
        switch(icon){
        case "gear":circle(12,12,8);circle(12,12,3);for(let n=0;n<8;n++){let a=n*.7854;line([12+8*Math.cos(a),12+8*Math.sin(a),12+10.5*Math.cos(a),12+10.5*Math.sin(a)])}break
        case "wall":c.strokeRect(2,4,20,16);circle(8,9,1.6);line([3,18,8,13,11,16,16,10,22,17]);break
        case "panels":c.strokeRect(2,4,20,16);line([9,4,9,20]);line([9,12,22,12]);break
        case "games":c.beginPath();c.moveTo(6,6);c.bezierCurveTo(2,6,-1,22,4,19);c.lineTo(9,15);c.lineTo(15,15);c.bezierCurveTo(26,27,22,6,18,6);c.closePath();c.stroke();line([5,11,9,11]);line([7,9,7,13]);circle(15,12,1,true);circle(18,10,1,true);break
        case "phone":c.strokeRect(5,2,14,20);line([10,19,14,19]);break
        case "copies":line([3,5,21,5,21,9,3,9,3,5]);line([5,9,5,20,19,20,19,9]);line([10,13,14,13]);break
        case "bell":line([3,18,6,14,6,9]);arc(12,9,6,Math.PI,2*Math.PI);line([18,9,18,14,21,18,3,18]);line([10,21,14,21]);break
        case "steam":circle(16,8,5);circle(16,8,2);circle(7,17,3);line([1,13,7,17]);line([7,14,11,8]);line([10,17,16,13]);break
        case "check":line([4,12,9,17,20,6]);break
        case "files":line([2,6,9,6,11,8,22,8,22,20,2,20,2,6]);line([2,11,22,11]);break
        case "software":for(let i=0;i<4;i++)c.strokeRect(3+10*(i%2),3+10*Math.floor(i/2),7,7);break
        case "term":line([3,5,10,12,3,19]);line([12,19,21,19]);break
        case "browser":circle(12,12,10);line([2,12,22,12]);c.beginPath();c.moveTo(12,2);c.bezierCurveTo(5,6,5,18,12,22);c.bezierCurveTo(19,18,19,6,12,2);c.stroke();break
        case "code":line([8,6,2,12,8,18]);line([16,6,22,12,16,18]);line([14,3,10,21]);break
        case "island":line([9,17,9,5,20,3,20,15]);line([9,9,20,7]);circle(6,17,3,true);circle(17,15,3,true);break
        case "wifi":for(var j=0;j<3;j++)arc(12,19,5+5*j,-2.36,-.78);circle(12,19,1.3,true);break
        case "bt":line([5,6,18,17,11,22,11,2,18,7,5,18]);break
        case "volume":case "mute":line([2,9,6,9,11,5,11,19,6,15,2,15,2,9]);if(icon==="volume"){arc(12,12,5,-.8,.8);arc(12,12,9,-.85,.85)}else{line([16,10,21,15]);line([16,15,21,10])}break
        case "tune":line([2,7,7,7]);circle(10,7,3);line([13,7,22,7]);line([2,17,12,17]);circle(15,17,3);line([18,17,22,17]);break
        case "play":line([6,3,21,12,6,21],true);break
        case "pause":c.fillRect(6,4,4,16);c.fillRect(14,4,4,16);break
        case "previous":case "next":if(icon==="previous"){c.translate(24,0);c.scale(-1,1)}line([4,5,16,12,4,19],true);c.fillRect(16,5,3,14);break
        case "power":arc(12,13,9,-1.03,4.17);line([12,2,12,12]);break
        case "close":line([5,5,19,19]);line([19,5,5,19]);break
        case "lock":c.strokeRect(4,10,16,11);arc(12,10,5,Math.PI,2*Math.PI);circle(12,15,1,true);break
        case "moon":c.beginPath();c.moveTo(11,2);c.bezierCurveTo(-3,6,2,27,17,20);c.lineTo(22,16);c.bezierCurveTo(12,18,6,9,11,2);c.fill();break
        case "shot":c.strokeRect(3,5,18,14);circle(12,12,4);break
        default:circle(12,12,7);break
        }
        c.restore()
    }
}
