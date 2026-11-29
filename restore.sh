bash

#!/bin/bash

set -euo pipefail

# Smart Backup System - Restore Script

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

BACKUP_ID="${1:-}"
RESTORE_DIR="${2:-}"
BACKUP_ROOT="${3:-$PROJECT_DIR/backups/local}"

if [[ -z "$BACKUP_ID" || -z "$RESTORE_DIR" ]]; then
    echo "Usage: ./scripts/restore.sh BACKUP_ID RESTORE_DIR [BACKUP_ROOT]"
    exit 1
fi

# Validate backup ID
if [[ ! "$BACKUP_ID" =~ ^snapshot_[0-9]{8}_[0-9]{6}_[0-9]+$ ]]; then
    echo "Error: Invalid backup ID format."
    exit 1
fi

BACKUP_ROOT="$(realpath -m "$BACKUP_ROOT")"
RESTORE_DIR="$(realpath -m "$RESTORE_DIR")"

SELECTED_BACKUP="$BACKUP_ROOT/$BACKUP_ID"

# Check backup exists
if [[ ! -d "$SELECTED_BACKUP" ]]; then
    echo "Error: Selected backup does not exist."
    exit 1
fi

# Check backup is complete
if [[ ! -f "$SELECTED_BACKUP/.complete" ]]; then
    echo "Error: Backup is incomplete or not verified."
    exit 1
fi

# Prevent restore destination from being inside backup storage
if [[ "$RESTORE_DIR" == "$BACKUP_ROOT" || "$RESTORE_DIR" == "$BACKUP_ROOT/"* ]]; then
    echo "Error: Restore destination cannot be inside backup storage."
    exit 1
fi

# Create restore destination if needed
mkdir -p "$RESTORE_DIR"

# Prevent overwriting existing files
if [[ -n "$(find "$RESTORE_DIR" -mindepth 1 -print -quit)" ]]; then
    echo "Error: Restore destination must be empty."
    echo "Choose a new empty directory."
    exit 1
fi

echo "======================================"
echo " SMART BACKUP RESTORE"
echo "======================================"
echo "Selected backup: $BACKUP_ID"
echo "Backup location: $SELECTED_BACKUP"
echo "Restore target : $RESTORE_DIR"
echo

# Restore selected snapshot
rsync -a \
    --exclude='/.complete' \
    "$SELECTED_BACKUP/" \
    "$RESTORE_DIR/"

echo
echo "Restore completed successfully!"
echo "Restored files to: $RESTORE_DIR"