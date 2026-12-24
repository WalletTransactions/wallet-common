# Tasks

## 1. Код wallet-common

- [x] 1.1 `util/jwks.hpp`/`util/jwks.cpp`: обновление вне `data_mutex_`
      (отдельный `refresh_mutex_`), negative-cache + лимит частоты на
      неизвестный `kid`, `refresh()` заменяет набор ключей с grace-окном;
      конструктор `Cache(url, Tuning)` + сохранён `Cache(url)`. Проверка:
      локальная сборка `g++ -fsyntax-only` + юнит-тест (п. 2) зелёный, прогон
      под ThreadSanitizer без races/deadlock.
- [ ] 1.2 `VERSION` 0.3.2 → 0.3.3; `bash scripts/vendor.sh` во все сервисы.
      Проверка: `bash scripts/vendor.sh --check` — все копии `ok`.

## 2. Тест (в wallet-api)

- [ ] 2.1 `wallet-api/tests/test_jwks.cpp` (счётчик обращений к фейковому
      JWKS): known-kid из кэша без сети; negative-cache не повторяет refresh;
      лимит частоты держит шторм разных неизвестных `kid`; ротация; grace —
      ключ держится, затем выводится. Регистрация в `tests/CMakeLists.txt`.
      Проверка: `ctest` wallet-api зелёный (CI).

## 3. Сервисы-потребители (releases)

- [ ] 3.1 wallet-api: копия + тест + bump VERSION; PR, CI зелёный, merge;
      rc-тег, строка `ok` в history test.
- [ ] 3.2 wallet-ai: копия + bump VERSION; PR, CI, merge; rc-тег, `ok`.
- [ ] 3.3 wallet-report: копия + bump VERSION; PR, CI, merge; rc-тег, `ok`.
- [ ] 3.4 wallet-gateway: копия + bump VERSION; PR, CI, merge; rc-тег, `ok`.
- [ ] 3.5 wallet-docs: копия + bump VERSION; PR, CI, merge; rc-тег, `ok`.

## 4. Проверка на test

- [ ] 4.1 После выката: токены с валидным `kid` проверяются (обычные вызовы
      API идут), сервисы живы (`/healthz` 200); шторм запросов с мусорным
      `kid` не кладёт проверку токенов (сервис остаётся отзывчивым).

## 5. Архив

- [x] 5.1 `openspec validate jwks-refresh-hardening --strict` без ошибок.
- [ ] 5.2 Архивировать change после выката на test всех потребителей.
