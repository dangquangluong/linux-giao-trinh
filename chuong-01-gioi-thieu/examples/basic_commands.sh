#!/bin/bash
# =============================================================================
# Chuong 1: Cac lenh co ban dau tien trong Linux
# =============================================================================

echo "=== THONG TIN HE THONG ==="

# Hien thi thong tin kernel
echo "Kernel version:"
uname -r

# Hien thi thong tin day du
echo ""
echo "Thong tin he thong day du:"
uname -a

# Xem ban phan phoi Linux
echo ""
echo "=== BAN PHAN PHOI ==="
cat /etc/os-release

# Xem nguoi dung hien tai
echo ""
echo "=== NGUOI DUNG HIEN TAI ==="
echo "Username: $(whoami)"
echo "User ID: $(id)"

# Xem thu muc hien tai
echo ""
echo "=== THU MUC HIEN TAI ==="
echo "Duong dan: $(pwd)"

# Xem ngay gio he thong
echo ""
echo "=== NGAY GIO ==="
date

# Xem uptime
echo ""
echo "=== UPTIME ==="
uptime

# Xem dung luong o dia
echo ""
echo "=== DUNG LUONG DIA ==="
df -h /

# Xem RAM
echo ""
echo "=== THONG TIN RAM ==="
free -h

# Liet ke file trong thu muc hien tai
echo ""
echo "=== DANH SACH FILE ==="
ls -la

echo ""
echo "=== HOAN THANH! ==="
echo "Ban da chay thanh cong cac lenh co ban dau tien."
