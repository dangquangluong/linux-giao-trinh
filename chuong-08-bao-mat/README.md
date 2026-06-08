# Chuong 8: Bao Mat He Thong Linux

## 8.1 Nguyen Tac Bao Mat Co Ban

### Nguyen tac toi thieu quyen (Least Privilege)
- Chi cap quyen vua du de thuc hien cong viec
- Khong dung root cho cac tac vu hang ngay
- Gioi han sudo cho tung lenh cu the

### Nguyen tac phong thu theo chieu sau (Defense in Depth)
- Nhieu lop bao mat: firewall, authentication, encryption, monitoring
- Khong dua vao mot lop bao mat duy nhat

## 8.2 Bao Mat Tai Khoan Nguoi Dung

### Chinh sach mat khau
```bash
# Cau hinh do manh mat khau
sudo apt install libpam-pwquality
sudo nano /etc/security/pwquality.conf
```

```
# /etc/security/pwquality.conf
minlen = 12            # Do dai toi thieu 12 ky tu
dcredit = -1           # It nhat 1 so
ucredit = -1           # It nhat 1 chu hoa
lcredit = -1           # It nhat 1 chu thuong
ocredit = -1           # It nhat 1 ky tu dac biet
maxrepeat = 3          # Toi da 3 ky tu lap lai
```

### Thoi han mat khau
```bash
# Xem chinh sach mat khau cua user
chage -l username

# Dat mat khau het han sau 90 ngay
sudo chage -M 90 username

# Bat buoc doi mat khau lan dang nhap ke tiep
sudo chage -d 0 username

# Cau hinh cho user moi
sudo nano /etc/login.defs
# PASS_MAX_DAYS   90
# PASS_MIN_DAYS   7
# PASS_WARN_AGE   14
```

### Khoa tai khoan
```bash
# Khoa tai khoan sau 5 lan dang nhap that bai
sudo apt install libpam-faillock

# Cau hinh trong /etc/pam.d/common-auth
# auth required pam_faillock.so preauth deny=5 unlock_time=900
# auth required pam_faillock.so authfail deny=5 unlock_time=900

# Xem tai khoan bi khoa
sudo faillock --user username

# Mo khoa
sudo faillock --user username --reset
```

## 8.3 Bao Mat SSH

### Cau hinh an toan cho SSH Server
File: `/etc/ssh/sshd_config`
```bash
# Doi port mac dinh
Port 2222

# Chi su dung Protocol 2
Protocol 2

# Tat dang nhap root
PermitRootLogin no

# Chi dung key authentication
PasswordAuthentication no
PubkeyAuthentication yes

# Gioi han so lan thu
MaxAuthTries 3
MaxSessions 5

# Timeout
ClientAliveInterval 300
ClientAliveCountMax 2
LoginGraceTime 60

# Chi cho phep user cu the
AllowUsers admin deploy

# Tat forwarding khong can thiet
X11Forwarding no
AllowTcpForwarding no

# Dung algorithm manh
KexAlgorithms curve25519-sha256@libssh.org
Ciphers chacha20-poly1305@openssh.com,aes256-gcm@openssh.com
MACs hmac-sha2-512-etm@openssh.com,hmac-sha2-256-etm@openssh.com
```

### Bao ve SSH bang Fail2Ban
```bash
# Cai dat
sudo apt install fail2ban

# Tao file cau hinh local
sudo cp /etc/fail2ban/jail.conf /etc/fail2ban/jail.local
sudo nano /etc/fail2ban/jail.local
```

```ini
[sshd]
enabled = true
port = 2222
filter = sshd
logpath = /var/log/auth.log
maxretry = 3
bantime = 3600
findtime = 600
```

```bash
# Khoi dong fail2ban
sudo systemctl enable fail2ban
sudo systemctl start fail2ban

# Xem trang thai
sudo fail2ban-client status sshd

# Xem IP bi ban
sudo fail2ban-client status sshd | grep "Banned IP"

# Unban IP
sudo fail2ban-client set sshd unbanip 192.168.1.100
```

