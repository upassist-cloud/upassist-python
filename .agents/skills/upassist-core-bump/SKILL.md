---
name: upassist-core-bump
description: Safe protocol for changing shared upassist-cloud/core models, enums, schemas, or Alembic migrations and bumping the src/core git submodule across dependent services.
---

# Протокол изменения и бампа `upassist-cloud/core`

`core` подключён как git submodule (`src/core`) в ~15 Python-сервисах. Сервисы деплоятся через Coolify **не мгновенно и не атомарно**, поэтому ломающее изменение в `core` роняет соседние контейнеры.

## Фаза 1: Изменения в `core`

1. Работай только в самом репозитории `core` (не редактируй `src/core` внутри `api` или воркеров напрямую без PR в `core`).
2. **Expand-and-Contract для БД и схем:**
   - Новые колонки в SQLAlchemy моделях — `nullable=True` или с `server_default`, чтобы старые версии сервисов продолжали работать до их редеплоя.
   - Не удаляй и не переименовывай колонки/enum-значения в одном PR с их заменой — делай удаление отдельным PR после обновления всех потребителей.
3. При изменении моделей создай миграцию Alembic и проверь:
   - ровно один `head` (`uv run pytest tests/test_alembic_heads.py`);
   - корректный `upgrade()` и `downgrade()`.
4. Прогони в `core`:
   ```bash
   uv run ruff check .
   uv run ruff format --check .
   uv run ty check
   uv run pytest -q
   ```
5. Открой и смержи PR в `upassist-cloud/core`.

## Фаза 2: Бамп подмодуля в сервисах

1. В каждом затронутом сервисе (`api`, `celery_service`, `alerts_service`, `ping_service` и др.) на новой ветке:
   ```bash
   git -C src/core fetch origin main
   git -C src/core checkout origin/main
   git add src/core
   ```
2. Адаптируй код сервиса и прогони локальные проверки (`ruff`, `ty`, `pytest`).
3. Открой PR с указанием ссылки на PR в `core`.

## Фаза 3: Если затронут HTTP API

1. Убедись, что в `api` проходит `tests/test_openapi_schema.py`.
2. В `frontend-new` запусти `npm run api:generate` и проверь `typecheck`, `lint`, `test`, `build`.
