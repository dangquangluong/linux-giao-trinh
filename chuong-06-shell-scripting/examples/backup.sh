#!/bin/bash
# =============================================================================
# Chuong 6: Script backup thu muc voi timestamp
# =============================================================================
set -euo pipefail

# --- CAU HINH ---
SOURCE_DIR="${1:-$HOME}"             # Thu muc can backup (mac dinh: home)
BACKUP_DIR="${2:-/tmp/backups}"      # Noi luu backup
MAX_BACKUPS=5                         # So luong backup giu lai
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
BACKUP_NAME="backup_${TIMESTAMP}.tar.gz"

# --- HAM ---

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1"
}

check_source() {
    if [ ! -d "$SOURCE_DIR" ]; then
        log "LOI: Thu muc nguon khong ton tai: $SOURCE_DIR"
        exit 1
    fi
}

create_backup_dir() {
    if [ ! -d "$BACKUP_DIR" ]; then
        mkdir -p "$BACKUP_DIR"
        log "Da tao thu muc backup: $BACKUP_DIR"
    fi
}

perform_backup() {
    log "Bat dau backup..."
    log "  Nguon: $SOURCE_DIR"
    log "  Dich:  $BACKUP_DIR/$BACKUP_NAME"

    tar -czf "$BACKUP_DIR/$BACKUP_NAME" \
        --exclude="*.tmp" \
        --exclude=".cache" \
        --exclude="node_modules" \
        -C "$(dirname "$SOURCE_DIR")" \
        "$(basename "$SOURCE_DIR")" 2>/dev/null

    if [ $? -eq 0 ]; then
        local size=$(ls -lh "$BACKUP_DIR/$BACKUP_NAME" | awk '{print $5}')
        log "Backup thanh cong! Kich thuoc: $size"
    else
        log "LOI: Backup that bai!"
        exit 1
    fi
}

cleanup_old_backups() {
    local count=$(ls -1 "$BACKUP_DIR"/backup_*.tar.gz 2>/dev/null | wc -l)

    if [ "$count" -gt "$MAX_BACKUPS" ]; then
        local to_delete=$((count - MAX_BACKUPS))
        log "Don dep: xoa $to_delete backup cu..."

        ls -1t "$BACKUP_DIR"/backup_*.tar.gz | tail -n "$to_delete" | while read -r file; do
            rm -f "$file"
            log "  Da xoa: $(basename "$file")"
        done
    fi
}

show_summary() {
    echo ""
    log "=== TOM TAT ==="
    log "Danh sach backup hien co:"
    ls -lht "$BACKUP_DIR"/backup_*.tar.gz 2>/dev/null | awk '{print "  " $5, $6, $7, $8, $9}'
    local total_size=$(du -sh "$BACKUP_DIR" 2>/dev/null | awk '{print $1}')
    log "Tong dung luong backup: $total_size"
}

# --- MAIN ---
log "========================================="
log "   BACKUP SCRIPT"
log "========================================="

check_source
create_backup_dir
perform_backup
cleanup_old_backups
show_summary

log ""
log "Hoan thanh!"
