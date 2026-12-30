---
name: upassist-debug-server-readonly
description: Strict read-only diagnostic protocol for inspecting production containers, logs, and configs on 188.246.224.24:/var/www/upassist. Always load before SSHing to the server.
---

# Read-Only отладка на сервере `188.246.224.24`

Прод-контейнеры деплоятся через **Coolify** из GitHub `main`. Директория `/var/www/upassist` на сервере — справочная/архивная.

## Разрешено (ТОЛЬКО чтение)

- Статус и логи контейнеров:
  - `docker ps --format "table {{.Names}}\t{{.Image}}\t{{.Status}}"`
  - `docker logs --tail 200 <container>`
  - `docker stats --no-stream`
- Read-only осмотр файлов/логов/конфигов (`cat`, `head`, `tail`, `rg`, `grep`, `ls`, `git status`, `git log -n 5`).
- Read-only SQL-запросы (`SELECT ... LIMIT ...`) только при явной необходимости диагностики.

## КАТЕГОРИЧЕСКИ ЗАПРЕЩЕНО

- Редактировать, создавать или удалять файлы в `/var/www/upassist` и на сервере.
- Выполнять `git pull`, `git checkout`, `git reset`, `git commit` на сервере.
- Перезапускать, останавливать или пересобирать контейнеры (`docker restart/stop/rm`, `docker compose up/down`).
- Выполнять мутирующие запросы к БД (`INSERT`, `UPDATE`, `DELETE`, `DROP`, `ALTER`), чистить Redis/Kafka.
- Печатать или копировать секреты/токены из `.env` или `.git/config` в чат, логи, PR или код.

## Что делать после нахождения причины бага

1. Вернуться в локальный git-репозиторий.
2. Написать воспроизводящий тест в `tests/`.
3. Исправить код в ветке `fix/...`, прогнать проверки и открыть PR.
4. После merge в `main` Coolify выкатит фикс автоматически.
