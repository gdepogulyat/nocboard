# 🖥️ NocBoard

[🇷🇺 Русский](#-русский) | [🇬🇧 English](#-english)

<p align="center">
  <img src="docs/screenshot.png" alt="NocBoard" width="100%">
</p>

---

## 🇷🇺 Русский

**Оперативная панель мониторинга для Zabbix + Grafana.**
Одна карточка — один хост. Цвет — статус. Всё остальное — детали.

### 📑 Содержание

- [Что это и зачем](#-что-это-и-зачем)
- [Возможности](#-возможности)
- [Требования](#-требования)
- [Шаг 0. Подготовка Linux-сервера](#шаг-0-подготовка-linux-сервера)
- [Шаг 1. Установка Docker](#шаг-1-установка-docker)
- [Шаг 2. Скачивание проекта](#шаг-2-скачивание-проекта)
- [Шаг 3. Настройка `.env`](#шаг-3-настройка-env)
- [Шаг 4. Запуск Grafana](#шаг-4-запуск-grafana)
- [Шаг 5. Импорт шаблона в Zabbix](#шаг-5-импорт-шаблона-в-zabbix)
- [Шаг 6. Установка сенсоров на Windows-хосты](#шаг-6-установка-сенсоров-на-windows-хосты)
- [Шаг 7. Установка сенсоров на Linux-хосты](#шаг-7-установка-сенсоров-на-linux-хосты)
- [Шаг 8. Добавление хостов в Zabbix (локальных и по внешнему IP)](#шаг-8-добавление-хостов-в-zabbix-локальных-и-по-внешнему-ip)
- [Шаг 9. Открытие дашборда](#шаг-9-открытие-дашборда)
- [Как работает цветовая индикация](#-как-работает-цветовая-индикация)
- [Как поменять пороги](#-как-поменять-пороги)
- [Структура проекта](#-структура-проекта)
- [Устранение неполадок](#-устранение-неполадок)
- [💖 Поддержать проект](#-поддержать-проект)
- [Лицензия](#-лицензия)

### 🎯 Что это и зачем

**NocBoard** — готовый дашборд Grafana, который подключается к вашему Zabbix 7.0+ и превращает список хостов в **адаптивную сетку статусных плиток**. Дежурный смотрит на экран — и сразу видит, где проблема.

Одна карточка = один хост.

Идеально для:

- дежурной комнаты и NOC;
- офисного ТВ «Всё ли онлайн?»;
- домашней лаборатории на 5–20 серверов;
- учебного стенда.

Не нужно писать скрипты, ставить тяжёлые агенты и разворачивать Kubernetes. `docker compose up -d` — и работает.

### ✨ Возможности

- 🧩 **Адаптивная сетка.** Размер карточек и шрифтов автоматически подстраивается под количество хостов и разрешение (FullHD / 4K / TV).
- 🎨 **Цветовая индикация:**
  - 🟢 **Зелёный** — хост онлайн, все показатели в норме.
  - 🟠 **Оранжевый** — высокая нагрузка (`CPU > 90%`, `RAM > 90%`) или мало места на системном разделе (C:// ≤ 5%).
  - 🔴 **Красный** — угроза оборудованию: перегрев (`CPU Temp > 85°C`), `SMART FAIL` или износ SSD (`Life < 10%`).
  - ⚫ **Серый** — хост `OFFLINE`.
- 📊 **Телеметрия на каждой карточке:**
  - загрузка CPU и RAM;
  - свободное место по всем разделам (`Free space: C: 49% | D: 71%`);
  - температура CPU;
  - здоровье системного диска (`SMART (C:): OK, Life: 98%`).
- 🔒 **Read-only сенсоры:**
  - **Windows** — `LibreHardwareMonitorLib` внутри папки Zabbix Agent, без установки драйверов и изменения реестра. Fallback — `Get-Disk` (Windows Storage API).
  - **Linux** — штатные `lm-sensors` и `smartmontools`. Автоопределение физического диска корневого раздела `/`.
- 🐳 **Только Docker.** Один `docker compose up -d` — и всё развёрнуто.

### 🧾 Требования

| Компонент | Версия | Где взять |
|---|---|---|
| **Linux-сервер** | Ubuntu 22.04 LTS / Debian 12+ | любой VPS / Proxmox / bare-metal |
| **Docker Engine** | 24+ | установим ниже |
| **Docker Compose** | v2 (плагин) | установим ниже |
| **Zabbix Server** | 7.0+ | уже развёрнутый и работающий |
| **Zabbix Agent** | 6.0+ | уже установленный на целевых хостах |
| **Свободное место** | ~2 GB | образы + данные Grafana |

> Windows-сервер как хост для Grafana тоже возможен, но инструкция ориентирована на Linux. Для Windows используйте WSL2 + Docker Desktop, это выходит за рамки README.

### Шаг 0. Подготовка Linux-сервера

Зайдите на сервер по SSH (или откройте терминал) и обновите систему:

```bash
sudo apt update
sudo apt upgrade -y
```

Установите базовые утилиты:

```bash
sudo apt install -y curl git ca-certificates gnupg lsb-release
```

Проверьте интернет:

```bash
curl -I https://github.com
```

Ожидаемо: `HTTP/2 200`.

### Шаг 1. Установка Docker

#### 1.1. Добавить официальный репозиторий Docker

```bash
sudo install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg \
  | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
sudo chmod a+r /etc/apt/keyrings/docker.gpg

echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
  https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" \
  | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
```

> На Debian замените `ubuntu` на `debian` в URL выше.

#### 1.2. Установить Docker + Compose plugin

```bash
sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
```

#### 1.3. Проверить

```bash
sudo docker --version
sudo docker compose version
```

Ожидаемо: `Docker version 24.x` и `Docker Compose version v2.x`.

#### 1.4. (Опционально) Работать без `sudo`

```bash
sudo usermod -aG docker $USER
newgrp docker
docker ps
```

Если `docker ps` не выдаёт ошибку прав — всё хорошо.

### Шаг 2. Скачивание проекта

```bash
cd ~
git clone https://github.com/gdepogulyat/nocboard.git
cd nocboard
```

Проверьте содержимое:

```bash
ls -la
```

Должны увидеть `docker-compose.yml`, `README.md`, `.env.example`, папки `grafana/`, `scripts/`, `zabbix/`.

### Шаг 3. Настройка `.env`

```bash
cp .env.example .env
nano .env
```

Заполните:

```env
GRAFANA_PORT=3000
GRAFANA_USER=admin
GRAFANA_PASSWORD=ВАШ_СИЛЬНЫЙ_ПАРОЛЬ

# URL вашего Zabbix API. ВАЖНО: путь заканчивается на /api_jsonrpc.php
ZABBIX_URL=http://192.168.1.10/api_jsonrpc.php

ZABBIX_USER=Admin
ZABBIX_PASSWORD=ваш_пароль_zabbix
```

> **Совет по безопасности:** заведите в Zabbix отдельного пользователя только для чтения (роль **Zabbix User**) и используйте его вместо `Admin`.

Сохраните: `Ctrl+O` → Enter → `Ctrl+X`.

### Шаг 4. Запуск Grafana

```bash
docker compose up -d
```

Первый запуск займёт 1–3 минуты: скачиваются образы и ставятся плагины **Zabbix** и **Dynamic Text**.

Проверьте статус:

```bash
docker compose ps
docker compose logs -f grafana
```

В логах должно быть:

```
logger=plugins.registration ... plugin registered
HTTP Server Listen ... address=0.0.0.0:3000
```

Выйти из логов: `Ctrl+C`.

Проверить локально:

```bash
curl -I http://localhost:3000
```

Ожидаемо: `HTTP/1.1 302 Found`.

### Шаг 5. Импорт шаблона в Zabbix

1. Откройте веб-интерфейс Zabbix (например, `http://192.168.1.10`).
2. **Data collection → Templates → Import**.
3. Загрузите файл `zabbix/zabbix_hw_template.yaml` из папки проекта.
4. Нажмите **Import**.
5. В списке появится шаблон **`Custom Hardware and Tile Status`**.
6. Привяжите его к вашим шаблонам:
   - **Data collection → Templates → `Windows by Zabbix agent` → Linked templates → Link** → выберите `Custom Hardware and Tile Status`.
   - То же самое для `Linux by Zabbix agent`.
7. Увеличьте таймаут агента: **Administration → General → Timeouts → Zabbix agent** → `20s` → **Update**.

> Без увеличения таймаута `UserParameter` со сложными скриптами будет иногда обрываться, и вместо реальных значений вы получите `-1`.

### Шаг 6. Установка сенсоров на Windows-хосты

На каждом Windows-хосте, за которым нужно наблюдать:

1. Убедитесь, что установлен **Zabbix Agent** (`C:\Program Files\Zabbix Agent\` или `Zabbix Agent 2\`).
2. Скачайте `scripts/windows/setup_lhm.ps1` и положите на **Рабочий стол**.
3. Откройте **cmd от имени Администратора** (Пуск → `cmd` → ПКМ → *Запуск от имени администратора*).
4. Выполните:

   ```bat
   powershell.exe -NoExit -NoProfile -ExecutionPolicy Bypass -File "%USERPROFILE%\Desktop\setup_lhm.ps1"
   ```

5. Скрипт:
   - скачает `LibreHardwareMonitorLib` в папку агента (не устанавливая в систему);
   - создаст `get_hw.ps1`;
   - допишет в `zabbix_agentd.conf` два `UserParameter` и `Timeout=20`;
   - откроет порт `10050`;
   - перезапустит службу агента;
   - выведет тестовые значения температуры и здоровья диска.
6. Файл `setup_lhm.ps1` с Рабочего стола можно удалить.

В Zabbix через 1–5 минут появятся два новых элемента на хосте:

- `custom.cpu.temp`
- `custom.disk.health`

### Шаг 7. Установка сенсоров на Linux-хосты

На каждом Linux-хосте (Ubuntu / Debian):

1. Скопируйте скрипт:

   ```bash
   scp scripts/linux/setup_linux_hw.sh user@host:~/setup_linux_hw.sh
   ```

2. Зайдите по SSH и запустите:

   ```bash
   sudo bash ~/setup_linux_hw.sh
   ```

3. Скрипт:
   - поставит `lm-sensors`, `smartmontools`, `jq`;
   - создаст `/usr/local/bin/get_hw.sh`;
   - добавит `UserParameter` в конфиг агента (`zabbix_agent2.conf` или `zabbix_agentd.conf`);
   - выдаст `zabbix` право на `smartctl` через sudoers;
   - перезапустит службу и напечатает тестовые значения.

### Шаг 8. Добавление хостов в Zabbix (локальных и по внешнему IP)

Панель работает по пассивной схеме: сервер Zabbix опрашивает агент по порту `10050`. Создайте узел сети в разделе **Data collection → Hosts → Create host**.

#### Основные параметры
* **Host name:** должен строго (с учётом регистра) совпадать с `Hostname=` в конфиге агента на целевой машине.
* **Templates:** выберите **`Windows by Zabbix agent`** для Windows или **`Linux by Zabbix agent`** для Linux (шаблон `Custom Hardware and Tile Status` подключится автоматически, если вы привязали его на Шаге 5).
* **Host groups:** укажите нужную группу (`Windows servers` или `Linux servers`).

#### Вариант А: Хост в локальной сети
* В блоке **Interfaces** выберите **Add → Agent**, впишите локальный IP машины и порт **`10050`**.
* В файле `zabbix_agentd.conf` на хосте укажите локальный IP Zabbix-сервера в параметре `Server=`.

#### Вариант Б: Удалённый хост за роутером (MikroTik)
1. **В Zabbix (Interfaces → Agent):** укажите белый IP объекта и порт **`10050`**.
2. **На клиенте (`zabbix_agentd.conf`):** пропишите белый IP Zabbix-сервера в строке `Server=` и перезапустите службу агента.
3. **На MikroTik (New Terminal):** пробросьте порт `10050` (TCP) на локальный IP компьютера, разрешив доступ только с IP вашего Zabbix-сервера:

```routeros
/ip firewall nat add chain=dstnat protocol=tcp dst-address=ВНЕШНИЙ_IP_РОУТЕРА dst-port=10050 src-address=IP_ZABBIX_СЕРВЕРА action=dst-nat to-addresses=ЛОКАЛЬНЫЙ_IP_ПК to-ports=10050 comment="zabbix"
/ip firewall filter add chain=forward protocol=tcp dst-address=ЛОКАЛЬНЫЙ_IP_ПК dst-port=10050 src-address=IP_ZABBIX_СЕРВЕРА connection-nat-state=dstnat action=accept place-before=0 comment="zabbix"
```

*(Рекомендуется закрепить локальный адрес ПК в **IP → DHCP Server → Leases → Make Static**).*

### Шаг 9. Открытие дашборда

Откройте в браузере:

```
http://IP_ВАШЕГО_СЕРВЕРА:3000
```

- Логин: `admin`
- Пароль: тот, что в `.env` (`GRAFANA_PASSWORD`)

Дашборд **NocBoard** уже должен быть в списке (Provisioned → Dashboards). Прямая ссылка в kiosk-режиме:

```
http://IP_ВАШЕГО_СЕРВЕРА:3000/d/nocboard?refresh=10s&kiosk
```

> UID дашборда — `nocboard`, поэтому путь `/d/nocboard`.

Для ТВ/киоска отлично работает Chromium в `--kiosk`.

### 🔧 Как поменять пороги

Пороги живут в **JavaScript-коде панели**, а не в threshold'ах Grafana. Меняются прямо в UI:

1. Открыть дашборд → **Edit** панели → вкладка **Options** → поле **Helpers / JS**.
2. Найти строки:

   ```js
   const isOverheat    = h.temp !== null && h.temp > 85;
   const isWearWarn    = h.disk !== null && h.disk >= 0 && h.disk <= 5;
   const isHighCpu     = h.cpu  !== null && h.cpu  > 90;
   const isHighRam     = h.ram  !== null && h.ram  > 90;
   // и в цикле:
   if (free <= 5 && (fs === '/' || fs === 'C:')) { alerts.push('LOW SPACE (' + fs + '): ' + free + '%'); ... }
   ```

3. Поменять числа на свои.
4. **Save dashboard**.

> ⚠️ Правки через UI сохраняются в БД Grafana. Чтобы они пережили пересоздание контейнера (`docker compose down -v`), экспортируйте дашборд (Share → Export → Save to file) и обновите `grafana/provisioning/dashboards/nocboard.json`.

### 📂 Структура проекта

```
nocboard/
├── .env.example
├── .gitignore
├── docker-compose.yml
├── README.md
├── grafana/
│   └── provisioning/
│       ├── datasources/zabbix.yaml
│       └── dashboards/
│           ├── provider.yaml
│           └── nocboard.json
├── scripts/
│   ├── windows/setup_lhm.ps1
│   └── linux/setup_linux_hw.sh
└── zabbix/
    └── zabbix_hw_template.yaml
```

### 🩺 Устранение неполадок

**Дашборд не появился в списке.**

```bash
docker compose logs grafana | grep -i provision
```

Проверьте, что пути в `provider.yaml` (`/etc/grafana/provisioning/dashboards`) реально смонтированы.

**Все хосты «OFFLINE» или дашборд пустой.**
Grafana → **Connections → Data sources → Zabbix → Save & test**. Убедитесь, что `ZABBIX_URL` заканчивается на `/api_jsonrpc.php` и Zabbix API доступен с сервера Grafana:

```bash
curl -I $ZABBIX_URL
```

**Температура/диск показывают `-1`.**

- Windows: проверьте, что DLL лежит в `C:\Program Files\Zabbix Agent\scripts\LHM\`; запустите `get_hw.ps1 temp` вручную.
- Linux: `sudo /usr/local/bin/get_hw.sh temp` и `sudo /usr/local/bin/get_hw.sh disk`.
- Убедитесь, что в Zabbix `Timeout` для агента = `20s`.

**`docker compose up -d` ругается «port is already allocated».**
Порт `3000` занят. Смените `GRAFANA_PORT` в `.env`, например на `3001`, и перезапустите.

**Плагин Dynamic Text или Zabbix не ставится.**

```bash
docker compose down
docker compose up -d
docker compose logs -f grafana | grep -i plugin
```

Иногда помогает `docker volume rm nocboard_grafana_data` (потеряете настройки БД Grafana).

---

## 💖 Поддержать проект

**NocBoard — бесплатный open-source-проект.** Если он помогает вам в работе и вы хотите отблагодарить автора — сделайте добровольный донат. Это лучший способ сказать «спасибо» и мотивировать на дальнейшие улучшения.

Все донаты — **безвозмездные подарки**. Они не дают доступа к какому-либо закрытому контенту, привилегиям или приоритетной поддержке.

### ☕ Оставить чаевые через CloudTips (Т-Банк)

👉 **[pay.cloudtips.ru/p/97b45255](https://pay.cloudtips.ru/p/97b45255)**

CloudTips — сервис от Т-Банка для приёма чаевых. Работает с любой российской картой и через СБП, **без комиссии для отправителя**.

**Как оставить чаевые (3 шага):**

1. Откройте ссылку [pay.cloudtips.ru/p/97b45255](https://pay.cloudtips.ru/p/97b45255).
2. Введите сумму (можно выбрать готовую или указать свою) и нажмите **«Поддержать»**.
3. Оплатите картой любого банка РФ или через **СБП** (сканирование QR из приложения банка). Готово — деньги уходят автору мгновенно.

> Если ссылка не открывается в браузере — попробуйте открыть её из мобильного приложения банка через «Оплата по ссылке / QR».

Спасибо за поддержку! ❤️

---

## 🇬🇧 English

**Real-time monitoring wallboard for Zabbix + Grafana.**
One card per host. Color is status. Everything else is detail.

### 📑 Table of Contents

- [What it is and why](#-what-it-is-and-why)
- [Features](#-features)
- [Requirements](#-requirements)
- [Step 0. Preparing the Linux server](#step-0-preparing-the-linux-server)
- [Step 1. Installing Docker](#step-1-installing-docker)
- [Step 2. Cloning the project](#step-2-cloning-the-project)
- [Step 3. Configuring `.env`](#step-3-configuring-env)
- [Step 4. Starting Grafana](#step-4-starting-grafana)
- [Step 5. Importing the template into Zabbix](#step-5-importing-the-template-into-zabbix)
- [Step 6. Installing sensors on Windows hosts](#step-6-installing-sensors-on-windows-hosts)
- [Step 7. Installing sensors on Linux hosts](#step-7-installing-sensors-on-linux-hosts)
- [Step 8. Adding hosts to Zabbix (LAN & Public IP / MikroTik)](#step-8-adding-hosts-to-zabbix-lan--public-ip--mikrotik)
- [Step 9. Opening the dashboard](#step-9-opening-the-dashboard)
- [How color coding works](#-how-color-coding-works)
- [How to change thresholds](#-how-to-change-thresholds)
- [Project structure](#-project-structure)
- [Troubleshooting](#-troubleshooting)
- [💖 Support the project](#-support-the-project)
- [License](#-license)

### 🎯 What it is and why

**NocBoard** is a ready-to-use Grafana dashboard that plugs into your Zabbix 7.0+ and turns your host list into an **adaptive status-tile grid**. A duty engineer looks at the screen and immediately sees where the problem is.

One card = one host.

Perfect for:

- NOC / duty rooms;
- an office TV ("Is everything online?");
- a home lab with 5–20 servers;
- training stands.

No custom scripts, no heavy agents, no Kubernetes. `docker compose up -d` — and it works.

### ✨ Features

- 🧩 **Adaptive grid.** Card and font sizes auto-adjust to host count and screen resolution (FullHD / 4K / TV).
- 🎨 **Color-coded status:**
  - 🟢 **Green** — host online, everything healthy.
  - 🟠 **Orange** — high load (`CPU > 90%`, `RAM > 90%`) or low free space on the OS partition (`C:` / `/` < 10%).
  - 🔴 **Red** — hardware threat: overheating (`CPU Temp > 85°C`), `SMART FAIL`, or SSD wear (`Life < 10%`).
  - ⚫ **Grey** — host `OFFLINE`.
- 📊 **Always-on telemetry per card:**
  - `CPU` and `RAM` utilization;
  - free space across all volumes (`Free space: C: 49% | D: 71%`);
  - `CPU Temp`;
  - OS drive health (`SMART (C:): OK, Life: 98%`).
- 🔒 **Read-only sensors:**
  - **Windows** — `LibreHardwareMonitorLib` placed inside the Zabbix Agent folder, no system-wide driver install, no registry changes. Fallback — `Get-Disk` (Windows Storage API).
  - **Linux** — standard `lm-sensors` and `smartmontools`. Auto-detects the physical block device behind the root filesystem `/`.
- 🐳 **Docker-only.** One `docker compose up -d` and you're done.

### 🧾 Requirements

| Component | Version | Where to get it |
|---|---|---|
| **Linux server** | Ubuntu 22.04 LTS / Debian 12+ | any VPS / Proxmox / bare-metal |
| **Docker Engine** | 24+ | installed below |
| **Docker Compose** | v2 (plugin) | installed below |
| **Zabbix Server** | 7.0+ | already deployed and running |
| **Zabbix Agent** | 6.0+ | already installed on target hosts |
| **Free disk space** | ~2 GB | images + Grafana data |

> Running the Grafana host on Windows is possible (WSL2 + Docker Desktop), but this README focuses on Linux.

### Step 0. Preparing the Linux server

Connect to the server over SSH (or open a terminal) and update the system:

```bash
sudo apt update
sudo apt upgrade -y
```

Install basic utilities:

```bash
sudo apt install -y curl git ca-certificates gnupg lsb-release
```

Check internet access:

```bash
curl -I https://github.com
```

Expected: `HTTP/2 200`.

### Step 1. Installing Docker

#### 1.1. Add the official Docker repository

```bash
sudo install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg \
  | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
sudo chmod a+r /etc/apt/keyrings/docker.gpg

echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
  https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" \
  | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
```

> On Debian, replace `ubuntu` with `debian` in the URL above.

#### 1.2. Install Docker + Compose plugin

```bash
sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
```

#### 1.3. Verify

```bash
sudo docker --version
sudo docker compose version
```

Expected: `Docker version 24.x` and `Docker Compose version v2.x`.

#### 1.4. (Optional) Run without `sudo`

```bash
sudo usermod -aG docker $USER
newgrp docker
docker ps
```

If `docker ps` runs without a permission error — you're good.

### Step 2. Cloning the project

```bash
cd ~
git clone https://github.com/gdepogulyat/nocboard.git
cd nocboard
```

Check the contents:

```bash
ls -la
```

You should see `docker-compose.yml`, `README.md`, `.env.example`, and the folders `grafana/`, `scripts/`, `zabbix/`.

### Step 3. Configuring `.env`

```bash
cp .env.example .env
nano .env
```

Fill in:

```env
GRAFANA_PORT=3000
GRAFANA_USER=admin
GRAFANA_PASSWORD=YOUR_STRONG_PASSWORD

# Your Zabbix API URL. IMPORTANT: the path must end with /api_jsonrpc.php
ZABBIX_URL=http://192.168.1.10/api_jsonrpc.php

ZABBIX_USER=Admin
ZABBIX_PASSWORD=your_zabbix_password
```

> **Security tip:** create a dedicated read-only Zabbix user (role **Zabbix User**) and use it instead of `Admin`.

Save: `Ctrl+O` → Enter → `Ctrl+X`.

### Step 4. Starting Grafana

```bash
docker compose up -d
```

The first launch takes 1–3 minutes: images are pulled and the **Zabbix** and **Dynamic Text** plugins are installed.

Check status:

```bash
docker compose ps
docker compose logs -f grafana
```

In the logs you should see:

```
logger=plugins.registration ... plugin registered
HTTP Server Listen ... address=0.0.0.0:3000
```

Exit logs: `Ctrl+C`.

Check locally:

```bash
curl -I http://localhost:3000
```

Expected: `HTTP/1.1 302 Found`.

### Step 5. Importing the template into Zabbix

1. Open the Zabbix web UI (e.g. `http://192.168.1.10`).
2. **Data collection → Templates → Import**.
3. Upload `zabbix/zabbix_hw_template.yaml` from the project folder.
4. Click **Import**.
5. The template **`Custom Hardware and Tile Status`** will appear in the list.
6. Link it to your templates:
   - **Data collection → Templates → `Windows by Zabbix agent` → Linked templates → Link** → select `Custom Hardware and Tile Status`.
   - Do the same for `Linux by Zabbix agent`.
7. Increase the agent timeout: **Administration → General → Timeouts → Zabbix agent** → `20s` → **Update**.

> Without the timeout increase, `UserParameter` calls with heavy scripts will occasionally be cut off and you'll get `-1` instead of real values.

### Step 6. Installing sensors on Windows hosts

On each Windows host to monitor:

1. Make sure **Zabbix Agent** is installed (`C:\Program Files\Zabbix Agent\` or `Zabbix Agent 2\`).
2. Download `scripts/windows/setup_lhm.ps1` and place it on the **Desktop**.
3. Open **cmd as Administrator** (Start → `cmd` → right-click → *Run as administrator*).
4. Run:

   ```bat
   powershell.exe -NoExit -NoProfile -ExecutionPolicy Bypass -File "%USERPROFILE%\Desktop\setup_lhm.ps1"
   ```

5. The script will:
   - download `LibreHardwareMonitorLib` into the agent folder (without installing it system-wide);
   - create `get_hw.ps1`;
   - append two `UserParameter` entries and `Timeout=20` to `zabbix_agentd.conf`;
   - open port `10050`;
   - restart the agent service;
   - print test readings for temperature and disk health.
6. You can delete `setup_lhm.ps1` from the Desktop afterwards.

In 1–5 minutes, two new items will appear in Zabbix for the host:

- `custom.cpu.temp`
- `custom.disk.health`

### Step 7. Installing sensors on Linux hosts

On each Linux host (Ubuntu / Debian):

1. Copy the script:

   ```bash
   scp scripts/linux/setup_linux_hw.sh user@host:~/setup_linux_hw.sh
   ```

2. Connect over SSH and run:

   ```bash
   sudo bash ~/setup_linux_hw.sh
   ```

3. The script will:
   - install `lm-sensors`, `smartmontools`, `jq`;
   - create `/usr/local/bin/get_hw.sh`;
   - add `UserParameter` entries to the agent config (`zabbix_agent2.conf` or `zabbix_agentd.conf`);
   - grant the `zabbix` user permission to run `smartctl` via sudoers;
   - restart the service and print test values.

### Step 8. Adding hosts to Zabbix (LAN & Public IP / MikroTik)

NocBoard uses **passive agent checks**: the Zabbix server connects directly to the agent on port `10050`. Register the host in Zabbix: **Data collection → Hosts → Create host**.

#### Basic host settings
* **Host name:** must match the `Hostname=` parameter in the target machine's agent config (`zabbix_agentd.conf` or `zabbix_agent2.conf`) **character-for-character (case-sensitive)**.
* **Templates:** select **`Windows by Zabbix agent`** for Windows or **`Linux by Zabbix agent`** for Linux (`Custom Hardware and Tile Status` will be linked automatically if configured in Step 5).
* **Host groups:** select an appropriate group (e.g. `Windows servers` or `Linux servers`).

#### Option A: Host in the same LAN as the Zabbix server
* Under **Interfaces**, click **Add → Agent**, enter the host's local IP address and port **`10050`**.
* Make sure `Server=` in the agent config points to the Zabbix server's local IP.

#### Option B: Remote host via Public IP (behind a router / MikroTik)
1. **In Zabbix (Interfaces → Agent):** enter the site's **public IP address** and port **`10050`**.
2. **On the target host (`zabbix_agentd.conf`):** set `Server=` to your **Zabbix server's public IP**, then restart the agent service.
3. **On the remote router (MikroTik example):** forward TCP port `10050` to the local machine and restrict access to your Zabbix server's IP (run in **New Terminal**):

```routeros
/ip firewall nat add chain=dstnat protocol=tcp dst-address=ROUTER_PUBLIC_IP dst-port=10050 src-address=ZABBIX_SERVER_IP action=dst-nat to-addresses=HOST_LOCAL_IP to-ports=10050 comment="zabbix"
/ip firewall filter add chain=forward protocol=tcp dst-address=HOST_LOCAL_IP dst-port=10050 src-address=ZABBIX_SERVER_IP connection-nat-state=dstnat action=accept place-before=0 comment="zabbix"
```

*(Tip: Make the host's DHCP lease static in **IP → DHCP Server → Leases → Make Static** so its local IP doesn't change on reboot).*

### Step 9. Opening the dashboard

Open in your browser:

```
http://YOUR_SERVER_IP:3000
```

- Login: `admin`
- Password: from `.env` (`GRAFANA_PASSWORD`)

The **NocBoard** dashboard should already be in the list (Provisioned → Dashboards). Direct kiosk-mode link:

```
http://YOUR_SERVER_IP:3000/d/nocboard?refresh=10s&kiosk
```

> The dashboard UID is `nocboard`, hence `/d/nocboard`.

For TV/kiosk use, Chromium in `--kiosk` mode works great.

### 🔧 How to change thresholds

Thresholds live in the panel's **JavaScript code**, not in Grafana thresholds. Edit them in the UI:

1. Open the dashboard → **Edit** the panel → **Options** tab → **Helpers / JS** field.
2. Find these lines:

   ```js
   const isOverheat    = h.temp !== null && h.temp > 85;
   const isWearWarn    = h.disk !== null && h.disk >= 0 && h.disk <= 5;
   const isHighCpu     = h.cpu  !== null && h.cpu  > 90;
   const isHighRam     = h.ram  !== null && h.ram  > 90;
   // and inside the loop:
    if (free <= 5 && (fs === '/' || fs === 'C:')) { alerts.push('LOW SPACE (' + fs + '): ' + free + '%'); ... }
   ```

3. Replace the numbers with your own.
4. **Save dashboard**.

> ⚠️ Edits via the UI are stored in the Grafana DB. To survive `docker compose down -v`, export the dashboard (Share → Export → Save to file) and update `grafana/provisioning/dashboards/nocboard.json`.

### 📂 Project structure

```
nocboard/
├── .env.example
├── .gitignore
├── docker-compose.yml
├── README.md
├── grafana/
│   └── provisioning/
│       ├── datasources/zabbix.yaml
│       └── dashboards/
│           ├── provider.yaml
│           └── nocboard.json
├── scripts/
│   ├── windows/setup_lhm.ps1
│   └── linux/setup_linux_hw.sh
└── zabbix/
    └── zabbix_hw_template.yaml
```

### 🩺 Troubleshooting

**Dashboard does not appear in the list.**

```bash
docker compose logs grafana | grep -i provision
```

Check that the paths in `provider.yaml` (`/etc/grafana/provisioning/dashboards`) are actually mounted.

**All hosts show "OFFLINE" or the dashboard is empty.**
Grafana → **Connections → Data sources → Zabbix → Save & test**. Make sure `ZABBIX_URL` ends with `/api_jsonrpc.php` and the Zabbix API is reachable from the Grafana server:

```bash
curl -I $ZABBIX_URL
```

**Temperature/disk show `-1`.**

- Windows: check that the DLL is in `C:\Program Files\Zabbix Agent\scripts\LHM\`; run `get_hw.ps1 temp` manually.
- Linux: `sudo /usr/local/bin/get_hw.sh temp` and `sudo /usr/local/bin/get_hw.sh disk`.
- Make sure Zabbix agent `Timeout` is `20s`.

**`docker compose up -d` complains "port is already allocated".**
Port `3000` is busy. Change `GRAFANA_PORT` in `.env`, e.g. to `3001`, and restart.

**The Dynamic Text or Zabbix plugin fails to install.**

```bash
docker compose down
docker compose up -d
docker compose logs -f grafana | grep -i plugin
```

Sometimes `docker volume rm nocboard_grafana_data` helps (you'll lose Grafana DB settings).

---

## 💖 Support the project

**NocBoard is a free open-source project.** If it helps you at work and you'd like to thank the author, you can send a voluntary donation. It's the best way to say "thank you" and to motivate further development.

All donations are **gratuitous gifts**. They do not grant access to any closed content, privileges, or priority support.

### ☕ Leave a tip via CloudTips (T-Bank)

👉 **[pay.cloudtips.ru/p/97b45255](https://pay.cloudtips.ru/p/97b45255)**

CloudTips is a tipping service by T-Bank. It accepts any Russian bank card and SBP (Fast Payment System) — **no fee for the sender**.

**How to leave a tip (3 steps):**

1. Open [pay.cloudtips.ru/p/97b45255](https://pay.cloudtips.ru/p/97b45255).
2. Enter an amount (pick a preset or enter your own) and click **"Поддержать"** (Support).
3. Pay with any Russian bank card or via **SBP** (scan the QR in your banking app). Done — the money reaches the author instantly.

> If the link doesn't open in a browser, try opening it from your bank's mobile app via "Pay by link / QR".

Thank you for your support! ❤️

---

## 🤝 License / Лицензия

MIT

## В проекте использованы / Built with

- [Grafana Labs](https://grafana.com) — Grafana
- [Alexander Zobnin](https://github.com/alexanderzobnin) — Zabbix datasource
- [Marcus Olsson](https://github.com/marcusolsson) — Dynamic Text panel
- [LibreHardwareMonitor](https://github.com/LibreHardwareMonitor/LibreHardwareMonitor) — Windows sensors / сенсоры Windows
