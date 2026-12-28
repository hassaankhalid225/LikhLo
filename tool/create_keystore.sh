#!/usr/bin/env bash
# Creates the Play upload key once. Never overwrites an existing keystore and
# never prints the password; it is stored in android/key.properties.
set -euo pipefail
cd "$(dirname "$0")/../android"
if [[ -e upload-keystore.jks || -e key.properties ]]; then
  echo "upload-keystore.jks or key.properties already exists. Nothing changed." >&2
  exit 1
fi
umask 077
# 512 random bytes leave well over 32 letters and digits after filtering.
KS_PASS="$(head -c 512 /dev/urandom | LC_ALL=C tr -dc 'A-Za-z0-9')"
KS_PASS="${KS_PASS:0:32}"
[[ ${#KS_PASS} -eq 32 ]] || { echo "Could not make a password" >&2; exit 1; }
export KS_PASS
keytool -genkeypair -keystore upload-keystore.jks -storetype PKCS12 \
  -alias upload -keyalg RSA -keysize 4096 -validity 10950 \
  -storepass:env KS_PASS -keypass:env KS_PASS \
  -dname "CN=Hassaan Khalid, O=Hassaan Khalid, C=PK"
cat > key.properties <<EOF
storeFile=upload-keystore.jks
storePassword=$KS_PASS
keyAlias=upload
keyPassword=$KS_PASS
EOF
echo "Created android/upload-keystore.jks and android/key.properties. Back up both."
