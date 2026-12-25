import QtQuick
Card{
    id:find
    required property Hub h
    width:570;height:438;color:"#fa090909"
    readonly property var actions: [
        ["Настройки qCazy Shell","settings"], ["Виджеты и док","parts"],
        ["Телефон","phone"], ["Игры и запись","games"], ["Копии настроек","copies"],
        ["Уведомления","events"], ["Инструменты","tools"], ["Управление","drawer"],
        ["Режим фокуса","focus"], ["Ночной режим","night"], ["Снимок экрана","screenshot"],
        ["Файлы","files"], ["Терминал","term"], ["Заблокировать","lock"],
        ["Браузер","browser"], ["Редактор","code"], ["Плеер","island"],
        ["Вернуть рабочий стол","home"], ["Режим «Музыка»","musicmode"],
        ["Режим «Игра»","gaming"], ["Выдвижной терминал","scratch"]
    ]
    property var matches:{
        const s=query.text.trim().toLowerCase()
        const m=s.match(/^(-?\d{1,12}(?:[.,]\d{1,8})?)\s*([+\-*/])\s*(-?\d{1,12}(?:[.,]\d{1,8})?)$/)
        if(m){
            const a=Number(m[1].replace(",",".")), b=Number(m[3].replace(",","."))
            let result=m[2]==="+"?a+b:m[2]==="-"?a-b:m[2]==="*"?a*b:a/b
            return [{label:"= "+(isFinite(result)?Number(result.toPrecision(12)):"Деление на ноль"),key:"answer"}]
        }
        let rows=h.apps.filter(a=>a.name.toLowerCase().includes(s)).map(a=>({label:a.name,app:a}))
        let ops=actions.map(row=>({label:row[0],key:row[1]})).filter(r=>r.label.toLowerCase().includes(s))
        return s?rows.concat(ops):ops.concat(rows)
    }
    function choose(i){
        const r=matches[i];if(!r)return
        if(r.key==="answer")return
        h.route("close")
        if(r.key)h.route(r.key)
        else r.app.execute()
    }
    function reset(){query.text="";list.currentIndex=0;query.forceActiveFocus()}
    onVisibleChanged:if(visible)reset()
    TextInput{
        id:query;x:24;y:21;width:find.width-95;font.pixelSize:21;clip:true;color:"white";focus:true;selectByMouse:true
        onTextChanged:list.currentIndex=0
        Label{anchors.fill:parent;visible:!query.text;color:"#aaa";text:"Найти приложение или действие";font.pixelSize:18}
        Keys.onEscapePressed:find.h.route("close")
        Keys.onUpPressed:list.decrementCurrentIndex()
        Keys.onDownPressed:list.incrementCurrentIndex()
        onAccepted:find.choose(list.currentIndex)
    }
    Key{icon:"close";x:find.width-54;y:15;onHit:find.h.route("close")}
    Rectangle{x:18;y:64;width:parent.width-36;height:1;color:"#333"}
    ListView{
        id:list;x:13;y:76;width:parent.width-26;height:344;clip:true
        model:find.matches;keyNavigationWraps:true
        delegate:Rectangle{
            id:row
            required property var modelData
            required property int index
            height:49;width:list.width;radius:12
            color:ListView.isCurrentItem?"#eee":hit.containsMouse?"#242424":"transparent"
            Label{x:14;anchors.verticalCenter:parent.verticalCenter;width:row.width-130;text:row.modelData.label;color:row.ListView.isCurrentItem?"black":"white"}
            Label{anchors.right:parent.right;anchors.rightMargin:15;anchors.verticalCenter:parent.verticalCenter;text:row.modelData.key?"Команда":"Приложение";font.pixelSize:11;color:"#888"}
            MouseArea{id:hit;anchors.fill:parent;hoverEnabled:true;onClicked:find.choose(row.index)}
        }
        Label{visible:!list.count;text:"Ничего не найдено";x:12;y:16}
    }
}