## 8.4 Firewall Nang Cao

### Cau hinh UFW cho server web
```bash
# Reset rules
sudo ufw reset

# Mac dinh: chan tat ca incoming, cho phep outgoing
sudo ufw default deny incoming
sudo ufw default allow outgoing

# Cho phep SSH (port tuy chinh)
sudo ufw allow 2222/tcp

# Cho phep web
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp

# Gioi han SSH (chong brute force)
sudo ufw limit 2222/tcp

# Cho phep tu mang noi bo
sudo ufw allow from 192.168.1.0/24

# Bat firewall
sudo ufw enable
```

### Rate Limiting voi iptables
```bash
# Gioi han so ket noi SSH moi
sudo iptables -A INPUT -p tcp --dport 22 \
    -m state --state NEW \
    -m recent --set --name SSH

sudo iptables -A INPUT -p tcp --dport 22 \
    -m state --state NEW \
    -m recent --update --seconds 60 --hitcount 4 --name SSH \
    -j DROP
```

## 8.5 Cap Nhat He Thong

```bash
# Ubuntu/Debian
sudo apt update && sudo apt upgrade -y

# Tu dong cap nhat bao mat
sudo apt install unattended-upgrades
sudo dpkg-reconfigure unattended-upgrades

# CentOS/RHEL
sudo yum update -y
# hoac
sudo dnf upgrade -y

# Kiem tra goi can cap nhat
apt list --upgradable

# Chi cap nhat bao mat
sudo apt-get -s dist-upgrade | grep "^Inst" | grep -i security
```

### Cau hinh tu dong cap nhat
File: `/etc/apt/apt.conf.d/50unattended-upgrades`
```
Unattended-Upgrade::Allowed-Origins {
    "${distro_id}:${distro_codename}-security";
};
Unattended-Upgrade::Automatic-Reboot "false";
Unattended-Upgrade::Mail "admin@example.com";
```

## 8.6 Giam Sat Va Log

### Xem log bao mat
```bash
# Log xac thuc (dang nhap)
sudo tail -f /var/log/auth.log       # Ubuntu
sudo tail -f /var/log/secure         # CentOS

# Xem dang nhap that bai
sudo grep "Failed password" /var/log/auth.log
sudo grep "Failed password" /var/log/auth.log | awk '{print $11}' | sort | uniq -c | sort -rn

# Xem dang nhap thanh cong
sudo grep "Accepted" /var/log/auth.log

# Log he thong
sudo journalctl -p err --since "1 hour ago"
```

### Audit system
```bash
# Cai dat auditd
sudo apt install auditd

# Bat dau giam sat
sudo systemctl enable auditd
sudo systemctl start auditd

# Giam sat file quan trong
sudo auditctl -w /etc/passwd -p wa -k user_changes
sudo auditctl -w /etc/shadow -p wa -k password_changes
sudo auditctl -w /etc/sudoers -p wa -k sudo_changes

# Xem audit log
sudo ausearch -k user_changes
sudo aureport --auth
```

### Kiem tra tinh toan ven file
```bash
# Su dung AIDE (Advanced Intrusion Detection Environment)
sudo apt install aide

# Khoi tao database
sudo aide --init
sudo cp /var/lib/aide/aide.db.new /var/lib/aide/aide.db

# Kiem tra thay doi
sudo aide --check
```

## 8.7 Ma Hoa Du Lieu

### Ma hoa disk voi LUKS
```bash
# Cai dat
sudo apt install cryptsetup

# Ma hoa partition
sudo cryptsetup luksFormat /dev/sdb1

# Mo partition da ma hoa
sudo cryptsetup open /dev/sdb1 encrypted_disk

# Format va mount
sudo mkfs.ext4 /dev/mapper/encrypted_disk
sudo mount /dev/mapper/encrypted_disk /mnt/secure

# Dong
sudo umount /mnt/secure
sudo cryptsetup close encrypted_disk
```

