qCazy Black 3.0 · Studio

**Три оформления и семь вкладок настроек.** Нажми на шестерёнку справа вверху, чтобы сменить обои, прозрачность, цвет акцента и расположение виджетов. Настройки сохраняются между запусками.

- **Луна, Дождь и Ронин.** Включи смену по времени суток или выбери свой фон.
- **Игры и запись.** Автоматическое переключение режима, захват видео и буфер последних 30 секунд.
- **Android.** Передача файла и поиск сопряжённого телефона через KDE Connect.
- **Серверы.** Управление локальным Minecraft через пользовательскую службу и резервные копии по расписанию.

Дополнительные модули подключаются по отдельности. При переходе с другой версии сначала отключи её автозапуск.

[Скачать ZIP](https://github.com/qcazydev/Arch-qCazy-Shell/releases/download/v3.0.0/qCazy-Black-3.zip) · [Видео](https://github.com/qcazydev/Arch-qCazy-Shell/releases/download/v3.0.0/qCazy-Black-3.mp4) · [SHA-256](https://github.com/qcazydev/Arch-qCazy-Shell/releases/download/v3.0.0/qCazy-Black-3.sha256)

### Первый запуск

В установленном Arch Linux войди в Hyprland под обычным пользователем. Открой терминал в папке с архивом и выполни

```bash
bsdtar -xf qCazy-Black-3.zip
cd qCazy-Black-3
bash install.sh
```

Проверь список пакетов перед подтверждением. Пробный запуск не включает автозагрузку. Для остановки выполни `bash ~/.local/share/qcazy-black-3/control stop`.

[Инструкция к этой версии](https://github.com/qcazydev/Arch-qCazy-Shell/blob/v3.0.0/README.md) · [Все выпуски](https://github.com/qcazydev/Arch-qCazy-Shell/releases)

Проверено в тестовой среде. На реальном рабочем столе проверь графику, звук и горячие клавиши перед подключением автозапуска.

<details>
<summary>Контрольная сумма ZIP</summary>

```text
185db86a4875bab0c8a4afe4e90beac81e171582ebe039aa3c43c460ca47539d  qCazy-Black-3.zip
```

</details>
