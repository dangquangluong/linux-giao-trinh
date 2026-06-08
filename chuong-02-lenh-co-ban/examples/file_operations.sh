#!/bin/bash
# =============================================================================
# Chuong 2: Thuc hanh thao tac file va thu muc
# =============================================================================

echo "=== THUC HANH THAO TAC FILE VA THU MUC ==="
echo ""

# Tao thu muc lam viec
WORKDIR="/tmp/linux-lab-ch02"
rm -rf "$WORKDIR"
mkdir -p "$WORKDIR"
cd "$WORKDIR"

echo "1. Tao cau truc thu muc..."
mkdir -p project/{src,docs,tests,config}
echo "   Da tao: project/src, project/docs, project/tests, project/config"

echo ""
echo "2. Tao cac file mau..."
echo "Day la file README" > project/docs/README.txt
echo "Source code chinh" > project/src/main.txt
echo "File cau hinh" > project/config/settings.txt
date > project/docs/created_date.txt

# Tao nhieu file cung luc
for i in $(seq 1 5); do
    echo "Noi dung file test $i" > "project/tests/test_$i.txt"
done
echo "   Da tao cac file trong cac thu muc"

echo ""
echo "3. Liet ke cau truc thu muc..."
echo "   Cau truc:"
find project -type f | sort | while read f; do
    echo "   $f"
done

echo ""
echo "4. Sao chep thu muc..."
cp -r project project-backup
echo "   Da sao chep project/ -> project-backup/"

echo ""
echo "5. Di chuyen va doi ten file..."
mv project/docs/README.txt project/docs/HUONG_DAN.txt
echo "   Da doi ten README.txt -> HUONG_DAN.txt"

echo ""
echo "6. Tim kiem file..."
echo "   Tim tat ca file .txt:"
find . -name "*.txt" -type f | head -10

echo ""
echo "7. Tim kiem noi dung trong file..."
echo "   Cac file chua tu 'test':"
grep -rl "test" project/

echo ""
echo "8. Thong tin file..."
echo "   Chi tiet file HUONG_DAN.txt:"
ls -la project/docs/HUONG_DAN.txt

echo ""
echo "9. Dem so file trong tung thu muc..."
for dir in project/*/; do
    count=$(find "$dir" -type f | wc -l)
    echo "   $dir: $count file(s)"
done

echo ""
echo "10. Nen thu muc..."
tar -czf project.tar.gz project/
echo "    Da tao project.tar.gz"
echo "    Kich thuoc: $(ls -lh project.tar.gz | awk '{print $5}')"

echo ""
echo "11. Xem noi dung file nen..."
echo "    Noi dung archive:"
tar -tzf project.tar.gz | head -10

echo ""
echo "12. Don dep..."
rm -rf "$WORKDIR"
echo "    Da xoa thu muc tam: $WORKDIR"

echo ""
echo "=== HOAN THANH BAI THUC HANH! ==="
