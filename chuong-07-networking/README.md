# Chuong 7: Networking

## 7.1 Khai Niem Mang Co Ban

### Mo hinh OSI (7 lop)
| Lop | Ten | Vi Du |
|-----|-----|-------|
| 7 | Application | HTTP, FTP, SSH, DNS |
| 6 | Presentation | SSL/TLS, JPEG |
| 5 | Session | NetBIOS |
| 4 | Transport | TCP, UDP |
| 3 | Network | IP, ICMP, ARP |
| 2 | Data Link | Ethernet, WiFi |
| 1 | Physical | Cap mang, song radio |

### Dia chi IP
- **IPv4**: 32 bit, vi du: 192.168.1.100
- **IPv6**: 128 bit, vi du: 2001:db8::1
- **Subnet mask**: Xac dinh phan network va host
- **Gateway**: Cong ra ngoai mang

### Cac dia chi dac biet
| Dia Chi | Y Nghia |
|---------|---------|
| 127.0.0.1 | Localhost (loopback) |
| 10.0.0.0/8 | Mang noi bo (Private) |
| 172.16.0.0/12 | Mang noi bo (Private) |
| 192.168.0.0/16 | Mang noi bo (Private) |
| 0.0.0.0 | Tat ca interfaces |
| 255.255.255.255 | Broadcast |

## 7.2 Cau Hinh Mang

### Xem thong tin mang
```bash
# Xem IP cua cac interface
ip addr show
ip a                       # Viet tat

# Xem chi interface cu the
ip addr show eth0

# Xem routing table
ip route show
ip r

# Xem interface dang hoat dong
ip link show

# Lenh cu (van dung duoc)
ifconfig
route -n
```

### Cau hinh IP tinh (Netplan - Ubuntu 18.04+)
File: `/etc/netplan/01-config.yaml`
```yaml
network:
  version: 2
  ethernets:
    eth0:
      dhcp4: no
      addresses:
        - 192.168.1.100/24
      gateway4: 192.168.1.1
      nameservers:
        addresses:
          - 8.8.8.8
          - 8.8.4.4
```

```bash
# Ap dung cau hinh
sudo netplan apply
```

### Cau hinh DNS
```bash
# File cau hinh DNS
cat /etc/resolv.conf

# Them DNS server
nameserver 8.8.8.8
nameserver 1.1.1.1

# File hosts (phan giai ten cuc bo)
sudo nano /etc/hosts
# 192.168.1.50  myserver.local
```

## 7.3 Cac Lenh Mang Quan Trong

### ping - Kiem tra ket noi
```bash
ping google.com            # Ping lien tuc
ping -c 4 192.168.1.1     # Ping 4 lan
ping -i 2 host            # Ping moi 2 giay
```

### traceroute - Theo doi duong di
```bash
traceroute google.com
tracepath google.com       # Khong can quyen root
```

### nslookup / dig - Truy van DNS
```bash
nslookup google.com
dig google.com
dig +short google.com      # Chi tra ve IP
dig MX gmail.com           # Truy van MX record
```

### curl / wget - Tai file va test HTTP
```bash
# Tai file
wget https://example.com/file.zip
curl -O https://example.com/file.zip

# Xem response HTTP
curl -I https://example.com          # Chi header
curl -v https://example.com          # Chi tiet
curl -X POST -d "data" url           # POST request

# Tai va luu voi ten khac
wget -O myfile.zip https://example.com/file.zip
curl -o myfile.zip https://example.com/file.zip
```

### netstat / ss - Xem ket noi mang
```bash
# Tat ca ket noi
ss -a
netstat -a

# Port dang listen
ss -tlnp
netstat -tlnp

# Ket noi TCP dang hoat dong
ss -tp

# Thong ke
ss -s
netstat -s
```

### nmap - Quet mang (can cai dat)
```bash
# Quet port tren host
nmap 192.168.1.1

# Quet subnet
nmap 192.168.1.0/24

# Quet port cu the
nmap -p 80,443,22 host

# Quet tat ca port
nmap -p- host

# Quet service version
nmap -sV host
```

## 7.4 SSH (Secure Shell)

### Ket noi SSH
```bash
# Ket noi co ban
ssh user@hostname
ssh user@192.168.1.100

# Su dung port khac
ssh -p 2222 user@host

# Thuc thi lenh tu xa
ssh user@host "ls -la /var/www"
```

### SSH Key Authentication
```bash
# Tao key pair
ssh-keygen -t ed25519 -C "my@email.com"
# Hoac RSA
ssh-keygen -t rsa -b 4096

# Copy public key sang server
ssh-copy-id user@server

# Hoac thu cong
cat ~/.ssh/id_ed25519.pub | ssh user@server "mkdir -p ~/.ssh && cat >> ~/.ssh/authorized_keys"
```

