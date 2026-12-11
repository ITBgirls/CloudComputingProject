#!/bin/bash
# Ridley University encrypted backup
# Usage: ridley-backup.sh full   (database + files, nightly)
#        ridley-backup.sh db     (database only, every 4 hours)
set -euo pipefail
trap 'logger -p user.err -t ridley-backup "Backup FAILED"' ERR

MODE="${1:-full}"
STAMP=$(date +%F_%H%M)
WORK=/var/backups/ridley
OFFHOST=/mnt/offhost/ridley
RECIPIENT="backup@ridley.local"
export GNUPGHOME=/root/.gnupg

mountpoint -q /mnt/offhost || { logger -p user.err -t ridley-backup "Off-host disk not mounted"; exit 1; }
mkdir -p "$WORK" "$OFFHOST"
chmod 700 "$WORK" "$OFFHOST"

# 1. Database dump (consistent, without locking tables)
mariadb-dump --single-transaction --databases ridley | gzip > "$WORK/db_$STAMP.sql.gz"

# 2. Files and web server configuration (full runs only)
if [ "$MODE" = "full" ]; then
  tar --exclude='ridley-university/backups' -czf "$WORK/srv_$STAMP.tar.gz" -C /srv ridley-university
  tar -czf "$WORK/web_$STAMP.tar.gz" -C / var/www/html etc/apache2/sites-available
fi

# 3. Encrypt, checksum, copy off-host, delete the unencrypted file
for f in "$WORK"/*_"$STAMP".*gz; do
  gpg --batch --yes --trust-model always --encrypt --recipient "$RECIPIENT" --output "$f.gpg" "$f"
  (cd "$WORK" && sha256sum "$(basename "$f").gpg" > "$(basename "$f").gpg.sha256")
  cp "$f.gpg" "$f.gpg.sha256" "$OFFHOST/"
  rm -f "$f"
done

# 4. Retention: 7 days locally, 28 days off-host
find "$WORK" -name '*.gpg*' -mtime +7 -delete
find "$OFFHOST" -name '*.gpg*' -mtime +28 -delete
logger -t ridley-backup "Backup $STAMP ($MODE) completed"
echo "Backup $STAMP ($MODE) completed"