### GPG - Ma hoa file
```bash
# Tao key pair
gpg --full-generate-key

# Ma hoa file
gpg -e -r recipient@email.com file.txt

# Giai ma
gpg -d file.txt.gpg > file.txt

# Ky so file
gpg --sign file.txt

# Xac minh chu ky
gpg --verify file.txt.gpg
```

## 8.8 Hardening He Thong

### Tat service khong can thiet
```bash
# Liet ke service dang chay
sudo systemctl list-units --type=service --state=running

# Tat service khong can
sudo systemctl stop bluetooth
sudo systemctl disable bluetooth

# Kiem tra port dang mo
ss -tlnp
# Dong cac port khong can thiet
```

### Cau hinh sysctl (kernel parameters)
File: `/etc/sysctl.d/99-security.conf`
```bash
# Tat IP forwarding (neu khong lam router)
net.ipv4.ip_forward = 0

# Chan ICMP redirect
net.ipv4.conf.all.accept_redirects = 0
net.ipv4.conf.all.send_redirects = 0

# Chong SYN flood
net.ipv4.tcp_syncookies = 1
net.ipv4.tcp_max_syn_backlog = 2048

# An thong tin kernel
kernel.dmesg_restrict = 1
kernel.kptr_restrict = 2

# Chan ping (tuy chon)
# net.ipv4.icmp_echo_ignore_all = 1
```

```bash
# Ap dung
sudo sysctl -p /etc/sysctl.d/99-security.conf
```

### File permissions quan trong
```bash
# Dam bao quyen dung cho file nhay cam
sudo chmod 600 /etc/shadow
sudo chmod 644 /etc/passwd
sudo chmod 640 /etc/group
sudo chmod 600 /etc/ssh/sshd_config
sudo chmod 700 /root

# Tim file SUID/SGID (co the la rui ro bao mat)
find / -perm -4000 -type f 2>/dev/null
find / -perm -2000 -type f 2>/dev/null

# Tim file writable boi everyone
find / -perm -002 -type f 2>/dev/null
```

## 8.9 SELinux / AppArmor

### AppArmor (Ubuntu)
```bash
# Xem trang thai
sudo apparmor_status

# Dat profile vao enforce mode
sudo aa-enforce /etc/apparmor.d/profile_name

# Dat vao complain mode (chi ghi log)
sudo aa-complain /etc/apparmor.d/profile_name
```

### SELinux (CentOS/RHEL)
```bash
# Xem trang thai
getenforce
sestatus

# Cac mode
# Enforcing: Chan va ghi log
# Permissive: Chi ghi log
# Disabled: Tat

# Thay doi mode tam thoi
sudo setenforce 1    # Enforcing
sudo setenforce 0    # Permissive

# Thay doi vinh vien: /etc/selinux/config
```

## 8.10 Checklist Bao Mat

- [ ] Cap nhat he thong thuong xuyen
- [ ] Su dung mat khau manh va key authentication
- [ ] Tat dang nhap root qua SSH
- [ ] Cau hinh firewall
- [ ] Cai dat Fail2Ban
- [ ] Tat service khong can thiet
- [ ] Giam sat log thuong xuyen
- [ ] Backup du lieu dinh ky
- [ ] Ma hoa du lieu nhay cam
- [ ] Kiem tra quyen file dinh ky
- [ ] Su dung 2FA khi co the
- [ ] Dat thoi han mat khau
- [ ] Gioi han quyen sudo

## Bai Tap

1. Cau hinh SSH server: doi port, tat root login, chi dung key auth
2. Cai dat va cau hinh Fail2Ban cho SSH
3. Cau hinh UFW theo nguyen tac chi mo port can thiet
4. Viet script kiem tra cac diem yeu bao mat co ban
5. Cau hinh tu dong cap nhat bao mat
6. Tim tat ca file SUID/SGID tren he thong va danh gia rui ro
