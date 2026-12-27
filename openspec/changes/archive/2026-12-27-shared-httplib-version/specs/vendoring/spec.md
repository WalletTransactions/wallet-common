## ADDED Requirements

### Requirement: Одна версия cpp-httplib
Файл `third_party/httplib.h` SHALL быть одинаковым во всех сервисах: gateway и
сервисы за ним должны разбирать запрос одинаково. `scripts/vendor.sh --check`
SHALL сравнивать его между целями и при расхождении печатать
`differs httplib.h` с версией каждого сервиса и завершаться с кодом 1.

#### Scenario: Обновлён один сервис
- **WHEN** у одного из сервисов другая версия `httplib.h`
- **THEN** проверка называет версии сервисов, код выхода 1

### Requirement: Отказ от двусмысленных запросов
Сервисы SHALL отвечать 400 на запрос с двусмысленной длиной тела
(`Content-Length` вместе с `Transfer-Encoding`, два разных `Content-Length`) и на
запрос без `Host` или с двумя `Host`.

#### Scenario: Две длины тела
- **WHEN** в запросе есть и `Content-Length`, и `Transfer-Encoding`
- **THEN** ответ 400, запрос не передаётся дальше
