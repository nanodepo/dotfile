# Модуль power

Управление профилями энергопотребления.
Обеспечивает переключение между режимами (power-saver, balanced, performance) на уровне системы.

## Почему power-profiles-daemon
Согласно `upstream-sources.md`, `power-profiles-daemon` обеспечивает нативную интеграцию через DBus-сервис `power-profiles-daemon.service` для управления энергопотреблением и обнаружения драйверов, заменяя конфликтующие TLP или tuned. 

## Состав
- **Пакет:** `power-profiles-daemon`
- **Юнит:** системный `power-profiles-daemon.service`
- **Конфигурация:** не требует статических файлов конфигурации, работает как DBus-сервис.

Модуль предоставляет базовую функциональность для управления через CLI (`powerprofilesctl`) или модулем power в Waybar.
