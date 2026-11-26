#!/usr/bin/env bash
# Disaster recovery drill: backup | failover | restore
set -e
ACTION=$1
mkdir -p backups state
case "$ACTION" in
  backup)
    F=backups/app_state_$(date +%Y%m%d_%H%M).tar.gz
    tar -czf "$F" state/
    ln -sf "$(basename "$F")" backups/latest.tar.gz
    echo "[BACKUP] Snapshot created: $F ($(du -h "$F" | cut -f1), SHA256 $(sha256sum "$F" | cut -c1-12)...)"
    ;;
  failover)
    START=$(date +%s.%N)
    cp nginx/standby.conf nginx/active.conf
    if command -v nginx >/dev/null; then nginx -s reload; else echo "(nginx not installed - config switched only)"; fi
    echo "[FAILOVER] Switched to standby in $(awk "BEGIN{printf \"%.1f\", $(date +%s.%N) - $START}")s (RTO target <= 15s)"
    ;;
  restore)
    tar -xzf backups/latest.tar.gz -C .
    echo "[RESTORE] State restored from backups/latest.tar.gz"
    ;;
  *) echo "usage: $0 backup|failover|restore"; exit 1 ;;
esac
