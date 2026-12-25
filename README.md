<p align="center">
  <img src="docs/media/cover.png" width="100%" alt="qCazy Shell · Black 3.0 — Arch Linux, Hyprland, Quickshell">
</p>

<p align="center">
  <strong>Чёрно-белый рабочий стол для Arch Linux и Hyprland</strong><br>
  <sub>Quickshell &nbsp; / &nbsp; Qt Quick &nbsp; / &nbsp; PipeWire &nbsp; / &nbsp; Wayland</sub>
</p>

<p align="center">
  <a href="https://github.com/qcazydev/Arch-qCazy-Shell/releases/download/v3.0.0/qCazy-Black-3.zip"><strong>↓ Скачать Black 3.0</strong></a>
  &nbsp;&nbsp; · &nbsp;&nbsp;
  <a href="https://github.com/qcazydev/Arch-qCazy-Shell/releases/download/v3.0.0/qCazy-Black-3.mp4">Видео · 25 с</a>
  &nbsp;&nbsp; · &nbsp;&nbsp;
  <a href="docs/guide.md">Руководство</a>
  &nbsp;&nbsp; · &nbsp;&nbsp;
  <a href="https://github.com/qcazydev/Arch-qCazy-Shell/releases">Все версии</a>
</p>

<a href="https://github.com/qcazydev/Arch-qCazy-Shell/releases/tag/v3.0.0"><img src="docs/media/showcase.webp" width="100%" alt="Смена трёх фонов, переключение режимов и открытие настроек qCazy Shell"></a>

<p align="center"><sub>Демонстрация интерфейса с тестовыми данными. Для просмотра без анимации открой скриншоты ниже.</sub></p>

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

Нужны установленный **Arch Linux**, сеанс **Hyprland** с PipeWire, один монитор и интернет. Сначала останови предыдущую версию. [Скачай ZIP](https://github.com/qcazydev/Arch-qCazy-Shell/releases/download/v3.0.0/qCazy-Black-3.zip) и открой терминал в папке загрузки.

```bash
bsdtar -xf qCazy-Black-3.zip
cd qCazy-Black-3
bash install.sh
```

Запускай от обычного пользователя. Установщик предложит доставить недостающие зависимости через pacman. Проверь список пакетов перед подтверждением. В пробном режиме конфигурация Hyprland остаётся прежней.

**Первые действия**  
Нажми правой кнопкой на обоях для быстрого управления, на часы для плеера или на значок Arch для поиска. Чтобы остановить пробный запуск, выполни

```bash
bash ~/.local/share/qcazy-black-3/control stop
```

<details>
<summary><strong>Как проверить архив</strong></summary>

Скачай [контрольные суммы](https://github.com/qcazydev/Arch-qCazy-Shell/releases/download/v3.0.0/qCazy-Black-3.sha256) в папку с ZIP. Перед распаковкой выполни

```bash
grep '  qCazy-Black-3.zip$' qCazy-Black-3.sha256 | sha256sum --check -
```

Если проверка завершилась ошибкой, скачай архив и контрольные суммы заново из одного выпуска.

</details>

<details>
<summary><strong>Автозапуск, горячие клавиши и откат</strong></summary>

Проверь графику, звук и раскладку. В «Виджеты и док» → «Клавиши и автозапуск» можно выбрать профиль. Для стандартного профиля из терминала выполни

```bash
bash ~/.local/share/qcazy-black-3/control enable
```

Сценарий сохраняет копию конфигурации в `~/.local/state/qcazy-black-3/`. Если захочешь убрать добавленный блок и остановить панель, выполни

```bash
bash ~/.local/share/qcazy-black-3/control disable
```

Команда сохраняет пакеты и пользовательские данные. Таймер резервных копий и сервер управляются отдельно. Подробности есть в [руководстве](docs/guide.md).

</details>

## Что внутри

<table>
  <tr>
    <td width="53%"><a href="docs/media/settings.webp"><img src="docs/media/settings.webp" width="100%" alt="Панель настроек на русском"></a></td>
    <td>
      <b>Музыка</b><br>Управление плеером через MPRIS и живой спектр CAVA.<br><br>
      <b>Игры</b><br>Скрытие панелей, запись экрана и буфер последних 30 секунд.<br><br>
      <b>Телефон</b><br>Заряд, поиск устройства и отправка файлов через KDE Connect.<br><br>
      <b>Серверы</b><br>Запуск локального Minecraft, журнал и копирование миров по расписанию.
    </td>
  </tr>
</table>

Дополнительные приложения устанавливаются по выбору в разделе «Инструменты». Для работы с Android нужно сопряжение. Захват экрана, история буфера и резервное копирование включаются отдельно.

| Клавиши | Действие | Клавиши | Действие |
| --- | --- | --- | --- |
| <kbd>Win</kbd> + <kbd>F2</kbd> | Настройки | <kbd>Win</kbd> + <kbd>A</kbd> | Управление |
| <kbd>Win</kbd> + <kbd>Space</kbd> | Поиск | <kbd>Win</kbd> + <kbd>I</kbd> | Плеер |
| <kbd>Win</kbd> + <kbd>Z</kbd> | Фокус | <kbd>Win</kbd> + <kbd>F8</kbd> | Игровой режим |
| <kbd>Win</kbd> + <kbd>S</kbd> | Серверы | <kbd>Win</kbd> + <kbd>N</kbd> | Уведомления |

Сочетания действуют после подключения стандартного профиля. Занятые сочетания могут быть пропущены.

## Выпуски

| Версия | Особенности | Скачать |
| --- | --- | --- |
| **[3.0 · Studio](https://github.com/qcazydev/Arch-qCazy-Shell/releases/tag/v3.0.0)** | Панель настроек, три фона, Android и игры | [ZIP](https://github.com/qcazydev/Arch-qCazy-Shell/releases/download/v3.0.0/qCazy-Black-3.zip) · [Видео](https://github.com/qcazydev/Arch-qCazy-Shell/releases/download/v3.0.0/qCazy-Black-3.mp4) |
| [2.0 · Modes](https://github.com/qcazydev/Arch-qCazy-Shell/releases/tag/v2.0.0) | Семь режимов, поиск и расширенное управление | [ZIP](https://github.com/qcazydev/Arch-qCazy-Shell/releases/download/v2.0.0/qCazy-Black-2.zip) · [Видео](https://github.com/qcazydev/Arch-qCazy-Shell/releases/download/v2.0.0/qCazy-Black-2.mp4) |
| [1.0 · Classic](https://github.com/qcazydev/Arch-qCazy-Shell/releases/tag/v1.0.0) | Реконструкция первого макета на общем коде 2.0 | [ZIP](https://github.com/qcazydev/Arch-qCazy-Shell/releases/download/v1.0.0/qCazy-Black-1.zip) · [Концепт](https://github.com/qcazydev/Arch-qCazy-Shell/releases/download/v1.0.0/qCazy-Black-1.mp4) |

Компоненты интерфейса и сценарии отката проверены в тестовой среде. На реальном ПК совместимость зависит от версий Hyprland, Quickshell, портала захвата и видеодрайверов.

---

<p align="center"><sub><a href="https://github.com/qcazydev">qCazy</a> &nbsp; / &nbsp; <a href="https://github.com/qcazydev/Arch-qCazy-Shell/issues">Сообщить об ошибке</a> &nbsp; / &nbsp; <a href="docs/guide.md">Документация</a></sub></p>
