#!/bin/bash

BASE="/srv/sauvegardes"
SOURCE="/srv/sonagri"
JOURNAL="/var/log/sonagri-sauvegarde.log"

if [[ "$EUID" -ne 0 ]]; then
    echo "Lance ce script avec sudo." >&2
    exit 1
fi

exec >> "$JOURNAL" 2>&1

DATE=$(/usr/bin/date +%F)
DESTINATION="$BASE/$DATE"
ARCHIVE="$DESTINATION/sonagri-etc-$DATE.tar.gz"

echo "[$(/usr/bin/date '+%F %T')] Début de la sauvegarde"

if [[ ! -d "$SOURCE" || ! -d /etc ]]; then
    echo "[$(/usr/bin/date '+%F %T')] ERREUR : dossier source absent"
    exit 1
fi

if ! /usr/bin/mkdir -p "$DESTINATION"; then
    echo "[$(/usr/bin/date '+%F %T')] ERREUR : création de $DESTINATION impossible"
    exit 1
fi

if ! /usr/bin/tar -czf "$ARCHIVE" -C / srv/sonagri etc; then
    echo "[$(/usr/bin/date '+%F %T')] ERREUR : création de l'archive échouée"
    exit 1
fi

echo "[$(/usr/bin/date '+%F %T')] Sauvegarde réussie : $ARCHIVE"
exit 0
