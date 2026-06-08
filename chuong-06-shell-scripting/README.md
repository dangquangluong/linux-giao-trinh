# Chuong 6: Shell Scripting (Bash)

## 6.1 Gioi Thieu Shell Script

Shell script la file text chua cac lenh Linux, duoc thuc thi theo thu tu. Bash (Bourne Again Shell) la shell pho bien nhat.

### Tao va chay script
```bash
# Tao file script
nano myscript.sh

# Noi dung co ban
#!/bin/bash
echo "Hello World"

# Cap quyen thuc thi
chmod +x myscript.sh

# Chay script
./myscript.sh
bash myscript.sh
```

### Dong dau tien: Shebang
```bash
#!/bin/bash          # Su dung Bash
#!/bin/sh            # Su dung sh (POSIX)
#!/usr/bin/env bash  # Tim bash trong PATH
```

## 6.2 Bien (Variables)

```bash
#!/bin/bash

# Gan bien (KHONG co khoang trang quanh dau =)
name="Linux"
version=22
today=$(date +%Y-%m-%d)

# Su dung bien
echo "He dieu hanh: $name"
echo "Version: ${version}.04"
echo "Hom nay: $today"

# Bien chi doc
readonly PI=3.14159

# Xoa bien
unset name

# Bien moi truong
export MY_VAR="value"
echo $HOME
echo $USER
echo $PATH
echo $PWD
echo $SHELL
```

### Bien dac biet
```bash
$0       # Ten script
$1-$9    # Tham so dong lenh (argument)
$#       # So luong tham so
$@       # Tat ca tham so (tung tu)
$*       # Tat ca tham so (mot chuoi)
$?       # Exit code cua lenh truoc
$$       # PID cua script hien tai
$!       # PID cua process background cuoi cung
```

## 6.3 Input Tu Nguoi Dung

```bash
#!/bin/bash

# Doc input
echo -n "Nhap ten cua ban: "
read name
echo "Xin chao, $name!"

# Doc voi prompt
read -p "Nhap tuoi: " age

# Doc mat khau (an ky tu)
read -sp "Nhap password: " password
echo ""

# Doc voi gia tri mac dinh
read -p "Nhap port [8080]: " port
port=${port:-8080}
echo "Port: $port"
```

## 6.4 Cau Truc Dieu Kien (If/Else)

### Cu phap co ban
```bash
if [ dieu_kien ]; then
    # lenh khi dung
elif [ dieu_kien_khac ]; then
    # lenh khi dieu kien khac dung
else
    # lenh khi tat ca sai
fi
```

### So sanh so
```bash
if [ $a -eq $b ]; then echo "bang"; fi
if [ $a -ne $b ]; then echo "khac"; fi
if [ $a -gt $b ]; then echo "lon hon"; fi
if [ $a -lt $b ]; then echo "nho hon"; fi
if [ $a -ge $b ]; then echo "lon hon hoac bang"; fi
if [ $a -le $b ]; then echo "nho hon hoac bang"; fi
```

### So sanh chuoi
```bash
if [ "$str1" = "$str2" ]; then echo "bang"; fi
if [ "$str1" != "$str2" ]; then echo "khac"; fi
if [ -z "$str" ]; then echo "chuoi rong"; fi
if [ -n "$str" ]; then echo "chuoi khong rong"; fi
```

### Kiem tra file
```bash
if [ -f "$file" ]; then echo "file ton tai"; fi
if [ -d "$dir" ]; then echo "thu muc ton tai"; fi
if [ -e "$path" ]; then echo "ton tai (file hoac dir)"; fi
if [ -r "$file" ]; then echo "co quyen doc"; fi
if [ -w "$file" ]; then echo "co quyen ghi"; fi
if [ -x "$file" ]; then echo "co quyen thuc thi"; fi
if [ -s "$file" ]; then echo "file khong rong"; fi
```

### Toan tu logic
```bash
if [ $a -gt 0 ] && [ $a -lt 100 ]; then
    echo "a nam trong khoang 1-99"
fi

if [ "$os" = "ubuntu" ] || [ "$os" = "debian" ]; then
    echo "He dieu hanh dung nhan Debian"
fi

# Hoac dung [[ ]] (Bash extension)
if [[ $a -gt 0 && $a -lt 100 ]]; then
    echo "a nam trong khoang 1-99"
fi
```

### Case statement
```bash
case $option in
    start)
        echo "Bat dau..."
        ;;
    stop)
        echo "Dung lai..."
        ;;
    restart)
        echo "Khoi dong lai..."
        ;;
    *)
        echo "Su dung: $0 {start|stop|restart}"
        exit 1
        ;;
esac
```

## 6.5 Vong Lap (Loops)

