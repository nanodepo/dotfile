# network

Сетевой стек системы. Включает NetworkManager, `iwd` в качестве Wi-Fi бэкенда,
`nm-connection-editor` для GUI-настройки и `wireless-regdb` для регуляторной базы частот.

## Особенности

- NetworkManager использует `iwd` как бэкенд для Wi-Fi
  (`/etc/NetworkManager/conf.d/wifi_backend.conf`), без `wpa_supplicant`.
- `iwd` запускается под управлением NetworkManager, поэтому `iwd.service` не включается
  напрямую (согласно ArchWiki).
- `nm-connection-editor` используется как графический интерфейс для профилей соединений
  (иконка в трее и базовый статус отображаются модулем `waybar`).
- Энергосбережение Wi-Fi отключено в NetworkManager
  (`/etc/NetworkManager/conf.d/powersave.conf`) и в `iwd` (`/etc/iwd/main.conf`).
- Для Wi-Fi адаптера Realtek RTL8852BE в `/etc/modprobe.d/rtw89.conf` отключены режим
  энергосбережения `rtw89_core` и состояния PCIe ASPM/CLKREQ у `rtw89_pci` (иначе карта
  срывается с `timed out to flush queues` и `reason: 4`). При изменении файла
  пересобирается initramfs (`mkinitcpio -P`).
- Пакет `wireless-regdb` убирает ошибку загрузки `regulatory.db` ядром (`cfg80211`).
