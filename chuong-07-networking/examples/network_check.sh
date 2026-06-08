#!/bin/bash
# =============================================================================
# Chuong 7: Script kiem tra tinh trang mang
# =============================================================================
set -uo pipefail

echo "============================================="
echo "   KIEM TRA TINH TRANG MANG"
echo "   Thoi gian: $(date '+%Y-%m-%d %H:%M:%S')"
echo "============================================="
echo ""

# --- CAU HINH ---
HOSTS_TO_CHECK=("8.8.8.8" "1.1.1.1" "google.com" "github.com")
PORTS_TO_CHECK=("google.com:80" "google.com:443" "github.com:22")

# --- HAM ---

check_internet() {
    echo "=== 1. KIEM TRA KET NOI INTERNET ==="
    echo ""
    for host in "${HOSTS_TO_CHECK[@]}"; do
        if ping -c 1 -W 3 "$host" &>/dev/null; then
            echo "  [OK]    $host - Ket noi thanh cong"
        else
            echo "  [FAIL]  $host - Khong ket noi duoc"
        fi
    done
    echo ""
}

check_dns() {
    echo "=== 2. KIEM TRA DNS ==="
    echo ""
    if command -v nslookup &>/dev/null; then
        local result=$(nslookup google.com 2>/dev/null | grep -c "Address")
        if [ "$result" -gt 1 ]; then
            echo "  [OK]    DNS dang hoat dong binh thuong"
            echo "          Google.com -> $(nslookup google.com 2>/dev/null | grep 'Address' | tail -1 | awk '{print $2}')"
        else
            echo "  [FAIL]  DNS khong phan giai duoc"
        fi
    elif command -v dig &>/dev/null; then
        local ip=$(dig +short google.com 2>/dev/null | head -1)
        if [ -n "$ip" ]; then
            echo "  [OK]    DNS dang hoat dong: google.com -> $ip"
        else
            echo "  [FAIL]  DNS khong phan giai duoc"
        fi
    else
        echo "  [SKIP]  Khong co nslookup hoac dig"
    fi
    echo ""
}

check_interfaces() {
    echo "=== 3. THONG TIN NETWORK INTERFACES ==="
    echo ""
    if command -v ip &>/dev/null; then
        ip -4 addr show 2>/dev/null | grep -E "^[0-9]+:|inet " | while IFS= read -r line; do
            echo "  $line"
        done
    elif command -v ifconfig &>/dev/null; then
        ifconfig 2>/dev/null | grep -E "^[a-z]|inet " | while IFS= read -r line; do
            echo "  $line"
        done
    fi
    echo ""
}

check_routes() {
    echo "=== 4. BANG DINH TUYEN (ROUTING TABLE) ==="
    echo ""
    if command -v ip &>/dev/null; then
        ip route show 2>/dev/null | while IFS= read -r line; do
            echo "  $line"
        done
    fi
    echo ""
    echo "  Default gateway:"
    ip route show default 2>/dev/null | awk '{print "    " $0}'
    echo ""
}

check_ports() {
    echo "=== 5. KIEM TRA PORT ==="
    echo ""
    for entry in "${PORTS_TO_CHECK[@]}"; do
        local host=$(echo "$entry" | cut -d: -f1)
        local port=$(echo "$entry" | cut -d: -f2)

        if command -v nc &>/dev/null; then
            if nc -z -w 3 "$host" "$port" 2>/dev/null; then
                echo "  [OPEN]   $host:$port"
            else
                echo "  [CLOSED] $host:$port"
            fi
        elif command -v timeout &>/dev/null; then
            if timeout 3 bash -c "echo >/dev/tcp/$host/$port" 2>/dev/null; then
                echo "  [OPEN]   $host:$port"
            else
                echo "  [CLOSED] $host:$port"
            fi
        fi
    done
    echo ""
}

check_listening_ports() {
    echo "=== 6. PORTS DANG LISTEN TREN MAY ==="
    echo ""
    if command -v ss &>/dev/null; then
        ss -tlnp 2>/dev/null | head -15 | while IFS= read -r line; do
            echo "  $line"
        done
    elif command -v netstat &>/dev/null; then
        netstat -tlnp 2>/dev/null | head -15 | while IFS= read -r line; do
            echo "  $line"
        done
    fi
    echo ""
}

check_bandwidth() {
    echo "=== 7. THONG KE NETWORK ==="
    echo ""
    if [ -f /proc/net/dev ]; then
        echo "  Interface      RX (bytes)        TX (bytes)"
        echo "  ------------------------------------------------"
        cat /proc/net/dev | tail -n +3 | while IFS= read -r line; do
            iface=$(echo "$line" | awk -F: '{print $1}' | xargs)
            rx=$(echo "$line" | awk -F: '{print $2}' | awk '{print $1}')
            tx=$(echo "$line" | awk -F: '{print $2}' | awk '{print $9}')
            if [ "$rx" -gt 0 ] 2>/dev/null; then
                printf "  %-15s %-18s %s\n" "$iface" "$rx" "$tx"
            fi
        done
    fi
    echo ""
}

check_firewall() {
    echo "=== 8. TRANG THAI FIREWALL ==="
    echo ""
    if command -v ufw &>/dev/null; then
        status=$(sudo ufw status 2>/dev/null || echo "Khong co quyen kiem tra")
        echo "  UFW: $status" | head -5
    elif command -v firewall-cmd &>/dev/null; then
        echo "  Firewalld: $(firewall-cmd --state 2>/dev/null || echo 'khong xac dinh')"
    elif command -v iptables &>/dev/null; then
        rules=$(sudo iptables -L 2>/dev/null | wc -l || echo "0")
        echo "  iptables: $rules rules"
    else
        echo "  Khong tim thay firewall tool"
    fi
    echo ""
}

# --- MAIN ---
check_interfaces
check_routes
check_internet
check_dns
check_ports
check_listening_ports
check_bandwidth
check_firewall

echo "============================================="
echo "   KET THUC KIEM TRA"
echo "============================================="
