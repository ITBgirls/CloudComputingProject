#!/bin/bash
# Ridley University health check - runs every 5 minutes from cron
LOG=/var/log/ridley-health.log
PROBLEMS=0
check() {
  if eval "$2" > /dev/null 2>&1; then
    echo "OK    $1"
  else
    echo "FAIL  $1"
    logger -p user.err -t ridley-health "FAIL: $1"
    PROBLEMS=$((PROBLEMS + 1))
  fi
}
{
  echo "=== $(date '+%F %T') ==="
  for s in apache2 mariadb ssh fail2ban ufw cron; do
    check "service $s running" "systemctl is-active --quiet $s"
  done
  check "website HTTPS serves Ridley homepage" "curl -skf https://localhost | grep -q 'Ridley University'"
  check "off-host backup disk mounted" "mountpoint -q /mnt/offhost"
  check "root disk below 85%" "[ \$(df --output=pcent / | tail -1 | tr -dc 0-9) -lt 85 ]"
  check "backup disk below 85%" "[ \$(df --output=pcent /mnt/offhost | tail -1 | tr -dc 0-9) -lt 85 ]"
  check "database backup newer than 5 hours" "find /mnt/offhost/ridley -name 'db_*.gpg' -mmin -300 | grep -q ."
  echo "Problems: $PROBLEMS"
} >> "$LOG"
[ "$PROBLEMS" -eq 0 ] && logger -t ridley-health "All checks passed"
exit 0
