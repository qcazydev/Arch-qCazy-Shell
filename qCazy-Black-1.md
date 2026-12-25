qCazy Black 1.0 · Classic

**Первое оформление qCazy.** На рабочем столе остаются звуковой спектр, сведения о системе и шесть быстрых кнопок. Когда открывается окно, карточки плавно исчезают.

- Монохромные обои «Луна» и текстовый логотип Arch.
- Плеер с визуализацией CAVA и управлением воспроизведением.
- Быстрая панель по правой кнопке мыши, настройка звука и затемнения фона.

> Выпуск собран заново по первому видеомакету на общем коде Black 2.0. Вложенное видео показывает исходный концепт, поэтому детали могут отличаться.

[Скачать ZIP](https://github.com/qcazydev/Arch-qCazy-Shell/releases/download/v1.0.0/qCazy-Black-1.zip) · [Видео](https://github.com/qcazydev/Arch-qCazy-Shell/releases/download/v1.0.0/qCazy-Black-1.mp4) · [SHA-256](https://github.com/qcazydev/Arch-qCazy-Shell/releases/download/v1.0.0/qCazy-Black-1.sha256)

### Первый запуск

В установленном Arch Linux войди в Hyprland под обычным пользователем. Открой терминал в папке с архивом и выполни

```bash
bsdtar -xf qCazy-Black-1.zip
cd qCazy-Black-1
bash install.sh
```

Проверь список пакетов перед подтверждением. Пробный запуск не включает автозагрузку. Для остановки выполни `bash ~/.local/share/qcazy-black-1/control stop`.

[Инструкция к этой версии](https://github.com/qcazydev/Arch-qCazy-Shell/blob/v1.0.0/README.md) · [Все выпуски](https://github.com/qcazydev/Arch-qCazy-Shell/releases)

Проверено в тестовой среде. На реальном рабочем столе проверь графику, звук и горячие клавиши перед подключением автозапуска.

<details>
<summary>Контрольная сумма ZIP</summary>

```text
86676bda84b27635eb6d3279926e4df4c8708c45f6d8c1a4788b8cb644bc3955  qCazy-Black-1.zip
```

</details>
