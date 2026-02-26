#!/bin/bash
#
# Автоматическая установка прозрачного прокси на роутер SNR-CPE-ME2-Lite
#
# Что делает:
#   1. Скачивает и устанавливает redsocks + libevent2 на роутер
#   2. Создаёт веб-страницу http://192.168.1.1/proxy.html для управления прокси
#   3. Создаёт CGI-обработчик для сохранения настроек и вкл/выкл
#   4. Создаёт init.d скрипт для управления через SSH
#
# Требования:
#   - Доступ к роутеру по SSH (Admin@<IP>)
#   - Роутер SNR-CPE-ME2-Lite (EasyWRT / OpenWrt, mipsel_24kc)
#
# Использование:
#   chmod +x setup.sh
#   ./setup.sh <IP роутера>
#
# Пример:
#   ./setup.sh 172.20.243.158
#
# После установки:
#   Открой http://192.168.1.1/proxy.html
#   Введи данные прокси -> Save -> ON
#   Для выключения: OFF (или ssh: /etc/init.d/proxyredirect stop)

set -e

ROUTER_IP="${1:-172.20.243.158}"
SSH_USER="Admin"
SSH_OPTS="-o HostKeyAlgorithms=+ssh-rsa -o PubkeyAcceptedAlgorithms=+ssh-rsa -o StrictHostKeyChecking=no"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

ssh_cmd() {
    ssh $SSH_OPTS "${SSH_USER}@${ROUTER_IP}" "$@"
}

scp_cmd() {
    scp -O $SSH_OPTS "$1" "${SSH_USER}@${ROUTER_IP}:$2"
}

echo "=== [1/5] Проверяю доступность роутера $ROUTER_IP ==="
ping -c 1 -W 3 "$ROUTER_IP" > /dev/null 2>&1 || { echo "Роутер $ROUTER_IP недоступен!"; exit 1; }
echo "OK"

echo "=== [2/5] Скачиваю и устанавливаю redsocks + libevent2 ==="
ssh_cmd '
    curl -k -L -o /tmp/libevent2.ipk "https://archive.openwrt.org/releases/18.06.9/packages/mipsel_24kc/base/libevent2_2.0.22-1_mipsel_24kc.ipk" 2>/dev/null
    curl -k -L -o /tmp/redsocks.ipk "https://archive.openwrt.org/releases/18.06.9/packages/mipsel_24kc/packages/redsocks_0.4-20150907-1_mipsel_24kc.ipk" 2>/dev/null
    opkg install /tmp/libevent2.ipk --force-depends 2>&1
    opkg install /tmp/redsocks.ipk --force-depends 2>&1
    rm -f /tmp/libevent2.ipk /tmp/redsocks.ipk
    redsocks -v 2>&1 | head -1
'
echo "OK"

echo "=== [3/5] Копирую init.d скрипт ==="
scp_cmd "${SCRIPT_DIR}/files/proxyredirect" "/etc/init.d/proxyredirect"
ssh_cmd 'chmod +x /etc/init.d/proxyredirect'
echo "OK"

echo "=== [4/5] Копирую веб-страницу и CGI ==="
scp_cmd "${SCRIPT_DIR}/files/proxy.html" "/www/proxy.html"
ssh_cmd 'mkdir -p /www/cgi-bin'
scp_cmd "${SCRIPT_DIR}/files/proxyctl" "/www/cgi-bin/proxyctl"
ssh_cmd 'chmod +x /www/cgi-bin/proxyctl'
echo "OK"

echo "=== [5/5] Готово! ==="
echo ""
echo "Открой в браузере: http://192.168.1.1/proxy.html"
echo ""
echo "На странице:"
echo "  1. Выбери тип прокси (SOCKS5/SOCKS4/HTTP CONNECT/HTTP Relay)"
echo "  2. Введи IP и порт прокси-сервера"
echo "  3. Логин/пароль (если нужна авторизация)"
echo "  4. Save -> ON"
echo ""
echo "Управление через SSH:"
echo "  ssh $SSH_OPTS ${SSH_USER}@${ROUTER_IP}"
echo "  /etc/init.d/proxyredirect start   # включить"
echo "  /etc/init.d/proxyredirect stop    # выключить"
