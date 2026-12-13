#!/usr/bin/env bash
# Writes the Android signing key from the repository secrets.
# Sets the step output ready=true, or ready=false with a warning when the
# secrets are missing (run tool/setup_signing.ps1 once to create them).
# Every update must be signed with the same key, otherwise Android refuses
# to install it over the previous version.
set -euo pipefail

if [ -z "${KEYSTORE_BASE64:-}" ] || [ -z "${KEYSTORE_PASSWORD:-}" ] || [ -z "${KEY_ALIAS:-}" ]; then
  echo "::warning::Android build skipped: signing secrets are missing. Run tool/setup_signing.ps1 once (see README)."
  echo "ready=false" >> "$GITHUB_OUTPUT"
  exit 0
fi

echo "$KEYSTORE_BASE64" | base64 -d > android/app/upload-keystore.jks
{
  echo "storeFile=upload-keystore.jks"
  echo "storePassword=$KEYSTORE_PASSWORD"
  echo "keyPassword=$KEYSTORE_PASSWORD"
  echo "keyAlias=$KEY_ALIAS"
} > android/key.properties
echo "ready=true" >> "$GITHUB_OUTPUT"
