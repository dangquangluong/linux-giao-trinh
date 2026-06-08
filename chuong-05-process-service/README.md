# Chuong 5: Process Va Service

## 5.1 Khai Niem Process

Process (tien trinh) la mot chuong trinh dang chay trong he thong. Moi process co mot PID (Process ID) duy nhat.

### Trang thai cua process
| Trang Thai | Ky Hieu | Mo Ta |
|-----------|---------|-------|
| Running | R | Dang chay hoac san sang chay |
| Sleeping | S | Dang cho (co the bi danh thuc) |
| Disk Sleep | D | Dang cho I/O (khong the bi kill) |
| Stopped | T | Bi dung (Ctrl+Z hoac signal) |
| Zombie | Z | Da ket thuc nhung chua duoc xu ly |

## 5.2 Xem Process

### ps - Xem danh sach process
```bash
ps                     # Process cua terminal hien tai
ps aux                 # Tat ca process (style BSD)
ps -ef                 # Tat ca process (style System V)
ps aux | grep nginx    # Tim process cu the

# Cac cot quan trong:
# USER: Nguoi chay process
# PID: Process ID
# %CPU: Phan tram CPU su dung
# %MEM: Phan tram RAM su dung
# VSZ: Virtual memory
# RSS: Physical memory
# STAT: Trang thai
# START: Thoi gian bat dau
# COMMAND: Lenh da chay
```

### top - Giam sat process thoi gian thuc
```bash
top                    # Giao dien giam sat
# Phim tat trong top:
# q: Thoat
# k: Kill process
# M: Sap xep theo memory
# P: Sap xep theo CPU
# 1: Hien thi tung CPU core
# h: Help
```

### htop - Phien ban tot hon cua top
```bash
sudo apt install htop
htop
# Giao dien do hoa trong terminal
# Dung phim F1-F10 de thao tac
```

### Cac lenh khac
```bash
pgrep nginx            # Tim PID theo ten
pidof nginx            # Tim PID cua chuong trinh
pstree                 # Hien thi cay process
```

## 5.3 Quan Ly Process

### Foreground va Background
```bash
command &              # Chay o background
jobs                   # Xem danh sach job
fg %1                  # Dua job 1 ve foreground
bg %1                  # Tiep tuc chay job 1 o background
Ctrl+Z                 # Dung (pause) process hien tai
Ctrl+C                 # Ket thuc (kill) process hien tai
```

### Kill process
```bash
kill PID               # Gui signal SIGTERM (ket thuc nhe nhang)
kill -9 PID            # Gui signal SIGKILL (buc ket thuc)
kill -HUP PID          # Reload cau hinh
killall nginx          # Kill tat ca process co ten "nginx"
pkill -f "python app"  # Kill theo pattern
```

### Cac signal quan trong
| Signal | So | Y Nghia |
|--------|-----|---------|
| SIGHUP | 1 | Reload cau hinh |
| SIGINT | 2 | Interrupt (Ctrl+C) |
| SIGKILL | 9 | Buc kill (khong the bat) |
| SIGTERM | 15 | Ket thuc nhe nhang (mac dinh) |
| SIGSTOP | 19 | Dung process |
| SIGCONT | 18 | Tiep tuc process |

### Priority va Nice
```bash
nice -n 10 command     # Chay voi priority thap hon
nice -n -5 command     # Chay voi priority cao hon (can root)
renice -5 -p PID       # Thay doi priority cua process dang chay
```

## 5.4 Systemd Va Service

Systemd la he thong init mac dinh tren hau het cac ban Linux hien dai. No quan ly viec khoi dong he thong va cac service.

### systemctl - Quan ly service
```bash
# Xem trang thai service
sudo systemctl status nginx

# Khoi dong / dung / restart
sudo systemctl start nginx
sudo systemctl stop nginx
sudo systemctl restart nginx

# Reload cau hinh (khong dung service)
sudo systemctl reload nginx

# Bat/tat khoi dong cung he thong
sudo systemctl enable nginx
sudo systemctl disable nginx

# Kiem tra co enable khong
sudo systemctl is-enabled nginx

# Xem tat ca service dang chay
sudo systemctl list-units --type=service --state=running

# Xem tat ca service
sudo systemctl list-units --type=service

# Xem service that bai
sudo systemctl --failed
```

