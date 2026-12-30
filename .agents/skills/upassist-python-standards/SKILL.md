---
name: upassist-python-standards
description: Unified Python coding, typing, linting, async I/O, and testing standards for all upassist-cloud backend services (uv, ruff, ty, pytest, SQLAlchemy, Litestar/FastAPI).
---

# Единые стандарты Python в `upassist-cloud`

## Инструменты (единый стек)

- **Пакеты и окружение:** `uv` (`pyproject.toml` + `uv.lock`). Не использовать `pip install` напрямую и не добавлять `black`/`isort` — их заменяет `ruff`.
- **Линтинг и форматирование:** `uv run ruff check` + `uv run ruff format --check`.
- **Типизация:** `uv run ty check`.
- **Тесты:** `uv run pytest -q`.

## Правила кода

1. **Async I/O без блокировок:** в async-функциях (Litestar, FastAPI, aiokafka, aiogram, asyncpg) не вызывать синхронный `requests`, `time.sleep`, тяжёлый синхронный I/O без `asyncio.to_thread`.
2. **Пулы и конкурентность:** учитывать соотношение `max_concurrency` воркера и `pool_size` PostgreSQL (не запускать 40 одновременных задач на пул из 20 соединений без семафора/ограничителя).
3. **Обработка ошибок:** никаких голых `except Exception: pass`. Логировать с контекстом (ID монитора/проекта/инцидента), пробрасывать или корректно отправлять в Sentry.
4. **Типы и границы:** использовать современные аннотации Python 3.12 (`X | None`, `list[str]`, `dict[str, Any]`), валидировать внешние payload через Pydantic/msgspec схемы.
5. **Секреты и конфиг:** все параметры окружения читать через конфиг/env, не хардкодить URL, токены и пароли.
6. **Ratchet-правило для legacy-кода:** любой новый или изменённый файл должен проходить `ruff check`, `ruff format --check` и `ty check` без ошибок. Старые нетронутые файлы не форматировать массово в рамках фичевого PR.