### Cau hinh SSH Client
File: `~/.ssh/config`
```
Host myserver
    HostName 192.168.1.100
    User admin
    Port 2222
    IdentityFile ~/.ssh/id_ed25519

Host production
    HostName prod.example.com
    User deploy
    ForwardAgent yes
```

```bash
# Ket noi bang alias
ssh myserver
```

### Bao mat SSH Server
File: `/etc/ssh/sshd_config`
```bash
# Doi port mac dinh
Port 2222

# Tat dang nhap bang root
PermitRootLogin no

# Chi cho phep key authentication
PasswordAuthentication no
PubkeyAuthentication yes

# Gioi han so lan dang nhap that bai
MaxAuthTries 3

# Chi cho phep user cu the
AllowUsers admin deploy
```

```bash
# Restart SSH service
sudo systemctl restart sshd
```

### SCP va SFTP - Truyen file
```bash
# SCP: Copy file den server
scp file.txt user@server:/path/
scp -r folder/ user@server:/path/

# SCP: Copy tu server ve
scp user@server:/path/file.txt ./

# SFTP: Truyen file tuong tac
sftp user@server
> put localfile.txt
> get remotefile.txt
> ls
> cd /path
> quit
```

## 7.5 Firewall

### UFW (Uncomplicated Firewall - Ubuntu)
```bash
# Bat/tat firewall
sudo ufw enable
sudo ufw disable

# Xem trang thai
sudo ufw status verbose

# Cho phep port
sudo ufw allow 22/tcp
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp

# Cho phep service
sudo ufw allow ssh
sudo ufw allow http
sudo ufw allow https

# Chan port
sudo ufw deny 3306/tcp

# Cho phep tu IP cu the
sudo ufw allow from 192.168.1.0/24 to any port 22

# Xoa rule
sudo ufw delete allow 80/tcp

# Reset tat ca rule
sudo ufw reset
```

### iptables (Nang cao)
```bash
# Xem rules hien tai
sudo iptables -L -n -v

# Cho phep SSH
sudo iptables -A INPUT -p tcp --dport 22 -j ACCEPT

# Cho phep HTTP/HTTPS
sudo iptables -A INPUT -p tcp --dport 80 -j ACCEPT
sudo iptables -A INPUT -p tcp --dport 443 -j ACCEPT

# Chan tat ca ket noi den (mac dinh)
sudo iptables -P INPUT DROP

# Cho phep ket noi da thiet lap
sudo iptables -A INPUT -m state --state ESTABLISHED,RELATED -j ACCEPT

# Cho phep localhost
sudo iptables -A INPUT -i lo -j ACCEPT

# Luu rules
sudo iptables-save > /etc/iptables/rules.v4
```

### firewalld (CentOS/RHEL)
```bash
# Xem zone hien tai
sudo firewall-cmd --get-active-zones

# Them service
sudo firewall-cmd --permanent --add-service=http
sudo firewall-cmd --permanent --add-service=https

# Them port
sudo firewall-cmd --permanent --add-port=8080/tcp

# Reload
sudo firewall-cmd --reload

# Xem rules
sudo firewall-cmd --list-all
```

## 7.6 Cong Cu Mang Nang Cao

### tcpdump - Bat goi tin mang
```bash
# Bat tat ca goi tin tren interface
sudo tcpdump -i eth0

# Loc theo port
sudo tcpdump -i eth0 port 80

# Loc theo host
sudo tcpdump -i eth0 host 192.168.1.100

# Luu ra file
sudo tcpdump -i eth0 -w capture.pcap

# Doc file pcap
tcpdump -r capture.pcap
```

### nc (netcat) - Cong cu mang da nang
```bash
# Test ket noi port
nc -zv host 80

# Quet nhieu port
nc -zv host 20-100

# Tao server don gian
nc -l 8080

# Gui du lieu
echo "Hello" | nc host 8080
```

## 7.7 DNS

### Cau hinh DNS Server (bind9)
```bash
sudo apt install bind9

# File cau hinh chinh
/etc/bind/named.conf
/etc/bind/named.conf.local
/etc/bind/named.conf.options
```

### Quan ly DNS record
| Kieu | Chuc Nang | Vi Du |
|------|-----------|-------|
| A | IPv4 address | example.com -> 1.2.3.4 |
| AAAA | IPv6 address | example.com -> 2001:db8::1 |
| CNAME | Alias | www -> example.com |
| MX | Mail server | mail.example.com |
| NS | Name server | ns1.example.com |
| TXT | Text record | SPF, DKIM |
| PTR | Reverse DNS | IP -> domain |

## Bai Tap

1. Cau hinh IP tinh cho may ao cua ban
2. Su dung SSH key de dang nhap vao may khac khong can password
3. Cau hinh UFW cho phep chi SSH, HTTP, HTTPS
4. Viet script kiem tra ket noi mang den nhieu host
5. Su dung tcpdump de bat va phan tich goi tin HTTP
6. Cau hinh SSH config de ket noi nhanh den server
