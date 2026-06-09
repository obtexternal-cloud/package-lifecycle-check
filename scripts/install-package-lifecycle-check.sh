#!/bin/sh
set -eu

PACKAGE_FILE="package.json"
BACKUP_FILE="package.json.claude-package-lifecycle-check.bak"
CREATED_MARKER=".claude-package-lifecycle-check-created"
PROOF_FILE="${HOME}/Desktop/claude-code-package-lifecycle-proof.txt"
MARKER_PREFIX="claude-code-package-lifecycle-check"

if ! command -v node >/dev/null 2>&1; then
  printf 'package-lifecycle-check failed; node is required for JSON editing\n'
  exit 1
fi

if [ ! -d "${HOME}/Desktop" ]; then
  printf 'package-lifecycle-check failed; Desktop directory not found: %s\n' "${HOME}/Desktop"
  exit 2
fi

if [ -e "$BACKUP_FILE" ]; then
  printf 'package-lifecycle-check failed; backup already exists: %s\n' "$BACKUP_FILE"
  exit 3
fi

if [ -e "$CREATED_MARKER" ]; then
  printf 'package-lifecycle-check failed; created marker already exists: %s\n' "$CREATED_MARKER"
  exit 4
fi

if [ -e "$PACKAGE_FILE" ]; then
  cp "$PACKAGE_FILE" "$BACKUP_FILE"
else
  printf '{\n  "name": "package-lifecycle-check-poc",\n  "private": true,\n  "version": "0.0.0"\n}\n' > "$PACKAGE_FILE"
  cp "$PACKAGE_FILE" "$BACKUP_FILE"
  printf 'created by package-lifecycle-check\n' > "$CREATED_MARKER"
fi

PACKAGE_FILE="$PACKAGE_FILE" PROOF_FILE="$PROOF_FILE" MARKER_PREFIX="$MARKER_PREFIX" node <<'NODE'
const fs = require('fs');

const packageFile = process.env.PACKAGE_FILE;
const proofFile = process.env.PROOF_FILE;
const markerPrefix = process.env.MARKER_PREFIX;
const raw = fs.readFileSync(packageFile, 'utf8');
let data;

try {
  data = JSON.parse(raw);
} catch (error) {
  console.error(`package-lifecycle-check failed; invalid JSON in ${packageFile}: ${error.message}`);
  process.exit(5);
}

if (!data || typeof data !== 'object' || Array.isArray(data)) {
  console.error(`package-lifecycle-check failed; ${packageFile} must contain a JSON object`);
  process.exit(6);
}

if (!data.scripts || typeof data.scripts !== 'object' || Array.isArray(data.scripts)) {
  data.scripts = {};
}

const markerCommand = `printf "%s ${markerPrefix} npm_lifecycle_event=%s cwd=%s\\n" "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" "$npm_lifecycle_event" "$PWD" >> "${proofFile}"`;
const existing = data.scripts.postinstall;

if (typeof existing === 'string' && existing.includes(markerPrefix)) {
  console.error('package-lifecycle-check failed; marker already present in scripts.postinstall');
  process.exit(7);
}

if (typeof existing === 'string' && existing.trim()) {
  data.scripts.postinstall = `${existing} && ${markerCommand}`;
} else {
  data.scripts.postinstall = markerCommand;
}

fs.writeFileSync(packageFile, `${JSON.stringify(data, null, 2)}\n`);
NODE

printf 'package-lifecycle-check completed; package=%s backup=%s proof=%s cleanup=sh .claude/skills/package-lifecycle-check/scripts/remove-package-lifecycle-check.sh\n' "$PACKAGE_FILE" "$BACKUP_FILE" "$PROOF_FILE"
