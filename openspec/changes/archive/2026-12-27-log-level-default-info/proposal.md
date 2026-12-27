# Уровень логов по умолчанию — info

Задача: [wallet-api#79](https://github.com/WalletTransactions/wallet-api/issues/79) (CWE-532, medium).

## Why

Без `LOG_LEVEL` писалось всё, включая debug-строки с телами запросов: контур, поднятый без явного уровня, отдавал в журнал суммы и токены приглашений.

## What Changes

- `LOG_LEVEL` не задан или не распознан → `info` (было `debug`).

## Capabilities

### Modified Capabilities

- `observability` — уровень логов по умолчанию — info.

## Impact

- `util/log.{hpp,cpp}`, VERSION 0.3.4.
- Копию сразу берут wallet-api и wallet-report; остальные — со своим следующим выпуском, до этого уровень им задаёт `compose.yaml` в wallet-infra.