### Tao custom service

Tao file: `/etc/systemd/system/myapp.service`

```ini
[Unit]
Description=My Application Service
After=network.target
Wants=network-online.target

[Service]
Type=simple
User=www-data
Group=www-data
WorkingDirectory=/opt/myapp
ExecStart=/opt/myapp/bin/start.sh
ExecStop=/opt/myapp/bin/stop.sh
ExecReload=/bin/kill -HUP $MAINPID
Restart=on-failure
RestartSec=5
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
```

```bash
# Reload systemd sau khi tao/sua service file
sudo systemctl daemon-reload

# Khoi dong service moi
sudo systemctl start myapp
sudo systemctl enable myapp
```

### Cac Type cua service
| Type | Mo Ta |
|------|-------|
| simple | Process chinh la ExecStart (mac dinh) |
| forking | Process se fork (tao child process) |
| oneshot | Chay mot lan roi ket thuc |
| notify | Bao cho systemd khi san sang |
| idle | Cho den khi khong co job nao chay |

## 5.5 Journalctl - Xem Log Service

```bash
# Xem log cua service
journalctl -u nginx

# Xem log thoi gian thuc
journalctl -u nginx -f

# Log tu thoi diem cu the
journalctl -u nginx --since "2024-01-01"
journalctl -u nginx --since "1 hour ago"

# Log cua boot hien tai
journalctl -b

# Xem log theo priority
journalctl -p err          # Chi xem error tro len
journalctl -p warning      # Warning tro len

# Gioi han so dong
journalctl -u nginx -n 50  # 50 dong cuoi

# Xem disk usage cua journal
journalctl --disk-usage

# Don dep log cu
sudo journalctl --vacuum-time=7d   # Xoa log cu hon 7 ngay
sudo journalctl --vacuum-size=100M # Giu lai toi da 100MB
```

## 5.6 Cron Jobs - Lap Lich

### Crontab
```bash
# Sua crontab cua user hien tai
crontab -e

# Xem crontab
crontab -l

# Xoa crontab
crontab -r
```

### Cu phap cron
```
*  *  *  *  *  command
|  |  |  |  |
|  |  |  |  +-- Ngay trong tuan (0-7, 0 va 7 la Chu nhat)
|  |  |  +----- Thang (1-12)
|  |  +-------- Ngay trong thang (1-31)
|  +----------- Gio (0-23)
+-------------- Phut (0-59)
```

### Vi du cron
```bash
# Moi 5 phut
*/5 * * * * /path/to/script.sh

# Hang ngay luc 2:30 sang
30 2 * * * /path/to/backup.sh

# Moi thu Hai luc 9h sang
0 9 * * 1 /path/to/report.sh

# Ngay 1 hang thang luc 0h
0 0 1 * * /path/to/monthly.sh

# Moi 30 phut trong gio lam viec
*/30 8-17 * * 1-5 /path/to/check.sh
```

### Cac thu muc cron he thong
```bash
/etc/cron.d/          # File cron cua he thong
/etc/cron.daily/      # Chay hang ngay
/etc/cron.hourly/     # Chay hang gio
/etc/cron.weekly/     # Chay hang tuan
/etc/cron.monthly/    # Chay hang thang
```

## 5.7 Giam Sat Tai Nguyen

```bash
# Tong quan tai nguyen
vmstat 1 5            # Virtual memory stats moi 1 giay, 5 lan
iostat 1 5            # I/O stats
mpstat 1 5            # CPU stats theo tung core

# Memory chi tiet
cat /proc/meminfo

# CPU info
cat /proc/cpuinfo
nproc                 # So luong CPU core

# Load average
uptime                # Load 1, 5, 15 phut
cat /proc/loadavg
```

## Bai Tap

1. Dung `ps aux` de tim 5 process su dung nhieu CPU nhat
2. Tao mot script chay o background va sau do kill no
3. Tao mot systemd service don gian (vi du: script ghi log moi phut)
4. Dat cron job de backup thu muc `/home` moi ngay luc 3h sang
5. Su dung `journalctl` de xem log cua SSH service
6. Giam sat he thong bang `top` va xac dinh process nao dung nhieu RAM nhat
