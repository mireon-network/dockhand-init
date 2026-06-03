# Dockhand Init

Скрипт первичной установки агента **Dockhand** ([hawser](https://github.com/finsys/hawser)) на Linux-хост с Docker.

## Требования

- Linux-сервер с установленным [Docker](https://docs.docker.com/engine/install/) и плагином Compose (`docker compose`)
- Права `root` (или `sudo`)
- Ключ агента (**TOKEN**) и имя ноды (**AGENT_NAME**) из панели Dockhand

## Быстрый запуск

```bash
curl -fsSL https://raw.githubusercontent.com/mireon-network/dockhand-init/main/install-dockhand.sh -o install-dockhand.sh
chmod +x install-dockhand.sh
sudo ./install-dockhand.sh
```

Скрипт запросит **TOKEN** и **AGENT_NAME**, создаст `/opt/dockhand/docker-compose.yml` и подскажет команду запуска.

Запуск контейнера:

```bash
cd /opt/dockhand && docker compose up -d
```

Проверка:

```bash
docker compose -f /opt/dockhand/docker-compose.yml ps
docker logs hawser
```

Агент слушает порт **2376** и подключается к Docker через `/var/run/docker.sock`.

## Что делает установка

| Путь | Описание |
|------|----------|
| `/opt/dockhand/docker-compose.yml` | Compose-файл с сервисом `hawser` |
| Образ | `ghcr.io/finsys/hawser:latest` |

При повторном запуске скрипт спросит, перезаписывать ли существующий compose-файл.

## Переменные окружения (в compose)

| Переменная | Описание |
|------------|----------|
| `TOKEN` | Ключ агента |
| `AGENT_NAME` | Имя ноды в UI (без пробелов и `/ \ " '`) |
| `PORT` | `2376` (по умолчанию) |

Опционально в `docker-compose.yml` можно раскомментировать `BIND_ADDRESS`, чтобы привязать сервис к нужному интерфейсу (например, Netbird).

## Обновление / переустановка

```bash
sudo ./install-dockhand.sh   # при необходимости — перезапись compose
cd /opt/dockhand && docker compose pull && docker compose up -d
```

## Лицензия

Скрипт распространяется как есть; образ hawser — см. репозиторий [finsys/hawser](https://github.com/finsys/hawser).
