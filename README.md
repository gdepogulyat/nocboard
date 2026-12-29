# 🖥️ NocBoard

<p align="center">
  <img src="docs/screenshot.png" alt="NocBoard" width="100%">
</p>

Оперативная панель мониторинга для Zabbix + Grafana.  
Одна карточка — один хост. Цвет — статус. Всё остальное — детали.

### 📑 Содержание

- [Что это и зачем](#-что-это-и-зачем)
- [Возможности](#-возможности)
- [Требования](#-требования)
- [Шаг 0. Подготовка Linux-сервера](#шаг-0-подготовка-linux-сервера)
- [Шаг 1. Установка Docker и Zabbix](#шаг-1-установка-docker-и-zabbix)
- [Шаг 2. Скачивание проекта и настройка `.env`](#шаг-2-скачивание-проекта-и-настройка-env)
- [Шаг 3. Запуск Grafana](#шаг-3-запуск-grafana)
- [Шаг 4. Импорт шаблона в Zabbix и линковка](#шаг-4-импорт-шаблона-в-zabbix-и-линковка)
- [Шаг 5. Установка сенсоров на Windows-хосты](#шаг-5-установка-сенсоров-на-windows-хосты)
- [Шаг 6. Установка сенсоров на Linux-хосты](#шаг-6-установка-сенсоров-на-linux-хосты)
- [Шаг 7. Добавление хостов в Zabbix](#шаг-7-добавление-хостов-в-zabbix)
- [Шаг 8. Открытие дашборда](#шаг-8-открытие-дашборда)
- [Как работает цветовая индикация](#-как-работает-цветовая-индикация)
- [Коды состояний дисков](#-коды-состояний-дисков)
- [Как поменять пороги](#-как-поменять-пороги)
- [Структура проекта](#-структура-проекта)
- [Устранение неполадок](#-устранение-неполадок)
- [💖 Поддержать проект](#-поддержать-проект)
- [Лицензия](#-лицензия)

---

## 🎯 Что это и зачем

NocBoard — готовый дашборд Grafana, который подключается к вашему Zabbix 7.0+ и превращает список хостов в адаптивную сетку статусных плиток. Дежурный смотрит на экран — и сразу видит, где проблема.

**Одна карточка = один хост.**

Идеально для:
- дежурной комнаты и NOC;
- офисного ТВ «Всё ли онлайн?»;
- домашней лаборатории на 5–20 серверов;
- учебного стенда.

Не нужно писать скрипты, ставить тяжёлые агенты и разворачивать Kubernetes. `docker compose up -d` — и работает.

---

## ✨ Возможности

🧩 **Адаптивная сетка.** Размер карточек и шрифтов автоматически подстраивается под количество хостов и разрешение (FullHD / 4K / TV).

🎨 **Цветовая индикация:**
- 🟢 **Зелёный** — хост онлайн, все показатели в норме.
- 🟠 **Оранжевый** — высокая нагрузка (`CPU > 90%`, `RAM > 90%`) или мало места на системном разделе (`C:` / `/` ≤ 5%).
- 🔴 **Красный** — угроза оборудованию: перегрев (`CPU Temp > 85°C`), `SMART FAIL` или износ **системного** SSD (`Life < 10%`).
- ⚫ **Серый** — хост `OFFLINE`.

📊 **Телеметрия на каждой карточке:**
- загрузка CPU и RAM;
- свободное место по всем разделам (`Free space: C: 49% | D: 71%`);
- температура CPU;
- здоровье дисков с именами (`System SSD: Good, Life: 100% | HDD 1: Good | SSD: Bad, Life: 9%`).

🔒 **Read-only сенсоры:**
- **Windows** — `LibreHardwareMonitorLib` + драйвер `PawnIO` внутри папки Zabbix Agent, без установки в систему. Fallback — стандартный Windows-шаблон `Disk Health`.
- **Linux** — штатные `lm-sensors` и `smartmontools`. Автоопределение физического диска корневого раздела `/` (включая LVM/RAID).

🐳 **Только Docker.** Один `docker compose up -d` — и всё развёрнуто.

---

## 🧾 Требования

| Компонент | Версия | Где взять |
|-----------|--------|-----------|
| Linux-сервер | Ubuntu 22.04 LTS / Debian 12+ | любой VPS / Proxmox / bare-metal |
| Docker Engine | 24+ | установим ниже |
| Docker Compose | v2 (плагин) | установим ниже |
| Zabbix Server | 7.0+ | установим в Шаге 1.5 (если ещё нет) |
| Zabbix Agent | 6.0+ | уже установленный на целевых хостах |
| Свободное место | ~2 GB | образы + данные Grafana |

Windows-сервер как хост для Grafana тоже возможен, но инструкция ориентирована на Linux. Для Windows используйте WSL2 + Docker Desktop, это выходит за рамки README.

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
---

## Шаг 1. Установка Docker и Zabbix

### 1.1. Добавить официальный репозиторий Docker

Вводите команды по очереди:

```bash
sudo rm -f /etc/apt/keyrings/docker.gpg /etc/apt/keyrings/docker.asc /etc/apt/sources.list.d/docker.list
sudo -v
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
```

Проверьте, что файл репозитория создан:

```bash
cat /etc/apt/sources.list.d/docker.list
```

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

### 1.4. Настроить запуск Docker без sudo (обязательно)

Чтобы команды `docker` и `docker compose` работали без `sudo`, добавьте своего пользователя в группу `docker`.

В примере ниже пользователь — `sysadmin`. Если вы зашли под другим именем, замените `sysadmin` на своё (узнать: `whoami`):

```bash
sudo usermod -aG docker sysadmin
```

Затем **перезайдите по SSH** (или выполните `newgrp docker`) и проверьте:

```bash
docker ps
```

Если ошибки прав нет — всё хорошо.

### 1.5. Установить Zabbix Server (если ещё не установлен)

> Если Zabbix 7.0+ уже развёрнут на другом сервере, пропустите этот пункт и укажите его IP на Шаге 2.

Выполняется в отдельной папке `~/zabbix` (до Шага 2):

```bash
mkdir -p ~/zabbix && cd ~/zabbix && cat > docker-compose.yml <<'EOF'
services:
  postgres:
    image: postgres:15-alpine
    restart: unless-stopped
    environment:
      POSTGRES_USER: zabbix
      POSTGRES_PASSWORD: zabbix
      POSTGRES_DB: zabbix
    volumes:
      - zbx_pg:/var/lib/postgresql/data
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U zabbix -d zabbix"]
      interval: 5s
      timeout: 5s
      retries: 10

  zabbix-server:
    image: zabbix/zabbix-server-pgsql:alpine-7.0-latest
    restart: unless-stopped
    environment:
      DB_SERVER_HOST: postgres
      POSTGRES_USER: zabbix
      POSTGRES_PASSWORD: zabbix
      POSTGRES_DB: zabbix
    depends_on:
      postgres:
        condition: service_healthy

  zabbix-web:
    image: zabbix/zabbix-web-nginx-pgsql:alpine-7.0-latest
    restart: unless-stopped
    ports:
      - "8080:8080"
    environment:
      ZBX_SERVER_HOST: zabbix-server
      DB_SERVER_HOST: postgres
      POSTGRES_USER: zabbix
      POSTGRES_PASSWORD: zabbix
      POSTGRES_DB: zabbix
      PHP_TZ: Europe/Moscow
    depends_on:
      postgres:
        condition: service_healthy
      zabbix-server:
        condition: service_started

volumes:
  zbx_pg:
EOF
docker compose up -d
```

Подождите 30–60 секунд (первый запуск заливает схему БД) и проверьте:

```bash
cd ~/zabbix && docker compose ps
```

Все 3 контейнера (`postgres`, `zabbix-server`, `zabbix-web`) должны быть в статусе `Up`, без `Restarting`.

Проверьте API:

```bash
curl -s -X POST http://localhost:8080/api_jsonrpc.php \
  -H "Content-Type: application/json-rpc" \
  -d '{"jsonrpc":"2.0","method":"apiinfo.version","params":[],"id":1}'
```

Ожидаемо: `{"jsonrpc":"2.0","result":"7.0.x","id":1}`.

Веб-интерфейс Zabbix: `http://<IP-сервера>:8080` (логин `Admin`, пароль `zabbix`).

---

## Шаг 2. Скачивание проекта и настройка `.env`

```bash
cd ~
git clone https://github.com/gdepogulyat/nocboard.git
cd nocboard
cp .env.example .env
nano .env
```

Узнайте IP сервера (если ещё не знаете):

```bash
hostname -I
```

Заполните `.env` (подставьте свой IP и при необходимости свои логин/пароль Zabbix):

```ini
GRAFANA_PORT=3000
GRAFANA_USER=admin
GRAFANA_PASSWORD=ВАШ_СИЛЬНЫЙ_ПАРОЛЬ

# URL вашего Zabbix API. ВАЖНО: путь заканчивается на /api_jsonrpc.php
ZABBIX_URL=http://192.168.3.49:8080/api_jsonrpc.php
ZABBIX_USER=Admin
ZABBIX_PASSWORD=zabbix
```

**Совет по безопасности:** заведите в Zabbix отдельного пользователя только для чтения (роль Zabbix User) и используйте его вместо `Admin`.

Сохраните: `Ctrl+O` → Enter → `Ctrl+X`.

Проверьте:

```bash
cat .env
```

---

## Шаг 3. Запуск Grafana

```bash
cd ~/nocboard
docker compose up -d
```

Первый запуск займёт 1–3 минуты: скачиваются образы и ставятся плагины Zabbix и Dynamic Text.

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

Grafana: `http://<IP-сервера>:3000`, логин `admin`, пароль из `GRAFANA_PASSWORD`.

---

## Шаг 4. Импорт шаблона в Zabbix и линковка

> ⚠️ **КРИТИЧНО:** без линковки шаблона данные с сенсоров не будут собираться. Шаблон `Custom Hardware and Tile Status` не содержит items для CPU utilization, Memory utilization, Space: Used, in % — эти данные приходят из стандартных шаблонов `Windows by Zabbix agent` и `Linux by Zabbix agent`.

### 4.1. Импорт шаблона

1. Откройте веб-интерфейс Zabbix (`http://<IP>:8080`).
2. **Data collection → Templates → Import**.
3. Загрузите файл `zabbix/zabbix_hw_template.yaml` из папки проекта.
4. Поставьте галочки **Update existing** и **Delete missing**.
5. Нажмите **Import**.

В списке появится шаблон `Custom Hardware and Tile Status`.

### 4.2. Линковка со стандартными шаблонами

1. **Data collection → Templates → `Windows by Zabbix agent` → Linked templates → Link → выберите `Custom Hardware and Tile Status` → Update**.
2. То же самое для **`Linux by Zabbix agent`**.

### 4.3. Увеличить таймаут агента

**Administration → General → Other → Timeouts → Zabbix agent** → установить **30s** → Update.

### 4.4. Увеличить таймаут сервера (если Zabbix в Docker)

Имя контейнера в нашем стеке — `zabbix-zabbix-server-1` (узнать точное: `docker ps | grep zabbix`):

```bash
sudo docker exec zabbix-zabbix-server-1 sed -i 's/^# Timeout=.*/Timeout=30/' /etc/zabbix/zabbix_server.conf
sudo docker restart zabbix-zabbix-server-1
```

Проверьте:

```bash
sudo docker exec zabbix-zabbix-server-1 grep -E "^Timeout=" /etc/zabbix/zabbix_server.conf
```

Должно вывести `Timeout=30`.

---

## Шаг 5. Установка сенсоров на Windows-хосты

На каждом Windows-хосте, за которым нужно наблюдать:

1. Убедитесь, что установлен Zabbix Agent (`C:\Program Files\Zabbix Agent\` или `Zabbix Agent 2\`).
2. Скачайте `scripts/windows/setup_lhm.ps1` и положите на Рабочий стол.
3. Откройте **PowerShell от имени Администратора**.
4. Выполните:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\Desktop\setup_lhm.ps1"
```

### Что делает скрипт

- Скачивает `LibreHardwareMonitorLib` и драйвер `PawnIO` с GitHub в папку агента.
- Создаёт `C:\Program Files\Zabbix Agent\scripts\get_hw.ps1`.
- Дописывает в `zabbix_agentd.conf` три `UserParameter` и `Timeout=30`:
  - `custom.cpu.temp`
  - `custom.disk.discovery`
  - `custom.disk.health[*]`
- Открывает порт `10050` в Windows Firewall.
- Перезапускает службу агента.

### Коды состояний дисков

| Код | Значение | Когда |
|-----|----------|-------|
| `0–100` | Процент здоровья SSD | LHM видит сенсор `Life` / `Available Spare` / `Percentage Used` |
| `101` | **Good** | HDD без ошибок SMART / SSD без сенсора, но SMART OK |
| `102` | **Bad** | Критические ошибки SMART |
| `103` | **Unideal** | Предупреждения SMART |

### Discovery rule

Скрипт возвращает JSON вида:

```json
{
  "data": [
    {"{#DISKLABEL}": "System SSD", "{#DISKIDX}": "0"},
    {"{#DISKLABEL}": "SSD", "{#DISKIDX}": "1"},
    {"{#DISKLABEL}": "HDD 1", "{#DISKIDX}": "2"}
  ]
}
```

Zabbix автоматически создаёт item-prototype'ы `Disk Health [System SSD]`, `Disk Health [SSD]`, `Disk Health [HDD 1]`.

### После установки

1. В Zabbix: **Data collection → Hosts → <хост> → Discovery rules → Disk Health → Execute now**.
2. Подождите 1–2 минуты.
3. **Monitoring → Latest data** → фильтр `Disk Health` → должны появиться item'ы.

---

## Шаг 6. Установка сенсоров на Linux-хосты

На каждом Linux-хосте (Ubuntu / Debian):

1. Скопируйте скрипт:

```bash
scp scripts/linux/setup_linux_hw.sh user@host:~/setup_linux_hw.sh
```

2. Зайдите по SSH и запустите:

```bash
sudo bash ~/setup_linux_hw.sh
```

### Что делает скрипт

- Ставит `lm-sensors`, `smartmontools`, `findutils`.
- Создаёт `/etc/zabbix/scripts/get_hw.sh`.
- Добавляет `UserParameter` в конфиг агента.
- Выдаёт `zabbix` право на `smartctl` через sudoers.
- Добавляет `zabbix` в группу `disk`.
- Перезапускает службу.

### После установки

1. В Zabbix: **Data collection → Hosts → <хост> → Discovery rules → Disk Health → Execute now**.
2. Подождите 1–2 минуты.
3. **Monitoring → Latest data** → фильтр `Disk Health` → должны появиться item'ы.

---

## Шаг 7. Добавление хостов в Zabbix

Панель работает по пассивной схеме: сервер Zabbix опрашивает агент по порту `10050`. Создайте узел сети в разделе **Data collection → Hosts → Create host**.

### Основные параметры

- **Host name**: должен строго совпадать с `Hostname=` в конфиге агента на целевой машине.
- **Templates**: `Windows by Zabbix agent` для Windows или `Linux by Zabbix agent` для Linux. Шаблон `Custom Hardware and Tile Status` подтянется автоматически.
- **Host groups**: нужная группа (`Windows servers` или `Linux servers`).

### Вариант А: Хост в локальной сети

В блоке **Interfaces** выберите **Add → Agent**, впишите локальный IP машины и порт `10050`.

В `zabbix_agentd.conf` на хосте укажите локальный IP Zabbix-сервера в параметре `Server=`.

### Вариант Б: Удалённый хост за роутером (MikroTik)

В Zabbix (**Interfaces → Agent**): укажите белый IP объекта и порт `10050`.

На клиенте (`zabbix_agentd.conf`): пропишите белый IP Zabbix-сервера в строке `Server=` и перезапустите службу агента.

На MikroTik (New Terminal): пробросьте порт `10050` (TCP) на локальный IP компьютера, разрешив доступ только с IP вашего Zabbix-сервера:

```
/ip firewall nat add chain=dstnat protocol=tcp dst-address=ВНЕШНИЙ_IP_РОУТЕРА dst-port=10050 src-address=IP_ZABBIX_СЕРВЕРА action=dst-nat to-addresses=ЛОКАЛЬНЫЙ_IP_ПК to-ports=10050 comment="zabbix"
/ip firewall filter add chain=forward protocol=tcp dst-address=ЛОКАЛЬНЫЙ_IP_ПК dst-port=10050 src-address=IP_ZABBIX_СЕРВЕРА connection-nat-state=dstnat action=accept place-before=0 comment="zabbix"
```

---

## Шаг 8. Открытие дашборда

Откройте в браузере:

```
http://IP_ВАШЕГО_СЕРВЕРА:3000
```

- **Логин**: `admin`
- **Пароль**: тот, что в `.env` (`GRAFANA_PASSWORD`)

Дашборд NocBoard уже должен быть в списке (**Provisioned → Dashboards**). Прямая ссылка в kiosk-режиме:

```
http://IP_ВАШЕГО_СЕРВЕРА:3000/d/nocboard?refresh=10s&kiosk
```

UID дашборда — `nocboard`.

---

## 🔧 Как работает цветовая индикация

### Приоритет датчиков

Дашборд использует **два источника** данных о здоровье дисков:

1. **Наш prototype** (`Disk Health [System SSD]`, `Disk Health [SSD]`, etc.) — в приоритете.
2. **Стандартный Windows-шаблон** (`Disk Health` без скобок) — fallback.

### Правила окраски карточки

| Условие | Цвет | Алерт |
|---------|------|-------|
| Хост offline (`Zabbix agent availability = 0`) | ⚫ Серый | `НЕ В СЕТИ` |
| `CPU Temp > 85°C` | 🔴 Красный | `ПЕРЕГРЕВ CPU: 87.5°C` |
| **Системный** диск: `Life < 10%` или код `102` (Bad) | 🔴 Красный | `ВЫСОКИЙ ИЗНОС ДИСКА (System SSD): 9%` |
| `CPU > 90%` | 🟠 Оранжевый | `ВЫСОКАЯ НАГРУЗКА CPU: 95%` |
| `RAM > 90%` | 🟠 Оранжевый | `ЗАНЯТО ОЗУ: 97%` |
| Свободное место на `C:` или `/` ≤ 5% | 🟠 Оранжевый | `МАЛО МЕСТА (C:): 2%` |
| Всё в норме | 🟢 Зелёный | — |

**Важно:** красный цвет срабатывает **только при износе системного диска**.

---

## 📊 Коды состояний дисков

| Код | Значение | Отображение |
|-----|----------|-------------|
| `0–9` | Критический износ | `Bad` + красный алерт (если системный) |
| `10–49` | Средний износ | `Unideal` |
| `50–100` | Хорошее состояние | `Good, Life: X%` |
| `101` | SMART OK без ошибок | `Good` |
| `102` | SMART FAIL / критические ошибки | `Bad` + красный алерт (если системный) |
| `103` | SMART с предупреждениями | `Unideal` |

---

## 🔧 Как поменять пороги

Пороги живут в JavaScript-коде панели, а не в threshold'ах Grafana. Меняются прямо в UI:

1. Открыть дашборд → **Edit** панели → вкладка **Options** → поле **Helpers / JS**.
2. Найти строки:

```javascript
const isOverheat = h.temp !== null && h.temp > 85;
const isHighCpu  = h.cpu  !== null && h.cpu  > 90;
const isHighRam  = h.ram  !== null && h.ram  > 90;
// и в цикле:
if (free <= 5 && (fs === '/' || fs === 'C:')) { alerts.push('МАЛО МЕСТА (' + fs + '): ' + free + '%'); ... }
```

3. Поменять числа на свои.
4. **Save dashboard**.

⚠️ Правки через UI сохраняются в БД Grafana. Чтобы они пережили пересоздание контейнера (`docker compose down -v`), экспортируйте дашборд (**Share → Export → Save to file**) и обновите `grafana/provisioning/dashboards/nocboard.json`.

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

### Дашборд не появился в списке

```bash
docker compose logs grafana | grep -i provision
```

Проверьте, что пути в `provider.yaml` (`/etc/grafana/provisioning/dashboards`) реально смонтированы.

### Все хосты «OFFLINE» или дашборд пустой

Grafana → **Connections → Data sources → Zabbix → Save & test**. Убедитесь, что `ZABBIX_URL` заканчивается на `/api_jsonrpc.php` и Zabbix API доступен с сервера Grafana:

```bash
curl -I $ZABBIX_URL
```

### Температура/диск показывают `-1` или пустые значения

**Windows:**
- Проверьте, что DLL лежит в `C:\Program Files\Zabbix Agent\scripts\LibreHardwareMonitorLib.dll`.
- Запустите вручную: `& "C:\Program Files\Zabbix Agent\zabbix_agentd.exe" -c "C:\Program Files\Zabbix Agent\zabbix_agentd.conf" -t custom.cpu.temp`.
- Убедитесь, что в Zabbix **Timeout** для агента = `30s`.
- Убедитесь, что в `zabbix_server.conf` (в Docker-контейнере) тоже `Timeout=30`.

**Linux:**
- `sudo /etc/zabbix/scripts/get_hw.sh temp` и `sudo /etc/zabbix/scripts/get_hw.sh disk nvme0n1`.
- Убедитесь, что `zabbix` в группе `disk`: `id zabbix`.
- Проверьте sudoers: `sudo -u zabbix sudo -n smartctl -x /dev/nvme0n1`.

### Prototype'ы не создались (нет `Disk Health [System SSD]`)

1. **Data collection → Hosts → <хост> → Discovery rules → Disk Health → Execute now**.
2. Подождите 1–2 минуты.
3. Проверьте **Monitoring → Latest data** → фильтр `Disk Health`.

### `docker compose up -d` ругается «port is already allocated»

Порт `3000` занят. Смените `GRAFANA_PORT` в `.env`, например на `3001`, и перезапустите.

### Плагин Dynamic Text или Zabbix не ставится

```bash
docker compose down
docker compose up -d
docker compose logs -f grafana | grep -i plugin
```

Иногда помогает `docker volume rm nocboard_grafana_data` (потеряете настройки БД Grafana).

---

## 💖 Поддержать проект

NocBoard — бесплатный open-source-проект. Если он помогает вам в работе и вы хотите отблагодарить автора — сделайте добровольный донат. Это лучший способ сказать «спасибо» и мотивировать на дальнейшие улучшения.

Все донаты — безвозмездные подарки. Они не дают доступа к какому-либо закрытому контенту, привилегиям или приоритетной поддержке.

### ☕ Оставить чаевые через CloudTips (Т-Банк)

👉 [pay.cloudtips.ru/p/97b45255](https://pay.cloudtips.ru/p/97b45255)

CloudTips — сервис от Т-Банка для приёма чаевых. Работает с любой российской картой и через СБП, без комиссии для отправителя.

**Как оставить чаевые (3 шага):**

1. Откройте ссылку [pay.cloudtips.ru/p/97b45255](https://pay.cloudtips.ru/p/97b45255).
2. Введите сумму (можно выбрать готовую или указать свою) и нажмите «Поддержать».
3. Оплатите картой любого банка РФ или через СБП (сканирование QR из приложения банка). Готово — деньги уходят автору мгновенно.

Если ссылка не открывается в браузере — попробуйте открыть её из мобильного приложения банка через «Оплата по ссылке / QR».

Спасибо за поддержку! ❤️
---

## 🤝 License / Лицензия

MIT

**В проекте использованы / Built with**

- [Grafana Labs](https://grafana.com) — Grafana
- [Alexander Zobnin](https://github.com/alexanderzobnin) — Zabbix datasource
- [Marcus Olsson](https://github.com/marcusolsson) — Dynamic Text panel
- [LibreHardwareMonitor](https://github.com/LibreHardwareMonitor/LibreHardwareMonitor) — Windows sensors / сенсоры Windows
- [PawnIO](https://github.com/namazso/PawnIO) — Windows kernel driver for hardware access
- [smartmontools](https://www.smartmontools.org) — Linux SMART monitoring
