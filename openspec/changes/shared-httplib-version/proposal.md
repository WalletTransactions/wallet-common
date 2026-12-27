## Why
Сервисы держали cpp-httplib 0.53.1 без позднейших исправлений разбора запросов
(#12). Копия лежит в каждом сервисе, и правила держать её одинаковой не было.

## What Changes
- cpp-httplib 0.72.0 во всех восьми сервисах, файл один и тот же.
- `vendor.sh --check` сверяет и `httplib.h` между соседними сервисами.

## Capabilities
### Modified Capabilities
- `vendoring`: общая версия httplib.

## Impact
Код wallet-common не меняется, раздавать его копии не нужно.
