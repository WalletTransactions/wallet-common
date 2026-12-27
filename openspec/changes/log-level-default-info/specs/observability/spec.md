## MODIFIED Requirements

### Requirement: Минимальный уровень логов
Переменная окружения `LOG_LEVEL` (`error`, `warn`, `info`, `debug`) SHALL
читаться один раз при первой записи; строки ниже заданного уровня не пишутся.
Не задана или не распознана — `info`: debug-строки включаются только явно.

#### Scenario: LOG_LEVEL=warn
- **WHEN** задан `LOG_LEVEL=warn`
- **THEN** `info` и `debug` не пишутся, `warn` и `error` пишутся

#### Scenario: LOG_LEVEL не задан
- **WHEN** сервис запущен без `LOG_LEVEL`
- **THEN** `debug` не пишется, `info`, `warn` и `error` пишутся
