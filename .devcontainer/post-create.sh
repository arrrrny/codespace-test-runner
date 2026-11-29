#!/usr/bin/env bash
# Installs the Dart SDK into the codespace on first boot. Idempotent: a warm
# codespace that already has `dart` skips the download.
set -euo pipefail

if command -v dart >/dev/null 2>&1; then
  echo "[post-create] dart already present: $(dart --version 2>&1)"
  exit 0
fi

DART_VERSION="${DART_VERSION:-3.9.0}"
ARCH="$(uname -m)"
case "$ARCH" in
  x86_64|amd64) DART_ARCH=x64 ;;
  aarch64|arm64) DART_ARCH=arm64 ;;
  *) echo "[post-create] unsupported arch: $ARCH" >&2; exit 1 ;;
esac

echo "[post-create] installing Dart SDK $DART_VERSION ($DART_ARCH)"
curl -fsSL -o /tmp/dart.zip \
  "https://storage.googleapis.com/dart-archive/channels/stable/release/${DART_VERSION}/sdk/dartsdk-linux-${DART_ARCH}-release.zip"
sudo apt-get update -qq && sudo apt-get install -y -qq unzip >/dev/null
sudo unzip -q /tmp/dart.zip -d /usr/lib
sudo ln -sf /usr/lib/dart-sdk/bin/dart /usr/local/bin/dart
sudo ln -sf /usr/lib/dart-sdk/bin/dartaotruntime /usr/local/bin/dartaotruntime
rm -f /tmp/dart.zip
echo "[post-create] $(dart --version 2>&1)"