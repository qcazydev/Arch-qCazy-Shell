## qCazy Shell 1.1.3 · Управление окнами из дока

Распакуй папку целиком и открой **Update.desktop** в Dolphin. Для графического запуска нужны Python, KDialog и сеанс Hyprland. Поддерживаются установка и обновление с 1.0.0, 1.1.0, 1.1.1-preview, 1.1.2-preview или 1.1.2. [Инструкция](docs/guide.md).

<p align="center">
  <img src="docs/media/cover.png" width="100%" alt="qCazy Shell 1.1.3 — Arch Linux, Hyprland, Quickshell">
</p>

<p align="center">
  <strong>Чёрно-белый рабочий стол для Arch Linux и Hyprland</strong><br>
  <sub>Quickshell &nbsp; / &nbsp; Qt Quick &nbsp; / &nbsp; PipeWire &nbsp; / &nbsp; Wayland</sub>
</p>

<p align="center">
  <a href="https://raw.githubusercontent.com/qcazydev/Arch-qCazy-Shell/9d56e4f47acdf997712b78f8486efa140fe8729f/qCazy-Shell-1.1.3.zip"><strong>↓ Скачать 1.1.3</strong></a>
  &nbsp;&nbsp; · &nbsp;&nbsp;
  <a href="https://github.com/qcazydev/Arch-qCazy-Shell/releases/download/v1.0.0/qCazy-Shell-1.0.0.mp4">Видео 1.0.0 · 25 с</a>
  &nbsp;&nbsp; · &nbsp;&nbsp;
  <a href="docs/guide.md">Руководство</a>
  &nbsp;&nbsp; · &nbsp;&nbsp;
  <a href="https://github.com/qcazydev/Arch-qCazy-Shell/releases/tag/v1.1.3">Релиз 1.1.3</a>
</p>

<a href="https://github.com/qcazydev/Arch-qCazy-Shell/releases/tag/v1.1.3"><img src="docs/media/showcase.webp" width="100%" alt="Смена трёх фонов, игровой режим и настройки qCazy Shell"></a>

<p align="center"><sub>Демонстрация интерфейса с тестовыми данными. Для просмотра без анимации открой скриншоты ниже.</sub></p>

## Новое в 1.1.3

Док показывает запущенные приложения. Наведи мышь на значок для просмотра окна, нажми для переключения или перетащи для закрепления. «Пуск» находится слева в доке. Правый клик по Arch открывает меню с диспетчером задач. В «Пуске» можно закрепить приложения правой кнопкой мыши. Колёсико над музыкальным островом регулирует громкость. Для карточек справа внизу нажми колокольчик и выбери «Включить». [Подробнее в руководстве](docs/guide.md).

**Если уже стоит 1.0.0, 1.1.0, 1.1.2 или предварительная сборка 1.1.1 / 1.1.2**, скачай ZIP выше и выполни в папке загрузки без sudo

```bash
bsdtar -xf qCazy-Shell-1.1.3.zip
cd qCazy-Shell-1.1.3
bash update.sh
```

Сценарий сохраняет старую папку целиком. Личные правки кода останутся в копии. Для первой установки см. «Быстрый запуск».

## Три оформления

Нажми на шестерёнку в правом верхнем углу. Выбери фон, задай цвет акцента и расположение виджетов. Настройки сохраняются сразу.

<table>
  <tr>
    <td width="33%" align="center"><a href="docs/media/moon.webp"><img src="docs/media/moon.webp" width="100%" alt="Луна, персонаж в наушниках и плеер слева"></a><br><b>Луна</b><br><sub>Пепел и звуковой спектр</sub></td>
    <td width="33%" align="center"><a href="docs/media/rain.webp"><img src="docs/media/rain.webp" width="100%" alt="Дождь, ночной город и карточки справа"></a><br><b>Дождь</b><br><sub>Ночной город и капли</sub></td>
    <td width="33%" align="center"><a href="docs/media/ronin.webp"><img src="docs/media/ronin.webp" width="100%" alt="Ронин на фоне полной луны"></a><br><b>Ронин</b><br><sub>Лунный свет и силуэты</sub></td>
  </tr>
</table>

## Быстрый запуск

