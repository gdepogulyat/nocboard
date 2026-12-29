# рџ–ҐпёЏ NocBoard

[рџ‡·рџ‡є Р СѓСЃСЃРєРёР№](#-СЂСѓСЃСЃРєРёР№) | [рџ‡¬рџ‡§ English](#-english)

<p align="center">
  <img src="docs/screenshot.png" alt="NocBoard" width="100%">
</p>

## рџ‡·рџ‡є Р СѓСЃСЃРєРёР№

РћРїРµСЂР°С‚РёРІРЅР°СЏ РїР°РЅРµР»СЊ РјРѕРЅРёС‚РѕСЂРёРЅРіР° РґР»СЏ Zabbix + Grafana.  
РћРґРЅР° РєР°СЂС‚РѕС‡РєР° вЂ” РѕРґРёРЅ С…РѕСЃС‚. Р¦РІРµС‚ вЂ” СЃС‚Р°С‚СѓСЃ. Р’СЃС‘ РѕСЃС‚Р°Р»СЊРЅРѕРµ вЂ” РґРµС‚Р°Р»Рё.

### рџ“‘ РЎРѕРґРµСЂР¶Р°РЅРёРµ

- [Р§С‚Рѕ СЌС‚Рѕ Рё Р·Р°С‡РµРј](#-С‡С‚Рѕ-СЌС‚Рѕ-Рё-Р·Р°С‡РµРј)
- [Р’РѕР·РјРѕР¶РЅРѕСЃС‚Рё](#-РІРѕР·РјРѕР¶РЅРѕСЃС‚Рё)
- [РўСЂРµР±РѕРІР°РЅРёСЏ](#-С‚СЂРµР±РѕРІР°РЅРёСЏ)
- [РЁР°Рі 0. РџРѕРґРіРѕС‚РѕРІРєР° Linux-СЃРµСЂРІРµСЂР°](#С€Р°Рі-0-РїРѕРґРіРѕС‚РѕРІРєР°-linux-СЃРµСЂРІРµСЂР°)
- [РЁР°Рі 1. РЈСЃС‚Р°РЅРѕРІРєР° Docker](#С€Р°Рі-1-СѓСЃС‚Р°РЅРѕРІРєР°-docker)
- [РЁР°Рі 2. РЎРєР°С‡РёРІР°РЅРёРµ РїСЂРѕРµРєС‚Р°](#С€Р°Рі-2-СЃРєР°С‡РёРІР°РЅРёРµ-РїСЂРѕРµРєС‚Р°)
- [РЁР°Рі 3. РќР°СЃС‚СЂРѕР№РєР° `.env`](#С€Р°Рі-3-РЅР°СЃС‚СЂРѕР№РєР°-env)
- [РЁР°Рі 4. Р—Р°РїСѓСЃРє Grafana](#С€Р°Рі-4-Р·Р°РїСѓСЃРє-grafana)
- [РЁР°Рі 5. РРјРїРѕСЂС‚ С€Р°Р±Р»РѕРЅР° РІ Zabbix Рё Р»РёРЅРєРѕРІРєР°](#С€Р°Рі-5-РёРјРїРѕСЂС‚-С€Р°Р±Р»РѕРЅР°-РІ-zabbix-Рё-Р»РёРЅРєРѕРІРєР°)
- [РЁР°Рі 6. РЈСЃС‚Р°РЅРѕРІРєР° СЃРµРЅСЃРѕСЂРѕРІ РЅР° Windows-С…РѕСЃС‚С‹](#С€Р°Рі-6-СѓСЃС‚Р°РЅРѕРІРєР°-СЃРµРЅСЃРѕСЂРѕРІ-РЅР°-windows-С…РѕСЃС‚С‹)
- [РЁР°Рі 7. РЈСЃС‚Р°РЅРѕРІРєР° СЃРµРЅСЃРѕСЂРѕРІ РЅР° Linux-С…РѕСЃС‚С‹](#С€Р°Рі-7-СѓСЃС‚Р°РЅРѕРІРєР°-СЃРµРЅСЃРѕСЂРѕРІ-РЅР°-linux-С…РѕСЃС‚С‹)
- [РЁР°Рі 8. Р”РѕР±Р°РІР»РµРЅРёРµ С…РѕСЃС‚РѕРІ РІ Zabbix](#С€Р°Рі-8-РґРѕР±Р°РІР»РµРЅРёРµ-С…РѕСЃС‚РѕРІ-РІ-zabbix)
- [РЁР°Рі 9. РћС‚РєСЂС‹С‚РёРµ РґР°С€Р±РѕСЂРґР°](#С€Р°Рі-9-РѕС‚РєСЂС‹С‚РёРµ-РґР°С€Р±РѕСЂРґР°)
- [РљР°Рє СЂР°Р±РѕС‚Р°РµС‚ С†РІРµС‚РѕРІР°СЏ РёРЅРґРёРєР°С†РёСЏ](#-РєР°Рє-СЂР°Р±РѕС‚Р°РµС‚-С†РІРµС‚РѕРІР°СЏ-РёРЅРґРёРєР°С†РёСЏ)
- [РљРѕРґС‹ СЃРѕСЃС‚РѕСЏРЅРёР№ РґРёСЃРєРѕРІ](#-РєРѕРґС‹-СЃРѕСЃС‚РѕСЏРЅРёР№-РґРёСЃРєРѕРІ)
- [РљР°Рє РїРѕРјРµРЅСЏС‚СЊ РїРѕСЂРѕРіРё](#-РєР°Рє-РїРѕРјРµРЅСЏС‚СЊ-РїРѕСЂРѕРіРё)
- [РЎС‚СЂСѓРєС‚СѓСЂР° РїСЂРѕРµРєС‚Р°](#-СЃС‚СЂСѓРєС‚СѓСЂР°-РїСЂРѕРµРєС‚Р°)
- [РЈСЃС‚СЂР°РЅРµРЅРёРµ РЅРµРїРѕР»Р°РґРѕРє](#-СѓСЃС‚СЂР°РЅРµРЅРёРµ-РЅРµРїРѕР»Р°РґРѕРє)
- [рџ’– РџРѕРґРґРµСЂР¶Р°С‚СЊ РїСЂРѕРµРєС‚](#-РїРѕРґРґРµСЂР¶Р°С‚СЊ-РїСЂРѕРµРєС‚)
- [Р›РёС†РµРЅР·РёСЏ](#-Р»РёС†РµРЅР·РёСЏ)

---

## рџЋЇ Р§С‚Рѕ СЌС‚Рѕ Рё Р·Р°С‡РµРј

NocBoard вЂ” РіРѕС‚РѕРІС‹Р№ РґР°С€Р±РѕСЂРґ Grafana, РєРѕС‚РѕСЂС‹Р№ РїРѕРґРєР»СЋС‡Р°РµС‚СЃСЏ Рє РІР°С€РµРјСѓ Zabbix 7.0+ Рё РїСЂРµРІСЂР°С‰Р°РµС‚ СЃРїРёСЃРѕРє С…РѕСЃС‚РѕРІ РІ Р°РґР°РїС‚РёРІРЅСѓСЋ СЃРµС‚РєСѓ СЃС‚Р°С‚СѓСЃРЅС‹С… РїР»РёС‚РѕРє. Р”РµР¶СѓСЂРЅС‹Р№ СЃРјРѕС‚СЂРёС‚ РЅР° СЌРєСЂР°РЅ вЂ” Рё СЃСЂР°Р·Сѓ РІРёРґРёС‚, РіРґРµ РїСЂРѕР±Р»РµРјР°.

**РћРґРЅР° РєР°СЂС‚РѕС‡РєР° = РѕРґРёРЅ С…РѕСЃС‚.**

РРґРµР°Р»СЊРЅРѕ РґР»СЏ:
- РґРµР¶СѓСЂРЅРѕР№ РєРѕРјРЅР°С‚С‹ Рё NOC;
- РѕС„РёСЃРЅРѕРіРѕ РўР’ В«Р’СЃС‘ Р»Рё РѕРЅР»Р°Р№РЅ?В»;
- РґРѕРјР°С€РЅРµР№ Р»Р°Р±РѕСЂР°С‚РѕСЂРёРё РЅР° 5вЂ“20 СЃРµСЂРІРµСЂРѕРІ;
- СѓС‡РµР±РЅРѕРіРѕ СЃС‚РµРЅРґР°.

РќРµ РЅСѓР¶РЅРѕ РїРёСЃР°С‚СЊ СЃРєСЂРёРїС‚С‹, СЃС‚Р°РІРёС‚СЊ С‚СЏР¶С‘Р»С‹Рµ Р°РіРµРЅС‚С‹ Рё СЂР°Р·РІРѕСЂР°С‡РёРІР°С‚СЊ Kubernetes. `docker compose up -d` вЂ” Рё СЂР°Р±РѕС‚Р°РµС‚.

---

## вњЁ Р’РѕР·РјРѕР¶РЅРѕСЃС‚Рё

рџ§© **РђРґР°РїС‚РёРІРЅР°СЏ СЃРµС‚РєР°.** Р Р°Р·РјРµСЂ РєР°СЂС‚РѕС‡РµРє Рё С€СЂРёС„С‚РѕРІ Р°РІС‚РѕРјР°С‚РёС‡РµСЃРєРё РїРѕРґСЃС‚СЂР°РёРІР°РµС‚СЃСЏ РїРѕРґ РєРѕР»РёС‡РµСЃС‚РІРѕ С…РѕСЃС‚РѕРІ Рё СЂР°Р·СЂРµС€РµРЅРёРµ (FullHD / 4K / TV).

рџЋЁ **Р¦РІРµС‚РѕРІР°СЏ РёРЅРґРёРєР°С†РёСЏ:**
- рџџў **Р—РµР»С‘РЅС‹Р№** вЂ” С…РѕСЃС‚ РѕРЅР»Р°Р№РЅ, РІСЃРµ РїРѕРєР°Р·Р°С‚РµР»Рё РІ РЅРѕСЂРјРµ.
- рџџ  **РћСЂР°РЅР¶РµРІС‹Р№** вЂ” РІС‹СЃРѕРєР°СЏ РЅР°РіСЂСѓР·РєР° (`CPU > 90%`, `RAM > 90%`) РёР»Рё РјР°Р»Рѕ РјРµСЃС‚Р° РЅР° СЃРёСЃС‚РµРјРЅРѕРј СЂР°Р·РґРµР»Рµ (`C:` / `/` в‰¤ 5%).
- рџ”ґ **РљСЂР°СЃРЅС‹Р№** вЂ” СѓРіСЂРѕР·Р° РѕР±РѕСЂСѓРґРѕРІР°РЅРёСЋ: РїРµСЂРµРіСЂРµРІ (`CPU Temp > 85В°C`), `SMART FAIL` РёР»Рё РёР·РЅРѕСЃ **СЃРёСЃС‚РµРјРЅРѕРіРѕ** SSD (`Life < 10%`).
- вљ« **РЎРµСЂС‹Р№** вЂ” С…РѕСЃС‚ `OFFLINE`.

рџ“Љ **РўРµР»РµРјРµС‚СЂРёСЏ РЅР° РєР°Р¶РґРѕР№ РєР°СЂС‚РѕС‡РєРµ:**
- Р·Р°РіСЂСѓР·РєР° CPU Рё RAM;
- СЃРІРѕР±РѕРґРЅРѕРµ РјРµСЃС‚Рѕ РїРѕ РІСЃРµРј СЂР°Р·РґРµР»Р°Рј (`Free space: C: 49% | D: 71%`);
- С‚РµРјРїРµСЂР°С‚СѓСЂР° CPU;
- Р·РґРѕСЂРѕРІСЊРµ РґРёСЃРєРѕРІ СЃ РёРјРµРЅР°РјРё (`System SSD: Good, Life: 100% | HDD 1: Good | SSD: Bad, Life: 9%`).

рџ”’ **Read-only СЃРµРЅСЃРѕСЂС‹:**
- **Windows** вЂ” `LibreHardwareMonitorLib` + РґСЂР°Р№РІРµСЂ `PawnIO` РІРЅСѓС‚СЂРё РїР°РїРєРё Zabbix Agent, Р±РµР· СѓСЃС‚Р°РЅРѕРІРєРё РІ СЃРёСЃС‚РµРјСѓ. Fallback вЂ” СЃС‚Р°РЅРґР°СЂС‚РЅС‹Р№ Windows-С€Р°Р±Р»РѕРЅ `Disk Health`.
- **Linux** вЂ” С€С‚Р°С‚РЅС‹Рµ `lm-sensors` Рё `smartmontools`. РђРІС‚РѕРѕРїСЂРµРґРµР»РµРЅРёРµ С„РёР·РёС‡РµСЃРєРѕРіРѕ РґРёСЃРєР° РєРѕСЂРЅРµРІРѕРіРѕ СЂР°Р·РґРµР»Р° `/` (РІРєР»СЋС‡Р°СЏ LVM/RAID).

рџђі **РўРѕР»СЊРєРѕ Docker.** РћРґРёРЅ `docker compose up -d` вЂ” Рё РІСЃС‘ СЂР°Р·РІС‘СЂРЅСѓС‚Рѕ.

---

## рџ§ѕ РўСЂРµР±РѕРІР°РЅРёСЏ

| РљРѕРјРїРѕРЅРµРЅС‚ | Р’РµСЂСЃРёСЏ | Р“РґРµ РІР·СЏС‚СЊ |
|-----------|--------|-----------|
| Linux-СЃРµСЂРІРµСЂ | Ubuntu 22.04 LTS / Debian 12+ | Р»СЋР±РѕР№ VPS / Proxmox / bare-metal |
| Docker Engine | 24+ | СѓСЃС‚Р°РЅРѕРІРёРј РЅРёР¶Рµ |
| Docker Compose | v2 (РїР»Р°РіРёРЅ) | СѓСЃС‚Р°РЅРѕРІРёРј РЅРёР¶Рµ |
| Zabbix Server | 7.0+ | СѓР¶Рµ СЂР°Р·РІС‘СЂРЅСѓС‚С‹Р№ Рё СЂР°Р±РѕС‚Р°СЋС‰РёР№ |
| Zabbix Agent | 6.0+ | СѓР¶Рµ СѓСЃС‚Р°РЅРѕРІР»РµРЅРЅС‹Р№ РЅР° С†РµР»РµРІС‹С… С…РѕСЃС‚Р°С… |
| РЎРІРѕР±РѕРґРЅРѕРµ РјРµСЃС‚Рѕ | ~2 GB | РѕР±СЂР°Р·С‹ + РґР°РЅРЅС‹Рµ Grafana |

Windows-СЃРµСЂРІРµСЂ РєР°Рє С…РѕСЃС‚ РґР»СЏ Grafana С‚РѕР¶Рµ РІРѕР·РјРѕР¶РµРЅ, РЅРѕ РёРЅСЃС‚СЂСѓРєС†РёСЏ РѕСЂРёРµРЅС‚РёСЂРѕРІР°РЅР° РЅР° Linux. Р”Р»СЏ Windows РёСЃРїРѕР»СЊР·СѓР№С‚Рµ WSL2 + Docker Desktop, СЌС‚Рѕ РІС‹С…РѕРґРёС‚ Р·Р° СЂР°РјРєРё README.

---

## РЁР°Рі 0. РџРѕРґРіРѕС‚РѕРІРєР° Linux-СЃРµСЂРІРµСЂР°

Р—Р°Р№РґРёС‚Рµ РЅР° СЃРµСЂРІРµСЂ РїРѕ SSH (РёР»Рё РѕС‚РєСЂРѕР№С‚Рµ С‚РµСЂРјРёРЅР°Р») Рё РѕР±РЅРѕРІРёС‚Рµ СЃРёСЃС‚РµРјСѓ:

```bash
sudo apt update
sudo apt upgrade -y
```

РЈСЃС‚Р°РЅРѕРІРёС‚Рµ Р±Р°Р·РѕРІС‹Рµ СѓС‚РёР»РёС‚С‹:

```bash
sudo apt install -y curl git ca-certificates gnupg lsb-release
```

РџСЂРѕРІРµСЂСЊС‚Рµ РёРЅС‚РµСЂРЅРµС‚:

```bash
curl -I https://github.com
```

РћР¶РёРґР°РµРјРѕ: `HTTP/2 200`.

---

## РЁР°Рі 1. РЈСЃС‚Р°РЅРѕРІРєР° Docker

### 1.1. Р”РѕР±Р°РІРёС‚СЊ РѕС„РёС†РёР°Р»СЊРЅС‹Р№ СЂРµРїРѕР·РёС‚РѕСЂРёР№ Docker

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

РќР° Debian Р·Р°РјРµРЅРёС‚Рµ `ubuntu` РЅР° `debian` РІ URL РІС‹С€Рµ.

### 1.2. РЈСЃС‚Р°РЅРѕРІРёС‚СЊ Docker + Compose plugin

```bash
sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
```

### 1.3. РџСЂРѕРІРµСЂРёС‚СЊ

```bash
sudo docker --version
sudo docker compose version
```

РћР¶РёРґР°РµРјРѕ: `Docker version 24.x` Рё `Docker Compose version v2.x`.

### 1.4. (РћРїС†РёРѕРЅР°Р»СЊРЅРѕ) Р Р°Р±РѕС‚Р°С‚СЊ Р±РµР· `sudo`

```bash
sudo usermod -aG docker $USER
newgrp docker
docker ps
```

Р•СЃР»Рё `docker ps` РЅРµ РІС‹РґР°С‘С‚ РѕС€РёР±РєСѓ РїСЂР°РІ вЂ” РІСЃС‘ С…РѕСЂРѕС€Рѕ.

---

## РЁР°Рі 2. РЎРєР°С‡РёРІР°РЅРёРµ РїСЂРѕРµРєС‚Р°

```bash
cd ~
git clone https://github.com/gdepogulyat/nocboard.git
cd nocboard
```

РџСЂРѕРІРµСЂСЊС‚Рµ СЃРѕРґРµСЂР¶РёРјРѕРµ:

```bash
ls -la
```

Р”РѕР»Р¶РЅС‹ СѓРІРёРґРµС‚СЊ `docker-compose.yml`, `README.md`, `.env.example`, РїР°РїРєРё `grafana/`, `scripts/`, `zabbix/`.

---

## РЁР°Рі 3. РќР°СЃС‚СЂРѕР№РєР° `.env`

```bash
cp .env.example .env
nano .env
```

Р—Р°РїРѕР»РЅРёС‚Рµ:

```ini
GRAFANA_PORT=3000
GRAFANA_USER=admin
GRAFANA_PASSWORD=Р’РђРЁ_РЎРР›Р¬РќР«Р™_РџРђР РћР›Р¬

# URL РІР°С€РµРіРѕ Zabbix API. Р’РђР–РќРћ: РїСѓС‚СЊ Р·Р°РєР°РЅС‡РёРІР°РµС‚СЃСЏ РЅР° /api_jsonrpc.php
ZABBIX_URL=http://192.168.1.10/api_jsonrpc.php
ZABBIX_USER=Admin
ZABBIX_PASSWORD=РІР°С€_РїР°СЂРѕР»СЊ_zabbix
```

**РЎРѕРІРµС‚ РїРѕ Р±РµР·РѕРїР°СЃРЅРѕСЃС‚Рё:** Р·Р°РІРµРґРёС‚Рµ РІ Zabbix РѕС‚РґРµР»СЊРЅРѕРіРѕ РїРѕР»СЊР·РѕРІР°С‚РµР»СЏ С‚РѕР»СЊРєРѕ РґР»СЏ С‡С‚РµРЅРёСЏ (СЂРѕР»СЊ Zabbix User) Рё РёСЃРїРѕР»СЊР·СѓР№С‚Рµ РµРіРѕ РІРјРµСЃС‚Рѕ `Admin`.

РЎРѕС…СЂР°РЅРёС‚Рµ: `Ctrl+O` в†’ Enter в†’ `Ctrl+X`.

---

## РЁР°Рі 4. Р—Р°РїСѓСЃРє Grafana

```bash
docker compose up -d
```

РџРµСЂРІС‹Р№ Р·Р°РїСѓСЃРє Р·Р°Р№РјС‘С‚ 1вЂ“3 РјРёРЅСѓС‚С‹: СЃРєР°С‡РёРІР°СЋС‚СЃСЏ РѕР±СЂР°Р·С‹ Рё СЃС‚Р°РІСЏС‚СЃСЏ РїР»Р°РіРёРЅС‹ Zabbix Рё Dynamic Text.

РџСЂРѕРІРµСЂСЊС‚Рµ СЃС‚Р°С‚СѓСЃ:

```bash
docker compose ps
docker compose logs -f grafana
```

Р’ Р»РѕРіР°С… РґРѕР»Р¶РЅРѕ Р±С‹С‚СЊ:

```
logger=plugins.registration ... plugin registered
HTTP Server Listen ... address=0.0.0.0:3000
```

Р’С‹Р№С‚Рё РёР· Р»РѕРіРѕРІ: `Ctrl+C`.

РџСЂРѕРІРµСЂРёС‚СЊ Р»РѕРєР°Р»СЊРЅРѕ:

```bash
curl -I http://localhost:3000
```

РћР¶РёРґР°РµРјРѕ: `HTTP/1.1 302 Found`.

---

## РЁР°Рі 5. РРјРїРѕСЂС‚ С€Р°Р±Р»РѕРЅР° РІ Zabbix Рё Р»РёРЅРєРѕРІРєР°

> вљ пёЏ **РљР РРўРР§РќРћ:** Р±РµР· Р»РёРЅРєРѕРІРєРё С€Р°Р±Р»РѕРЅР° РґР°РЅРЅС‹Рµ СЃ СЃРµРЅСЃРѕСЂРѕРІ РЅРµ Р±СѓРґСѓС‚ СЃРѕР±РёСЂР°С‚СЊСЃСЏ. РЁР°Р±Р»РѕРЅ `Custom Hardware and Tile Status` РЅРµ СЃРѕРґРµСЂР¶РёС‚ items РґР»СЏ CPU utilization, Memory utilization, Space: Used, in % вЂ” СЌС‚Рё РґР°РЅРЅС‹Рµ РїСЂРёС…РѕРґСЏС‚ РёР· СЃС‚Р°РЅРґР°СЂС‚РЅС‹С… С€Р°Р±Р»РѕРЅРѕРІ `Windows by Zabbix agent` Рё `Linux by Zabbix agent`.

### 5.1. РРјРїРѕСЂС‚ С€Р°Р±Р»РѕРЅР°

1. РћС‚РєСЂРѕР№С‚Рµ РІРµР±-РёРЅС‚РµСЂС„РµР№СЃ Zabbix (РЅР°РїСЂРёРјРµСЂ, `http://192.168.1.10`).
2. **Data collection в†’ Templates в†’ Import**.
3. Р—Р°РіСЂСѓР·РёС‚Рµ С„Р°Р№Р» `zabbix/zabbix_hw_template.yaml` РёР· РїР°РїРєРё РїСЂРѕРµРєС‚Р°.
4. РџРѕСЃС‚Р°РІСЊС‚Рµ РіР°Р»РѕС‡РєРё **Update existing** Рё **Delete missing**.
5. РќР°Р¶РјРёС‚Рµ **Import**.

Р’ СЃРїРёСЃРєРµ РїРѕСЏРІРёС‚СЃСЏ С€Р°Р±Р»РѕРЅ `Custom Hardware and Tile Status`.

### 5.2. Р›РёРЅРєРѕРІРєР° СЃ СЃС‚Р°РЅРґР°СЂС‚РЅС‹РјРё С€Р°Р±Р»РѕРЅР°РјРё

Р§С‚РѕР±С‹ РїСЂРё СЃРѕР·РґР°РЅРёРё С…РѕСЃС‚Р° РЅР°С€ С€Р°Р±Р»РѕРЅ РїРѕРґС‚СЏРіРёРІР°Р»СЃСЏ Р°РІС‚РѕРјР°С‚РёС‡РµСЃРєРё, РїСЂРёРІСЏР¶РёС‚Рµ РµРіРѕ Рє СЃС‚Р°РЅРґР°СЂС‚РЅС‹Рј:

1. **Data collection в†’ Templates в†’ `Windows by Zabbix agent` в†’ Linked templates в†’ Link в†’ РІС‹Р±РµСЂРёС‚Рµ `Custom Hardware and Tile Status` в†’ Update**.
2. РўРѕ Р¶Рµ СЃР°РјРѕРµ РґР»СЏ **`Linux by Zabbix agent`**.

РџРѕСЃР»Рµ СЌС‚РѕРіРѕ РїСЂРё РґРѕР±Р°РІР»РµРЅРёРё РЅРѕРІРѕРіРѕ С…РѕСЃС‚Р° СЃ С€Р°Р±Р»РѕРЅРѕРј `Windows by Zabbix agent` (РёР»Рё `Linux by Zabbix agent`) С€Р°Р±Р»РѕРЅ `Custom Hardware and Tile Status` РїРѕРґРєР»СЋС‡РёС‚СЃСЏ Р°РІС‚РѕРјР°С‚РёС‡РµСЃРєРё вЂ” РЅРµ РЅСѓР¶РЅРѕ Р±СѓРґРµС‚ РґРµР»Р°С‚СЊ СЌС‚Рѕ РІСЂСѓС‡РЅСѓСЋ.

### 5.3. РЈРІРµР»РёС‡РёС‚СЊ С‚Р°Р№РјР°СѓС‚ Р°РіРµРЅС‚Р°

**Administration в†’ General в†’ Other в†’ Timeouts в†’ Zabbix agent** в†’ СѓСЃС‚Р°РЅРѕРІРёС‚СЊ **30s** в†’ Update.

Р‘РµР· СѓРІРµР»РёС‡РµРЅРёСЏ С‚Р°Р№РјР°СѓС‚Р° `UserParameter` СЃРѕ СЃР»РѕР¶РЅС‹РјРё СЃРєСЂРёРїС‚Р°РјРё (LibreHardwareMonitorLib) Р±СѓРґРµС‚ РѕР±СЂС‹РІР°С‚СЊСЃСЏ, Рё РІРјРµСЃС‚Рѕ СЂРµР°Р»СЊРЅС‹С… Р·РЅР°С‡РµРЅРёР№ РІС‹ РїРѕР»СѓС‡РёС‚Рµ РѕС€РёР±РєСѓ `Timeout while executing a shell script`.

### 5.4. РЈРІРµР»РёС‡РёС‚СЊ С‚Р°Р№РјР°СѓС‚ СЃРµСЂРІРµСЂР° (РµСЃР»Рё Zabbix РІ Docker)

Р•СЃР»Рё РІР°С€ Zabbix-СЃРµСЂРІРµСЂ СЂР°Р±РѕС‚Р°РµС‚ РІ Docker (РєР°Рє РІ СЌС‚РѕРј РїСЂРѕРµРєС‚Рµ), РЅСѓР¶РЅРѕ С‚Р°РєР¶Рµ СѓРІРµР»РёС‡РёС‚СЊ С‚Р°Р№РјР°СѓС‚ РІРЅСѓС‚СЂРё РєРѕРЅС‚РµР№РЅРµСЂР°:

```bash
sudo docker exec zabbix7-zabbix-server-1 sed -i 's/^# Timeout=.*/Timeout=30/' /etc/zabbix/zabbix_server.conf
sudo docker restart zabbix7-zabbix-server-1
```

РџСЂРѕРІРµСЂСЊС‚Рµ:

```bash
sudo docker exec zabbix7-zabbix-server-1 grep -E "^Timeout=" /etc/zabbix/zabbix_server.conf
```

Р”РѕР»Р¶РЅРѕ РІС‹РІРµСЃС‚Рё `Timeout=30`.

Р•СЃР»Рё РёРјСЏ РєРѕРЅС‚РµР№РЅРµСЂР° РґСЂСѓРіРѕРµ вЂ” РїРѕСЃРјРѕС‚СЂРёС‚Рµ СЃРїРёСЃРѕРє:

```bash
sudo docker ps | grep -i zabbix
```

РСЃРїРѕР»СЊР·СѓР№С‚Рµ РёРјСЏ РёР· РєРѕР»РѕРЅРєРё `NAMES` РІРјРµСЃС‚Рѕ `zabbix7-zabbix-server-1`.

---

## РЁР°Рі 6. РЈСЃС‚Р°РЅРѕРІРєР° СЃРµРЅСЃРѕСЂРѕРІ РЅР° Windows-С…РѕСЃС‚С‹

РќР° РєР°Р¶РґРѕРј Windows-С…РѕСЃС‚Рµ, Р·Р° РєРѕС‚РѕСЂС‹Рј РЅСѓР¶РЅРѕ РЅР°Р±Р»СЋРґР°С‚СЊ:

1. РЈР±РµРґРёС‚РµСЃСЊ, С‡С‚Рѕ СѓСЃС‚Р°РЅРѕРІР»РµРЅ Zabbix Agent (`C:\Program Files\Zabbix Agent\` РёР»Рё `Zabbix Agent 2\`).
2. РЎРєР°С‡Р°Р№С‚Рµ `scripts/windows/setup_lhm.ps1` Рё РїРѕР»РѕР¶РёС‚Рµ РЅР° Р Р°Р±РѕС‡РёР№ СЃС‚РѕР».
3. РћС‚РєСЂРѕР№С‚Рµ **PowerShell РѕС‚ РёРјРµРЅРё РђРґРјРёРЅРёСЃС‚СЂР°С‚РѕСЂР°** (РџСѓСЃРє в†’ `PowerShell` в†’ РџРљРњ в†’ Р—Р°РїСѓСЃРє РѕС‚ РёРјРµРЅРё Р°РґРјРёРЅРёСЃС‚СЂР°С‚РѕСЂР°).
4. Р’С‹РїРѕР»РЅРёС‚Рµ:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\Desktop\setup_lhm.ps1"
```

### Р§С‚Рѕ РґРµР»Р°РµС‚ СЃРєСЂРёРїС‚

- РЎРєР°С‡РёРІР°РµС‚ `LibreHardwareMonitorLib` Рё РґСЂР°Р№РІРµСЂ `PawnIO` СЃ GitHub РІ РїР°РїРєСѓ Р°РіРµРЅС‚Р° (Р±РµР· СѓСЃС‚Р°РЅРѕРІРєРё РІ СЃРёСЃС‚РµРјСѓ).
- РЎРѕР·РґР°С‘С‚ `C:\Program Files\Zabbix Agent\scripts\get_hw.ps1` вЂ” СЃРєСЂРёРїС‚ СЃР±РѕСЂР° С‚РµР»РµРјРµС‚СЂРёРё.
- Р”РѕРїРёСЃС‹РІР°РµС‚ РІ `zabbix_agentd.conf` С‚СЂРё `UserParameter` Рё `Timeout=30`:
  - `custom.cpu.temp` вЂ” С‚РµРјРїРµСЂР°С‚СѓСЂР° CPU (С‡РµСЂРµР· LHM).
  - `custom.disk.discovery` вЂ” discovery rule РґР»СЏ РґРёСЃРєРѕРІ (РІРѕР·РІСЂР°С‰Р°РµС‚ JSON СЃ РёРјРµРЅР°РјРё `System SSD`, `SSD`, `HDD 1`, etc.).
  - `custom.disk.health[*]` вЂ” Р·РґРѕСЂРѕРІСЊРµ РєРѕРЅРєСЂРµС‚РЅРѕРіРѕ РґРёСЃРєР° РїРѕ РёРЅРґРµРєСЃСѓ.
- РћС‚РєСЂС‹РІР°РµС‚ РїРѕСЂС‚ `10050` РІ Windows Firewall.
- РџРµСЂРµР·Р°РїСѓСЃРєР°РµС‚ СЃР»СѓР¶Р±Сѓ Р°РіРµРЅС‚Р°.
- Р’С‹РІРѕРґРёС‚ С‚РµСЃС‚РѕРІС‹Рµ Р·РЅР°С‡РµРЅРёСЏ С‚РµРјРїРµСЂР°С‚СѓСЂС‹ Рё Р·РґРѕСЂРѕРІСЊСЏ РґРёСЃРєРѕРІ.

Р¤Р°Р№Р» `setup_lhm.ps1` СЃ Р Р°Р±РѕС‡РµРіРѕ СЃС‚РѕР»Р° РјРѕР¶РЅРѕ СѓРґР°Р»РёС‚СЊ.

### РљРѕРґС‹ СЃРѕСЃС‚РѕСЏРЅРёР№ РґРёСЃРєРѕРІ

РЎРєСЂРёРїС‚ РІРѕР·РІСЂР°С‰Р°РµС‚ С‡РёСЃР»РѕРІС‹Рµ РєРѕРґС‹:

| РљРѕРґ | Р—РЅР°С‡РµРЅРёРµ | РљРѕРіРґР° |
|-----|----------|-------|
| `0вЂ“100` | РџСЂРѕС†РµРЅС‚ Р·РґРѕСЂРѕРІСЊСЏ SSD | LHM РІРёРґРёС‚ СЃРµРЅСЃРѕСЂ `Life` / `Available Spare` / `Percentage Used` |
| `101` | **Good** | HDD Р±РµР· РѕС€РёР±РѕРє SMART / SSD Р±РµР· СЃРµРЅСЃРѕСЂР°, РЅРѕ SMART OK |
| `102` | **Bad** | РљСЂРёС‚РёС‡РµСЃРєРёРµ РѕС€РёР±РєРё SMART: `Offline Uncorrectable > 0`, `Reallocated Sector Count` РЅРёР¶Рµ threshold, `FAILING_NOW` |
| `103` | **Unideal** | РџСЂРµРґСѓРїСЂРµР¶РґРµРЅРёСЏ SMART: `Reallocated Sector Count > 0`, `Pending Sectors > 0`, `Uncorrectable ECC Errors > 0`, `Load/Unload Cycles > 100000`, `Seek Error Rate > 0` |

### Discovery rule

РЎРєСЂРёРїС‚ СЃРѕР·РґР°С‘С‚ discovery rule `custom.disk.discovery`, РєРѕС‚РѕСЂР°СЏ РІРѕР·РІСЂР°С‰Р°РµС‚ JSON РІРёРґР°:

```json
{
  "data": [
    {"{#DISKLABEL}": "System SSD", "{#DISKIDX}": "0"},
    {"{#DISKLABEL}": "SSD", "{#DISKIDX}": "1"},
    {"{#DISKLABEL}": "HDD 1", "{#DISKIDX}": "2"}
  ]
}
```

Zabbix Р°РІС‚РѕРјР°С‚РёС‡РµСЃРєРё СЃРѕР·РґР°С‘С‚ item-prototype'С‹ `Disk Health [System SSD]`, `Disk Health [SSD]`, `Disk Health [HDD 1]` СЃ РєР»СЋС‡Р°РјРё `custom.disk.health[0]`, `custom.disk.health[1]`, `custom.disk.health[2]`.

### РџРѕСЃР»Рµ СѓСЃС‚Р°РЅРѕРІРєРё

1. Р’ Zabbix: **Data collection в†’ Hosts в†’ <С…РѕСЃС‚> в†’ Discovery rules в†’ Disk Health в†’ Execute now**.
2. РџРѕРґРѕР¶РґРёС‚Рµ 1вЂ“2 РјРёРЅСѓС‚С‹.
3. **Monitoring в†’ Latest data** в†’ С„РёР»СЊС‚СЂ `Disk Health` в†’ РґРѕР»Р¶РЅС‹ РїРѕСЏРІРёС‚СЊСЃСЏ item'С‹ `Disk Health [System SSD]`, `Disk Health [SSD]`, etc. СЃРѕ Р·РЅР°С‡РµРЅРёСЏРјРё Рё СЃРІРµР¶РёРј `Last check`.

---

## РЁР°Рі 7. РЈСЃС‚Р°РЅРѕРІРєР° СЃРµРЅСЃРѕСЂРѕРІ РЅР° Linux-С…РѕСЃС‚С‹

РќР° РєР°Р¶РґРѕРј Linux-С…РѕСЃС‚Рµ (Ubuntu / Debian):

1. РЎРєРѕРїРёСЂСѓР№С‚Рµ СЃРєСЂРёРїС‚:

```bash
scp scripts/linux/setup_linux_hw.sh user@host:~/setup_linux_hw.sh
```

2. Р—Р°Р№РґРёС‚Рµ РїРѕ SSH Рё Р·Р°РїСѓСЃС‚РёС‚Рµ:

```bash
sudo bash ~/setup_linux_hw.sh
```

### Р§С‚Рѕ РґРµР»Р°РµС‚ СЃРєСЂРёРїС‚

- РЎС‚Р°РІРёС‚ `lm-sensors`, `smartmontools`, `findutils`.
- РЎРѕР·РґР°С‘С‚ `/etc/zabbix/scripts/get_hw.sh` вЂ” СЃРєСЂРёРїС‚ СЃР±РѕСЂР° С‚РµР»РµРјРµС‚СЂРёРё.
- Р”РѕР±Р°РІР»СЏРµС‚ `UserParameter` РІ РєРѕРЅС„РёРі Р°РіРµРЅС‚Р° (`zabbix_agent2.conf` РёР»Рё `zabbix_agentd.conf`).
- Р’С‹РґР°С‘С‚ `zabbix` РїСЂР°РІРѕ РЅР° `smartctl` С‡РµСЂРµР· sudoers (`/etc/sudoers.d/zabbix-smartctl`).
- Р”РѕР±Р°РІР»СЏРµС‚ `zabbix` РІ РіСЂСѓРїРїСѓ `disk` (РґР»СЏ РґРѕСЃС‚СѓРїР° Рє `/sys/class/hwmon`).
- РџРµСЂРµР·Р°РїСѓСЃРєР°РµС‚ СЃР»СѓР¶Р±Сѓ Рё РїРµС‡Р°С‚Р°РµС‚ С‚РµСЃС‚РѕРІС‹Рµ Р·РЅР°С‡РµРЅРёСЏ.

### РћРїСЂРµРґРµР»РµРЅРёРµ СЃРёСЃС‚РµРјРЅРѕРіРѕ РґРёСЃРєР°

РЎРєСЂРёРїС‚ РєРѕСЂСЂРµРєС‚РЅРѕ СЂРµР·РѕР»РІРёС‚ СЃРёСЃС‚РµРјРЅС‹Р№ РґРёСЃРє РґР°Р¶Рµ РїСЂРё LVM/RAID:
- `/dev/mapper/ubuntu--vg-ubuntu--lv` в†’ `dm-0` в†’ slaves в†’ `nvme0n1p3` в†’ `nvme0n1`.
- Р РµР·СѓР»СЊС‚Р°С‚: РјРµС‚РєР° `System SSD` РґР»СЏ prototype'Р°.

### РџРѕСЃР»Рµ СѓСЃС‚Р°РЅРѕРІРєРё

1. Р’ Zabbix: **Data collection в†’ Hosts в†’ <С…РѕСЃС‚> в†’ Discovery rules в†’ Disk Health в†’ Execute now**.
2. РџРѕРґРѕР¶РґРёС‚Рµ 1вЂ“2 РјРёРЅСѓС‚С‹.
3. **Monitoring в†’ Latest data** в†’ С„РёР»СЊС‚СЂ `Disk Health` в†’ РґРѕР»Р¶РЅС‹ РїРѕСЏРІРёС‚СЊСЃСЏ item'С‹.

---

## РЁР°Рі 8. Р”РѕР±Р°РІР»РµРЅРёРµ С…РѕСЃС‚РѕРІ РІ Zabbix

РџР°РЅРµР»СЊ СЂР°Р±РѕС‚Р°РµС‚ РїРѕ РїР°СЃСЃРёРІРЅРѕР№ СЃС…РµРјРµ: СЃРµСЂРІРµСЂ Zabbix РѕРїСЂР°С€РёРІР°РµС‚ Р°РіРµРЅС‚ РїРѕ РїРѕСЂС‚Сѓ `10050`. РЎРѕР·РґР°Р№С‚Рµ СѓР·РµР» СЃРµС‚Рё РІ СЂР°Р·РґРµР»Рµ **Data collection в†’ Hosts в†’ Create host**.

### РћСЃРЅРѕРІРЅС‹Рµ РїР°СЂР°РјРµС‚СЂС‹

- **Host name**: РґРѕР»Р¶РµРЅ СЃС‚СЂРѕРіРѕ (СЃ СѓС‡С‘С‚РѕРј СЂРµРіРёСЃС‚СЂР°) СЃРѕРІРїР°РґР°С‚СЊ СЃ `Hostname=` РІ РєРѕРЅС„РёРіРµ Р°РіРµРЅС‚Р° РЅР° С†РµР»РµРІРѕР№ РјР°С€РёРЅРµ.
- **Templates**: РІС‹Р±РµСЂРёС‚Рµ `Windows by Zabbix agent` РґР»СЏ Windows РёР»Рё `Linux by Zabbix agent` РґР»СЏ Linux. РЁР°Р±Р»РѕРЅ `Custom Hardware and Tile Status` РїРѕРґС‚СЏРЅРµС‚СЃСЏ Р°РІС‚РѕРјР°С‚РёС‡РµСЃРєРё Р±Р»Р°РіРѕРґР°СЂСЏ Р»РёРЅРєРѕРІРєРµ РёР· РЁР°РіР° 5.
- **Host groups**: СѓРєР°Р¶РёС‚Рµ РЅСѓР¶РЅСѓСЋ РіСЂСѓРїРїСѓ (`Windows servers` РёР»Рё `Linux servers`).

### Р’Р°СЂРёР°РЅС‚ Рђ: РҐРѕСЃС‚ РІ Р»РѕРєР°Р»СЊРЅРѕР№ СЃРµС‚Рё

Р’ Р±Р»РѕРєРµ **Interfaces** РІС‹Р±РµСЂРёС‚Рµ **Add в†’ Agent**, РІРїРёС€РёС‚Рµ Р»РѕРєР°Р»СЊРЅС‹Р№ IP РјР°С€РёРЅС‹ Рё РїРѕСЂС‚ `10050`.

Р’ С„Р°Р№Р»Рµ `zabbix_agentd.conf` РЅР° С…РѕСЃС‚Рµ СѓРєР°Р¶РёС‚Рµ Р»РѕРєР°Р»СЊРЅС‹Р№ IP Zabbix-СЃРµСЂРІРµСЂР° РІ РїР°СЂР°РјРµС‚СЂРµ `Server=`.

### Р’Р°СЂРёР°РЅС‚ Р‘: РЈРґР°Р»С‘РЅРЅС‹Р№ С…РѕСЃС‚ Р·Р° СЂРѕСѓС‚РµСЂРѕРј (MikroTik)

Р’ Zabbix (**Interfaces в†’ Agent**): СѓРєР°Р¶РёС‚Рµ Р±РµР»С‹Р№ IP РѕР±СЉРµРєС‚Р° Рё РїРѕСЂС‚ `10050`.

РќР° РєР»РёРµРЅС‚Рµ (`zabbix_agentd.conf`): РїСЂРѕРїРёС€РёС‚Рµ Р±РµР»С‹Р№ IP Zabbix-СЃРµСЂРІРµСЂР° РІ СЃС‚СЂРѕРєРµ `Server=` Рё РїРµСЂРµР·Р°РїСѓСЃС‚РёС‚Рµ СЃР»СѓР¶Р±Сѓ Р°РіРµРЅС‚Р°.

РќР° MikroTik (New Terminal): РїСЂРѕР±СЂРѕСЃСЊС‚Рµ РїРѕСЂС‚ `10050` (TCP) РЅР° Р»РѕРєР°Р»СЊРЅС‹Р№ IP РєРѕРјРїСЊСЋС‚РµСЂР°, СЂР°Р·СЂРµС€РёРІ РґРѕСЃС‚СѓРї С‚РѕР»СЊРєРѕ СЃ IP РІР°С€РµРіРѕ Zabbix-СЃРµСЂРІРµСЂР°:

```
/ip firewall nat add chain=dstnat protocol=tcp dst-address=Р’РќР•РЁРќРР™_IP_Р РћРЈРўР•Р Рђ dst-port=10050 src-address=IP_ZABBIX_РЎР•Р Р’Р•Р Рђ action=dst-nat to-addresses=Р›РћРљРђР›Р¬РќР«Р™_IP_РџРљ to-ports=10050 comment="zabbix"
/ip firewall filter add chain=forward protocol=tcp dst-address=Р›РћРљРђР›Р¬РќР«Р™_IP_РџРљ dst-port=10050 src-address=IP_ZABBIX_РЎР•Р Р’Р•Р Рђ connection-nat-state=dstnat action=accept place-before=0 comment="zabbix"
```

(Р РµРєРѕРјРµРЅРґСѓРµС‚СЃСЏ Р·Р°РєСЂРµРїРёС‚СЊ Р»РѕРєР°Р»СЊРЅС‹Р№ Р°РґСЂРµСЃ РџРљ РІ **IP в†’ DHCP Server в†’ Leases в†’ Make Static**).

---

## РЁР°Рі 9. РћС‚РєСЂС‹С‚РёРµ РґР°С€Р±РѕСЂРґР°

РћС‚РєСЂРѕР№С‚Рµ РІ Р±СЂР°СѓР·РµСЂРµ:

```
http://IP_Р’РђРЁР•Р“Рћ_РЎР•Р Р’Р•Р Рђ:3000
```

- **Р›РѕРіРёРЅ**: `admin`
- **РџР°СЂРѕР»СЊ**: С‚РѕС‚, С‡С‚Рѕ РІ `.env` (`GRAFANA_PASSWORD`)

Р”Р°С€Р±РѕСЂРґ NocBoard СѓР¶Рµ РґРѕР»Р¶РµРЅ Р±С‹С‚СЊ РІ СЃРїРёСЃРєРµ (**Provisioned в†’ Dashboards**). РџСЂСЏРјР°СЏ СЃСЃС‹Р»РєР° РІ kiosk-СЂРµР¶РёРјРµ:

```
http://IP_Р’РђРЁР•Р“Рћ_РЎР•Р Р’Р•Р Рђ:3000/d/nocboard?refresh=10s&kiosk
```

UID РґР°С€Р±РѕСЂРґР° вЂ” `nocboard`, РїРѕСЌС‚РѕРјСѓ РїСѓС‚СЊ `/d/nocboard`.

Р”Р»СЏ РўР’/РєРёРѕСЃРєР° РѕС‚Р»РёС‡РЅРѕ СЂР°Р±РѕС‚Р°РµС‚ Chromium РІ `--kiosk`.

---

## рџ”§ РљР°Рє СЂР°Р±РѕС‚Р°РµС‚ С†РІРµС‚РѕРІР°СЏ РёРЅРґРёРєР°С†РёСЏ

### РџСЂРёРѕСЂРёС‚РµС‚ РґР°С‚С‡РёРєРѕРІ

Р”Р°С€Р±РѕСЂРґ РёСЃРїРѕР»СЊР·СѓРµС‚ **РґРІР° РёСЃС‚РѕС‡РЅРёРєР°** РґР°РЅРЅС‹С… Рѕ Р·РґРѕСЂРѕРІСЊРµ РґРёСЃРєРѕРІ:

1. **РќР°С€ prototype** (`Disk Health [System SSD]`, `Disk Health [SSD]`, etc.) вЂ” РІ РїСЂРёРѕСЂРёС‚РµС‚Рµ. Р”Р°С‘С‚ РёРјРµРЅРѕРІР°РЅРЅС‹Рµ РґРёСЃРєРё СЃ РїСЂРѕС†РµРЅС‚Р°РјРё Р·РґРѕСЂРѕРІСЊСЏ.
2. **РЎС‚Р°РЅРґР°СЂС‚РЅС‹Р№ Windows-С€Р°Р±Р»РѕРЅ** (`Disk Health` Р±РµР· СЃРєРѕР±РѕРє) вЂ” fallback. РСЃРїРѕР»СЊР·СѓРµС‚СЃСЏ, РµСЃР»Рё РЅР°С€ prototype РЅРµ РѕРїСЂРѕСЃРёР»СЃСЏ (С‚Р°Р№РјР°СѓС‚, СЃРєСЂРёРїС‚ РЅРµ СѓСЃС‚Р°РЅРѕРІР»РµРЅ).

Р•СЃР»Рё РЅР°С€ prototype РѕРїСЂРѕСЃРёР»СЃСЏ вЂ” СЂРёСЃСѓРµС‚СЃСЏ `System SSD: Good, Life: 100% | HDD 1: Good`. Р•СЃР»Рё РЅРµС‚ вЂ” fallback `Disk: Good`.

### РџСЂР°РІРёР»Р° РѕРєСЂР°СЃРєРё РєР°СЂС‚РѕС‡РєРё

| РЈСЃР»РѕРІРёРµ | Р¦РІРµС‚ | РђР»РµСЂС‚ |
|---------|------|-------|
| РҐРѕСЃС‚ offline (`Zabbix agent availability = 0`) | вљ« РЎРµСЂС‹Р№ | `РќР• Р’ РЎР•РўР` |
| `CPU Temp > 85В°C` | рџ”ґ РљСЂР°СЃРЅС‹Р№ | `РџР•Р Р•Р“Р Р•Р’ CPU: 87.5В°C` |
| **РЎРёСЃС‚РµРјРЅС‹Р№** РґРёСЃРє: `Life < 10%` РёР»Рё РєРѕРґ `102` (Bad) | рџ”ґ РљСЂР°СЃРЅС‹Р№ | `Р’Р«РЎРћРљРР™ РР—РќРћРЎ Р”РРЎРљРђ (System SSD): 9%` РёР»Рё `Р”РРЎРљ Р’Р«РҐРћР”РРў РР— РЎРўР РћРЇ (System SSD)` |
| `CPU > 90%` | рџџ  РћСЂР°РЅР¶РµРІС‹Р№ | `Р’Р«РЎРћРљРђРЇ РќРђР“Р РЈР—РљРђ CPU: 95%` |
| `RAM > 90%` | рџџ  РћСЂР°РЅР¶РµРІС‹Р№ | `Р—РђРќРЇРўРћ РћР—РЈ: 97%` |
| РЎРІРѕР±РѕРґРЅРѕРµ РјРµСЃС‚Рѕ РЅР° `C:` РёР»Рё `/` в‰¤ 5% | рџџ  РћСЂР°РЅР¶РµРІС‹Р№ | `РњРђР›Рћ РњР•РЎРўРђ (C:): 2%` |
| Р’СЃС‘ РІ РЅРѕСЂРјРµ | рџџў Р—РµР»С‘РЅС‹Р№ | вЂ” |

**Р’Р°Р¶РЅРѕ:** РєСЂР°СЃРЅС‹Р№ С†РІРµС‚ СЃСЂР°Р±Р°С‚С‹РІР°РµС‚ **С‚РѕР»СЊРєРѕ РїСЂРё РёР·РЅРѕСЃРµ СЃРёСЃС‚РµРјРЅРѕРіРѕ РґРёСЃРєР°**. Р•СЃР»Рё РёР·РЅРѕС€РµРЅ РЅРµ-СЃРёСЃС‚РµРјРЅС‹Р№ РґРёСЃРє (РЅР°РїСЂРёРјРµСЂ, `SSD: Bad, Life: 9%`), РєР°СЂС‚РѕС‡РєР° РѕСЃС‚Р°С‘С‚СЃСЏ Р·РµР»С‘РЅРѕР№ вЂ” Р°Р»РµСЂС‚ РѕС‚РѕР±СЂР°Р¶Р°РµС‚СЃСЏ С‚РѕР»СЊРєРѕ РІ СЃС‚СЂРѕРєРµ SMART.

---

## рџ“Љ РљРѕРґС‹ СЃРѕСЃС‚РѕСЏРЅРёР№ РґРёСЃРєРѕРІ

| РљРѕРґ | Р—РЅР°С‡РµРЅРёРµ | РћС‚РѕР±СЂР°Р¶РµРЅРёРµ |
|-----|----------|-------------|
| `0вЂ“9` | РљСЂРёС‚РёС‡РµСЃРєРёР№ РёР·РЅРѕСЃ | `Bad` + РєСЂР°СЃРЅС‹Р№ Р°Р»РµСЂС‚ (РµСЃР»Рё СЃРёСЃС‚РµРјРЅС‹Р№) |
| `10вЂ“49` | РЎСЂРµРґРЅРёР№ РёР·РЅРѕСЃ | `Unideal` |
| `50вЂ“100` | РҐРѕСЂРѕС€РµРµ СЃРѕСЃС‚РѕСЏРЅРёРµ | `Good, Life: X%` |
| `101` | SMART OK Р±РµР· РѕС€РёР±РѕРє | `Good` |
| `102` | SMART FAIL / РєСЂРёС‚РёС‡РµСЃРєРёРµ РѕС€РёР±РєРё | `Bad` + РєСЂР°СЃРЅС‹Р№ Р°Р»РµСЂС‚ (РµСЃР»Рё СЃРёСЃС‚РµРјРЅС‹Р№) |
| `103` | SMART СЃ РїСЂРµРґСѓРїСЂРµР¶РґРµРЅРёСЏРјРё | `Unideal` |

---

## рџ”§ РљР°Рє РїРѕРјРµРЅСЏС‚СЊ РїРѕСЂРѕРіРё

РџРѕСЂРѕРіРё Р¶РёРІСѓС‚ РІ JavaScript-РєРѕРґРµ РїР°РЅРµР»Рё, Р° РЅРµ РІ threshold'Р°С… Grafana. РњРµРЅСЏСЋС‚СЃСЏ РїСЂСЏРјРѕ РІ UI:

1. РћС‚РєСЂС‹С‚СЊ РґР°С€Р±РѕСЂРґ в†’ **Edit** РїР°РЅРµР»Рё в†’ РІРєР»Р°РґРєР° **Options** в†’ РїРѕР»Рµ **Helpers / JS**.
2. РќР°Р№С‚Рё СЃС‚СЂРѕРєРё:

```javascript
const isOverheat = h.temp !== null && h.temp > 85;
const isHighCpu  = h.cpu  !== null && h.cpu  > 90;
const isHighRam  = h.ram  !== null && h.ram  > 90;
// Рё РІ С†РёРєР»Рµ:
if (free <= 5 && (fs === '/' || fs === 'C:')) { alerts.push('РњРђР›Рћ РњР•РЎРўРђ (' + fs + '): ' + free + '%'); ... }
```

3. РџРѕРјРµРЅСЏС‚СЊ С‡РёСЃР»Р° РЅР° СЃРІРѕРё.
4. **Save dashboard**.

вљ пёЏ РџСЂР°РІРєРё С‡РµСЂРµР· UI СЃРѕС…СЂР°РЅСЏСЋС‚СЃСЏ РІ Р‘Р” Grafana. Р§С‚РѕР±С‹ РѕРЅРё РїРµСЂРµР¶РёР»Рё РїРµСЂРµСЃРѕР·РґР°РЅРёРµ РєРѕРЅС‚РµР№РЅРµСЂР° (`docker compose down -v`), СЌРєСЃРїРѕСЂС‚РёСЂСѓР№С‚Рµ РґР°С€Р±РѕСЂРґ (**Share в†’ Export в†’ Save to file**) Рё РѕР±РЅРѕРІРёС‚Рµ `grafana/provisioning/dashboards/nocboard.json`.

---

## рџ“‚ РЎС‚СЂСѓРєС‚СѓСЂР° РїСЂРѕРµРєС‚Р°

```
nocboard/
 в”њв”Ђв”Ђ .env.example
 в”њв”Ђв”Ђ .gitignore
 в”њв”Ђв”Ђ docker-compose.yml
 в”њв”Ђв”Ђ README.md
 в”њв”Ђв”Ђ grafana/
 в”‚   в””в”Ђв”Ђ provisioning/
 в”‚       в”њв”Ђв”Ђ datasources/zabbix.yaml
 в”‚       в””в”Ђв”Ђ dashboards/
 в”‚           в”њв”Ђв”Ђ provider.yaml
 в”‚           в””в”Ђв”Ђ nocboard.json
 в”њв”Ђв”Ђ scripts/
 в”‚   в”њв”Ђв”Ђ windows/setup_lhm.ps1
 в”‚   в””в”Ђв”Ђ linux/setup_linux_hw.sh
 в””в”Ђв”Ђ zabbix/
     в””в”Ђв”Ђ zabbix_hw_template.yaml
```

---

## рџ©є РЈСЃС‚СЂР°РЅРµРЅРёРµ РЅРµРїРѕР»Р°РґРѕРє

### Р”Р°С€Р±РѕСЂРґ РЅРµ РїРѕСЏРІРёР»СЃСЏ РІ СЃРїРёСЃРєРµ

```bash
docker compose logs grafana | grep -i provision
```

РџСЂРѕРІРµСЂСЊС‚Рµ, С‡С‚Рѕ РїСѓС‚Рё РІ `provider.yaml` (`/etc/grafana/provisioning/dashboards`) СЂРµР°Р»СЊРЅРѕ СЃРјРѕРЅС‚РёСЂРѕРІР°РЅС‹.

### Р’СЃРµ С…РѕСЃС‚С‹ В«OFFLINEВ» РёР»Рё РґР°С€Р±РѕСЂРґ РїСѓСЃС‚РѕР№

Grafana в†’ **Connections в†’ Data sources в†’ Zabbix в†’ Save & test**. РЈР±РµРґРёС‚РµСЃСЊ, С‡С‚Рѕ `ZABBIX_URL` Р·Р°РєР°РЅС‡РёРІР°РµС‚СЃСЏ РЅР° `/api_jsonrpc.php` Рё Zabbix API РґРѕСЃС‚СѓРїРµРЅ СЃ СЃРµСЂРІРµСЂР° Grafana:

```bash
curl -I $ZABBIX_URL
```

### РўРµРјРїРµСЂР°С‚СѓСЂР°/РґРёСЃРє РїРѕРєР°Р·С‹РІР°СЋС‚ `-1` РёР»Рё РїСѓСЃС‚С‹Рµ Р·РЅР°С‡РµРЅРёСЏ

**Windows:**
- РџСЂРѕРІРµСЂСЊС‚Рµ, С‡С‚Рѕ DLL Р»РµР¶РёС‚ РІ `C:\Program Files\Zabbix Agent\scripts\LibreHardwareMonitorLib.dll`.
- Р—Р°РїСѓСЃС‚РёС‚Рµ РІСЂСѓС‡РЅСѓСЋ: `& "C:\Program Files\Zabbix Agent\zabbix_agentd.exe" -c "C:\Program Files\Zabbix Agent\zabbix_agentd.conf" -t custom.cpu.temp`.
- РЈР±РµРґРёС‚РµСЃСЊ, С‡С‚Рѕ РІ Zabbix **Timeout** РґР»СЏ Р°РіРµРЅС‚Р° = `30s` (Administration в†’ General в†’ Other в†’ Timeouts).
- РЈР±РµРґРёС‚РµСЃСЊ, С‡С‚Рѕ РІ `zabbix_server.conf` (РІ Docker-РєРѕРЅС‚РµР№РЅРµСЂРµ) С‚РѕР¶Рµ `Timeout=30`.

**Linux:**
- `sudo /etc/zabbix/scripts/get_hw.sh temp` Рё `sudo /etc/zabbix/scripts/get_hw.sh disk nvme0n1`.
- РЈР±РµРґРёС‚РµСЃСЊ, С‡С‚Рѕ `zabbix` РІ РіСЂСѓРїРїРµ `disk`: `id zabbix`.
- РџСЂРѕРІРµСЂСЊС‚Рµ sudoers: `sudo -u zabbix sudo -n smartctl -x /dev/nvme0n1`.

### Prototype'С‹ РЅРµ СЃРѕР·РґР°Р»РёСЃСЊ (РЅРµС‚ `Disk Health [System SSD]`)

1. **Data collection в†’ Hosts в†’ <С…РѕСЃС‚> в†’ Discovery rules в†’ Disk Health в†’ Execute now**.
2. РџРѕРґРѕР¶РґРёС‚Рµ 1вЂ“2 РјРёРЅСѓС‚С‹.
3. РџСЂРѕРІРµСЂСЊС‚Рµ **Monitoring в†’ Latest data** в†’ С„РёР»СЊС‚СЂ `Disk Health`.

Р•СЃР»Рё item'С‹ РЅРµ РїРѕСЏРІРёР»РёСЃСЊ вЂ” РїСЂРѕРІРµСЂСЊС‚Рµ, С‡С‚Рѕ С€Р°Р±Р»РѕРЅ `Custom Hardware and Tile Status` РїСЂРёРІСЏР·Р°РЅ Рє С…РѕСЃС‚Сѓ (**Hosts в†’ <С…РѕСЃС‚> в†’ Templates**).

### SMART С‚Рѕ РїРѕСЏРІР»СЏРµС‚СЃСЏ, С‚Рѕ РёСЃС‡РµР·Р°РµС‚ РЅР° РєР°СЂС‚РѕС‡РєРµ

Р­С‚Рѕ С‚Р°Р№РјР°СѓС‚ РїСЂРё С…РѕР»РѕРґРЅРѕРј РєСЌС€Рµ LHM. Р РµС€РµРЅРёРµ:

```powershell
# РќР° РїСЂРѕР±Р»РµРјРЅРѕРј С…РѕСЃС‚Рµ вЂ” СѓРІРµР»РёС‡РёС‚СЊ TTL РєСЌС€Р° РґРѕ 360 СЃРµРє
(Get-Content "C:\Program Files\Zabbix Agent\scripts\get_hw.ps1") -replace '\-lt 120','-lt 360' | Set-Content "C:\Program Files\Zabbix Agent\scripts\get_hw.ps1"
Remove-Item "C:\Program Files\Zabbix Agent\scripts\hw_cache.json" -Force -ErrorAction SilentlyContinue
Restart-Service "Zabbix Agent*"
```

Р СѓРІРµР»РёС‡РёС‚СЊ `delay` discovery rule СЃ `10m` РґРѕ `30m` РІ Zabbix (СЂРµР¶Рµ РїРµСЂРµСЃРѕР·РґР°РІР°С‚СЊ prototype'С‹ = РјРµРЅСЊС€Рµ С…РѕР»РѕРґРЅС‹С… СЃС‚Р°СЂС‚РѕРІ).

### РќР° РєР°СЂС‚РѕС‡РєРµ `SMART (C:): Good` РІРјРµСЃС‚Рѕ `System SSD: Good, Life: 100%`

Р­С‚Рѕ fallback РЅР° СЃС‚Р°РЅРґР°СЂС‚РЅС‹Р№ Windows-С€Р°Р±Р»РѕРЅРЅС‹Р№ item `Disk Health` вЂ” Р·РЅР°С‡РёС‚ РЅР°С€ prototype РЅРµ РѕРїСЂРѕСЃРёР»СЃСЏ. РџСЂРёС‡РёРЅС‹ Рё СЂРµС€РµРЅРёСЏ:

- **РўР°Р№РјР°СѓС‚**: СѓРІРµР»РёС‡СЊС‚Рµ `Timeout` РґРѕ `30` РІ `zabbix_agentd.conf` РЅР° С…РѕСЃС‚Рµ Рё РІ `zabbix_server.conf` РЅР° СЃРµСЂРІРµСЂРµ.
- **РЎС‚Р°СЂС‹Р№ СЃРєСЂРёРїС‚**: РїРµСЂРµСѓСЃС‚Р°РЅРѕРІРёС‚Рµ `setup_lhm.ps1` (РІРµСЂСЃРёСЏ СЃ `Timeout=30` Рё TTL РєСЌС€Р° 360 СЃРµРєСѓРЅРґ).
- **РљСЌС€**: СѓРґР°Р»РёС‚Рµ `C:\Program Files\Zabbix Agent\scripts\hw_cache.json` Рё РїРµСЂРµР·Р°РїСѓСЃС‚РёС‚Рµ Р°РіРµРЅС‚.

### `docker compose up -d` СЂСѓРіР°РµС‚СЃСЏ В«port is already allocatedВ»

РџРѕСЂС‚ `3000` Р·Р°РЅСЏС‚. РЎРјРµРЅРёС‚Рµ `GRAFANA_PORT` РІ `.env`, РЅР°РїСЂРёРјРµСЂ РЅР° `3001`, Рё РїРµСЂРµР·Р°РїСѓСЃС‚РёС‚Рµ.

### РџР»Р°РіРёРЅ Dynamic Text РёР»Рё Zabbix РЅРµ СЃС‚Р°РІРёС‚СЃСЏ

```bash
docker compose down
docker compose up -d
docker compose logs -f grafana | grep -i plugin
```

РРЅРѕРіРґР° РїРѕРјРѕРіР°РµС‚ `docker volume rm nocboard_grafana_data` (РїРѕС‚РµСЂСЏРµС‚Рµ РЅР°СЃС‚СЂРѕР№РєРё Р‘Р” Grafana).

---

## рџ’– РџРѕРґРґРµСЂР¶Р°С‚СЊ РїСЂРѕРµРєС‚

NocBoard вЂ” Р±РµСЃРїР»Р°С‚РЅС‹Р№ open-source-РїСЂРѕРµРєС‚. Р•СЃР»Рё РѕРЅ РїРѕРјРѕРіР°РµС‚ РІР°Рј РІ СЂР°Р±РѕС‚Рµ Рё РІС‹ С…РѕС‚РёС‚Рµ РѕС‚Р±Р»Р°РіРѕРґР°СЂРёС‚СЊ Р°РІС‚РѕСЂР° вЂ” СЃРґРµР»Р°Р№С‚Рµ РґРѕР±СЂРѕРІРѕР»СЊРЅС‹Р№ РґРѕРЅР°С‚. Р­С‚Рѕ Р»СѓС‡С€РёР№ СЃРїРѕСЃРѕР± СЃРєР°Р·Р°С‚СЊ В«СЃРїР°СЃРёР±РѕВ» Рё РјРѕС‚РёРІРёСЂРѕРІР°С‚СЊ РЅР° РґР°Р»СЊРЅРµР№С€РёРµ СѓР»СѓС‡С€РµРЅРёСЏ.

Р’СЃРµ РґРѕРЅР°С‚С‹ вЂ” Р±РµР·РІРѕР·РјРµР·РґРЅС‹Рµ РїРѕРґР°СЂРєРё. РћРЅРё РЅРµ РґР°СЋС‚ РґРѕСЃС‚СѓРїР° Рє РєР°РєРѕРјСѓ-Р»РёР±Рѕ Р·Р°РєСЂС‹С‚РѕРјСѓ РєРѕРЅС‚РµРЅС‚Сѓ, РїСЂРёРІРёР»РµРіРёСЏРј РёР»Рё РїСЂРёРѕСЂРёС‚РµС‚РЅРѕР№ РїРѕРґРґРµСЂР¶РєРµ.

### в• РћСЃС‚Р°РІРёС‚СЊ С‡Р°РµРІС‹Рµ С‡РµСЂРµР· CloudTips (Рў-Р‘Р°РЅРє)

рџ‘‰ [pay.cloudtips.ru/p/97b45255](https://pay.cloudtips.ru/p/97b45255)

CloudTips вЂ” СЃРµСЂРІРёСЃ РѕС‚ Рў-Р‘Р°РЅРєР° РґР»СЏ РїСЂРёС‘РјР° С‡Р°РµРІС‹С…. Р Р°Р±РѕС‚Р°РµС‚ СЃ Р»СЋР±РѕР№ СЂРѕСЃСЃРёР№СЃРєРѕР№ РєР°СЂС‚РѕР№ Рё С‡РµСЂРµР· РЎР‘Рџ, Р±РµР· РєРѕРјРёСЃСЃРёРё РґР»СЏ РѕС‚РїСЂР°РІРёС‚РµР»СЏ.

**РљР°Рє РѕСЃС‚Р°РІРёС‚СЊ С‡Р°РµРІС‹Рµ (3 С€Р°РіР°):**

1. РћС‚РєСЂРѕР№С‚Рµ СЃСЃС‹Р»РєСѓ [pay.cloudtips.ru/p/97b45255](https://pay.cloudtips.ru/p/97b45255).
2. Р’РІРµРґРёС‚Рµ СЃСѓРјРјСѓ (РјРѕР¶РЅРѕ РІС‹Р±СЂР°С‚СЊ РіРѕС‚РѕРІСѓСЋ РёР»Рё СѓРєР°Р·Р°С‚СЊ СЃРІРѕСЋ) Рё РЅР°Р¶РјРёС‚Рµ В«РџРѕРґРґРµСЂР¶Р°С‚СЊВ».
3. РћРїР»Р°С‚РёС‚Рµ РєР°СЂС‚РѕР№ Р»СЋР±РѕРіРѕ Р±Р°РЅРєР° Р Р¤ РёР»Рё С‡РµСЂРµР· РЎР‘Рџ (СЃРєР°РЅРёСЂРѕРІР°РЅРёРµ QR РёР· РїСЂРёР»РѕР¶РµРЅРёСЏ Р±Р°РЅРєР°). Р“РѕС‚РѕРІРѕ вЂ” РґРµРЅСЊРіРё СѓС…РѕРґСЏС‚ Р°РІС‚РѕСЂСѓ РјРіРЅРѕРІРµРЅРЅРѕ.

Р•СЃР»Рё СЃСЃС‹Р»РєР° РЅРµ РѕС‚РєСЂС‹РІР°РµС‚СЃСЏ РІ Р±СЂР°СѓР·РµСЂРµ вЂ” РїРѕРїСЂРѕР±СѓР№С‚Рµ РѕС‚РєСЂС‹С‚СЊ РµС‘ РёР· РјРѕР±РёР»СЊРЅРѕРіРѕ РїСЂРёР»РѕР¶РµРЅРёСЏ Р±Р°РЅРєР° С‡РµСЂРµР· В«РћРїР»Р°С‚Р° РїРѕ СЃСЃС‹Р»РєРµ / QRВ».

РЎРїР°СЃРёР±Рѕ Р·Р° РїРѕРґРґРµСЂР¶РєСѓ! вќ¤пёЏ
---

## рџ‡¬рџ‡§ English

Real-time monitoring wallboard for Zabbix + Grafana.  
One card per host. Color is status. Everything else is detail.

### рџ“‘ Table of Contents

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
- [рџ’– Support the project](#-support-the-project)
- [License](#-license)

---

## рџЋЇ What it is and why

NocBoard is a ready-to-use Grafana dashboard that plugs into your Zabbix 7.0+ and turns your host list into an adaptive status-tile grid. A duty engineer looks at the screen and immediately sees where the problem is.

**One card = one host.**

Perfect for:
- NOC / duty rooms;
- an office TV ("Is everything online?");
- a home lab with 5вЂ“20 servers;
- training stands.

No custom scripts, no heavy agents, no Kubernetes. `docker compose up -d` вЂ” and it works.

---

## вњЁ Features

рџ§© **Adaptive grid.** Card and font sizes auto-adjust to host count and screen resolution (FullHD / 4K / TV).

рџЋЁ **Color-coded status:**
- рџџў **Green** вЂ” host online, everything healthy.
- рџџ  **Orange** вЂ” high load (`CPU > 90%`, `RAM > 90%`) or low free space on the OS partition (`C:` / `/` в‰¤ 5%).
- рџ”ґ **Red** вЂ” hardware threat: overheating (`CPU Temp > 85В°C`), `SMART FAIL`, or **system** SSD wear (`Life < 10%`).
- вљ« **Grey** вЂ” host `OFFLINE`.

рџ“Љ **Always-on telemetry per card:**
- `CPU` and `RAM` utilization;
- free space across all volumes (`Free space: C: 49% | D: 71%`);
- `CPU Temp`;
- host uptime (`Uptime: 59d 3h 20m`);
- named disk health (`System SSD: Good, Life: 100% | HDD 1: Good | SSD: Bad, Life: 9%`).

рџ”’ **Read-only sensors:**
- **Windows** вЂ” `LibreHardwareMonitorLib` + `PawnIO` driver placed inside the Zabbix Agent folder, no system-wide install. Fallback вЂ” standard Windows template `Disk Health`.
- **Linux** вЂ” standard `lm-sensors` and `smartmontools`. Auto-detects the physical block device behind the root filesystem `/` (including LVM/RAID).

рџђі **Docker-only.** One `docker compose up -d` and you're done.

---

## рџ§ѕ Requirements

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

If `docker ps` runs without a permission error вЂ” you're good.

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

Save: `Ctrl+O` в†’ Enter в†’ `Ctrl+X`.

---

## Step 4. Starting Grafana

```bash
docker compose up -d
```

The first launch takes 1вЂ“3 minutes: images are pulled and the Zabbix and Dynamic Text plugins are installed.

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

> вљ пёЏ **CRITICAL:** without template linking, sensor data will not be collected. The template `Custom Hardware and Tile Status` does **not** contain items for CPU utilization, Memory utilization, or Space: Used, in % вЂ” these come from standard templates `Windows by Zabbix agent` and `Linux by Zabbix agent`.

### 5.1. Import the template

1. Open the Zabbix web UI (e.g. `http://192.168.1.10`).
2. **Data collection в†’ Templates в†’ Import**.
3. Upload `zabbix/zabbix_hw_template.yaml` from the project folder.
4. Check **Update existing** and **Delete missing**.
5. Click **Import**.

The template `Custom Hardware and Tile Status` will appear in the list.

### 5.2. Link to standard templates

To make our template attach automatically when a host is created, link it to the standard ones:

1. **Data collection в†’ Templates в†’ `Windows by Zabbix agent` в†’ Linked templates в†’ Link в†’ select `Custom Hardware and Tile Status` в†’ Update**.
2. Do the same for **`Linux by Zabbix agent`**.

After that, when you add a new host with template `Windows by Zabbix agent` (or `Linux by Zabbix agent`), the template `Custom Hardware and Tile Status` will be attached automatically вЂ” no manual work needed.

### 5.3. Increase agent timeout

**Administration в†’ General в†’ Other в†’ Timeouts в†’ Zabbix agent** в†’ set to **30s** в†’ Update.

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
3. Open **PowerShell as Administrator** (Start в†’ `PowerShell` в†’ right-click в†’ Run as administrator).
4. Run:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\Desktop\setup_lhm.ps1"
```

### What the script does

- Downloads `LibreHardwareMonitorLib` and `PawnIO` driver from GitHub into the agent folder (without system-wide install).
- Creates `C:\Program Files\Zabbix Agent\scripts\get_hw.ps1` вЂ” the telemetry collection script.
- Appends three `UserParameter` entries and `Timeout=30` to `zabbix_agentd.conf`:
  - `custom.cpu.temp` вЂ” CPU temperature (via LHM).
  - `custom.disk.discovery` вЂ” disk discovery rule (returns JSON with names `System SSD`, `SSD`, `HDD 1`, etc.).
  - `custom.disk.health[*]` вЂ” health of a specific disk by index.
- Opens port `10050` in Windows Firewall.
- Restarts the agent service.
- Prints test readings for temperature and disk health.

You can delete `setup_lhm.ps1` from the Desktop afterwards.

### Disk status codes

The script returns numeric codes:

| Code | Meaning | When |
|------|---------|------|
| `0вЂ“100` | SSD health percentage | LHM sees `Life` / `Available Spare` / `Percentage Used` sensor |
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

1. In Zabbix: **Data collection в†’ Hosts в†’ <host> в†’ Discovery rules в†’ Disk Health в†’ Execute now**.
2. Wait 1вЂ“2 minutes.
3. **Monitoring в†’ Latest data** в†’ filter `Disk Health` в†’ should show items `Disk Health [System SSD]`, `Disk Health [SSD]`, etc. with values and fresh `Last check`.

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
- Creates `/etc/zabbix/scripts/get_hw.sh` вЂ” the telemetry collection script.
- Adds `UserParameter` entries to the agent config (`zabbix_agent2.conf` or `zabbix_agentd.conf`).
- Grants `zabbix` permission to run `smartctl` via sudoers (`/etc/sudoers.d/zabbix-smartctl`).
- Adds `zabbix` to the `disk` group (for access to `/sys/class/hwmon`).
- Restarts the service and prints test values.

### System disk detection

The script correctly resolves the system disk even with LVM/RAID:
- `/dev/mapper/ubuntu--vg-ubuntu--lv` в†’ `dm-0` в†’ slaves в†’ `nvme0n1p3` в†’ `nvme0n1`.
- Result: label `System SSD` for the prototype.

### After installation

1. In Zabbix: **Data collection в†’ Hosts в†’ <host> в†’ Discovery rules в†’ Disk Health в†’ Execute now**.
2. Wait 1вЂ“2 minutes.
3. **Monitoring в†’ Latest data** в†’ filter `Disk Health` в†’ should show items.

---

## Step 8. Adding hosts to Zabbix

NocBoard uses passive agent checks: the Zabbix server connects directly to the agent on port `10050`. Register the host in Zabbix: **Data collection в†’ Hosts в†’ Create host**.

### Basic host settings

- **Host name**: must match the `Hostname=` parameter in the target machine's agent config (`zabbix_agentd.conf` or `zabbix_agent2.conf`) character-for-character (case-sensitive).
- **Templates**: select `Windows by Zabbix agent` for Windows or `Linux by Zabbix agent` for Linux. The template `Custom Hardware and Tile Status` will be attached automatically thanks to the linking from Step 5.
- **Host groups**: select an appropriate group (e.g. `Windows servers` or `Linux servers`).

### Option A: Host in the same LAN as the Zabbix server

Under **Interfaces**, click **Add в†’ Agent**, enter the host's local IP address and port `10050`.

Make sure `Server=` in the agent config points to the Zabbix server's local IP.

### Option B: Remote host via Public IP (behind a router / MikroTik)

In Zabbix (**Interfaces в†’ Agent**): enter the site's public IP address and port `10050`.

On the target host (`zabbix_agentd.conf`): set `Server=` to your Zabbix server's public IP, then restart the agent service.

On the remote router (MikroTik example): forward TCP port `10050` to the local machine and restrict access to your Zabbix server's IP (run in New Terminal):

```
/ip firewall nat add chain=dstnat protocol=tcp dst-address=ROUTER_PUBLIC_IP dst-port=10050 src-address=ZABBIX_SERVER_IP action=dst-nat to-addresses=HOST_LOCAL_IP to-ports=10050 comment="zabbix"
/ip firewall filter add chain=forward protocol=tcp dst-address=HOST_LOCAL_IP dst-port=10050 src-address=ZABBIX_SERVER_IP connection-nat-state=dstnat action=accept place-before=0 comment="zabbix"
```

(Tip: Make the host's DHCP lease static in **IP в†’ DHCP Server в†’ Leases в†’ Make Static** so its local IP doesn't change on reboot).

---

## Step 9. Opening the dashboard

Open in your browser:

```
http://YOUR_SERVER_IP:3000
```

- **Login**: `admin`
- **Password**: from `.env` (`GRAFANA_PASSWORD`)

The NocBoard dashboard should already be in the list (**Provisioned в†’ Dashboards**). Direct kiosk-mode link:

```
http://YOUR_SERVER_IP:3000/d/nocboard?refresh=10s&kiosk
```

The dashboard UID is `nocboard`, hence `/d/nocboard`.

For TV/kiosk use, Chromium in `--kiosk` mode works great.

---

## рџ”§ How color coding works

### Sensor priority

The dashboard uses **two sources** of disk health data:

1. **Our prototype** (`Disk Health [System SSD]`, `Disk Health [SSD]`, etc.) вЂ” priority. Gives named disks with health percentages.
2. **Standard Windows template** (`Disk Health` without brackets) вЂ” fallback. Used if our prototype didn't poll (timeout, script not installed).

If our prototype polled вЂ” renders `System SSD: Good, Life: 100% | HDD 1: Good`. If not вЂ” fallback `Disk: Good`.

### Card coloring rules

| Condition | Color | Alert |
|-----------|-------|-------|
| Host offline (`Zabbix agent availability = 0`) | вљ« Grey | `OFFLINE` |
| `CPU Temp > 85В°C` | рџ”ґ Red | `CPU OVERHEAT: 87.5В°C` |
| **System** disk: `Life < 10%` or code `102` (Bad) | рџ”ґ Red | `HIGH DISK WEAR (System SSD): 9%` or `DISK FAILING (System SSD)` |
| `CPU > 90%` | рџџ  Orange | `HIGH CPU LOAD: 95%` |
| `RAM > 90%` | рџџ  Orange | `HIGH RAM USAGE: 97%` |
| Free space on `C:` or `/` в‰¤ 5% | рџџ  Orange | `LOW SPACE (C:): 2%` |
| Everything OK | рџџў Green | вЂ” |

**Important:** red color triggers **only for system disk wear**. If a non-system disk is worn (e.g. `SSD: Bad, Life: 9%`), the card stays green вЂ” the alert is shown only in the SMART line.

---

## рџ“Љ Disk status codes

| Code | Meaning | Display |
|------|---------|---------|
| `0вЂ“9` | Critical wear | `Bad` + red alert (if system) |
| `10вЂ“49` | Medium wear | `Unideal` |
| `50вЂ“100` | Good condition | `Good, Life: X%` |
| `101` | SMART OK, no errors | `Good` |
| `102` | SMART FAIL / critical errors | `Bad` + red alert (if system) |
| `103` | SMART warnings | `Unideal` |

---

## рџ”§ How to change thresholds

Thresholds live in the panel's JavaScript code, not in Grafana thresholds. Edit them in the UI:

1. Open the dashboard в†’ **Edit** the panel в†’ **Options** tab в†’ **Helpers / JS** field.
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

вљ пёЏ Edits via the UI are stored in the Grafana DB. To survive `docker compose down -v`, export the dashboard (**Share в†’ Export в†’ Save to file**) and update `grafana/provisioning/dashboards/nocboard.json`.

---

## рџ“‚ Project structure

```
nocboard/
 в”њв”Ђв”Ђ .env.example
 в”њв”Ђв”Ђ .gitignore
 в”њв”Ђв”Ђ docker-compose.yml
 в”њв”Ђв”Ђ README.md
 в”њв”Ђв”Ђ grafana/
 в”‚   в””в”Ђв”Ђ provisioning/
 в”‚       в”њв”Ђв”Ђ datasources/zabbix.yaml
 в”‚       в””в”Ђв”Ђ dashboards/
 в”‚           в”њв”Ђв”Ђ provider.yaml
 в”‚           в””в”Ђв”Ђ nocboard.json
 в”њв”Ђв”Ђ scripts/
 в”‚   в”њв”Ђв”Ђ windows/setup_lhm.ps1
 в”‚   в””в”Ђв”Ђ linux/setup_linux_hw.sh
 в””в”Ђв”Ђ zabbix/
     в””в”Ђв”Ђ zabbix_hw_template.yaml
```

---

## рџ©є Troubleshooting

### Dashboard does not appear in the list

```bash
docker compose logs grafana | grep -i provision
```

Check that the paths in `provider.yaml` (`/etc/grafana/provisioning/dashboards`) are actually mounted.

### All hosts show "OFFLINE" or the dashboard is empty

Grafana в†’ **Connections в†’ Data sources в†’ Zabbix в†’ Save & test**. Make sure `ZABBIX_URL` ends with `/api_jsonrpc.php` and the Zabbix API is reachable from the Grafana server:

```bash
curl -I $ZABBIX_URL
```

### Temperature/disk show `-1` or empty values

**Windows:**
- Check that the DLL is in `C:\Program Files\Zabbix Agent\scripts\LibreHardwareMonitorLib.dll`.
- Run manually: `& "C:\Program Files\Zabbix Agent\zabbix_agentd.exe" -c "C:\Program Files\Zabbix Agent\zabbix_agentd.conf" -t custom.cpu.temp`.
- Make sure Zabbix agent **Timeout** = `30s` (Administration в†’ General в†’ Other в†’ Timeouts).
- Make sure `zabbix_server.conf` (in Docker container) also has `Timeout=30`.

**Linux:**
- `sudo /etc/zabbix/scripts/get_hw.sh temp` and `sudo /etc/zabbix/scripts/get_hw.sh disk nvme0n1`.
- Make sure `zabbix` is in the `disk` group: `id zabbix`.
- Check sudoers: `sudo -u zabbix sudo -n smartctl -x /dev/nvme0n1`.

### Prototypes not created (no `Disk Health [System SSD]`)

1. **Data collection в†’ Hosts в†’ <host> в†’ Discovery rules в†’ Disk Health в†’ Execute now**.
2. Wait 1вЂ“2 minutes.
3. Check **Monitoring в†’ Latest data** в†’ filter `Disk Health`.

If items didn't appear вЂ” check that template `Custom Hardware and Tile Status` is attached to the host (**Hosts в†’ <host> в†’ Templates**).

### SMART appears and disappears on the card

This is a timeout on cold LHM cache. Fix:

```powershell
# On the affected host вЂ” increase cache TTL to 360 seconds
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

## рџ’– Support the project

NocBoard is a free open-source project. If it helps you at work and you'd like to thank the author, you can send a voluntary donation. It's the best way to say "thank you" and to motivate further development.

All donations are gratuitous gifts. They do not grant access to any closed content, privileges, or priority support.

### в• Leave a tip via CloudTips (T-Bank)

рџ‘‰ [pay.cloudtips.ru/p/97b45255](https://pay.cloudtips.ru/p/97b45255)

CloudTips is a tipping service by T-Bank. It accepts any Russian bank card and SBP (Fast Payment System) вЂ” no fee for the sender.

**How to leave a tip (3 steps):**

1. Open [pay.cloudtips.ru/p/97b45255](https://pay.cloudtips.ru/p/97b45255).
2. Enter an amount (pick a preset or enter your own) and click "РџРѕРґРґРµСЂР¶Р°С‚СЊ" (Support).
3. Pay with any Russian bank card or via SBP (scan the QR in your banking app). Done вЂ” the money reaches the author instantly.

If the link doesn't open in a browser, try opening it from your bank's mobile app via "Pay by link / QR".

Thank you for your support! вќ¤пёЏ

---

## рџ¤ќ License / Р›РёС†РµРЅР·РёСЏ

MIT

**Р’ РїСЂРѕРµРєС‚Рµ РёСЃРїРѕР»СЊР·РѕРІР°РЅС‹ / Built with**

- [Grafana Labs](https://grafana.com) вЂ” Grafana
- [Alexander Zobnin](https://github.com/alexanderzobnin) вЂ” Zabbix datasource
- [Marcus Olsson](https://github.com/marcusolsson) вЂ” Dynamic Text panel
- [LibreHardwareMonitor](https://github.com/LibreHardwareMonitor/LibreHardwareMonitor) вЂ” Windows sensors / СЃРµРЅСЃРѕСЂС‹ Windows
- [PawnIO](https://github.com/namazso/PawnIO) вЂ” Windows kernel driver for hardware access
- [smartmontools](https://www.smartmontools.org) вЂ” Linux SMART monitoring
