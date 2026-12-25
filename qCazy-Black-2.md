qCazy Black 2.0 · Modes

**Семь режимов рабочего стола.** В режиме «Код» открываются терминал, редактор и браузер. «Музыка» оставляет крупный плеер, а «Дзен» убирает панели и карточки.

- Открой быстрые настройки правой кнопкой мыши на обоях.
- Нажми на часы, чтобы раскрыть плеер.
- Нажми на значок Arch, чтобы найти приложение или выполнить расчёт.

В комплекте есть отдельная тема блокировки, горячие клавиши и опциональный автозапуск с копией конфигурации.

[Скачать ZIP](https://github.com/qcazydev/Arch-qCazy-Shell/releases/download/v2.0.0/qCazy-Black-2.zip) · [Видео](https://github.com/qcazydev/Arch-qCazy-Shell/releases/download/v2.0.0/qCazy-Black-2.mp4) · [SHA-256](https://github.com/qcazydev/Arch-qCazy-Shell/releases/download/v2.0.0/qCazy-Black-2.sha256)

### Первый запуск

В установленном Arch Linux войди в Hyprland под обычным пользователем. Открой терминал в папке с архивом и выполни

```bash
bsdtar -xf qCazy-Black-2.zip
cd qCazy-Black-2
bash install.sh
```

Проверь список пакетов перед подтверждением. Пробный запуск не включает автозагрузку. Для остановки выполни `bash ~/.local/share/qcazy-black/control stop`.

[Инструкция к этой версии](https://github.com/qcazydev/Arch-qCazy-Shell/blob/v2.0.0/README.md) · [Все выпуски](https://github.com/qcazydev/Arch-qCazy-Shell/releases)

Проверено в тестовой среде. На реальном рабочем столе проверь графику, звук и горячие клавиши перед подключением автозапуска.

<details>
<summary>Контрольная сумма ZIP</summary>

```text
3e2ff01fe28c62b64797dd01aa4579e1db37a8b32c202d714b38b74cf4421830  qCazy-Black-2.zip
```

</details>
