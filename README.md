# Router Proxy Setup (SNR-CPE-ME2-Lite)

## RU

Автоматическая установка прозрачного прокси на роутер SNR-CPE-ME2-Lite (EasyWRT / OpenWrt).

Весь TCP-трафик WiFi-клиентов перенаправляется через указанный внешний прокси-сервер. Управление — через веб-страницу на роутере или SSH.

### Что устанавливается на роутер

| Файл | Назначение |
|---|---|
| `redsocks` + `libevent2` | Пакеты из OpenWrt — перенаправление трафика через прокси |
| `/www/proxy.html` | Веб-страница настройки прокси |
| `/www/cgi-bin/proxyctl` | CGI-обработчик (сохранение настроек, вкл/выкл) |
| `/etc/init.d/proxyredirect` | Скрипт управления сервисом |

### Установка

```bash
chmod +x setup.sh
./setup.sh <IP роутера>
```

Пример:

```bash
./setup.sh 172.20.243.158
```

### Использование

1. Открой в браузере: `http://192.168.1.1/proxy.html`
2. Выбери тип прокси (SOCKS5 / SOCKS4 / HTTP CONNECT / HTTP Relay)
3. Введи IP и порт прокси-сервера
4. Логин/пароль — если прокси требует авторизацию
5. **Save** — сохранить настройки
6. **ON** — включить проксирование
7. **OFF** — выключить проксирование (мгновенно)

### Управление через SSH

```bash
ssh -o HostKeyAlgorithms=+ssh-rsa -o PubkeyAcceptedAlgorithms=+ssh-rsa Admin@<IP>

/etc/init.d/proxyredirect start   # включить
/etc/init.d/proxyredirect stop    # выключить
```

### Структура

```
router-proxy-setup/
├── setup.sh              — скрипт автоустановки (запускать с ПК)
├── README.md             — этот файл
└── files/
    ├── proxyredirect     — init.d скрипт (вкл/выкл на роутере)
    ├── proxy.html        — веб-страница настройки прокси
    └── proxyctl          — CGI-обработчик
```

### Поддерживаемые типы прокси

- **SOCKS5** — с авторизацией и без
- **SOCKS4** — без авторизации
- **HTTP CONNECT** — HTTPS-прокси с авторизацией
- **HTTP Relay** — HTTP-прокси с авторизацией

### Примечания

- Проксируется только TCP-трафик
- Локальные/приватные сети (192.168.x.x, 10.x.x.x, 172.16-31.x.x) не проксируются
- После перезагрузки роутера прокси выключен (настройки сохраняются, нужно нажать ON)
- Роутер: SNR-CPE-ME2-Lite, прошивка EasyWRT 2.6.1 (OpenWrt, mipsel_24kc)

---

## EN

Automatic transparent proxy setup for SNR-CPE-ME2-Lite router (EasyWRT / OpenWrt).

All TCP traffic from WiFi clients is redirected through a specified external proxy server. Managed via a web page on the router or SSH.

### What gets installed on the router

| File | Purpose |
|---|---|
| `redsocks` + `libevent2` | OpenWrt packages — traffic redirection through proxy |
| `/www/proxy.html` | Proxy settings web page |
| `/www/cgi-bin/proxyctl` | CGI handler (save settings, start/stop) |
| `/etc/init.d/proxyredirect` | Service management script |

### Installation

```bash
chmod +x setup.sh
./setup.sh <router IP>
```

Example:

```bash
./setup.sh 172.20.243.158
```

### Usage

1. Open in browser: `http://192.168.1.1/proxy.html`
2. Select proxy type (SOCKS5 / SOCKS4 / HTTP CONNECT / HTTP Relay)
3. Enter proxy server IP and port
4. Login/password — if the proxy requires authentication
5. **Save** — save settings
6. **ON** — enable proxying
7. **OFF** — disable proxying (instant)

### SSH management

```bash
ssh -o HostKeyAlgorithms=+ssh-rsa -o PubkeyAcceptedAlgorithms=+ssh-rsa Admin@<IP>

/etc/init.d/proxyredirect start   # enable
/etc/init.d/proxyredirect stop    # disable
```

### Structure

```
router-proxy-setup/
├── setup.sh              — auto-install script (run from PC)
├── README.md             — this file
└── files/
    ├── proxyredirect     — init.d script (start/stop on router)
    ├── proxy.html        — proxy settings web page
    └── proxyctl          — CGI handler
```

### Supported proxy types

- **SOCKS5** — with or without authentication
- **SOCKS4** — no authentication
- **HTTP CONNECT** — HTTPS proxy with authentication
- **HTTP Relay** — HTTP proxy with authentication

### Notes

- Only TCP traffic is proxied
- Local/private networks (192.168.x.x, 10.x.x.x, 172.16-31.x.x) are not proxied
- After router reboot, proxy is off (settings are saved, press ON to re-enable)
- Router: SNR-CPE-ME2-Lite, firmware EasyWRT 2.6.1 (OpenWrt, mipsel_24kc)
