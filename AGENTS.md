# Правила репозитория `upassist-cloud/upassist-python`

Официальный публичный Python SDK для Upassist (`uv_build`, `httpx`, `attrs`).

## Важно

- Репозиторий **публичный** — никаких внутренних токенов, секретов и приватных URL.
- Генерируемые модели и клиент обновляются из `upassist-cloud/sdks`.
- Перед коммитом и PR прогонять:
  ```bash
  uv sync && uv run python -c "import upassist"
  ```

## Скиллы и хуки

- `.agents/skills/upassist-git-pr/SKILL.md`, `upassist-python-standards`, `upassist-review-checklist`.
- `.claude/hooks/pre-tool-guard.sh`.
