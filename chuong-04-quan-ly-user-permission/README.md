# Chuong 4: Quan Ly User Va Permission

## 4.1 Quan Ly Nguoi Dung (User)

### Thong tin nguoi dung
```bash
# Xem thong tin user hien tai
whoami
id

# Xem thong tin user bat ky
id username
finger username    # Can cai dat goi finger

# File luu thong tin user
cat /etc/passwd    # Danh sach user
cat /etc/shadow    # Mat khau (ma hoa)
cat /etc/group     # Danh sach group
```

### Cau truc file /etc/passwd
```
username:x:UID:GID:comment:home_dir:shell
```

Vi du:
```
john:x:1001:1001:John Doe:/home/john:/bin/bash
```

### Tao nguoi dung moi
```bash
# Tao user co ban
sudo useradd username

# Tao user voi cac tuy chon
sudo useradd -m -s /bin/bash -c "Nguyen Van A" -G sudo,docker nguyenvana

# Giai thich:
# -m: Tao thu muc home
# -s: Shell mac dinh
# -c: Comment (ten day du)
# -G: Them vao cac group phu

# Dat mat khau
sudo passwd username
```

### Sua thong tin user
```bash
# Doi ten user
sudo usermod -l newname oldname

# Them user vao group
sudo usermod -aG docker username

# Doi shell
sudo usermod -s /bin/zsh username

# Khoa tai khoan
sudo usermod -L username

# Mo khoa
sudo usermod -U username
```

### Xoa user
```bash
sudo userdel username          # Xoa user, giu lai home
sudo userdel -r username       # Xoa user va thu muc home
```

## 4.2 Quan Ly Nhom (Group)

```bash
# Tao nhom moi
sudo groupadd developers

# Them user vao nhom
sudo usermod -aG developers username

# Xem cac nhom cua user
groups username

# Xoa user khoi nhom
sudo gpasswd -d username developers

# Xoa nhom
sudo groupdel developers

# Liet ke thanh vien nhom
getent group developers
```

## 4.3 He Thong Phan Quyen (Permission)

### Cau truc quyen
```
-rwxr-xr-- 1 owner group size date filename
```

| Vi Tri | Y Nghia |
|--------|---------|
| Ky tu 1 | Kieu file (- file, d dir, l link) |
| Ky tu 2-4 | Quyen cua owner (user) |
| Ky tu 5-7 | Quyen cua group |
| Ky tu 8-10 | Quyen cua others |

### Cac quyen co ban

| Ky Hieu | So | Y Nghia cho File | Y Nghia cho Thu Muc |
|---------|-----|-----------------|---------------------|
| r | 4 | Doc noi dung | Liet ke noi dung |
| w | 2 | Ghi/sua noi dung | Tao/xoa file trong do |
| x | 1 | Thuc thi | Truy cap (cd vao) |

### chmod - Thay doi quyen

#### Dang so (Octal)
```bash
chmod 755 file.sh      # rwxr-xr-x
chmod 644 file.txt     # rw-r--r--
chmod 700 secret/      # rwx------
chmod 600 private.key  # rw-------
```

#### Dang chu (Symbolic)
```bash
chmod u+x script.sh       # Them quyen execute cho owner
chmod g+w file.txt         # Them quyen write cho group
chmod o-r file.txt         # Bo quyen read cho others
chmod a+r file.txt         # Them quyen read cho tat ca
chmod u=rwx,g=rx,o=r file  # Dat quyen cu the
```

### chown - Doi chu so huu
```bash
sudo chown user file.txt              # Doi owner
sudo chown user:group file.txt        # Doi owner va group
sudo chown -R user:group folder/      # Doi de quy cho thu muc
```

### chgrp - Doi nhom
```bash
sudo chgrp developers project/
sudo chgrp -R www-data /var/www/
```

## 4.4 Quyen Dac Biet

### SUID (Set User ID)
Khi thuc thi, process chay voi quyen cua owner file (khong phai nguoi chay).

```bash
chmod u+s program        # Dat SUID
chmod 4755 program       # SUID + rwxr-xr-x
ls -la /usr/bin/passwd   # Vi du: -rwsr-xr-x
```

### SGID (Set Group ID)
- Voi file: Process chay voi quyen cua group
- Voi thu muc: File moi tao se thuoc group cua thu muc

```bash
chmod g+s folder/        # Dat SGID cho thu muc
chmod 2755 folder/       # SGID + rwxr-xr-x
```

### Sticky Bit
Chi owner cua file moi duoc xoa file trong thu muc (dung cho /tmp).

```bash
chmod +t folder/         # Dat sticky bit
chmod 1777 /tmp          # Sticky bit + rwxrwxrwx
ls -ld /tmp              # drwxrwxrwt
```

## 4.5 Umask

Umask dinh nghia quyen MAC DINH khi tao file/thu muc moi.

```bash
# Xem umask hien tai
umask

# Dat umask
umask 022    # File moi: 644, Thu muc moi: 755
umask 077    # File moi: 600, Thu muc moi: 700
```

### Cach tinh:
- Quyen thu muc = 777 - umask
- Quyen file = 666 - umask

## 4.6 ACL (Access Control List)

ACL cho phep phan quyen chi tiet hon chmod thong thuong.

```bash
# Cai dat ACL tools
sudo apt install acl

# Xem ACL
getfacl file.txt

# Dat ACL cho user cu the
setfacl -m u:john:rwx file.txt

# Dat ACL cho group
setfacl -m g:developers:rx folder/

# Xoa ACL
setfacl -x u:john file.txt

# Xoa toan bo ACL
setfacl -b file.txt
```

## 4.7 sudo Va su

### su - Chuyen doi user
```bash
su - username          # Dang nhap nhu user khac
su -                   # Dang nhap nhu root
```

### sudo - Thuc thi lenh voi quyen root
```bash
sudo command           # Chay 1 lenh voi quyen root
sudo -i                # Mo shell root
sudo -u user command   # Chay lenh voi quyen user khac
```

### Cau hinh sudo (/etc/sudoers)
```bash
# Mo file sudoers an toan
sudo visudo

# Cho phep user chay tat ca lenh
username ALL=(ALL:ALL) ALL

# Cho phep group
%developers ALL=(ALL:ALL) ALL

# Khong can nhap password
username ALL=(ALL) NOPASSWD: ALL

# Chi cho phep lenh cu the
username ALL=(ALL) /usr/bin/systemctl restart nginx
```

## Bai Tap

1. Tao 3 user moi: developer1, developer2, manager1
2. Tao group "devteam" va them developer1, developer2 vao
3. Tao thu muc `/project` voi quyen SGID cho group devteam
4. Dat quyen sao cho chi thanh vien devteam moi doc/ghi duoc trong `/project`
5. Cau hinh sudo cho manager1 co the restart nginx ma khong can password
6. Thuc hanh voi ACL: cho phep 1 user doc file ma khong thay doi quyen chmod
