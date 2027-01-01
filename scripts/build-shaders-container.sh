#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -ne 4 ]; then
  echo "Usage: $0 <root> <docker> <image> <platform>" >&2
  exit 1
fi

root=$1
docker=$2
image=$3
platform=$4

source "$(dirname "$0")/container-workspace.sh"

dttr_prepare_container_workspace "$root" "dttr-shader-container" \
  --exclude='./modules/sidecar/shaders/cache'

"$docker" run --rm \
  --platform "$platform" \
  -v "$DTTR_CONTAINER_WORKSPACE:/workspace" \
  -w /workspace \
  "$image" bash ./scripts/ci-build-shaders.sh

dttr_copy_staged_output_back "$root" "modules/sidecar/shaders/cache/sdl3gpu"
