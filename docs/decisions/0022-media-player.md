# ADR-0022: Media player

Статус: `accepted`

## Контекст

Workstation должен воспроизводить локальные audio/video, subtitles и streams
через PipeWire, оставаясь native Wayland и не вводя медиатеку как обязательный
сервис.

## Решение

mpv из официального пакета `mpv` является provider `media-player`. Базовый
config использует автоматический `gpu-next`/Wayland context, PipeWire audio и
hardware decoding только после обнаружения поддерживаемого driver; X11 context
не задаётся.

MPRIS adapter добавляется отдельным малым plugin только если panel/media-key
integration его требует. Модуль не индексирует пользовательскую медиатеку, не
запускает background server и не меняет screen idle policy вне активного
playback.

## Последствия

- Один player покрывает audio, video и network streams.
- Hardware decode является разрешаемой оптимизацией, а software decode —
  проверяемым fallback.
- URI schemes и MIME назначаются явно.

## Альтернативы

- **VLC** предоставляет полный GUI, но добавляет больше toolkit и plugin
  surface.
- **Celluloid** улучшает GTK UX, но остаётся дополнительной оболочкой над mpv.
- **Browser playback** не покрывает локальные MIME и subtitles независимо.

## Источники

Проверено 2026-07-22: [mpv manual](https://mpv.io/manual/stable/),
[`mpv`](https://archlinux.org/packages/extra/x86_64/mpv/),
[PipeWire](https://docs.pipewire.org/).
