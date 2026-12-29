# 🖥️ NocBoard

[🇷🇺 Русский](#-русский) | [🇬🇧 English](#-english)

<p align="center">
  <img src="docs/screenshot.png" alt="NocBoard" width="100%">
</p>

## 🇷🇺 Русский

Оперативная панель мониторинга для Zabbix + Grafana.  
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
- [Шаг 5. Импорт шаблона в Zabbix и линковка](#шаг-5-импорт-шаблона-в-zabbix-и-линковка)
- [Шаг 6. Установка сенсоров на Windows-хосты](#шаг-6-установка-сенсоров-на-windows-хосты)
- [Шаг 7. Установка сенсоров на Linux-хосты](#шаг-7-установка-сенсоров-на-linux-хосты)
- [Шаг 8. Добавление хостов в Zabbix](#шаг-8-добавление-хостов-в-zabbix)
- [Шаг 9. Открытие дашборда](#шаг-9-открытие-дашборда)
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
| Zabbix Server | 7.0+ | уже развёрнутый и работающий |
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

## Шаг 1. Установка Docker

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
```bash

Если `docker ps` не выдаёт ошибку прав — всё хорошо.

---

## Шаг 2. Скачивание проекта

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

---

## Шаг 3. Настройка `.env`

```bash
cp .env.example .env
nano .env
```

Заполните:

```ini
GRAFANA_PORT=3000
GRAFANA_USER=admin
GRAFANA_PASSWORD=ВАШ_СИЛЬНЫЙ_ПАРОЛЬ

# URL вашего Zabbix API. ВАЖНО: путь заканчивается на /api_jsonrpc.php
ZABBIX_URL=http://192.168.1.10/api_jsonrpc.php
ZABBIX_USER=Admin
ZABBIX_PASSWORD=ваш_пароль_zabbix
```

**Совет по безопасности:** заведите в Zabbix отдельного пользователя только для чтения (роль Zabbix User) и используйте его вместо `Admin`.

Сохраните: `Ctrl+O` → Enter → `Ctrl+X`.

---

## Шаг 4. Запуск Grafana

```bash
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

---

## Шаг 5. Импорт шаблона в Zabbix и линковка

> ⚠️ **КРИТИЧНО:** без линковки шаблона данные с сенсоров не будут собираться. Шаблон `Custom Hardware and Tile Status` не содержит items для CPU utilization, Memory utilization, Space: Used, in % — эти данные приходят из стандартных шаблонов `Windows by Zabbix agent` и `Linux by Zabbix agent`.

### 5.1. Импорт шаблона

1. Откройте веб-интерфейс Zabbix (например, `http://192.168.1.10`).
2. **Data collection → Templates → Import**.
3. Загрузите файл `zabbix/zabbix_hw_template.yaml` из папки проекта.
4. Поставьте галочки **Update existing** и **Delete missing**.
5. Нажмите **Import**.

В списке появится шаблон `Custom Hardware and Tile Status`.

### 5.2. Линковка с стандартными шаблонами

Чтобы при создании хоста наш шаблон подтягивался автоматически, привяжите его к стандартным:

1. **Data collection → Templates → `Windows by Zabbix agent` → Linked templates → Link → выберите `Custom Hardware and Tile Status` → Update**.
2. То же самое для **`Linux by Zabbix agent`**.

После этого при добавлении нового хоста с шаблоном `Windows by Zabbix agent` (или `Linux by Zabbix agent`) шаблон `Custom Hardware and Tile Status` подключится автоматически — не нужно будет делать это вручную.

### 5.3. Увеличить таймаут агента

**Administration → General → Other → Timeouts → Zabbix agent** → установить **30s** → Update.

Без увеличения таймаута `UserParameter` со сложными скриптами (LibreHardwareMonitorLib) будет обрываться, и вместо реальных значений вы получите ошибку `Timeout while executing a shell script`.

### 5.4. Увеличить таймаут сервера (если Zabbix в Docker)

Если ваш Zabbix-сервер работает в Docker (как в этом проекте), нужно также увеличить таймаут внутри контейнера:

```bash
sudo docker exec zabbix7-zabbix-server-1 sed -i 's/^# Timeout=.*/Timeout=30/' /etc/zabbix/zabbix_server.conf
sudo docker restart zabbix7-zabbix-server-1
```

Проверьте:

```bash
sudo docker exec zabbix7-zabbix-server-1 grep -E "^Timeout=" /etc/zabbix/zabbix_server.conf
```

Должно вывести `Timeout=30`.

Если имя контейнера другое — посмотрите список:

```bash
sudo docker ps | grep -i zabbix
```

Используйте имя из колонки `NAMES` вместо `zabbix7-zabbix-server-1`.

---

## Шаг 6. Установка сенсоров на Windows-хосты

На каждом Windows-хосте, за которым нужно наблюдать:

1. Убедитесь, что установлен Zabbix Agent (`C:\Program Files\Zabbix Agent\` или `Zabbix Agent 2\`).
2. Скачайте `scripts/windows/setup_lhm.ps1` и положите на Рабочий стол.
3. Откройте **PowerShell от имени Администратора** (Пуск → `PowerShell` → ПКМ → Запуск от имени администратора).
4. Выполните:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\Desktop\setup_lhm.ps1"
```

### Что делает скрипт

- Скачивает `LibreHardwareMonitorLib` и драйвер `PawnIO` с GitHub в папку агента (без установки в систему).
- Создаёт `C:\Program Files\Zabbix Agent\scripts\get_hw.ps1` — скрипт сбора телеметрии.
- Дописывает в `zabbix_agentd.conf` три `UserParameter` и `Timeout=30`:
  - `custom.cpu.temp` — температура CPU (через LHM).
  - `custom.disk.discovery` — discovery rule для дисков (возвращает JSON с именами `System SSD`, `SSD`, `HDD 1`, etc.).
  - `custom.disk.health[*]` — здоровье конкретного диска по индексу.
- Открывает порт `10050` в Windows Firewall.
- Перезапускает службу агента.
- Выводит тестовые значения температуры и здоровья дисков.

Файл `setup_lhm.ps1` с Рабочего стола можно удалить.

### Коды состояний дисков

Скрипт возвращает числовые коды:

| Код | Значение | Когда |
|-----|----------|-------|
| `0–100` | Процент здоровья SSD | LHM видит сенсор `Life` / `Available Spare` / `Percentage Used` |
| `101` | **Good** | HDD без ошибок SMART / SSD без сенсора, но SMART OK |
| `102` | **Bad** | Критические ошибки SMART: `Offline Uncorrectable > 0`, `Reallocated Sector Count` ниже threshold, `FAILING_NOW` |
| `103` | **Unideal** | Предупреждения SMART: `Reallocated Sector Count > 0`, `Pending Sectors > 0`, `Uncorrectable ECC Errors > 0`, `Load/Unload Cycles > 100000`, `Seek Error Rate > 0` |

### Discovery rule

Скрипт создаёт discovery rule `custom.disk.discovery`, которая возвращает JSON вида:

```json
{
  "data": [
    {"{#DISKLABEL}": "System SSD", "{#DISKIDX}": "0"},
    {"{#DISKLABEL}": "SSD", "{#DISKIDX}": "1"},
    {"{#DISKLABEL}": "HDD 1", "{#DISKIDX}": "2"}
  ]
}
```

Zabbix автоматически создаёт item-prototype'ы `Disk Health [System SSD]`, `Disk Health [SSD]`, `Disk Health [HDD 1]` с ключами `custom.disk.health[0]`, `custom.disk.health[1]`, `custom.disk.health[2]`.

### После установки

1. В Zabbix: **Data collection → Hosts → <хост> → Discovery rules → Disk Health → Execute now**.
2. Подождите 1–2 минуты.
3. **Monitoring → Latest data** → фильтр `Disk Health` → должны появиться item'ы `Disk Health [System SSD]`, `Disk Health [SSD]`, etc. со значениями и свежим `Last check`.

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

### Что делает скрипт

- Ставит `lm-sensors`, `smartmontools`, `findutils`.
- Создаёт `/etc/zabbix/scripts/get_hw.sh` — скрипт сбора телеметрии.
- Добавляет `UserParameter` в конфиг агента (`zabbix_agent2.conf` или `zabbix_agentd.conf`).
- Выдаёт `zabbix` право на `smartctl` через sudoers (`/etc/sudoers.d/zabbix-smartctl`).
- Добавляет `zabbix` в группу `disk` (для доступа к `/sys/class/hwmon`).
- Перезапускает службу и печатает тестовые значения.

### Определение системного диска

Скрипт корректно резолвит системный диск даже при LVM/RAID:
- `/dev/mapper/ubuntu--vg-ubuntu--lv` → `dm-0` → slaves → `nvme0n1p3` → `nvme0n1`.
- Результат: метка `System SSD` для prototype'а.

### После установки

1. В Zabbix: **Data collection → Hosts → <хост> → Discovery rules → Disk Health → Execute now**.
2. Подождите 1–2 минуты.
3. **Monitoring → Latest data** → фильтр `Disk Health` → должны появиться item'ы.

---

## Шаг 8. Добавление хостов в Zabbix

Панель работает по пассивной схеме: сервер Zabbix опрашивает агент по порту `10050`. Создайте узел сети в разделе **Data collection → Hosts → Create host**.

### Основные параметры

- **Host name**: должен строго (с учётом регистра) совпадать с `Hostname=` в конфиге агента на целевой машине.
- **Templates**: выберите `Windows by Zabbix agent` для Windows или `Linux by Zabbix agent` для Linux. Шаблон `Custom Hardware and Tile Status` подтянется автоматически благодаря линковке из Шага 5.
- **Host groups**: укажите нужную группу (`Windows servers` или `Linux servers`).

### Вариант А: Хост в локальной сети

В блоке **Interfaces** выберите **Add → Agent**, впишите локальный IP машины и порт `10050`.

В файле `zabbix_agentd.conf` на хосте укажите локальный IP Zabbix-сервера в параметре `Server=`.

### Вариант Б: Удалённый хост за роутером (MikroTik)

В Zabbix (**Interfaces → Agent**): укажите белый IP объекта и порт `10050`.

На клиенте (`zabbix_agentd.conf`): пропишите белый IP Zabbix-сервера в строке `Server=` и перезапустите службу агента.

На MikroTik (New Terminal): пробросьте порт `10050` (TCP) на локальный IP компьютера, разрешив доступ только с IP вашего Zabbix-сервера:

```
/ip firewall nat add chain=dstnat protocol=tcp dst-address=ВНЕШНИЙ_IP_РОУТЕРА dst-port=10050 src-address=IP_ZABBIX_СЕРВЕРА action=dst-nat to-addresses=ЛОКАЛЬНЫЙ_IP_ПК to-ports=10050 comment="zabbix"
/ip firewall filter add chain=forward protocol=tcp dst-address=ЛОКАЛЬНЫЙ_IP_ПК dst-port=10050 src-address=IP_ZABBIX_СЕРВЕРА connection-nat-state=dstnat action=accept place-before=0 comment="zabbix"
```

(Рекомендуется закрепить локальный адрес ПК в **IP → DHCP Server → Leases → Make Static**).

---

## Шаг 9. Открытие дашборда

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

UID дашборда — `nocboard`, поэтому путь `/d/nocboard`.

Для ТВ/киоска отлично работает Chromium в `--kiosk`.

---

## 🔧 Как работает цветовая индикация

### Приоритет датчиков

Дашборд использует **два источника** данных о здоровье дисков:

1. **Наш prototype** (`Disk Health [System SSD]`, `Disk Health [SSD]`, etc.) — в приоритете. Даёт именованные диски с процентами здоровья.
2. **Стандартный Windows-шаблон** (`Disk Health` без скобок) — fallback. Используется, если наш prototype не опросился (таймаут, скрипт не установлен).

Если наш prototype опросился — рисуется `System SSD: Good, Life: 100% | HDD 1: Good`. Если нет — fallback `Disk: Good`.

### Правила окраски карточки

| Условие | Цвет | Алерт |
|---------|------|-------|
| Хост offline (`Zabbix agent availability = 0`) | ⚫ Серый | `НЕ В СЕТИ` |
| `CPU Temp > 85°C` | 🔴 Красный | `ПЕРЕГРЕВ CPU: 87.5°C` |
| **Системный** диск: `Life < 10%` или код `102` (Bad) | 🔴 Красный | `ВЫСОКИЙ ИЗНОС ДИСКА (System SSD): 9%` или `ДИСК ВЫХОДИТ ИЗ СТРОЯ (System SSD)` |
| `CPU > 90%` | 🟠 Оранжевый | `ВЫСОКАЯ НАГРУЗКА CPU: 95%` |
| `RAM > 90%` | 🟠 Оранжевый | `ЗАНЯТО ОЗУ: 97%` |
| Свободное место на `C:` или `/` ≤ 5% | 🟠 Оранжевый | `МАЛО МЕСТА (C:): 2%` |
| Всё в норме | 🟢 Зелёный | — |

**Важно:** красный цвет срабатывает **только при износе системного диска**. Если изношен не-системный диск (например, `SSD: Bad, Life: 9%`), карточка остаётся зелёной — алерт отображается только в строке SMART.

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
- Убедитесь, что в Zabbix **Timeout** для агента = `30s` (Administration → General → Other → Timeouts).
- Убедитесь, что в `zabbix_server.conf` (в Docker-контейнере) тоже `Timeout=30`.

**Linux:**
- `sudo /etc/zabbix/scripts/get_hw.sh temp` и `sudo /etc/zabbix/scripts/get_hw.sh disk nvme0n1`.
- Убедитесь, что `zabbix` в группе `disk`: `id zabbix`.
- Проверьте sudoers: `sudo -u zabbix sudo -n smartctl -x /dev/nvme0n1`.

### Prototype'ы не создались (нет `Disk Health [System SSD]`)

1. **Data collection → Hosts → <хост> → Discovery rules → Disk Health → Execute now**.
2. Подождите 1–2 минуты.
3. Проверьте **Monitoring → Latest data** → фильтр `Disk Health`.

Если item'ы не появились — проверьте, что шаблон `Custom Hardware and Tile Status` привязан к хосту (**Hosts → <хост> → Templates**).

### SMART то появляется, то исчезает на карточке

Это таймаут при холодном кэше LHM. Решение:

```powershell
# На проблемном хосте — увеличить TTL кэша до 360 сек
(Get-Content "C:\Program Files\Zabbix Agent\scripts\get_hw.ps1") -replace '\-lt 120','-lt 360' | Set-Content "C:\Program Files\Zabbix Agent\scripts\get_hw.ps1"
Remove-Item "C:\Program Files\Zabbix Agent\scripts\hw_cache.json" -Force -ErrorAction SilentlyContinue
Restart-Service "Zabbix Agent*"
```

И увеличить `delay` discovery rule с `10m` до `30m` в Zabbix (реже пересоздавать prototype'ы = меньше холодных стартов).

### На карточке `SMART (C:): Good` вместо `System SSD: Good, Life: 100%`

Это fallback на стандартный Windows-шаблонный item `Disk Health` — значит наш prototype не опросился. Причины и решения:

- **Таймаут**: увеличьте `Timeout` до `30` в `zabbix_agentd.conf` на хосте и в `zabbix_server.conf` на сервере.
- **Старый скрипт**: переустановите `setup_lhm.ps1` (версия с `Timeout=30` и TTL кэша 360 секунд).
- **Кэш**: удалите `C:\Program Files\Zabbix Agent\scripts\hw_cache.json` и перезапустите агент.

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

## 🇬🇧 English

Real-time monitoring wallboard for Zabbix + Grafana.  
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
- [Step 5. Importing the template into Zabbix and linking](#step-5-importing-the-template-into-zabbix-and-linking)
- [Step 6. Installing sensors on Windows hosts](#step-6-installing-sensors-on-windows-hosts)
- [Step 7. Installing sensors on Linux hosts](#step-7-installing-sensors-on-linux-hosts)
- [Step 8. Adding hosts to Zabbix](#step-8-adding-hosts-to-zabbix)
- [Step 9. Opening the dashboard](#step-9-opening-the-dashboard)
- [How color coding works](#-how-color-coding-works)
- [Disk status codes](#-disk-status-codes)
- [How to change thresholds](#-how-to-change-thresholds)
- [Project structure](#-project-structure)
- [Troubleshooting](#-troubleshooting)
- [💖 Support the project](#-support-the-project)
- [License](#-license)

---

## 🎯 What it is and why

NocBoard is a ready-to-use Grafana dashboard that plugs into your Zabbix 7.0+ and turns your host list into an adaptive status-tile grid. A duty engineer looks at the screen and immediately sees where the problem is.

**One card = one host.**

Perfect for:
- NOC / duty rooms;
- an office TV ("Is everything online?");
- a home lab with 5–20 servers;
- training stands.

No custom scripts, no heavy agents, no Kubernetes. `docker compose up -d` — and it works.

---

## ✨ Features

🧩 **Adaptive grid.** Card and font sizes auto-adjust to host count and screen resolution (FullHD / 4K / TV).

🎨 **Color-coded status:**
- 🟢 **Green** — host online, everything healthy.
- 🟠 **Orange** — high load (`CPU > 90%`, `RAM > 90%`) or low free space on the OS partition (`C:` / `/` ≤ 5%).
- 🔴 **Red** — hardware threat: overheating (`CPU Temp > 85°C`), `SMART FAIL`, or **system** SSD wear (`Life < 10%`).
- ⚫ **Grey** — host `OFFLINE`.

📊 **Always-on telemetry per card:**
- `CPU` and `RAM` utilization;
- free space across all volumes (`Free space: C: 49% | D: 71%`);
- `CPU Temp`;
- named disk health (`System SSD: Good, Life: 100% | HDD 1: Good | SSD: Bad, Life: 9%`).

🔒 **Read-only sensors:**
- **Windows** — `LibreHardwareMonitorLib` + `PawnIO` driver placed inside the Zabbix Agent folder, no system-wide install. Fallback — standard Windows template `Disk Health`.
- **Linux** — standard `lm-sensors` and `smartmontools`. Auto-detects the physical block device behind the root filesystem `/` (including LVM/RAID).

🐳 **Docker-only.** One `docker compose up -d` and you're done.

---

## 🧾 Requirements

| Component | Version | Where to get it |
|-----------|---------|-----------------|
| Linux server | Ubuntu 22.04 LTS / Debian 12+ | any VPS / Proxmox / bare-metal |
| Docker Engine | 24+ | installed below |
| Docker Compose | v2 (plugin) | installed below |
| Zabbix Server | 7.0+ | already deployed and running |
| Zabbix Agent | 6.0+ | already installed on target hosts |
| Free disk space | ~2 GB | images + Grafana data |

Running the Grafana host on Windows is possible (WSL2 + Docker Desktop), but this README focuses on Linux.

---

## Step 0. Preparing the Linux server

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

---

## Step 1. Installing Docker

### 1.1. Add the official Docker repository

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

On Debian, replace `ubuntu` with `debian` in the URL above.

### 1.2. Install Docker + Compose plugin

```bash
sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
```

### 1.3. Verify

```bash
sudo docker --version
sudo docker compose version
```

Expected: `Docker version 24.x` and `Docker Compose version v2.x`.

### 1.4. (Optional) Run without `sudo`

```bash
sudo usermod -aG docker $USER
newgrp docker
docker ps
```

If `docker ps` runs without a permission error — you're good.

---

## Step 2. Cloning the project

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

---

## Step 3. Configuring `.env`

```bash
cp .env.example .env
nano .env
```

Fill in:

```ini
GRAFANA_PORT=3000
GRAFANA_USER=admin
GRAFANA_PASSWORD=YOUR_STRONG_PASSWORD

# Your Zabbix API URL. IMPORTANT: the path must end with /api_jsonrpc.php
ZABBIX_URL=http://192.168.1.10/api_jsonrpc.php
ZABBIX_USER=Admin
ZABBIX_PASSWORD=your_zabbix_password
```

**Security tip:** create a dedicated read-only Zabbix user (role Zabbix User) and use it instead of `Admin`.

Save: `Ctrl+O` → Enter → `Ctrl+X`.

---

## Step 4. Starting Grafana

```bash
docker compose up -d
```

The first launch takes 1–3 minutes: images are pulled and the Zabbix and Dynamic Text plugins are installed.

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

---

## Step 5. Importing the template into Zabbix and linking

> ⚠️ **CRITICAL:** without template linking, sensor data will not be collected. The template `Custom Hardware and Tile Status` does **not** contain items for CPU utilization, Memory utilization, or Space: Used, in % — these come from standard templates `Windows by Zabbix agent` and `Linux by Zabbix agent`.

### 5.1. Import the template

1. Open the Zabbix web UI (e.g. `http://192.168.1.10`).
2. **Data collection → Templates → Import**.
3. Upload `zabbix/zabbix_hw_template.yaml` from the project folder.
4. Check **Update existing** and **Delete missing**.
5. Click **Import**.

The template `Custom Hardware and Tile Status` will appear in the list.

### 5.2. Link to standard templates

To make our template attach automatically when a host is created, link it to the standard ones:

1. **Data collection → Templates → `Windows by Zabbix agent` → Linked templates → Link → select `Custom Hardware and Tile Status` → Update**.
2. Do the same for **`Linux by Zabbix agent`**.

After that, when you add a new host with template `Windows by Zabbix agent` (or `Linux by Zabbix agent`), the template `Custom Hardware and Tile Status` will be attached automatically — no manual work needed.

### 5.3. Increase agent timeout

**Administration → General → Other → Timeouts → Zabbix agent** → set to **30s** → Update.

Without the timeout increase, `UserParameter` calls with heavy scripts (LibreHardwareMonitorLib) will occasionally be cut off and you'll get `Timeout while executing a shell script` instead of real values.

### 5.4. Increase server timeout (if Zabbix is in Docker)

If your Zabbix server runs in Docker (as in this project), you also need to increase the timeout inside the container:

```bash
sudo docker exec zabbix7-zabbix-server-1 sed -i 's/^# Timeout=.*/Timeout=30/' /etc/zabbix/zabbix_server.conf
sudo docker restart zabbix7-zabbix-server-1
```

Verify:

```bash
sudo docker exec zabbix7-zabbix-server-1 grep -E "^Timeout=" /etc/zabbix/zabbix_server.conf
```

Should output `Timeout=30`.

If the container name is different, list them:

```bash
sudo docker ps | grep -i zabbix
```

Use the name from the `NAMES` column instead of `zabbix7-zabbix-server-1`.

---

## Step 6. Installing sensors on Windows hosts

On each Windows host to monitor:

1. Make sure Zabbix Agent is installed (`C:\Program Files\Zabbix Agent\` or `Zabbix Agent 2\`).
2. Download `scripts/windows/setup_lhm.ps1` and place it on the Desktop.
3. Open **PowerShell as Administrator** (Start → `PowerShell` → right-click → Run as administrator).
4. Run:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\Desktop\setup_lhm.ps1"
```

### What the script does

- Downloads `LibreHardwareMonitorLib` and `PawnIO` driver from GitHub into the agent folder (without system-wide install).
- Creates `C:\Program Files\Zabbix Agent\scripts\get_hw.ps1` — the telemetry collection script.
- Appends three `UserParameter` entries and `Timeout=30` to `zabbix_agentd.conf`:
  - `custom.cpu.temp` — CPU temperature (via LHM).
  - `custom.disk.discovery` — disk discovery rule (returns JSON with names `System SSD`, `SSD`, `HDD 1`, etc.).
  - `custom.disk.health[*]` — health of a specific disk by index.
- Opens port `10050` in Windows Firewall.
- Restarts the agent service.
- Prints test readings for temperature and disk health.

You can delete `setup_lhm.ps1` from the Desktop afterwards.

### Disk status codes

The script returns numeric codes:

| Code | Meaning | When |
|------|---------|------|
| `0–100` | SSD health percentage | LHM sees `Life` / `Available Spare` / `Percentage Used` sensor |
| `101` | **Good** | HDD with no SMART errors / SSD without sensor but SMART OK |
| `102` | **Bad** | Critical SMART errors: `Offline Uncorrectable > 0`, `Reallocated Sector Count` below threshold, `FAILING_NOW` |
| `103` | **Unideal** | SMART warnings: `Reallocated Sector Count > 0`, `Pending Sectors > 0`, `Uncorrectable ECC Errors > 0`, `Load/Unload Cycles > 100000`, `Seek Error Rate > 0` |

### Discovery rule

The script creates discovery rule `custom.disk.discovery`, which returns JSON like:

```json
{
  "data": [
    {"{#DISKLABEL}": "System SSD", "{#DISKIDX}": "0"},
    {"{#DISKLABEL}": "SSD", "{#DISKIDX}": "1"},
    {"{#DISKLABEL}": "HDD 1", "{#DISKIDX}": "2"}
  ]
}
```

Zabbix automatically creates item prototypes `Disk Health [System SSD]`, `Disk Health [SSD]`, `Disk Health [HDD 1]` with keys `custom.disk.health[0]`, `custom.disk.health[1]`, `custom.disk.health[2]`.

### After installation

1. In Zabbix: **Data collection → Hosts → <host> → Discovery rules → Disk Health → Execute now**.
2. Wait 1–2 minutes.
3. **Monitoring → Latest data** → filter `Disk Health` → should show items `Disk Health [System SSD]`, `Disk Health [SSD]`, etc. with values and fresh `Last check`.

---

## Step 7. Installing sensors on Linux hosts

On each Linux host (Ubuntu / Debian):

1. Copy the script:

```bash
scp scripts/linux/setup_linux_hw.sh user@host:~/setup_linux_hw.sh
```

2. Connect over SSH and run:

```bash
sudo bash ~/setup_linux_hw.sh
```

### What the script does

- Installs `lm-sensors`, `smartmontools`, `findutils`.
- Creates `/etc/zabbix/scripts/get_hw.sh` — the telemetry collection script.
- Adds `UserParameter` entries to the agent config (`zabbix_agent2.conf` or `zabbix_agentd.conf`).
- Grants `zabbix` permission to run `smartctl` via sudoers (`/etc/sudoers.d/zabbix-smartctl`).
- Adds `zabbix` to the `disk` group (for access to `/sys/class/hwmon`).
- Restarts the service and prints test values.

### System disk detection

The script correctly resolves the system disk even with LVM/RAID:
- `/dev/mapper/ubuntu--vg-ubuntu--lv` → `dm-0` → slaves → `nvme0n1p3` → `nvme0n1`.
- Result: label `System SSD` for the prototype.

### After installation

1. In Zabbix: **Data collection → Hosts → <host> → Discovery rules → Disk Health → Execute now**.
2. Wait 1–2 minutes.
3. **Monitoring → Latest data** → filter `Disk Health` → should show items.

---

## Step 8. Adding hosts to Zabbix

NocBoard uses passive agent checks: the Zabbix server connects directly to the agent on port `10050`. Register the host in Zabbix: **Data collection → Hosts → Create host**.

### Basic host settings

- **Host name**: must match the `Hostname=` parameter in the target machine's agent config (`zabbix_agentd.conf` or `zabbix_agent2.conf`) character-for-character (case-sensitive).
- **Templates**: select `Windows by Zabbix agent` for Windows or `Linux by Zabbix agent` for Linux. The template `Custom Hardware and Tile Status` will be attached automatically thanks to the linking from Step 5.
- **Host groups**: select an appropriate group (e.g. `Windows servers` or `Linux servers`).

### Option A: Host in the same LAN as the Zabbix server

Under **Interfaces**, click **Add → Agent**, enter the host's local IP address and port `10050`.

Make sure `Server=` in the agent config points to the Zabbix server's local IP.

### Option B: Remote host via Public IP (behind a router / MikroTik)

In Zabbix (**Interfaces → Agent**): enter the site's public IP address and port `10050`.

On the target host (`zabbix_agentd.conf`): set `Server=` to your Zabbix server's public IP, then restart the agent service.

On the remote router (MikroTik example): forward TCP port `10050` to the local machine and restrict access to your Zabbix server's IP (run in New Terminal):

```
/ip firewall nat add chain=dstnat protocol=tcp dst-address=ROUTER_PUBLIC_IP dst-port=10050 src-address=ZABBIX_SERVER_IP action=dst-nat to-addresses=HOST_LOCAL_IP to-ports=10050 comment="zabbix"
/ip firewall filter add chain=forward protocol=tcp dst-address=HOST_LOCAL_IP dst-port=10050 src-address=ZABBIX_SERVER_IP connection-nat-state=dstnat action=accept place-before=0 comment="zabbix"
```

(Tip: Make the host's DHCP lease static in **IP → DHCP Server → Leases → Make Static** so its local IP doesn't change on reboot).

---

## Step 9. Opening the dashboard

Open in your browser:

```
http://YOUR_SERVER_IP:3000
```

- **Login**: `admin`
- **Password**: from `.env` (`GRAFANA_PASSWORD`)

The NocBoard dashboard should already be in the list (**Provisioned → Dashboards**). Direct kiosk-mode link:

```
http://YOUR_SERVER_IP:3000/d/nocboard?refresh=10s&kiosk
```

The dashboard UID is `nocboard`, hence `/d/nocboard`.

For TV/kiosk use, Chromium in `--kiosk` mode works great.

---

## 🔧 How color coding works

### Sensor priority

The dashboard uses **two sources** of disk health data:

1. **Our prototype** (`Disk Health [System SSD]`, `Disk Health [SSD]`, etc.) — priority. Gives named disks with health percentages.
2. **Standard Windows template** (`Disk Health` without brackets) — fallback. Used if our prototype didn't poll (timeout, script not installed).

If our prototype polled — renders `System SSD: Good, Life: 100% | HDD 1: Good`. If not — fallback `Disk: Good`.

### Card coloring rules

| Condition | Color | Alert |
|-----------|-------|-------|
| Host offline (`Zabbix agent availability = 0`) | ⚫ Grey | `OFFLINE` |
| `CPU Temp > 85°C` | 🔴 Red | `CPU OVERHEAT: 87.5°C` |
| **System** disk: `Life < 10%` or code `102` (Bad) | 🔴 Red | `HIGH DISK WEAR (System SSD): 9%` or `DISK FAILING (System SSD)` |
| `CPU > 90%` | 🟠 Orange | `HIGH CPU LOAD: 95%` |
| `RAM > 90%` | 🟠 Orange | `HIGH RAM USAGE: 97%` |
| Free space on `C:` or `/` ≤ 5% | 🟠 Orange | `LOW SPACE (C:): 2%` |
| Everything OK | 🟢 Green | — |

**Important:** red color triggers **only for system disk wear**. If a non-system disk is worn (e.g. `SSD: Bad, Life: 9%`), the card stays green — the alert is shown only in the SMART line.

---

## 📊 Disk status codes

| Code | Meaning | Display |
|------|---------|---------|
| `0–9` | Critical wear | `Bad` + red alert (if system) |
| `10–49` | Medium wear | `Unideal` |
| `50–100` | Good condition | `Good, Life: X%` |
| `101` | SMART OK, no errors | `Good` |
| `102` | SMART FAIL / critical errors | `Bad` + red alert (if system) |
| `103` | SMART warnings | `Unideal` |

---

## 🔧 How to change thresholds

Thresholds live in the panel's JavaScript code, not in Grafana thresholds. Edit them in the UI:

1. Open the dashboard → **Edit** the panel → **Options** tab → **Helpers / JS** field.
2. Find these lines:

```javascript
const isOverheat = h.temp !== null && h.temp > 85;
const isHighCpu  = h.cpu  !== null && h.cpu  > 90;
const isHighRam  = h.ram  !== null && h.ram  > 90;
// and inside the loop:
if (free <= 5 && (fs === '/' || fs === 'C:')) { alerts.push('LOW SPACE (' + fs + '): ' + free + '%'); ... }
```

3. Replace the numbers with your own.
4. **Save dashboard**.

⚠️ Edits via the UI are stored in the Grafana DB. To survive `docker compose down -v`, export the dashboard (**Share → Export → Save to file**) and update `grafana/provisioning/dashboards/nocboard.json`.

---

## 📂 Project structure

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

## 🩺 Troubleshooting

### Dashboard does not appear in the list

```bash
docker compose logs grafana | grep -i provision
```

Check that the paths in `provider.yaml` (`/etc/grafana/provisioning/dashboards`) are actually mounted.

### All hosts show "OFFLINE" or the dashboard is empty

Grafana → **Connections → Data sources → Zabbix → Save & test**. Make sure `ZABBIX_URL` ends with `/api_jsonrpc.php` and the Zabbix API is reachable from the Grafana server:

```bash
curl -I $ZABBIX_URL
```

### Temperature/disk show `-1` or empty values

**Windows:**
- Check that the DLL is in `C:\Program Files\Zabbix Agent\scripts\LibreHardwareMonitorLib.dll`.
- Run manually: `& "C:\Program Files\Zabbix Agent\zabbix_agentd.exe" -c "C:\Program Files\Zabbix Agent\zabbix_agentd.conf" -t custom.cpu.temp`.
- Make sure Zabbix agent **Timeout** = `30s` (Administration → General → Other → Timeouts).
- Make sure `zabbix_server.conf` (in Docker container) also has `Timeout=30`.

**Linux:**
- `sudo /etc/zabbix/scripts/get_hw.sh temp` and `sudo /etc/zabbix/scripts/get_hw.sh disk nvme0n1`.
- Make sure `zabbix` is in the `disk` group: `id zabbix`.
- Check sudoers: `sudo -u zabbix sudo -n smartctl -x /dev/nvme0n1`.

### Prototypes not created (no `Disk Health [System SSD]`)

1. **Data collection → Hosts → <host> → Discovery rules → Disk Health → Execute now**.
2. Wait 1–2 minutes.
3. Check **Monitoring → Latest data** → filter `Disk Health`.

If items didn't appear — check that template `Custom Hardware and Tile Status` is attached to the host (**Hosts → <host> → Templates**).

### SMART appears and disappears on the card

This is a timeout on cold LHM cache. Fix:

```powershell
# On the affected host — increase cache TTL to 360 seconds
(Get-Content "C:\Program Files\Zabbix Agent\scripts\get_hw.ps1") -replace '\-lt 120','-lt 360' | Set-Content "C:\Program Files\Zabbix Agent\scripts\get_hw.ps1"
Remove-Item "C:\Program Files\Zabbix Agent\scripts\hw_cache.json" -Force -ErrorAction SilentlyContinue
Restart-Service "Zabbix Agent*"
```

Also increase the discovery rule `delay` from `10m` to `30m` in Zabbix (less frequent prototype recreation = fewer cold starts).

### Card shows `SMART (C:): Good` instead of `System SSD: Good, Life: 100%`

This means our prototype didn't poll, and the fallback to the standard Windows template item `Disk Health` kicked in. Reasons and fixes:

- **Timeout**: increase `Timeout` to `30` in `zabbix_agentd.conf` on the host and in `zabbix_server.conf` on the server.
- **Old script**: reinstall `setup_lhm.ps1` (version with `Timeout=30` and cache TTL 360 seconds).
- **Cache**: delete `C:\Program Files\Zabbix Agent\scripts\hw_cache.json` and restart the agent.

### `docker compose up -d` complains "port is already allocated"

Port `3000` is busy. Change `GRAFANA_PORT` in `.env`, e.g. to `3001`, and restart.

### The Dynamic Text or Zabbix plugin fails to install

```bash
docker compose down
docker compose up -d
docker compose logs -f grafana | grep -i plugin
```

Sometimes `docker volume rm nocboard_grafana_data` helps (you'll lose Grafana DB settings).

---

## 💖 Support the project

NocBoard is a free open-source project. If it helps you at work and you'd like to thank the author, you can send a voluntary donation. It's the best way to say "thank you" and to motivate further development.

All donations are gratuitous gifts. They do not grant access to any closed content, privileges, or priority support.

### ☕ Leave a tip via CloudTips (T-Bank)

👉 [pay.cloudtips.ru/p/97b45255](https://pay.cloudtips.ru/p/97b45255)

CloudTips is a tipping service by T-Bank. It accepts any Russian bank card and SBP (Fast Payment System) — no fee for the sender.

**How to leave a tip (3 steps):**

1. Open [pay.cloudtips.ru/p/97b45255](https://pay.cloudtips.ru/p/97b45255).
2. Enter an amount (pick a preset or enter your own) and click "Поддержать" (Support).
3. Pay with any Russian bank card or via SBP (scan the QR in your banking app). Done — the money reaches the author instantly.

If the link doesn't open in a browser, try opening it from your bank's mobile app via "Pay by link / QR".

Thank you for your support! ❤️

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
