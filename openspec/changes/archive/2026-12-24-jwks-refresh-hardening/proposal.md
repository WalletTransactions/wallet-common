# Proposal: JWKS-кэш не блокируется обновлением и выводит старые ключи

## Why

Security-аудит 2026-12-23,
[wallet-common#11](https://github.com/WalletTransactions/wallet-common/issues/11)
(severity HIGH). `util/jwks.cpp` вендорится во все сервисы, проверяющие токены
(wallet-api, wallet-ai, wallet-report, wallet-gateway, wallet-docs). Два изъяна:

- **DoS.** Неизвестный `kid` уводит проверку в синхронный HTTP к google-auth
  (таймаут 5 с) **под глобальным мьютексом**, без negative-cache и лимита
  частоты. Поток токенов со случайным `kid` ставит проверку токенов всех
  запросов сервиса в очередь за этим локом — проверка встаёт.
- **Ротация.** `refresh()` только добавляет ключи и никогда не удаляет: ключ,
  выведенный из ротации (в т. ч. скомпрометированный), остаётся доверенным до
  рестарта всех сервисов.

## What Changes

- Обновление JWKS идёт **вне** общего лока данных: проверка токена с известным
  `kid` никогда не ждёт сети.
- **Negative-cache** на неизвестный `kid` и **лимит частоты** обновления:
  шторм случайных `kid` даёт не больше одного обращения к JWKS за интервал,
  память negative-cache ограничена.
- `refresh()` **заменяет** набор ключей содержимым JWKS; выведенный ключ ещё
  принимается в пределах **grace-окна**, затем удаляется.
- Новый конструктор `jwks::Cache(url, Tuning)` (интервалы настраиваемы; для
  тестов — крошечные). Старый `jwks::Cache(url)` сохранён — API совместим,
  `VERSION` 0.3.2 → 0.3.3 (патч).
- Раскладка во все сервисы `scripts/vendor.sh`; юнит-тест кэша — в
  wallet-api/tests (у wallet-common своего харнесса нет).

## Capabilities

### Modified Capabilities

- `token-verification`: поведение кэша JWKS при промахе, штормe неизвестных
  `kid` и выводе ключа из ротации.

## Impact

- **Код:** `util/jwks.hpp`, `util/jwks.cpp`, `README.md` (таблица файлов —
  без изменения строки), `VERSION`.
- **Тест:** `wallet-api/tests/test_jwks.cpp` (фейковый счётчик обращений к
  JWKS; negative-cache, лимит частоты, ротация, grace), регистрация в
  `wallet-api/tests/CMakeLists.txt`.
- **Сервисы-потребители (releases):** wallet-api, wallet-ai, wallet-report,
  wallet-gateway, wallet-docs — новая копия, bump VERSION, rc-тег, выкат test.
  google-auth (эмитент) и wallet-telegram копию несут, но `jwks::Cache` не
  инстанцируют — синхронизируются при следующем своём релизе.
- **Порядок выката:** безопасен в любом порядке; API совместим, поведение
  строго не слабее прежнего.
