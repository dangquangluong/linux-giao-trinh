#!/bin/bash
# =============================================================================
# Chuong 6: Script tao bao cao he thong tu dong
# =============================================================================
set -euo pipefail

# --- CAU HINH ---
REPORT_DIR="${1:-/tmp/system-reports}"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
REPORT_FILE="$REPORT_DIR/report_${TIMESTAMP}.txt"

# --- HAM ---

log() {
    echo "$1" | tee -a "$REPORT_FILE"
}

section() {
    log ""
    log "================================================================"
    log "  $1"
    log "================================================================"
    log ""
}

# --- MAIN ---

# Tao thu muc bao cao
mkdir -p "$REPORT_DIR"

# Header
log "================================================================"
log "        BAO CAO HE THONG LINUX"
log "        Thoi gian: $(date '+%Y-%m-%d %H:%M:%S')"
log "        Hostname:  $(hostname)"
log "================================================================"

# 1. Thong tin he thong
section "1. THONG TIN HE THONG"
log "He dieu hanh : $(cat /etc/os-release 2>/dev/null | grep PRETTY_NAME | cut -d= -f2 | tr -d '"' || echo 'N/A')"
log "Kernel       : $(uname -r)"
log "Architecture : $(uname -m)"
log "Uptime       : $(uptime -p 2>/dev/null || uptime)"

# 2. CPU
section "2. THONG TIN CPU"
log "Model CPU    : $(grep 'model name' /proc/cpuinfo 2>/dev/null | head -1 | cut -d: -f2 | xargs || echo 'N/A')"
log "So cores     : $(nproc 2>/dev/null || echo 'N/A')"
log "Load Average : $(cat /proc/loadavg 2>/dev/null | awk '{print $1, $2, $3}' || echo 'N/A')"

# 3. Memory
section "3. THONG TIN MEMORY"
if command -v free &>/dev/null; then
    free -h 2>/dev/null | while IFS= read -r line; do
        log "$line"
    done
fi

# 4. Disk
section "4. DUNG LUONG DISK"
df -hT 2>/dev/null | while IFS= read -r line; do
    log "$line"
done

# 5. Network
section "5. CAU HINH MANG"
log "Cac interface:"
if command -v ip &>/dev/null; then
    ip -4 addr show 2>/dev/null | grep -E "inet |^[0-9]" | while IFS= read -r line; do
        log "  $line"
    done
else
    ifconfig 2>/dev/null | grep -E "^[a-z]|inet " | while IFS= read -r line; do
        log "  $line"
    done
fi

# 6. Cac port dang listen
section "6. PORTS DANG LISTEN"
if command -v ss &>/dev/null; then
    ss -tlnp 2>/dev/null | head -20 | while IFS= read -r line; do
        log "$line"
    done
elif command -v netstat &>/dev/null; then
    netstat -tlnp 2>/dev/null | head -20 | while IFS= read -r line; do
        log "$line"
    done
fi

# 7. Top process
section "7. TOP 10 PROCESS (CPU)"
ps aux --sort=-%cpu 2>/dev/null | head -11 | while IFS= read -r line; do
    log "$line"
done

# 8. User dang login
section "8. USER DANG DANG NHAP"
who 2>/dev/null | while IFS= read -r line; do
    log "$line"
done
if [ -z "$(who 2>/dev/null)" ]; then
    log "Khong co user nao dang dang nhap qua terminal"
fi

# 9. Service quan trong
section "9. TRANG THAI SERVICE"
if command -v systemctl &>/dev/null; then
    services=("sshd" "nginx" "apache2" "mysql" "postgresql" "docker" "firewalld" "ufw")
    for svc in "${services[@]}"; do
        status=$(systemctl is-active "$svc" 2>/dev/null || echo "not-found")
        case $status in
            active)   log "  [ACTIVE]    $svc" ;;
            inactive) log "  [INACTIVE]  $svc" ;;
            *)        ;; # Bo qua service khong cai dat
        esac
    done
fi

# 10. Bao mat co ban
section "10. KIEM TRA BAO MAT CO BAN"

# Kiem tra root login qua SSH
if [ -f /etc/ssh/sshd_config ]; then
    root_login=$(grep -i "^PermitRootLogin" /etc/ssh/sshd_config 2>/dev/null | awk '{print $2}')
    log "SSH PermitRootLogin: ${root_login:-khong cau hinh (mac dinh)}"
fi

# Dem so user co UID 0
root_users=$(awk -F: '$3 == 0 {print $1}' /etc/passwd 2>/dev/null | wc -l)
log "So user co UID 0 (root): $root_users"

# Kiem tra update
if command -v apt &>/dev/null; then
    updates=$(apt list --upgradable 2>/dev/null | grep -c upgradable || echo "0")
    log "Cac goi can update (apt): $updates"
fi

# Footer
section "KET THUC BAO CAO"
log "File bao cao: $REPORT_FILE"
log "Kich thuoc: $(ls -lh "$REPORT_FILE" | awk '{print $5}')"

echo ""
echo "Bao cao da duoc luu tai: $REPORT_FILE"
