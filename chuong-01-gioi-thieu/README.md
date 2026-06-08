# Chuong 1: Gioi Thieu Linux

## 1.1 Linux La Gi?

Linux la mot he dieu hanh ma nguon mo (open-source) duoc xay dung dua tren nhan (kernel) Linux. No duoc Linus Torvalds tao ra vao nam 1991 va hien nay duoc su dung rong rai tren server, desktop, thiet bi nhung va dien thoai di dong (Android).

### Dac Diem Noi Bat

- **Ma nguon mo**: Mien phi su dung va co the chinh sua
- **Bao mat cao**: It bi virus va malware
- **On dinh**: Uptime cao, phu hop cho server
- **Linh hoat**: Nhieu ban phan phoi (distro) cho nhieu muc dich
- **Cong dong lon**: Ho tro tu cong dong toan cau

## 1.2 Lich Su Phat Trien

| Nam | Su Kien |
|-----|---------|
| 1969 | Unix duoc tao ra tai Bell Labs |
| 1983 | Richard Stallman khoi xuong du an GNU |
| 1991 | Linus Torvalds phat hanh Linux kernel 0.01 |
| 1993 | Debian va Slackware ra doi |
| 2004 | Ubuntu phat hanh phien ban dau tien |
| 2011 | Linux kernel 3.0 |
| 2020+ | Linux thong tri thi truong server va cloud |

## 1.3 Cac Ban Phan Phoi Pho Bien

### Danh cho nguoi moi
- **Ubuntu**: Than thien, cong dong lon, nhieu tai lieu
- **Linux Mint**: Giao dien tuong tu Windows
- **Fedora**: Cong nghe moi nhat tu Red Hat

### Danh cho server
- **Ubuntu Server**: Pho bien tren cloud
- **CentOS / Rocky Linux**: On dinh, phu hop doanh nghiep
- **Debian**: On dinh tuyet doi

### Danh cho chuyen gia
- **Arch Linux**: Tuy chinh toi da
- **Gentoo**: Bien dich tu ma nguon

## 1.4 Cai Dat Linux

### Cach 1: Cai dat tren may ao (Khuyen nghi cho nguoi moi)

1. Tai VirtualBox tu [virtualbox.org](https://www.virtualbox.org)
2. Tai file ISO cua Ubuntu tu [ubuntu.com](https://ubuntu.com/download)
3. Tao may ao moi trong VirtualBox:
   - RAM: 2GB tro len
   - Disk: 20GB tro len
   - Network: NAT hoac Bridged
4. Mount file ISO va khoi dong may ao
5. Lam theo huong dan cai dat tren man hinh

### Cach 2: Dual boot

1. Tao USB boot bang Rufus hoac Etcher
2. Chia phan vung o cung cho Linux
3. Boot tu USB va cai dat
4. Cau hinh GRUB bootloader

### Cach 3: WSL (Windows Subsystem for Linux)

```bash
# Mo PowerShell voi quyen Admin
wsl --install

# Cai dat Ubuntu
wsl --install -d Ubuntu
```

## 1.5 Cau Truc He Thong Linux

```
/               # Thu muc goc (root)
├── bin/        # Cac lenh co ban
├── boot/       # File khoi dong
├── dev/        # Thiet bi (devices)
├── etc/        # File cau hinh
├── home/       # Thu muc nguoi dung
├── lib/        # Thu vien he thong
├── media/      # Thiet bi gan ngoai
├── mnt/        # Mount point
├── opt/        # Phan mem bo sung
├── proc/       # Thong tin process
├── root/       # Thu muc cua root user
├── sbin/       # Lenh quan tri he thong
├── tmp/        # File tam thoi
├── usr/        # Chuong trinh nguoi dung
└── var/        # Du lieu thay doi (log, cache)
```

## 1.6 Terminal Va Shell

Terminal (hay con goi la command line) la cong cu chinh de tuong tac voi Linux. Shell la chuong trinh xu ly cac lenh ban nhap vao.

### Cac shell pho bien:
- **Bash** (Bourne Again Shell) - Mac dinh tren hau het cac distro
- **Zsh** - Nhieu tinh nang mo rong
- **Fish** - Than thien voi nguoi dung

### Mo terminal:
- Ubuntu: `Ctrl + Alt + T`
- Hoac tim "Terminal" trong menu ung dung

## 1.7 Mot So Lenh Dau Tien

```bash
# Xem thong tin he thong
uname -a

# Xem ban phan phoi
cat /etc/os-release

# Xem nguoi dung hien tai
whoami

# Xem thu muc hien tai
pwd

# Liet ke file
ls

# Xem lich su lenh
history
```

## Bai Tap

1. Cai dat Ubuntu tren may ao (VirtualBox hoac VMware)
2. Mo terminal va chay cac lenh o muc 1.7
3. Tim hieu them ve distro ban dang su dung bang lenh `cat /etc/os-release`
4. Thu cac phim tat trong terminal: Tab (auto-complete), Ctrl+C (huy lenh), Ctrl+L (xoa man hinh)

## Tai Lieu Tham Khao

- [The Linux Documentation Project](https://tldp.org)
- [Ubuntu Documentation](https://help.ubuntu.com)
- [Linux Journey](https://linuxjourney.com)
