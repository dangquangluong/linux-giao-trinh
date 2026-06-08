# Chuong 3: He Thong File Trong Linux

## 3.1 Tong Quan Cau Truc Thu Muc

Linux su dung cau truc thu muc dang cay (tree) voi thu muc goc `/` (root directory).

### Cac Thu Muc Quan Trong

| Thu Muc | Chuc Nang |
|---------|-----------|
| `/` | Thu muc goc cua toan bo he thong |
| `/bin` | Cac lenh co ban (ls, cp, mv, cat...) |
| `/sbin` | Lenh quan tri he thong (fdisk, mkfs...) |
| `/etc` | File cau hinh he thong |
| `/home` | Thu muc ca nhan cua nguoi dung |
| `/root` | Thu muc home cua root |
| `/var` | Du lieu thay doi: log, mail, spool |
| `/tmp` | File tam thoi (bi xoa khi reboot) |
| `/usr` | Chuong trinh va thu vien nguoi dung |
| `/opt` | Phan mem cai dat thu cong |
| `/dev` | File thiet bi (device files) |
| `/proc` | He thong file ao chua thong tin process |
| `/sys` | Thong tin ve kernel va hardware |
| `/mnt` | Diem mount tam thoi |
| `/media` | Thiet bi luu tru gan ngoai (USB, CD) |
| `/boot` | File khoi dong (kernel, grub) |
| `/lib` | Thu vien he thong |

## 3.2 Kieu File Trong Linux

Linux co 7 kieu file:

| Ky Hieu | Kieu | Mo Ta |
|---------|------|-------|
| `-` | Regular file | File thuong (text, binary) |
| `d` | Directory | Thu muc |
| `l` | Symbolic link | Lien ket mem |
| `b` | Block device | Thiet bi khoi (dia cung) |
| `c` | Character device | Thiet bi ky tu (terminal) |
| `p` | Named pipe | FIFO |
| `s` | Socket | Socket file |

```bash
# Xem kieu file
ls -l
file document.pdf
stat myfile.txt
```

## 3.3 He Thong File (Filesystem)

### Cac loai filesystem pho bien

| Filesystem | Mo Ta |
|-----------|-------|
| ext4 | Mac dinh tren hau het distro Linux |
| xfs | Hieu suat cao, pho bien tren CentOS/RHEL |
| btrfs | Filesystem hien dai, ho tro snapshot |
| ntfs | He thong file cua Windows |
| vfat/fat32 | Tuong thich nhieu he dieu hanh |
| tmpfs | Filesystem tren RAM |
| nfs | Network File System |

### Xem filesystem dang su dung
```bash
df -Th               # Xem filesystem va dung luong
lsblk                # Liet ke cac thiet bi khoi
blkid                # Xem UUID va filesystem type
cat /etc/fstab       # Cau hinh mount khi boot
```

## 3.4 Quan Ly Disk

### Xem thong tin disk
```bash
# Xem toan bo disk va partition
lsblk

# Xem chi tiet dung luong
df -h

# Xem dung luong thu muc
du -sh /var/log
du -sh * | sort -rh | head -10   # Top 10 thu muc lon nhat

# Xem thong tin phan vung
fdisk -l             # Can quyen root
```

### Tao partition moi (Vi du voi disk /dev/sdb)
```bash
# Su dung fdisk
sudo fdisk /dev/sdb
# n -> tao moi
# p -> primary
# 1 -> so partition
# Enter -> mac dinh first sector
# +10G -> kich thuoc 10GB
# w -> ghi va thoat

# Format partition
sudo mkfs.ext4 /dev/sdb1

# Mount
sudo mkdir -p /mnt/data
sudo mount /dev/sdb1 /mnt/data
```

### Mount va Umount
```bash
# Mount thu cong
sudo mount /dev/sdb1 /mnt/data
sudo mount -t ntfs /dev/sdc1 /mnt/usb

# Umount
sudo umount /mnt/data

# Mount tu dong khi boot (them vao /etc/fstab)
# UUID=xxxx-xxxx  /mnt/data  ext4  defaults  0  2
```

## 3.5 File /etc/fstab

File nay dinh nghia cac filesystem duoc mount tu dong khi boot.

```
# <device>          <mount point>  <type>  <options>     <dump>  <pass>
UUID=abc-123        /              ext4    defaults      0       1
UUID=def-456        /home          ext4    defaults      0       2
UUID=ghi-789        swap           swap    sw            0       0
/dev/sdb1           /mnt/data      ext4    defaults,noatime  0   2
```

### Cac options pho bien:
- `defaults`: rw, suid, dev, exec, auto, nouser, async
- `noatime`: Khong cap nhat access time (tang hieu suat)
- `ro`: Read-only
- `noexec`: Khong cho phep thuc thi file
- `nosuid`: Khong cho phep SUID bit

## 3.6 LVM (Logical Volume Manager)

LVM cho phep quan ly disk linh hoat hon, co the thay doi kich thuoc phan vung khi dang chay.

### Khai niem
- **PV (Physical Volume)**: Disk vat ly
- **VG (Volume Group)**: Nhom cac PV lai
- **LV (Logical Volume)**: Phan vung logic tren VG

### Cac lenh LVM co ban
```bash
# Tao Physical Volume
sudo pvcreate /dev/sdb /dev/sdc

# Tao Volume Group
sudo vgcreate mydata /dev/sdb /dev/sdc

# Tao Logical Volume
sudo lvcreate -L 20G -n myvolume mydata

# Format va mount
sudo mkfs.ext4 /dev/mydata/myvolume
sudo mount /dev/mydata/myvolume /mnt/mydata

# Mo rong Logical Volume
sudo lvextend -L +10G /dev/mydata/myvolume
sudo resize2fs /dev/mydata/myvolume
```

## 3.7 Swap

Swap la vung luu tru tren disk duoc dung khi RAM day.

```bash
# Xem swap hien tai
swapon --show
free -h

# Tao swap file
sudo fallocate -l 2G /swapfile
sudo chmod 600 /swapfile
sudo mkswap /swapfile
sudo swapon /swapfile

# Them vao fstab de mount tu dong
echo '/swapfile swap swap sw 0 0' | sudo tee -a /etc/fstab
```

## 3.8 Lien Ket (Links)

### Hard link
```bash
ln original.txt hardlink.txt
# Cung tro den cung inode, xoa original van doc duoc hardlink
```

### Symbolic link (Soft link)
```bash
ln -s /path/to/original symlink
# Tuong tu shortcut, xoa original thi symlink bi hong
```

### So sanh
| Dac Diem | Hard Link | Soft Link |
|----------|-----------|-----------|
| Qua partition | Khong | Co |
| Link den thu muc | Khong | Co |
| Xoa file goc | Van hoat dong | Bi hong |
| Inode | Cung inode | Khac inode |

## Bai Tap

1. Xem cau truc thu muc cua he thong bang `lsblk` va `df -h`
2. Tao mot file swap 1GB va kich hoat no
3. Tao hard link va soft link, sau do xoa file goc va quan sat su khac biet
4. Tim 10 thu muc chiem nhieu dung luong nhat trong `/var`
5. Doc va giai thich noi dung file `/etc/fstab` tren may ban