Понадобятся **Arch Linux**, сеанс **Hyprland** с PipeWire и интернет для установки пакетов. Интерфейс рассчитан на один монитор. Если уже используешь другую панель, останови её перед пробным запуском. [Скачай ZIP](https://raw.githubusercontent.com/qcazydev/Arch-qCazy-Shell/9d56e4f47acdf997712b78f8486efa140fe8729f/qCazy-Shell-1.1.3.zip) и открой терминал в папке загрузки.

```bash
bsdtar -xf qCazy-Shell-1.1.3.zip
cd qCazy-Shell-1.1.3
bash install.sh
```

Запускай от обычного пользователя. Установщик предложит доставить недостающие зависимости через pacman. Проверь список пакетов перед подтверждением. В пробном режиме конфигурация Hyprland остаётся прежней.

**Первые действия**  
Нажми правой кнопкой на обоях для быстрого управления, на часы для плеера или на «Пуск» для просмотра всех приложений. Чтобы остановить пробный запуск, выполни

```bash
bash ~/.local/share/qcazy-shell/control stop
```

<details>
<summary><strong>Проверка архива перед распаковкой</strong></summary>

Скачай [контрольные суммы](https://raw.githubusercontent.com/qcazydev/Arch-qCazy-Shell/9d56e4f47acdf997712b78f8486efa140fe8729f/qCazy-Shell-1.1.3.sha256) в папку с ZIP. Перед распаковкой выполни

```bash
grep '  qCazy-Shell-1.1.3.zip$' qCazy-Shell-1.1.3.sha256 | sha256sum --check -
```

Если проверка завершилась ошибкой, скачай архив и контрольные суммы заново из одного выпуска.

</details>

<details>
<summary><strong>Автозапуск, горячие клавиши и откат</strong></summary>

Проверь графику, звук и раскладку. В «Виджеты и док» → «Клавиши и автозапуск» можно выбрать профиль. Для стандартного профиля из терминала выполни

```bash
bash ~/.local/share/qcazy-shell/control enable
```

Сценарий сохраняет копию конфигурации в `~/.local/state/qcazy-shell/`. Если захочешь убрать добавленный блок и остановить панель, выполни

```bash
bash ~/.local/share/qcazy-shell/control disable
```

Команда сохраняет пакеты и пользовательские данные. Расписание резервных копий отключается отдельно. Подробности есть в [руководстве](docs/guide.md).

</details>

## Что внутри

<table>
  <tr>
    <td width="53%"><a href="docs/media/settings.webp"><img src="docs/media/settings.webp" width="100%" alt="Панель настроек на русском"></a></td>
    <td>
      <b>Музыка</b><br>Управление плеером через MPRIS и живой спектр CAVA.<br><br>
      <b>Игры</b><br>Скрытие панелей, запись экрана и буфер последних 30 секунд.<br><br>
      <b>Телефон</b><br>Заряд, поиск устройства и отправка файлов через KDE Connect.<br><br>
      <b>Копии настроек</b><br>Сохраняй настройки qCazy Shell и Hyprland в выбранной папке.
    </td>
  </tr>
</table>

В доке есть браузер, центр программ, снимок области, плеер, редактор, файловый менеджер и поиск. Оболочка учитывает системный выбор приложений. В поиске также работает калькулятор.

В быстром меню доступны семь режимов. «Фокус» скрывает док, «Код» открывает редактор и браузер, а «Дзен» оставляет только фон. «Домой» возвращает обычный рабочий стол.

Дополнительные приложения устанавливаются по выбору в разделе «Инструменты». Для работы с Android нужно сопряжение. Захват экрана, история буфера и резервное копирование включаются отдельно.

| Клавиши | Действие | Клавиши | Действие |
| --- | --- | --- | --- |
| <kbd>Win</kbd> + <kbd>F2</kbd> | Настройки | <kbd>Win</kbd> + <kbd>A</kbd> | Управление |
| <kbd>Win</kbd> + <kbd>Space</kbd> | Поиск | <kbd>Win</kbd> + <kbd>I</kbd> | Плеер |
| <kbd>Win</kbd> + <kbd>Z</kbd> | Фокус | <kbd>Win</kbd> + <kbd>F8</kbd> | Игровой режим |
| <kbd>Win</kbd> + <kbd>Enter</kbd> | Терминал | <kbd>Win</kbd> + <kbd>N</kbd> | Уведомления |

Сочетания действуют после подключения стандартного профиля. Занятые сочетания могут быть пропущены.

Компоненты интерфейса и сценарии отката проверены в тестовой среде. На реальном ПК совместимость зависит от версий Hyprland, Quickshell, портала захвата и видеодрайверов.

---

<p align="center"><sub><b>qCazy Shell &nbsp; 1.1.3</b> &nbsp; / &nbsp; <a href="https://github.com/qcazydev/Arch-qCazy-Shell/issues">Сообщить об ошибке</a> &nbsp; / &nbsp; <a href="docs/guide.md">Документация</a></sub></p>
