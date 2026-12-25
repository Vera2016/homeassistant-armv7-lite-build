#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HA_CORE_DIR="${HA_CORE_DIR:-$HOME/ha-core}"
DOCKERFILE_NAME="Dockerfile.homeassistant-armv7-lite"
STUB_NAME="hassio_stub.py"
IMAGE_TAG="${IMAGE_TAG:-homeassistant-armv7-lite:latest}"
EXPORT_TAR="${EXPORT_TAR:-$HOME/homeassistant-armv7-lite.tar.gz}"
PULL_BASE="${PULL_BASE:-false}"

if [ ! -d "$HA_CORE_DIR/homeassistant" ]; then
  echo "错误: 未在 $HA_CORE_DIR 找到 home-assistant/core 源码，请通过 HA_CORE_DIR 指定路径" >&2
  exit 1
fi

cp "$SCRIPT_DIR/$DOCKERFILE_NAME" "$HA_CORE_DIR/$DOCKERFILE_NAME"
cp "$SCRIPT_DIR/$STUB_NAME" "$HA_CORE_DIR/$STUB_NAME"

cd "$HA_CORE_DIR"
docker buildx build \
  --platform linux/arm/v7 \
  --pull="$PULL_BASE" \
  --progress=plain \
  -f "$DOCKERFILE_NAME" \
  -t "$IMAGE_TAG" \
  --load .

if [ "${SKIP_EXPORT:-0}" != "1" ]; then
  docker save "$IMAGE_TAG" | gzip -1 > "$EXPORT_TAR"
  ls -lh "$EXPORT_TAR"
fi
