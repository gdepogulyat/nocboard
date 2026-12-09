#!/bin/bash
set -e

if [ "$EUID" -ne 0 ]; then
    echo "[ERROR] Run as root (sudo bash setup_linux_hw.sh)"
    exit 1
fi

echo "[1/4] Installing lm-sensors, smartmontools and jq..."
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq && apt-get install -y -qq lm-sensors smartmontools jq >/dev/null

echo "[2/4] Creating hardware sensor script /usr/local/bin/get_hw.sh..."
cat << 'SCRIPT' > /usr/local/bin/get_hw.sh
#!/bin/bash
METRIC="$1"

if [ "$METRIC" = "temp" ]; then
    TEMP=$(sensors -j 2>/dev/null | jq -r '
      [.. | objects | to_entries[] | select(.key | test("temp[0-9]+_input")) | .value]

      | map(select(. > 0 and . < 130)) | max // empty
    ' 2>/dev/null)
    if [ -n "$TEMP" ]; then
        printf "%.1f\n" "$TEMP"
        exit 0
    fi
    for z in /sys/class/thermal/thermal_zone*/temp; do
        if [ -r "$z" ]; then
            VAL=$(cat "$z" 2>/dev/null)
            if [ -n "$VAL" ] && [ "$VAL" -gt 1000 ] && [ "$VAL" -lt 130000 ]; then
                awk "BEGIN {printf \"%.1f\n\", $VAL/1000}"
                exit 0
            fi
        fi
    done
    echo "-1"
    exit 0
fi

if [ "$METRIC" = "disk" ]; then
    ROOT_SRC=$(findmnt -n -o SOURCE / 2>/dev/null)
    BASE_DEV=$(lsblk -no PKNAME "$ROOT_SRC" 2>/dev/null | head -n 1)
    [ -z "$BASE_DEV" ] && BASE_DEV=$(basename "$ROOT_SRC")
    DEV="/dev/${BASE_DEV}"
    [[ "$DEV" == /dev/nvme* ]] && DEV=$(echo "$DEV" | sed -E 's/(nvme[0-9]+n[0-9]+).*/\1/')

    if [ ! -b "$DEV" ]; then
        echo "-1"
        exit 0
    fi

    JSON=$(sudo smartctl -a -j "$DEV" 2>/dev/null || true)
    if [ -z "$JSON" ]; then
        echo "-1"
        exit 0
    fi

    PASSED=$(echo "$JSON" | jq -r '.smart_status.passed // empty')
    if [ "$PASSED" = "false" ]; then
        echo "102"
        exit 0
    fi

    NVME_USED=$(echo "$JSON" | jq -r '.nvme_smart_health_information_log.percentage_used // empty')
    if [ -n "$NVME_USED" ]; then
        LIFE=$((100 - NVME_USED))
        [ "$LIFE" -lt 0 ] && LIFE=0
        echo "$LIFE"
        exit 0
    fi

    SATA_WEAR=$(echo "$JSON" | jq -r '
      .ata_smart_attributes.table // []
      | map(select(.id == 177 or .id == 202 or .id == 231 or .id == 232 or .id == 233))
      | .[0].value // empty
    ')
    if [ -n "$SATA_WEAR" ] && [ "$SATA_WEAR" -ge 0 ] && [ "$SATA_WEAR" -le 100 ]; then
        echo "$SATA_WEAR"
        exit 0
    fi

    if [ "$PASSED" = "true" ]; then
        echo "101"
    else
        echo "-1"
    fi
    exit 0
fi
SCRIPT
chmod +x /usr/local/bin/get_hw.sh

echo "[3/4] Configuring sudoers and Zabbix Agent..."
echo "zabbix ALL=(ALL) NOPASSWD: /usr/sbin/smartctl" > /etc/sudoers.d/zabbix-smartctl
chmod 0440 /etc/sudoers.d/zabbix-smartctl

CONF=""
SVC=""
if [ -f /etc/zabbix/zabbix_agent2.conf ]; then
    CONF="/etc/zabbix/zabbix_agent2.conf"
    SVC="zabbix-agent2"
elif [ -f /etc/zabbix/zabbix_agentd.conf ]; then
    CONF="/etc/zabbix/zabbix_agentd.conf"
    SVC="zabbix-agent"
else
    echo "[ERROR] Zabbix agent config not found in /etc/zabbix!"
    exit 1
fi

sed -i '/^Timeout=/d;/^UserParameter=custom\.cpu\.temp/d;/^UserParameter=custom\.disk\.health/d' "$CONF"
cat << 'CFG' >> "$CONF"
Timeout=20
UserParameter=custom.cpu.temp,/usr/local/bin/get_hw.sh temp
UserParameter=custom.disk.health,/usr/local/bin/get_hw.sh disk
CFG

echo "[4/4] Restarting $SVC and testing sensors..."
systemctl restart "$SVC"

echo "CPU Temp (C): $(/usr/local/bin/get_hw.sh temp)"
echo "OS Disk Health (/): $(/usr/local/bin/get_hw.sh disk)"
