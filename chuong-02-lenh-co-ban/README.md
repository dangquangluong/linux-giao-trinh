# Chuong 2: Lenh Co Ban Trong Linux

## 2.1 Di Chuyen Va Xem Thu Muc

### pwd - Xem thu muc hien tai
```bash
pwd
# /home/username
```

### cd - Di chuyen thu muc
```bash
cd /home           # Di chuyen den /home
cd ~               # Ve thu muc home cua nguoi dung
cd ..              # Len thu muc cha
cd -               # Ve thu muc truoc do
cd /var/log        # Di chuyen den duong dan tuyet doi
```

### ls - Liet ke noi dung thu muc
```bash
ls                 # Liet ke co ban
ls -l              # Hien thi chi tiet (long format)
ls -la             # Bao gom file an
ls -lh             # Kich thuoc dang doc duoc (human-readable)
ls -lt             # Sap xep theo thoi gian
ls -lR             # Liet ke de quy (recursive)
```

## 2.2 Thao Tac Voi File

### touch - Tao file moi
```bash
touch file.txt                 # Tao file rong
touch file1.txt file2.txt      # Tao nhieu file
touch -t 202301011200 file.txt # Thay doi timestamp
```

### cp - Sao chep file
```bash
cp source.txt dest.txt         # Sao chep file
cp -r folder1/ folder2/        # Sao chep thu muc (recursive)
cp -i file.txt backup/         # Hoi truoc khi ghi de
cp -p file.txt backup/         # Giu nguyen quyen va timestamp
```

### mv - Di chuyen/Doi ten file
```bash
mv old.txt new.txt             # Doi ten file
mv file.txt /tmp/              # Di chuyen file
mv -i file.txt dest/           # Hoi truoc khi ghi de
```

### rm - Xoa file
```bash
rm file.txt                    # Xoa file
rm -i file.txt                 # Hoi truoc khi xoa
rm -r folder/                  # Xoa thu muc va noi dung ben trong
rm -rf folder/                 # Xoa khong hoi (NGUY HIEM - can than!)
```

### mkdir - Tao thu muc
```bash
mkdir newdir                   # Tao thu muc
mkdir -p a/b/c                 # Tao thu muc long nhau
mkdir -m 755 mydir             # Tao voi quyen cu the
```

### rmdir - Xoa thu muc rong
```bash
rmdir emptydir                 # Chi xoa duoc thu muc rong
```

## 2.3 Xem Noi Dung File

### cat - Hien thi toan bo noi dung
```bash
cat file.txt                   # Xem noi dung file
cat -n file.txt                # Hien thi so dong
cat file1.txt file2.txt        # Noi nhieu file
```

### less / more - Xem theo trang
```bash
less largefile.txt             # Xem tung trang (q de thoat)
more largefile.txt             # Tuong tu less nhung it tinh nang hon
```

### head / tail - Xem dau/cuoi file
```bash
head -n 10 file.txt            # 10 dong dau
tail -n 20 file.txt            # 20 dong cuoi
tail -f /var/log/syslog        # Theo doi file theo thoi gian thuc
```

### wc - Dem dong, tu, ky tu
```bash
wc file.txt                    # Dem dong, tu, byte
wc -l file.txt                 # Chi dem so dong
wc -w file.txt                 # Chi dem so tu
```

## 2.4 Tim Kiem

### find - Tim kiem file
```bash
find / -name "*.log"                   # Tim file theo ten
find /home -type f -size +100M         # Tim file lon hon 100MB
find . -type f -mtime -7               # File thay doi trong 7 ngay
find . -type d -name "backup"          # Tim thu muc
find . -name "*.tmp" -delete           # Tim va xoa
```

### grep - Tim kiem noi dung trong file
```bash
grep "error" logfile.txt               # Tim dong chua "error"
grep -i "error" logfile.txt            # Khong phan biet hoa thuong
grep -r "TODO" /project/               # Tim de quy trong thu muc
grep -n "pattern" file.txt             # Hien thi so dong
grep -c "error" logfile.txt            # Dem so lan xuat hien
grep -v "debug" logfile.txt            # Hien thi dong KHONG chua "debug"
```

### which / whereis - Tim vi tri lenh
```bash
which python3                          # Duong dan cua lenh
whereis nginx                          # Vi tri binary, source, man page
```

## 2.5 Redirect Va Pipe

### Redirect output
```bash
echo "Hello" > file.txt                # Ghi de vao file
echo "World" >> file.txt               # Ghi them vao cuoi file
ls /nonexist 2> error.log              # Redirect loi (stderr)
command > output.txt 2>&1              # Redirect ca stdout va stderr
```

### Pipe (|)
```bash
ls -la | grep ".txt"                   # Loc ket qua
cat file.txt | sort                    # Sap xep noi dung
ps aux | grep nginx                    # Tim process
cat access.log | sort | uniq -c | sort -rn  # Dem va sap xep
```

## 2.6 Nen Va Giai Nen

### tar - Tao va giai nen archive
```bash
tar -czf archive.tar.gz folder/        # Nen voi gzip
tar -xzf archive.tar.gz                # Giai nen gzip
tar -cjf archive.tar.bz2 folder/       # Nen voi bzip2
tar -xjf archive.tar.bz2               # Giai nen bzip2
tar -tf archive.tar.gz                  # Xem noi dung archive
```

### zip/unzip
```bash
zip -r archive.zip folder/             # Nen thanh zip
unzip archive.zip                      # Giai nen zip
unzip -l archive.zip                   # Xem noi dung zip
```

## 2.7 Cac Lenh Tien Ich Khac

```bash
echo "Hello World"             # In ra man hinh
clear                          # Xoa man hinh (hoac Ctrl+L)
history                        # Xem lich su lenh
alias ll='ls -la'              # Tao lenh tat
man ls                         # Xem huong dan su dung lenh
date                           # Xem ngay gio
cal                            # Xem lich
```

## Bai Tap

1. Tao cau truc thu muc sau: `project/src/`, `project/docs/`, `project/tests/`
2. Tao 5 file .txt trong thu muc `project/docs/`
3. Sao chep toan bo thu muc `project/` sang `project-backup/`
4. Tim tat ca file `.txt` trong he thong co kich thuoc lon hon 1KB
5. Su dung pipe de dem so file trong thu muc `/etc/`
6. Nen thu muc `project/` thanh file `project.tar.gz`
7. Thuc hanh redirect: ghi danh sach file vao mot file text

## Meo Hay

- Nhan `Tab` de tu dong hoan thanh ten file/lenh
- Dung `Ctrl+R` de tim kiem trong lich su lenh
- Dung `!!` de chay lai lenh truoc do
- Dung `sudo !!` de chay lai lenh truoc do voi quyen root
