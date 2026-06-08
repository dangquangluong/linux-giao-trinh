#!/bin/bash
# =============================================================================
# Chuong 3: Script hien thi thong tin disk va filesystem
# =============================================================================

echo "============================================="
echo "   BAO CAO THONG TIN DISK & FILESYSTEM"
echo "============================================="
echo ""

# 1. Thong tin tong quat cac disk
echo "=== THIET BI LUU TRU ==="
echo ""
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINT 2>/dev/null || echo "Khong the chay lsblk"

echo ""
echo "=== DUNG LUONG FILESYSTEM ==="
echo ""
df -hT 2>/dev/null | head -20

echo ""
echo "=== THONG TIN SWAP ==="
echo ""
echo "Swap usage:"
free -h | grep -i swap

echo ""
if [ -f /proc/swaps ]; then
    echo "Chi tiet swap:"
    cat /proc/swaps
fi

echo ""
echo "=== TOP 10 THU MUC LON NHAT TRONG / ==="
echo ""
du -sh /* 2>/dev/null | sort -rh | head -10

echo ""
echo "=== MOUNT POINTS HIEN TAI ==="
echo ""
mount | grep -E "^/dev" | column -t 2>/dev/null || mount | grep -E "^/dev"

echo ""
echo "=== NOI DUNG /etc/fstab ==="
echo ""
if [ -f /etc/fstab ]; then
    grep -v "^#" /etc/fstab | grep -v "^$"
else
    echo "File /etc/fstab khong ton tai"
fi

echo ""
echo "=== THONG TIN INODE ==="
echo ""
df -i 2>/dev/null | head -10

echo ""
echo "=== CANH BAO DUNG LUONG ==="
echo ""
# Canh bao neu partition nao su dung tren 80%
df -h 2>/dev/null | awk 'NR>1 {
    gsub(/%/,"",$5)
    if ($5+0 > 80) {
        printf "CANH BAO: %s da su dung %s%% (mount: %s)\n", $1, $5, $6
    }
}'

WARN_COUNT=$(df -h 2>/dev/null | awk 'NR>1 {gsub(/%/,"",$5); if ($5+0 > 80) count++} END {print count+0}')
if [ "$WARN_COUNT" -eq 0 ]; then
    echo "Tat ca partition deu con du dung luong (< 80%)"
fi

echo ""
echo "============================================="
echo "   KET THUC BAO CAO"
echo "============================================="
