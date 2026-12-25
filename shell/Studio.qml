import QtQuick

Card {
    id:s
    required property Hub h
    width:876;height:580;radius:24;color:"#fc101012";border.color:"#525255"
    readonly property var names:["Оформление","Виджеты и док","Игры и запись","Телефон","Серверы","Инструменты","Уведомления"]
    readonly property var icons:["wall","panels","games","phone","servers","tune","bell"]
    readonly property int page:h.page
    readonly property var d:h.data
    readonly property color ink:h.accent
    property string pending:""
    onPageChanged:{pending="";appear.restart()}
    Keys.onEscapePressed:h.dismiss()
    Timer{id:cancel;interval:4000;onTriggered:s.pending=""}
    function ask(k){if(pending===k){pending="";h.route(k)}else{pending=k;cancel.restart()}}
    MouseArea{anchors.fill:parent;onClicked:s.forceActiveFocus()}
    component Hint: Label {font.pixelSize:13;color:"#a6a6af"}
    component Head: Label {font.pixelSize:15;font.weight:Font.DemiBold}
    component Rule: Rectangle {width:592;height:1;color:"#2b2b30"}
    component Section: Hint {height:29;font.pixelSize:11;font.letterSpacing:1.55;font.bold:true}
    component Btn: Key {base:"#28282e";height:36;radius:10}
    component Toggle: Item {
        required property string title
        required property string field
        property string note:""
        property bool on:!!s.h.cfg[field]
        width:592;height:note?60:43
        Label{x:0;y:note?7:0;height:note?23:parent.height;text:parent.title;width:519}
        Hint{visible:!!parent.note;y:31;width:519;text:parent.note}
        Rectangle{
            x:548;width:44;height:24;radius:12;color:parent.on?s.ink:"#37373d"
            anchors.verticalCenter:parent.verticalCenter
            Behavior on color{ColorAnimation{duration:140}}
            Rectangle{x:parent.parent.on?23:3;y:3;width:18;height:18;radius:9;color:parent.parent.on?"#101012":"#eee"
                Behavior on x{NumberAnimation{duration:175*s.h.speed;easing.type:Easing.OutCubic}}}
        }
        MouseArea{anchors.fill:parent;cursorShape:Qt.PointingHandCursor;onClicked:s.h.put(parent.field,!parent.on)}
    }
    component SliderRow: Item {
        id:sr
        required property string title
        required property string field
        required property int lo
        required property int hi
        property real ratio:drag.pressed?Math.min(1,Math.max(0,drag.mouseX/drag.width)):(s.h.cfg[field]-lo)/(hi-lo)
        height:50;width:592
        Label{height:parent.height;text:sr.title}
        Rectangle{x:228;y:23;width:293;height:4;radius:2;color:"#414148"
            Rectangle{width:parent.width*sr.ratio;height:4;color:s.ink;radius:2}
            Rectangle{x:parent.width*sr.ratio-7;y:-5;width:14;height:14;color:s.ink;radius:7}
        }
        MouseArea{id:drag;x:228;width:293;height:50;cursorShape:Qt.PointingHandCursor
            onReleased:m=>s.h.put(sr.field,Math.round(sr.lo+(sr.hi-sr.lo)*Math.min(1,Math.max(0,m.x/width))))}
        Label{width:58;anchors.right:parent.right;height:50;horizontalAlignment:Text.AlignRight;text:Math.round(sr.lo+(sr.hi-sr.lo)*sr.ratio)+"%"}
    }
    component Options: Item{
        id:opt
        required property var items
        required property string field
        required property string title
        width:592;height:50
        Label{height:parent.height;text:opt.title}
        Row{
            anchors.right:parent.right;anchors.verticalCenter:parent.verticalCenter;spacing:5
            Repeater{model:opt.items
                Btn{
                    required property int index;required property string modelData
                    label:modelData;width:113;lit:s.h.cfg[opt.field]===index
                    onHit:s.h.put(opt.field,index)
                }
            }
        }
    }
    component Line: Item{
        id:ln
        required property string title
        property string note:""
        property string button:""
        property string action:""
        property bool confirm:false
        property bool allowed:true
        width:592;height:61
        Label{y:note?6:0;height:note?24:parent.height;text:ln.title;width:415}
        Hint{y:32;text:ln.note;width:420}
        Btn{
            width:158;anchors.right:parent.right;anchors.verticalCenter:parent.verticalCenter
            enabled:ln.allowed;opacity:enabled?1:.48
            label:ln.confirm && s.pending===ln.action?"Подтвердить":ln.button
            lit:ln.confirm && s.pending===ln.action
            onHit:ln.confirm?s.ask(ln.action):s.h.route(ln.action)
        }
    }

    Rectangle{x:209;y:1;width:1;height:parent.height-2;color:"#303033"}
    Glyph{x:25;y:25;width:29;height:29;icon:"arch";ink:s.ink}
    Head{x:66;y:23;text:"qCazy";font.pixelSize:21;font.bold:true}
    Hint{x:66;y:53;text:"B L A C K    /    3 . 0";font.pixelSize:10}
    Column{x:13;y:102;spacing:6
        Repeater{model:s.names
            Rectangle{
                id:nav;required property int index;required property string modelData
                property bool active:index===s.page
                width:182;height:44;radius:12
                color:active?s.ink:navMouse.containsMouse?"#29292d":"transparent"
                Behavior on color{ColorAnimation{duration:140*s.h.speed}}
                Glyph{x:14;y:12;width:19;height:19;icon:s.icons[nav.index];ink:nav.active?"#101013":"#b9b9be"}
                Label{x:44;height:44;text:nav.modelData;font.weight:nav.active?Font.DemiBold:Font.Normal;color:nav.active?"#101013":"#d6d6db"}
                MouseArea{id:navMouse;anchors.fill:parent;hoverEnabled:true;cursorShape:Qt.PointingHandCursor;onClicked:s.h.openPage(nav.index)}
            }
        }
    }
    Rectangle{x:22;y:488;width:163;height:1;color:"#333336"}
    Label{x:24;y:507;width:162;text:(s.d.user||"qcazy")+"@"+(s.d.host||"arch");font.weight:Font.DemiBold}
    Hint{x:24;y:533;text:"Hyprland   ·   "+(s.d.hz||"—");font.pixelSize:12}
    Label{x:246;y:27;text:s.names[s.page];font.pixelSize:26;font.weight:Font.DemiBold}
    Hint{x:593;y:39;width:180;horizontalAlignment:Text.AlignRight;text:s.h.saveText}
    Key{x:805;y:28;icon:"close";base:"#262629";onHit:s.h.dismiss()}
    Item{
        id:canvas;x:246;y:80;width:592;height:440
        NumberAnimation{id:appear;target:canvas;property:"opacity";from:.20;to:1;duration:180*s.h.speed}
        Column{
            visible:s.page===0
            Row{
                width:592;height:32
                Section{width:431;text:"ОБОИ"}
                Key{height:25;width:161;label:"＋  Свой файл";base:"#26262a";onHit:s.h.route("setwall")}
            }
            Row{
                height:134;spacing:11
                Repeater{
                    model:["moon.png","noir.png","ronin.png"]
                    Item{
                        id:tile;required property int index;required property string modelData
                        width:190;height:128
                        Rectangle{width:190;height:105;radius:12;color:"#141416";border.width:2;border.color:s.h.wall===tile.modelData?s.ink:thumbMouse.containsMouse?"#888":"#303035"
                            Image{anchors.fill:parent;anchors.margins:5;source:tile.modelData;fillMode:Image.PreserveAspectCrop;sourceSize.width:450;clip:true}
                            Rectangle{x:155;y:10;width:24;height:24;radius:12;visible:s.h.wall===tile.modelData;color:s.ink
                                Glyph{anchors.centerIn:parent;width:17;height:17;icon:"check";ink:"#101010"}}
                        }
                        Label{y:111;x:3;text:["Луна","Дождь","Ронин"][tile.index];font.pixelSize:13;color:s.h.wall===tile.modelData?s.ink:"#aaaab1"}
                        MouseArea{id:thumbMouse;anchors.fill:parent;hoverEnabled:true;cursorShape:Qt.PointingHandCursor
                            onClicked:{s.h.put("cycle",false);s.h.put("wall",tile.index)}}
                    }
                }
            }
            Toggle{field:"cycle";title:"Менять обои по времени суток"}
            Rule{}
            Item{
                width:592;height:50
                Label{text:"Акцент";height:parent.height}
                Row{anchors.right:parent.right;y:9;spacing:9
                    Repeater{model:["#f3f3f3","#b2cffb","#c2e9cc","#ffbfaa","#d0c0ff"]
                        Rectangle{required property int index;required property string modelData
                            width:35;height:35;radius:18;border.color:s.h.cfg.accent===index?modelData:"transparent";color:"transparent"
                            Rectangle{width:25;height:25;radius:13;color:parent.modelData;anchors.centerIn:parent}
                            MouseArea{anchors.fill:parent;cursorShape:Qt.PointingHandCursor;onClicked:s.h.put("accent",parent.index)}
                        }
                    }
                }
            }
            SliderRow{title:"Затемнение фона";field:"dim";lo:0;hi:75}
            SliderRow{title:"Непрозрачность панелей";field:"glass";lo:58;hi:100}
            Rule{}
            Toggle{field:"ash";title:s.h.wall==="noir.png"?"Капли дождя":"Летящий пепел"}
            Options{title:"Анимации";field:"motion";items:["Выкл.","Плавно","Быстро"]}
        }
        Column{
            visible:s.page===1
            Section{text:"РАБОЧИЙ СТОЛ"}
            Options{title:"Положение карточек";field:"position";items:["Авто","Слева","Справа"]}
            SliderRow{title:"Размер карточек";field:"size";lo:75;hi:115}
            Toggle{title:"Сведения о компьютере";field:"info"}
            Toggle{title:"Плеер и спектр звука";field:"player"}
            Rule{}
            Toggle{title:"Оставлять док на экране";field:"pin";note:"Игра, фокус и дзен по-прежнему скрывают док."}
            Toggle{title:"Показывать Steam вместо Spotify";field:"steam"}
            Rule{}
            Line{title:"Монитор";note:"Режимы и частота обновления в wdisplays";button:s.d.displayTool?"Настроить":"Нет wdisplays";action:"display";allowed:!!s.d.displayTool}
            Line{title:"Клавиши и автозапуск";note:"Подключение с копией текущего конфига";button:"Управление";action:"bindings"}
        }
        Column{
            visible:s.page===2
            Section{text:"ВО ВРЕМЯ ИГРЫ"}
            Toggle{title:"Включать игровой режим автоматически";note:"По окнам Steam с ID игры, Minecraft и Gamescope";field:"autoGame"}
            Toggle{title:"Приостанавливать уведомления Dunst";note:"После игры возвращается прежний режим.";field:"quietGame"}
            Row{height:57;spacing:8
                Btn{label:s.h.mode==="Игра"?"Вернуть стол":"Игровой режим";width:192;lit:s.h.mode==="Игра";onHit:s.h.route("gaming")}
                Btn{label:"Steam";width:192;onHit:s.h.route("steam")}
                Btn{label:"Minecraft";width:192;onHit:s.h.route("mcgame")}
            }
            Rule{}
            Item{height:15;width:1}
            Section{text:"ЗАПИСЬ ЭКРАНА   /   60 FPS"}
            Head{height:34;text:s.d.capture|| (s.d.recTool?"Захват выключен":"Для записи нужен gpu-screen-recorder")}
            Hint{height:29;text:"Выбор окна через портал. Записывается системный звук, микрофон выключен."}
            Row{spacing:8;height:57
                Repeater{model:["Запись","Буфер 30 с","Сохранить клип"]
                    Btn{required property int index;required property string modelData
                        width:192;label:(s.d.recMode===["record","replay","saveclip"][index])?"Остановить":modelData
                        enabled:!!s.d.recTool && (index===2?s.d.recMode==="replay":(!s.d.recMode||s.d.recMode===["record","replay"][index]));opacity:enabled?1:.42
                        onHit:s.h.route(["record","replay","saveclip"][index])}
                }
            }
            Rule{}
            Line{title:"Счётчик FPS и температуры";note:"Скопировать параметры запуска игры в Steam";button:"MangoHud";action:"mango"}
        }
        Column{
            visible:s.page===3
            Section{text:"ANDROID   /   KDE CONNECT"}
            Toggle{title:"Показывать телефон на верхней панели";note:"Проверять доступность сопряжённых устройств";field:"phone"}
            Rectangle{width:592;height:113;radius:16;color:"#1c1c20"
                Glyph{x:22;y:31;width:48;height:48;icon:"phone";ink:s.ink}
                Head{x:87;y:25;width:300;font.pixelSize:20;text:s.h.selected.name||(s.d.kdeTool?"Нет подключения":"Нужен kdeconnect")}
                Hint{x:87;y:61;width:310;text:s.h.selected.id?"На связи   ·   "+(s.h.selected.battery>=0?s.h.selected.battery+"% заряда":"Заряд неизвестен"):"Открой KDE Connect на обоих устройствах"}
                Btn{x:435;y:39;width:139;label:"Обновить";onHit:s.h.command("phones")}
            }
            Item{width:1;height:14}
            Row{height:57;spacing:8
                Btn{width:192;label:"Сопряжение";onHit:s.h.route("kde")}
                Btn{width:192;label:"Отправить файл";enabled:!!s.h.selected.id;opacity:enabled?1:.42;onHit:s.h.route("sendfile:"+s.h.selected.id)}
                Btn{width:192;label:"Найти телефон";enabled:!!s.h.selected.id;opacity:enabled?1:.42;onHit:s.h.route("ring:"+s.h.selected.id)}
            }
            Line{visible:(s.d.phones||[]).length>1;title:"Несколько устройств";button:"Следующее";action:"nextdevice"}
            Rule{}
            Line{title:"Музыка, мышь и обмен файлами";note:"Разрешения и плагины настраиваются в KDE Connect.";button:"Открыть";action:"kde"}
            Line{title:"За пределами дома";note:"Удалённое подключение настраивается отдельно.";button:"Инструкция";action:"help"}
        }
        Column{
            visible:s.page===4
            Section{text:"МОИ ХОСТИНГИ"}
            Row{height:57;spacing:8
                Repeater{model:["Minecraft Hosting","BotHost","HostiMan"]
                    Btn{required property int index;required property string modelData;width:192;label:modelData+"  ↗";onHit:s.h.route(["minecraft","bots","hostiman"][index])}
                }
            }
            Rule{}
            Item{height:11;width:1}
            Section{text:"ЛОКАЛЬНЫЙ MINECRAFT"}
            Line{title:"Minecraft   ·   "+(s.d.mcText||"Проверяю…");note:"~/Minecraft/server   ·   server.jar";button:"Подключить";action:"mcsetup"}
            Row{height:55;spacing:8
                Btn{label:"Запустить";width:192;enabled:!!s.d.mcReady&&!s.d.mcOn;opacity:enabled?1:.4;onHit:s.h.command("mcstart")}
                Btn{label:s.pending==="mcstop"?"Подтвердить":"Остановить";width:192;enabled:!!s.d.mcOn;opacity:enabled?1:.4;onHit:s.ask("mcstop")}
                Btn{label:"Журнал";width:192;onHit:s.h.route("serverlog")}
            }
            Rule{}
            Item{height:12;width:1}
            Section{text:"РЕЗЕРВНЫЕ КОПИИ"}
            Line{title:s.d.destination||"Папка не выбрана";note:"Выбери папку на втором диске или флешке.";button:"Выбрать папку";action:"backupfolder"}
            Line{title:"Сервер, проекты и настройки";note:s.d.backupText||"Перед копированием останови сервер.";button:"Создать копию";action:"backup";allowed:!!s.d.destination && !s.d.mcOn && !s.d.busy}
            Line{title:"Ежедневное копирование";note:"Только при доступном диске и остановленном сервере";button:"Расписание";action:"timer"}
        }
        Column{
            visible:s.page===5
            Section{text:"БЫСТРЫЕ ДЕЙСТВИЯ"}
            Line{title:"Диспетчер задач";note:"Ctrl + Shift + Esc   ·   htop";button:"Открыть";action:"tasks"}
            Line{title:"Распознать текст с экрана";note:"Win + T   ·   русский и английский, результат в буфере";button:"Выделить";action:"ocr"}
            Line{title:"Переводчик";note:"Открыть Dialect, вставить текст вручную";button:"Открыть";action:"translator"}
            Rule{}
            Toggle{title:"История текста в буфере обмена";note:"Сохраняет скопированный текст на диске, включая личные данные.";field:"history"}
            Line{title:"Выбрать текст из истории";note:"Win + V   ·   cliphist и wofi";button:"Открыть";action:"clip"}
            Rule{}
            Line{title:"Снимок области";note:"Выдели фрагмент, затем вставь с помощью Ctrl + V";button:"Снимок";action:"screenshot"}
            Line{title:"Дополнительные приложения";note:"Установка по выбору в терминале";button:"Пакеты";action:"packages"}
        }
        Column{
            visible:s.page===6
            Line{title:"Не беспокоить";note:"История Dunst остаётся на компьютере.";button:s.d.dnd?"Снять паузу":"Пауза";action:"dnd"}
            Rule{}
            Item{width:1;height:15}
            Section{text:"НЕДАВНИЕ УВЕДОМЛЕНИЯ"}
            ListView{width:592;height:2.0;clip:true;model:s.d.events||[]
                delegate:Item{required property var modelData;width:590;height:54
                    Head{text:parent.modelData.app;width:555}
                    Hint{y:25;text:parent.modelData.text;width:555}
                }
                Hint{visible:!parent.count;anchors.centerIn:parent;text:"Пока нет сообщений в истории Dunst"}
            }
            Line{title:"История";note:"Показаны только заголовки последних 30 сообщений";button:"Обновить";action:"notices"}
        }
    }
    Hint{x:246;y:549;width:530;text:s.h.notice||["Настройки применяются сразу","Авто размещает карточки напротив персонажа","Режим меняет только рабочий стол. Игры остаются открыты.","Доступ только после сопряжения","Существующие копии не перезаписываются","Win + A    ·    Центр управления","Win + N    ·    История событий"][s.page]}
    Hint{x:801;y:549;text:"ESC";font.pixelSize:11;font.letterSpacing:1.1}
}
