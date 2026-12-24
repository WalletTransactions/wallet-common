# Tasks

## 1. Код wallet-common

- [x] 1.1 `util/jwks.hpp`/`util/jwks.cpp`: обновление вне `data_mutex_`
      (отдельный `refresh_mutex_`), negative-cache + лимит частоты на
      неизвестный `kid`, `refresh()` заменяет набор ключей с grace-окном;
      конструктор `Cache(url, Tuning)` + сохранён `Cache(url)`. Проверка:
      локальная сборка `g++ -fsyntax-only` + юнит-тест (п. 2) зелёный, прогон
      под ThreadSanitizer без races/deadlock.
- [x] 1.2 `VERSION` 0.3.2 → 0.3.3; `bash scripts/vendor.sh` во все сервисы.
      Проверка: `bash scripts/vendor.sh --check` — все копии `ok`.

## 2. Тест (в wallet-api)

- [x] 2.1 `wallet-api/tests/test_jwks.cpp` (счётчик обращений к фейковому
      JWKS): known-kid из кэша без сети; negative-cache не повторяет refresh;
      лимит частоты держит шторм разных неизвестных `kid`; ротация; grace —
      ключ держится, затем выводится. Регистрация в `tests/CMakeLists.txt`.
      Проверка: `ctest` wallet-api зелёный (CI, PR #85).

## 3. Сервисы-потребители (releases)

- [x] 3.1 wallet-api: копия + тест + VERSION 1.2.5→1.2.6; PR #85, CI зелёный,
      merge; `v1.2.6-rc.1`, history `ok` 2026-12-24T17:54.
- [x] 3.2 wallet-ai: копия + VERSION →0.3.1 (ребейз на конкурентный #45 0.3.0);
      PR #46, CI, merge; `v0.3.1-rc.1`, history `ok` 2026-12-24T18:09.
- [x] 3.3 wallet-report: копия + VERSION 0.4.2→0.4.3; PR #45, CI, merge;
      `v0.4.3-rc.1`, history `ok` 2026-12-24T18:00.
- [x] 3.4 wallet-gateway: копия + VERSION 1.1.3→1.1.4; PR #39, CI, merge;
      `v1.1.4-rc.1`, history `ok` 2026-12-24T18:00.
- [x] 3.5 wallet-docs: копия + VERSION 0.1.9→0.1.10; PR #34, CI, merge;
      `v0.1.10-rc.1`, history `ok` 2026-12-24T17:59.

## 4. Проверка на test

- [x] 4.1 После выката: валидный access-JWT проверяется сквозь контур
      (login 200; `GET /api/reports/accounts` → 200 с данными — новый jwks в
      gateway 1.1.4 и wallet-report 0.4.3 принимает валидный `kid`); шторм из
      120 запросов с разными мусорными `kid` (20 параллельно) → все 401 за
      ~1 с, gateway отзывчив (`/healthz` 0.6 мс, валидный вызов 7 мс во время
      шторма). Строгое доказательство лимита/без-лока — юнит + ThreadSanitizer.

## 5. Архив

- [x] 5.1 `openspec validate jwks-refresh-hardening --strict` без ошибок.
- [x] 5.2 Архивировать change после выката на test всех потребителей.
