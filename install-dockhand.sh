#!/usr/bin/env bash
# Установка агента Dockhand (hawser): /opt/dockhand + docker-compose.yml
set -euo pipefail

INSTALL_DIR="/opt/dockhand"
COMPOSE_FILE="${INSTALL_DIR}/docker-compose.yml"

INSTALL_URL="https://raw.githubusercontent.com/mireon-network/dockhand-init/main/install-dockhand.sh"

# При curl … | bash stdin — это скрипт, не терминал; ввод с /dev/tty
read_tty() {
    if [[ ! -r /dev/tty ]]; then
        echo "Ошибка: нет интерактивного TTY." >&2
        hint_env_vars
        exit 1
    fi
    read "$@" </dev/tty
}

hint_env_vars() {
    echo "Переменные перед curl не попадают в bash по pipe. Используйте:" >&2
    echo "  curl -fsSL ${INSTALL_URL} | sudo -E env TOKEN='…' AGENT_NAME='…' bash" >&2
    echo "  sudo TOKEN='…' AGENT_NAME='…' bash -c \"\$(curl -fsSL ${INSTALL_URL})\"" >&2
}

if [[ "$(id -u)" -ne 0 ]]; then
    echo "Запустите от root: curl -fsSL …/install-dockhand.sh | sudo bash" >&2
    exit 1
fi

if [[ -f "$COMPOSE_FILE" ]]; then
    read_tty -r -p "Файл ${COMPOSE_FILE} уже есть. Перезаписать? [y/N]: " overwrite
    if [[ ! "${overwrite,,}" =~ ^y(es)?$ ]]; then
        echo "Отменено."
        exit 0
    fi
fi

echo "=== Установка Dockhand (hawser) ==="
echo

if [[ -z "${TOKEN:-}" ]]; then
    read_tty -r -s -p "Ключ (TOKEN): " TOKEN
    echo
fi
if [[ -z "${AGENT_NAME:-}" ]]; then
    read_tty -r -p "Название ноды (AGENT_NAME): " AGENT_NAME
fi

if [[ ! -t 0 ]] && [[ -z "${TOKEN// }" || -z "${AGENT_NAME// }" ]]; then
    hint_env_vars
fi

if [[ -z "${TOKEN// }" ]]; then
    echo "Ошибка: ключ не может быть пустым." >&2
    exit 1
fi

if [[ -z "${AGENT_NAME// }" ]]; then
    echo "Ошибка: название ноды не может быть пустым." >&2
    exit 1
fi

if [[ "$AGENT_NAME" =~ [[:space:]/\\\"\'] ]]; then
    echo "Ошибка: в названии ноды недопустимы пробелы и символы / \\ \" '" >&2
    exit 1
fi

mkdir -p "$INSTALL_DIR"

yaml_escape() {
    local s=$1
    s=${s//\\/\\\\}
    s=${s//\"/\\\"}
    printf '%s' "$s"
}

TOKEN_YAML=$(yaml_escape "$TOKEN")
AGENT_NAME_YAML=$(yaml_escape "$AGENT_NAME")

cat > "$COMPOSE_FILE" <<EOF
# /opt/dockhand/docker-compose.yml
services:
  hawser:
    image: ghcr.io/finsys/hawser:latest
    container_name: hawser
    restart: unless-stopped
    volumes:
      - /var/run/docker.sock:/var/run/docker.sock
    environment:
      PORT: "2376"
      TOKEN: "${TOKEN_YAML}"   # openssl rand -base64 32
      AGENT_NAME: "${AGENT_NAME_YAML}"        # имя хоста для UI
      # опционально: только Netbird-интерфейс
      # BIND_ADDRESS: "0.0.0.0"
    ports:
      - "2376:2376"
EOF

chmod 0644 "$COMPOSE_FILE"

echo
echo "Создано: ${COMPOSE_FILE}"
echo "  AGENT_NAME: ${AGENT_NAME}"
echo
echo "Запуск контейнера…"
cd "$INSTALL_DIR"
docker compose up -d
echo
echo "Готово. Проверка: docker compose -f ${COMPOSE_FILE} ps"
