# ADR-0015: Управление desktop audio

Статус: `accepted`

## Контекст

PipeWire и WirePlumber уже владеют audio graph. Media keys нужен небольшой
command provider, а маршрутизация streams и устройств требует графического
mixer без второго audio daemon.

## Решение

`wpctl` из WirePlumber является command provider для volume, mute и media-key
bindings. `pavucontrol` из официального пакета Arch является графическим audio
mixer и работает через PulseAudio compatibility API PipeWire.

Waybar показывает состояние из PipeWire/WirePlumber и открывает
`pavucontrol`. Изменение default sink/source выполняется средствами audio
stack; отдельные `pulseaudio`, `pamixer` или tray audio daemon не добавляются.

## Последствия

- Media keys и automation используют тот же policy manager, что и audio graph.
- GUI не владеет daemon и может быть закрыт без потери звука.
- Doctor проверяет `wpctl status`, default devices, mute и тестовый stream.

## Альтернативы

- **`pactl`** совместим, но обходит native WirePlumber control surface.
- **`pamixer`** добавляет CLI без новой capability.
- **Полный desktop audio applet** создаёт второй status owner рядом с Waybar.

## Источники

Проверено 2026-07-22: [WirePlumber tools](https://pipewire.pages.freedesktop.org/wireplumber/tools/wpctl.html),
[`pavucontrol`](https://archlinux.org/packages/extra/x86_64/pavucontrol/),
[PipeWire PulseAudio compatibility](https://docs.pipewire.org/page_pulseaudio.html).