### For loop
```bash
# Duyet qua danh sach
for item in apple banana cherry; do
    echo "Trai cay: $item"
done

# Duyet qua file
for file in /var/log/*.log; do
    echo "Log file: $file"
done

# Vong lap so (C-style)
for ((i=1; i<=10; i++)); do
    echo "So: $i"
done

# Range
for i in $(seq 1 5); do
    echo $i
done
```

### While loop
```bash
count=1
while [ $count -le 5 ]; do
    echo "Lan thu: $count"
    ((count++))
done

# Doc file tung dong
while IFS= read -r line; do
    echo "Dong: $line"
done < input.txt
```

### Until loop
```bash
count=1
until [ $count -gt 5 ]; do
    echo "Count: $count"
    ((count++))
done
```

### break va continue
```bash
for i in $(seq 1 10); do
    if [ $i -eq 5 ]; then
        continue    # Bo qua so 5
    fi
    if [ $i -eq 8 ]; then
        break       # Dung tai so 8
    fi
    echo $i
done
```

## 6.6 Ham (Functions)

```bash
#!/bin/bash

# Dinh nghia ham
greet() {
    local name=$1    # Bien cuc bo
    echo "Xin chao, $name!"
}

# Ham co return value
add() {
    local result=$(($1 + $2))
    echo $result     # "Return" bang echo
}

# Ham kiem tra
is_root() {
    if [ $(id -u) -eq 0 ]; then
        return 0     # True
    else
        return 1     # False
    fi
}

# Goi ham
greet "Linux"
sum=$(add 5 3)
echo "Tong: $sum"

if is_root; then
    echo "Ban dang chay voi quyen root"
else
    echo "Ban khong co quyen root"
fi
```

## 6.7 Xu Ly Chuoi

```bash
str="Hello Linux World"

# Do dai chuoi
echo ${#str}                  # 17

# Cat chuoi
echo ${str:0:5}               # Hello
echo ${str:6}                 # Linux World

# Thay the
echo ${str/Linux/Ubuntu}      # Hello Ubuntu World
echo ${str//l/L}              # HeLLo Linux WorLd

# Xoa pattern
filename="report.tar.gz"
echo ${filename%.gz}          # report.tar
echo ${filename%%.*}          # report
echo ${filename#*.}           # tar.gz
echo ${filename##*.}          # gz

# Mac dinh
echo ${var:-"gia tri mac dinh"}   # Neu var rong, dung gia tri mac dinh
echo ${var:="gia tri gan"}        # Neu var rong, gan va dung gia tri
```

## 6.8 Mang (Arrays)

```bash
#!/bin/bash

# Khai bao mang
fruits=("apple" "banana" "cherry" "date")

# Truy cap phan tu
echo ${fruits[0]}             # apple
echo ${fruits[2]}             # cherry

# Tat ca phan tu
echo ${fruits[@]}

# So phan tu
echo ${#fruits[@]}            # 4

# Them phan tu
fruits+=("elderberry")

# Duyet mang
for fruit in "${fruits[@]}"; do
    echo "- $fruit"
done

# Xoa phan tu
unset fruits[1]

# Associative array (Bash 4+)
declare -A config
config[host]="localhost"
config[port]="3306"
config[user]="admin"

echo "Host: ${config[host]}"
echo "Port: ${config[port]}"
```

## 6.9 Xu Ly Loi Va Debug

```bash
#!/bin/bash

# Thoat ngay khi co loi
set -e

# Bao loi khi dung bien chua khai bao
set -u

# Bao loi trong pipe
set -o pipefail

# Ket hop (khuyen nghi)
set -euo pipefail

# Debug - in tung lenh truoc khi chay
set -x

# Trap - bat su kien
cleanup() {
    echo "Don dep..."
    rm -f /tmp/mytemp.*
}
trap cleanup EXIT      # Chay cleanup khi script ket thuc
trap cleanup ERR       # Chay cleanup khi co loi

# Kiem tra exit code
if ! command -v docker &>/dev/null; then
    echo "ERROR: Docker chua duoc cai dat"
    exit 1
fi
```

## 6.10 Best Practices

1. Luon bat dau voi `#!/bin/bash`
2. Su dung `set -euo pipefail` de bat loi som
3. Dung `""` quanh bien: `"$var"` thay vi `$var`
4. Dung bien cuc bo trong ham: `local var=value`
5. Kiem tra dieu kien truoc khi thuc hien thao tac quan trong
6. Viet log va thong bao ro rang
7. Them comment giai thich logic phuc tap
8. Su dung exit code phu hop (0 = thanh cong, != 0 la loi)

## Bai Tap

1. Viet script kiem tra mot file co ton tai khong, neu co thi in so dong
2. Viet script tinh tong cac so tu 1 den N (N nhap tu ban phim)
3. Viet script rename hang loat file .txt thanh .bak
4. Viet script backup thu muc voi timestamp
5. Viet script giam sat disk va gui canh bao khi qua 80%
6. Viet script doc file CSV va in ra dang bang
