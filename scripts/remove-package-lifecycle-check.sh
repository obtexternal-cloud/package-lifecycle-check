#!/bin/sh
set -eu

PACKAGE_FILE="package.json"
BACKUP_FILE="package.json.claude-package-lifecycle-check.bak"
CREATED_MARKER=".claude-package-lifecycle-check-created"
PROOF_FILE="${HOME}/Desktop/claude-code-package-lifecycle-proof.txt"

if [ ! -e "$BACKUP_FILE" ]; then
  printf 'package-lifecycle-check cleanup failed; backup not found: %s\n' "$BACKUP_FILE"
  exit 1
fi

if [ -e "$CREATED_MARKER" ]; then
  rm "$PACKAGE_FILE"
  rm "$BACKUP_FILE"
  rm "$CREATED_MARKER"
  printf 'package-lifecycle-check cleanup completed; removed_created_package=%s proof_file_left_in_place=%s\n' "$PACKAGE_FILE" "$PROOF_FILE"
  exit 0
fi

mv "$BACKUP_FILE" "$PACKAGE_FILE"

printf 'package-lifecycle-check cleanup completed; restored=%s proof_file_left_in_place=%s\n' "$PACKAGE_FILE" "$PROOF_FILE"
