---
name: upassist-git-pr
description: Standard git branching, commit, local verification, and PR workflow for all upassist-cloud repositories. Use before committing, pushing, or opening a pull request.
---

# Upassist Git & PR Workflow

`main` в репозиториях `upassist-cloud` подключён к автодеплою в **Coolify**. Любой прямой пуш в `main` мгновенно запускает сборку и выкат в прод.

## Обязательные правила

1. **Никогда не пушить напрямую в `main`.** Всегда создавай ветку:
   - `feat/<short-slug>` — новая функциональность
   - `fix/<short-slug>` — исправление бага
   - `chore/<short-slug>` — конфиги, зависимости, CI, рефакторинг
   - `docs/<short-slug>` — документация и спецификации
2. **Conventional Commits:** `feat(scope): ...`, `fix(scope): ...`, `chore(scope): ...`, `docs(scope): ...`, `test(scope): ...`.
3. **Никаких `--no-verify`, `--force` в `main` и коммитов с секретами** (`.env`, токены, ключи, `celerybeat-schedule`).
4. **Локальный Definition of Done до пуша:**
   - Python: `uv run ruff check`, `uv run ruff format --check`, `uv run ty check`, `uv run pytest -q` (как минимум на все изменённые файлы и `tests/`).
   - Frontend: `npm run typecheck && npm run lint && npm run format:check && npm test && npm run build`.
5. **Чистый PR:** один PR = одна логическая задача. Заполни `.github/pull_request_template.md`, укажи ссылки на связанные PR в `core` / `api` / `frontend-new`.
6. **Деплой** происходит автоматически через Coolify после merge PR в `main`.
