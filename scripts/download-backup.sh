#!/bin/bash -ex
# Downloads the latest backup from the backup server into userfiles/.
#
# The database dump and the private files are encrypted with age. Decrypting
# them requires:
# - age 1.3 or later, for the post-quantum keys.
# - An age identity whose public key is listed in jenkins/backup-recipients.txt
#   in the homelab repository. A new machine needs its own key, created with
#   `age-keygen -pq` and added there; it can decrypt from the next daily backup.
# - BACKUP_AGE_IDENTITY_COMMAND: a shell command that prints that identity, for
#   example:
#   export BACKUP_AGE_IDENTITY_COMMAND='RBW_PROFILE=pieter rbw get "age backups t14s"'
#   export BACKUP_AGE_IDENTITY_COMMAND='cat ~/.config/age/backup.key'
# The identity is passed to age through a process substitution, so it is never
# stored in a shell variable or printed by `bash -x`.

set -o pipefail

: "${BACKUP_AGE_IDENTITY_COMMAND:?must hold a command that prints the age identity, see scripts/download-backup.sh}"

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )"
cd $SCRIPT_DIR/..

HOST=arch-beelink.lan
BACKUP=/srv/workspace/backups/zonnedauw/daily.0

# Prints the decrypted content of a file in the encrypted/ folder of the backup.
# The encrypted file is read over SSH, so no copy of it is kept.
decrypt() {
  ssh $HOST cat "$BACKUP/encrypted/$1" | age --decrypt --identity <(bash -c "$BACKUP_AGE_IDENTITY_COMMAND")
}

# Copy the unencrypted files. The decrypted files are excluded, so --delete does
# not remove them.
mkdir -p userfiles
rsync -az --delete --exclude=/encrypted/ --exclude=/dump.sql.gz --exclude=/private/ $HOST:$BACKUP/ userfiles

# Decrypt into temporary paths first, so a failed decryption leaves the previous
# download intact. A later run of the rsync above deletes leftover temporary
# paths.
decrypt dump.sql.gz.age > userfiles/dump.sql.gz.tmp
mkdir userfiles/private.tmp
decrypt private.tar.age | tar --extract --file=- --directory=userfiles/private.tmp

# Replace the previous files, so no stale private files remain.
mv userfiles/dump.sql.gz.tmp userfiles/dump.sql.gz
chmod u+w -R userfiles/private 2> /dev/null || true
rm -rf userfiles/private
mv userfiles/private.tmp/private userfiles/private
rmdir userfiles/private.tmp
