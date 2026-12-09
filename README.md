# 🖥️ NocBoard

**Оперативная стена мониторинга для Zabbix + Grafana.**
Одна карточка — один хост. Цвет — статус. Всё остальное — детали.

<p align="center">
  <img src="docs/screenshot.png" alt="NocBoard" width="100%">
</p>

---

## 📑 Содержание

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
- [Шаг 8. Открытие дашборда](#шаг-8-открытие-дашборда)
- [Как работает цветовая индикация](#-как-работает-цветовая-индикация)
- [Как поменять пороги](#-как-поменять-пороги)
- [Структура проекта](#-структура-проекта)
- [Устранение неполадок](#-устранение-неполадок)
- [Лицензия](#-лицензия)

---

## 🎯 Что это и зачем

**NocBoard** — готовый дашборд Grafana, который подключается к вашему Zabbix 7.0+ и превращает список хостов в **адаптивную сетку статусных плиток**. Дежурный смотрит на экран — и сразу видит, где проблема.

Одна карточка = один хост.

Идеально для:

- дежурной комнаты и NOC;
- офисного ТВ «всё ли онлайн?»;
- домашней лаборатории на 5–20 серверов;
- учебного стенда.

Не нужно писать скрипты, ставить тяжёлые агенты и разворачивать Kubernetes. `docker compose up -d` — и работает.

---

## ✨ Возможности

- 🧩 **Адаптивная сетка.** Размер карточек и шрифтов автоматически подстраивается под количество хостов и разрешение (FullHD / 4K / TV).
- 🎨 **Цветовая индикация:**
  - 🟢 **Зелёный** — хост онлайн, все показатели в норме.
  - 🟠 **Оранжевый** — высокая нагрузка (`CPU > 90%`, `RAM > 90%`) или мало места на системном разделе (`C:` / `/` < 10%).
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

---

## 🧾 Требования

| Компонент | Версия | Где взять |
|---|---|---|
| **Linux-сервер** | Ubuntu 22.04 LTS / Debian 12+ | любой VPS / Proxmox / bare-metal |
| **Docker Engine** | 24+ | установим ниже |
| **Docker Compose** | v2 (плагин) | установим ниже |
| **Zabbix Server** | 7.0+ | уже развёрнутый и работающий |
| **Zabbix Agent** | 6.0+ | уже установленный на целевых хостах |
| **Свободное место** | ~2 GB | образы + данные Grafana |

> Windows-сервер как хост для Grafana тоже возможен, но инструкция ориентирована на Linux. Для Windows используйте WSL2 + Docker Desktop, это выходит за рамки README.

---

## Шаг 0. Подготовка Linux-сервера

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

---

## Шаг 1. Установка Docker

### 1.1. Добавить официальный репозиторий Docker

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

### 1.2. Установить Docker + Compose plugin

```bash
sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
```

### 1.3. Проверить

```bash
sudo docker --version
sudo docker compose version
```

Ожидаемо: `Docker version 24.x` и `Docker Compose version v2.x`.

### 1.4. (Опционально) Работать без `sudo`

```bash
sudo usermod -aG docker $USER
newgrp docker
docker ps
```

Если `docker ps` не выдаёт ошибку прав — всё хорошо.

---

## Шаг 2. Скачивание проекта

```bash
cd ~
git clone https://github.com/YOUR_GITHUB_USERNAME/nocboard.git
cd nocboard
```

Проверьте содержимое:

```bash
ls -la
```

Должны увидеть `docker-compose.yml`, `README.md`, `.env.example`, папки `grafana/`, `scripts/`, `zabbix/`.

---

## Шаг 3. Настройка `.env`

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

---

## Шаг 4. Запуск Grafana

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

---

## Шаг 5. Импорт шаблона в Zabbix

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

---

## Шаг 6. Установка сенсоров на Windows-хосты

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

---

## Шаг 7. Установка сенсоров на Linux-хосты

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

---

## Шаг 8. Открытие дашборда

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

---

## 🎨 Как работает цветовая индикация

| Цвет | Условие |
|---|---|
| 🟢 Зелёный | `Zabbix agent availability == 1` и все пороги в норме |
| 🟠 Оранжевый | `CPU > 90%` **или** `RAM > 90%` **или** свободно на `C:` / `/` меньше `10%` |
| 🔴 Красный | `CPU Temp > 85°C` **или** `SMART = FAIL (102)` **или** `Life < 10%` |
| ⚫ Серый | `Zabbix agent availability != 1` |

Приоритет: **Офлайн → Красный → Оранжевый → Зелёный**.

---

## 🔧 Как поменять пороги

Пороги живут в **JavaScript-коде панели**, а не в threshold'ах Grafana. Меняются прямо в UI:

1. Открыть дашборд → **Edit** панели → вкладка **Options** → поле **Helpers / JS**.
2. Найти строки:

   ```js
   const isOverheat    = h.temp !== null && h.temp > 85;
   const isWearWarn    = h.disk !== null && h.disk >= 0 && h.disk < 10;
   const isHighCpu     = h.cpu  !== null && h.cpu  > 90;
   const isHighRam     = h.ram  !== null && h.ram  > 90;
   // и в цикле:
   if (free < 10) { alerts.push('LOW SPACE (' + fs + '): ' + free + '%'); ... }
   ```

3. Поменять числа на свои.
4. **Save dashboard**.

> ⚠️ Правки через UI сохраняются в БД Grafana. Чтобы они пережили пересоздание контейнера (`docker compose down -v`), экспортируйте дашборд (Share → Export → Save to file) и обновите `grafana/provisioning/dashboards/nocboard.json`.

---

## 📂 Структура проекта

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

---

## 🩺 Устранение неполадок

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

## 🤝 Лицензия

MIT — используйте, форкайте, пиарте.

## 🙏 Благодарности

- [Grafana Labs](https://grafana.com) — Grafana
- [Alexander Zobnin](https://github.com/alexanderzobnin) — Zabbix datasource
- [Marcus Olsson](https://github.com/marcusolsson) — Dynamic Text panel
- [LibreHardwareMonitor](https://github.com/LibreHardwareMonitor/LibreHardwareMonitor) — сенсоры Windows