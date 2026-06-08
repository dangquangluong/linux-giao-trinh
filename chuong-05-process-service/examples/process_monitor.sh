#!/bin/bash
# =============================================================================
# Chuong 5: Script giam sat process va tai nguyen he thong
# =============================================================================

echo "============================================="
echo "   GIAM SAT PROCESS VA TAI NGUYEN"
echo "============================================="
echo "   Thoi gian: $(date '+%Y-%m-%d %H:%M:%S')"
echo "============================================="
echo ""

# 1. Thong tin he thong co ban
echo "=== THONG TIN HE THONG ==="
echo "Hostname: $(hostname)"
echo "Kernel: $(uname -r)"
echo "Uptime: $(uptime -p 2>/dev/null || uptime)"
echo ""

# 2. CPU Load
echo "=== CPU LOAD ==="
echo "Load Average: $(cat /proc/loadavg 2>/dev/null | awk '{print "1 phut:", $1, "| 5 phut:", $2, "| 15 phut:", $3}')"
echo "So CPU cores: $(nproc 2>/dev/null || echo 'N/A')"
echo ""

# 3. Memory
echo "=== THONG TIN MEMORY ==="
free -h 2>/dev/null || echo "Lenh 'free' khong kha dung"
echo ""

# 4. Top 10 process dung nhieu CPU nhat
echo "=== TOP 10 PROCESS DUNG NHIEU CPU ==="
printf "%-10s %-10s %-6s %-6s %s\n" "USER" "PID" "%CPU" "%MEM" "COMMAND"
echo "---------------------------------------------------"
ps aux --sort=-%cpu 2>/dev/null | head -11 | tail -10 | \
    awk '{printf "%-10s %-10s %-6s %-6s %s\n", $1, $2, $3, $4, $11}'
echo ""

# 5. Top 10 process dung nhieu RAM nhat
echo "=== TOP 10 PROCESS DUNG NHIEU RAM ==="
printf "%-10s %-10s %-6s %-6s %s\n" "USER" "PID" "%CPU" "%MEM" "COMMAND"
echo "---------------------------------------------------"
ps aux --sort=-%mem 2>/dev/null | head -11 | tail -10 | \
    awk '{printf "%-10s %-10s %-6s %-6s %s\n", $1, $2, $3, $4, $11}'
echo ""

# 6. Tong so process
echo "=== THONG KE PROCESS ==="
TOTAL=$(ps aux 2>/dev/null | wc -l)
RUNNING=$(ps aux 2>/dev/null | awk '$8 ~ /R/ {count++} END {print count+0}')
SLEEPING=$(ps aux 2>/dev/null | awk '$8 ~ /S/ {count++} END {print count+0}')
ZOMBIE=$(ps aux 2>/dev/null | awk '$8 ~ /Z/ {count++} END {print count+0}')

echo "Tong so process: $TOTAL"
echo "Running: $RUNNING"
echo "Sleeping: $SLEEPING"
echo "Zombie: $ZOMBIE"
echo ""

# 7. Kiem tra zombie process
if [ "$ZOMBIE" -gt 0 ]; then
    echo "CANH BAO: Co $ZOMBIE zombie process!"
    echo "Chi tiet:"
    ps aux 2>/dev/null | awk '$8 ~ /Z/ {print "  PID:", $2, "PPID:", $3, "CMD:", $11}'
    echo ""
fi

# 8. Dung luong disk
echo "=== DUNG LUONG DISK ==="
df -h 2>/dev/null | grep -E "^/dev" | awk '{
    gsub(/%/,"",$5)
    status = "OK"
    if ($5+0 > 90) status = "NGUY HIEM"
    else if ($5+0 > 80) status = "CANH BAO"
    printf "%-20s %5s/%5s (%s%%) [%s]\n", $6, $3, $2, $5, status
}'
echo ""

# 9. Kiem tra cac service quan trong
echo "=== TRANG THAI SERVICE ==="
SERVICES="sshd nginx mysql docker cron"
for svc in $SERVICES; do
    if command -v systemctl &>/dev/null; then
        status=$(systemctl is-active "$svc" 2>/dev/null)
        if [ "$status" = "active" ]; then
            echo "  [ACTIVE]   $svc"
        elif [ "$status" = "inactive" ]; then
            echo "  [INACTIVE] $svc"
        else
            echo "  [------]   $svc (khong cai dat)"
        fi
    fi
done
echo ""

# 10. Ket noi mang
echo "=== KET NOI MANG ==="
if command -v ss &>/dev/null; then
    echo "Cac port dang LISTEN:"
    ss -tlnp 2>/dev/null | grep LISTEN | awk '{print "  " $4}' | head -10
elif command -v netstat &>/dev/null; then
    echo "Cac port dang LISTEN:"
    netstat -tlnp 2>/dev/null | grep LISTEN | awk '{print "  " $4}' | head -10
fi
echo ""

echo "============================================="
echo "   KET THUC BAO CAO"
echo "   $(date '+%Y-%m-%d %H:%M:%S')"
echo "============================================="
