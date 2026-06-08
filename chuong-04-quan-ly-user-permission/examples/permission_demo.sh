#!/bin/bash
# =============================================================================
# Chuong 4: Demo phan quyen trong Linux
# =============================================================================

echo "============================================="
echo "   DEMO HE THONG PHAN QUYEN LINUX"
echo "============================================="
echo ""

# Thu muc lam viec
WORKDIR="/tmp/permission-demo"
rm -rf "$WORKDIR"
mkdir -p "$WORKDIR"
cd "$WORKDIR"

echo "=== 1. TAO FILE VA XEM QUYEN MAC DINH ==="
echo ""
touch file_normal.txt
mkdir dir_normal
echo "File vua tao:"
ls -la file_normal.txt
echo "Thu muc vua tao:"
ls -ld dir_normal
echo ""
echo "Umask hien tai: $(umask)"
echo "(File mac dinh: 666 - $(umask) = $((0666 & ~$(umask) | 0)))"

echo ""
echo "=== 2. THAY DOI QUYEN BANG SO (OCTAL) ==="
echo ""
chmod 755 file_normal.txt
echo "chmod 755: $(ls -la file_normal.txt | awk '{print $1}')"
chmod 644 file_normal.txt
echo "chmod 644: $(ls -la file_normal.txt | awk '{print $1}')"
chmod 600 file_normal.txt
echo "chmod 600: $(ls -la file_normal.txt | awk '{print $1}')"

echo ""
echo "=== 3. THAY DOI QUYEN BANG CHU (SYMBOLIC) ==="
echo ""
chmod 000 file_normal.txt
echo "Ban dau (000): $(ls -la file_normal.txt | awk '{print $1}')"
chmod u+rwx file_normal.txt
echo "u+rwx:         $(ls -la file_normal.txt | awk '{print $1}')"
chmod g+rx file_normal.txt
echo "g+rx:          $(ls -la file_normal.txt | awk '{print $1}')"
chmod o+r file_normal.txt
echo "o+r:           $(ls -la file_normal.txt | awk '{print $1}')"

echo ""
echo "=== 4. QUYEN DOI VOI THU MUC ==="
echo ""
mkdir -p testdir
touch testdir/file1.txt testdir/file2.txt

echo "Thu muc voi quyen 755 (binh thuong):"
chmod 755 testdir
ls -ld testdir
echo "  -> Co the: cd vao, liet ke, tao file"

echo ""
echo "Thu muc voi quyen 700 (chi owner):"
chmod 700 testdir
ls -ld testdir
echo "  -> Chi owner moi vao duoc"

echo ""
echo "=== 5. BANG THAM KHAO QUYEN ==="
echo ""
echo "So  | Quyen     | Y Nghia"
echo "----|-----------|--------"
echo "777 | rwxrwxrwx | Tat ca quyen cho tat ca (KHONG NEN dung)"
echo "755 | rwxr-xr-x | Owner full, group+others doc va thuc thi"
echo "700 | rwx------ | Chi owner co toan quyen"
echo "644 | rw-r--r-- | Owner doc/ghi, others chi doc"
echo "600 | rw------- | Chi owner doc/ghi"
echo "555 | r-xr-xr-x | Tat ca chi doc va thuc thi"
echo "444 | r--r--r-- | Tat ca chi doc"

echo ""
echo "=== 6. HARD LINK VA PERMISSION ==="
echo ""
echo "Noi dung goc" > original.txt
chmod 644 original.txt
ln original.txt hardlink.txt
echo "Original: $(ls -la original.txt | awk '{print $1, $2}')"
echo "Hardlink: $(ls -la hardlink.txt | awk '{print $1, $2}')"
echo "(Ca hai co cung inode va cung quyen)"

echo ""
echo "=== 7. SYMBOLIC LINK VA PERMISSION ==="
echo ""
ln -s original.txt symlink.txt
echo "Original: $(ls -la original.txt | awk '{print $1}')"
echo "Symlink:  $(ls -la symlink.txt | awk '{print $1}')"
echo "(Symlink luon hien thi lrwxrwxrwx, quyen thuc te la cua file goc)"

echo ""
echo "=== 8. THONG TIN USER VA GROUP ==="
echo ""
echo "User hien tai: $(whoami)"
echo "User ID: $(id -u)"
echo "Group chinh: $(id -gn)"
echo "Tat ca groups: $(groups)"

echo ""
echo "=== DON DEP ==="
rm -rf "$WORKDIR"
echo "Da xoa thu muc tam: $WORKDIR"

echo ""
echo "============================================="
echo "   KET THUC DEMO"
echo "============================================="
